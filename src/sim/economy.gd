class_name Economy
extends RefCounted
## Nakit, enflasyon, aylık gider, faturalar/tahsilat, yıllık vergi ve iflas (GDD 13).

var data: GameData


func _init(game_data: GameData) -> void:
	data = game_data


## enflasyon(yıl): base_year'a göre fiyat çarpanı. "historical" mod M7'de (şimdilik "simple" kullanılır).
static func inflation(game_data: GameData, year: int) -> float:
	var rate: float = game_data.balf("economy.simple_rate")
	return pow(1.0 + rate, year - game_data.bali("time.base_year"))


## Gider öder (vergi matrahından düşülür).
## kind/detail: finans ekranındaki "Son hareketler" satırı (K-152; metin LEDGER_<KIND>).
func pay(state: SimState, amount: float, kind: String = "other", detail: String = "") -> void:
	state.cash -= amount
	state.book(0.0, amount)
	state.log_cash(-amount, kind, detail)


## Kasaya para girer. income_part: bunun ajans geliri (vergi matrahı) olan kısmı; avans ve kredi gibi gelir olmayan girişte 0.
func receive(state: SimState, amount: float, income_part: float, kind: String, detail: String = "") -> void:
	state.cash += amount
	if income_part != 0.0:
		state.book(income_part, 0.0)
	state.log_cash(amount, kind, detail)


## Müşteri adına medya ödemesi (vergiye girmez): tedarikçiye vadeli ödenir (GDD 13.3 "peşin veya 30 gün").
func add_payable(state: SimState, amount: float) -> void:
	state.payables.append({"amount": amount, "due_week": state.clock.week_index + data.bali("cashflow.media_payment_weeks")})


## Müşteriye fatura keser. amount: toplam tutar; income_part: bunun ajans geliri olan kısmı (fee, komisyon, prim).
func invoice(state: SimState, client: Dictionary, amount: float, income_part: float) -> void:
	var pay_score: float = float(client["personality"]["pay"])
	var weeks: int = 0
	for term: Dictionary in data.bal("cashflow.payment_terms"):
		if pay_score >= float(term["min_pay"]):
			weeks = int(term["weeks"])
			break
	var late_p: float = (100.0 - pay_score) / 100.0 * data.balf("cashflow.late_chance_mult")
	if state.rng.chance("economy", late_p):
		var extra: Array = data.bal("cashflow.late_extra_weeks")
		weeks += state.rng.range_i("economy", int(extra[0]), int(extra[1]))
	state.receivables.append({"client_id": client["id"], "name": str(client.get("name", "")), "amount": amount, "income": income_part,
		"due_week": state.clock.week_index + weeks})


## Müşterinin kampanya başında ödediği medya avansı (K-050): mahalle esnafı vermez, yerel yarısını, ulusal ve çok uluslu tamamını.
func media_advance(client: Dictionary, media_budget: float) -> float:
	return media_budget * float(data.bal("cashflow.media_advance_by_scale")[int(client.get("scale", 0))])


## Her hafta sonu: vadesi gelen faturaları tahsil et, kırmızı süreyi say, iflası kontrol et.
func weekly(state: SimState) -> void:
	var remaining: Array[Dictionary] = []
	for r: Dictionary in state.receivables:
		if int(r["due_week"]) <= state.clock.week_index:
			receive(state, float(r["amount"]), float(r["income"]), "collect", str(r.get("name", _client_name(state, str(r.get("client_id", ""))))))
		else:
			remaining.append(r)
	state.receivables = remaining
	var unpaid: Array[Dictionary] = []
	for p: Dictionary in state.payables:
		if int(p["due_week"]) <= state.clock.week_index:
			state.cash -= float(p["amount"])
			state.log_cash(-float(p["amount"]), "media")
		else:
			unpaid.append(p)
	state.payables = unpaid
	var oldest: int = state.clock.week_index - _ledger_weeks()
	while not state.ledger.is_empty() and int(state.ledger[0]["w"]) <= oldest:
		state.ledger.pop_front()
	if state.cash < 0.0:
		state.red_weeks += 1
		if state.red_weeks >= data.bali("cashflow.red_weeks_to_bankrupt"):
			state.bankrupt = true
	else:
		state.red_weeks = 0


## Her ay sonu: sabit gider + extra (kira ve maaşlar+SGK; M7'de yazılım abonelikleri eklenecek).
func monthly(state: SimState, extra: float = 0.0) -> void:
	pay(state, data.balf("cashflow.monthly_base_cost") * inflation(data, state.clock.year()) + extra, "monthly")


## Ay sonu giderleri kalem kalem (K-152): MonthlyCosts.breakdown; kredi taksiti hariç (LoanSystem öder).
func monthly_parts(state: SimState, parts: Dictionary) -> void:
	for key: String in MonthlyCosts.ORDER:
		if key == "loan" or float(parts.get(key, 0.0)) <= 0.0:
			continue
		pay(state, float(parts[key]), key)


## Yıl sonu: kurumlar vergisi (kâr varsa) ve yıllık sayaçların sıfırlanması.
func yearly(state: SimState) -> float:
	var profit: float = state.year_income - state.year_expense
	var tax: float = maxf(0.0, profit) * data.balf("economy.corporate_tax")
	state.cash -= tax
	state.log_cash(-tax, "tax")
	state.year_income = 0.0
	state.year_expense = 0.0
	if tax > 0.0:
		state.book(0.0, tax, false)  # K-149: finans grafiğinde görünsün; gelecek yılın matrahından düşmesin
	# Aylık finans kaydı (yalnızca arayüz için): son cashflow.history_months ay.
	while state.finance_months.size() > data.bali("cashflow.history_months"):
		state.finance_months.pop_front()
	return tax


func _ledger_weeks() -> int:
	return data.bali("cashflow.ledger_weeks")


static func _client_name(state: SimState, client_id: String) -> String:
	var c: Dictionary = state.clients.get(client_id, {})
	return str(c.get("name", ""))
