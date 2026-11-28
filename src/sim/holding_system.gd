class_name HoldingSystem
extends RefCounted
## Holding: yan şirketler (GDD 18, K-155). Plaza katından (holding.min_office) itibaren satın alınır.
## Her yan şirket her ay küçük bir kâr getirir ve ajansa kalıcı bir avantaj verir (data/subsidiaries.json "effects").
## state.holding: id → { "week": alındığı hafta }.
##
## Etki anahtarları (hepsi isteğe bağlı; birden çok şirketinki birleşir):
##   production_margin_mult  prodüksiyon marjı çarpanı (MediaPlanning.settle_delivery; en çok holding.max_production_margin)
##   event_rep_loss_mult     olaylardaki itibar kaybı çarpanı (EventEffects)
##   commission_bonus        medya komisyonuna eklenir (kampanya başında setup.commission_rate)
##   category_er_mult        { kanal kategorisi: etkileşim çarpanı } (kampanya başında setup.category_er_mult)
##   influencer_fee_mult     influencer ücreti çarpanı (InfluencerSystem.fee)

var data: GameData


func _init(game_data: GameData) -> void:
	data = game_data


func unlocked(state: SimState) -> bool:
	return state.office_level >= data.bali("holding.min_office")


func owns(state: SimState, id: String) -> bool:
	return state.holding.has(id)


func price(state: SimState, id: String) -> float:
	return float(data.subsidiaries[id]["price_1990"]) * Economy.inflation(data, state.clock.year())


func monthly_profit(state: SimState, id: String) -> float:
	return float(data.subsidiaries[id]["profit_1990"]) * Economy.inflation(data, state.clock.year())


## "" ya da neden alınamadığı (hata anahtarı).
func block_reason(state: SimState, id: String) -> String:
	if not data.subsidiaries.has(id):
		return "ERR_HOLDING_LOCKED"
	if owns(state, id):
		return "ERR_HOLDING_OWNED"
	if not unlocked(state):
		return "ERR_HOLDING_LOCKED"
	if int(data.subsidiaries[id]["available_from"]) > state.clock.year():
		return "ERR_HOLDING_YEAR"
	if state.cash < price(state, id):
		return "ERR_NO_CASH"
	return ""


func buy(state: SimState, economy: Economy, id: String) -> String:
	var err: String = block_reason(state, id)
	if not err.is_empty():
		return err
	economy.pay(state, price(state, id), "holding", str(data.subsidiaries[id]["name_key"]))
	state.holding[id] = {"week": state.clock.week_index}
	return ""


## Ay sonu: sahip olunan şirketlerin kârı kasaya girer (vergi matrahına da).
func monthly(state: SimState, economy: Economy) -> void:
	var total: float = 0.0
	for id: String in state.holding:
		total += monthly_profit(state, id)
	if total > 0.0:
		economy.receive(state, total, total, "holding_income")


## Sahip olunan şirketlerin birleşik etkisi.
static func effects(game_data: GameData, state: SimState) -> Dictionary:
	var out: Dictionary = {"production_margin_mult": 1.0, "event_rep_loss_mult": 1.0, "commission_bonus": 0.0,
		"category_er_mult": {}, "influencer_fee_mult": 1.0}
	for id: String in state.holding:
		var fx: Dictionary = game_data.subsidiaries.get(id, {}).get("effects", {})
		for key: String in fx:
			match key:
				"commission_bonus":
					out[key] = float(out[key]) + float(fx[key])
				"category_er_mult":
					var cats: Dictionary = out[key]
					for cat: String in fx[key]:
						cats[cat] = float(cats.get(cat, 1.0)) * float(fx[key][cat])
				_:
					out[key] = float(out[key]) * float(fx[key])
	return out
