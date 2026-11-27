class_name FinancePanel
extends VBoxContainer
## Finans özeti (GDD 13.6, M2 sade sürüm): nakit, bekleyen tahsilat/ödemeler, dönem gelir-gideri;
## banka kredisi (GDD 13.5, M10). UI-2d (Cozy Refined referansı):
## sekmeler (bu ay / son 3 ay / bu yıl), nakit-gelir-gider şeridi, ikonlu ödeme satırları, son 6 ay gelir grafiği,
## kredi ve matbaa kartları. Dönem gelir-gideri SimState.finance_months kaydından okunur.
## K-122: kaydırma yok; üstte görünüm sekmeleri (özet / banka kredisi / matbaalar), dönem sekmeleri yalnız özette.

const PERIODS: Array = [["month", "UI_FIN_TAB_MONTH"], ["quarter", "UI_FIN_TAB_QUARTER"], ["year", "UI_FIN_SECTION_YEAR"]]
const CHART_MONTHS: int = 6
const COST_ICONS: Dictionary = {"payroll": "users", "rent": "building", "tools": "device-desktop", "equipment": "tool",
	"loan": "building-bank", "base": "receipt"}
const VIEWS: Array = [["summary", "UI_FIN_VIEW_SUMMARY"], ["ledger", "UI_FIN_VIEW_LEDGER"], ["loan", "UI_LOAN_TITLE"], ["suppliers", "UI_SUPPLIERS"]]

var _period: String = "month"
var _view: String = "summary"
var _views: HBoxContainer
var _summary_card: PanelContainer
var _mid: HBoxContainer
var _tabs: HBoxContainer
var _summary: HBoxContainer
var _rows: VBoxContainer
var _chart: FinanceChart
var _suppliers: VBoxContainer
var _loan: VBoxContainer
var _ledger: FinanceLedger  # K-152: son hareketler
var _ledger_card: PanelContainer
var _sig: String = ""
var _costs_open: bool = false  # S8: satır kartında aylık gider dökümü açık mı
var _loan_amount: int = -1  # S8: kredi tutarı ve vadesi seçili düğmeler (açılır menü yerine)
var _loan_term: int = 1


func _init() -> void:
	add_theme_constant_override("separation", CozyTheme.SPACE_M)
	add_child(UiUtil.heading(tr("MENU_FINANCE")))
	var top: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_M)
	# Taslak 16: kısa başlık ve bilgi işareti; uzun açıklama işaretin üstüne gelince çıkar.
	_views = UiUtil.hbox(0)
	top.add_child(_views)
	var info: TextureRect = UiUtil.icon("info", 16, CozyTheme.FOREST)
	info.mouse_filter = Control.MOUSE_FILTER_STOP
	info.tooltip_text = tr("UI_FINANCE_SHORT") + "
" + tr("UI_FINANCE_HINT")
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(info)
	top.add_child(UiUtil.spacer())
	_tabs = UiUtil.hbox(0)
	top.add_child(_tabs)
	add_child(top)
	_summary_card = _card()
	_summary = UiUtil.hbox(CozyTheme.SPACE_M)
	_summary_card.add_child(_summary)
	var mid: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_M)
	add_child(mid)
	_mid = mid
	var rows_card: PanelContainer = _card(mid)
	rows_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows_card.size_flags_stretch_ratio = 1.6
	rows_card.custom_minimum_size.y = float(DataDB.data.raw["ui_layout.json"]["finance_rows_height"])  # S8: döküm açılınca pencere zıplamasın
	_rows = UiUtil.vbox(CozyTheme.SPACE_S)
	rows_card.add_child(_rows)
	var chart_card: PanelContainer = _card(mid)
	chart_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var chart_col: VBoxContainer = UiUtil.vbox(4)
	chart_card.add_child(chart_col)
	chart_col.add_child(UiUtil.label(tr("UI_FIN_CHART"), 13, CozyTheme.MUTED))
	_chart = FinanceChart.new()
	_chart.custom_minimum_size = Vector2(150.0, 120.0)
	_chart.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chart_col.add_child(_chart)
	_ledger_card = _card()
	_ledger_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_ledger = FinanceLedger.new()
	_ledger_card.add_child(_ledger)
	_loan = _titled_card("building-bank", tr("UI_LOAN_TITLE"))
	_suppliers = _titled_card("receipt", tr("UI_SUPPLIERS"))


func _card(parent: Control = self) -> PanelContainer:
	var card: PanelContainer = PanelContainer.new()
	card.theme_type_variation = "Card"
	parent.add_child(card)
	return card


## İkonlu başlıklı kart; içerik kutusunu döndürür.
func _titled_card(icon_name: String, title: String) -> VBoxContainer:
	var col: VBoxContainer = UiUtil.vbox(CozyTheme.SPACE_S)
	_card().add_child(col)
	var head: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_S)
	head.add_child(UiUtil.icon(icon_name, 26, CozyTheme.FOREST))
	var l: Label = Label.new()
	l.text = title
	l.theme_type_variation = "CardHeading"
	head.add_child(l)
	col.add_child(head)
	var body: VBoxContainer = UiUtil.vbox(6)
	col.add_child(body)
	return body


func _tab_buttons() -> void:
	UiUtil.clear(_views)
	_views.add_child(UiUtil.segmented(VIEWS, _view, func(id: String) -> void:
		_view = id
		refresh()))
	UiUtil.clear(_tabs)
	_tabs.add_child(UiUtil.segmented(PERIODS, _period, func(id: String) -> void:
		_period = id
		refresh()))
	_tabs.visible = _view == "summary"
	_summary_card.visible = _view == "summary"
	_mid.visible = _view == "summary"
	_ledger_card.visible = _view == "ledger"
	_loan.get_parent().get_parent().visible = _view == "loan"
	_suppliers.get_parent().get_parent().visible = _view == "suppliers"


## Seçili dönemin (gelir, gider)'i: bu ay ve son 3 ay aylık kayıttan, bu yıl yıl toplamından.
func _period_totals(s: SimState) -> Vector2:
	if _period == "year":
		return Vector2(s.year_income, s.year_expense)
	var now: int = s.clock.year() * 12 + s.clock.month() - 1
	var span: int = 1 if _period == "month" else 3
	var total: Vector2 = Vector2.ZERO
	for rec: Dictionary in s.finance_months:
		if int(rec["m"]) > now - span:
			total += Vector2(float(rec["in"]), float(rec["out"]))
	return total


## Son n ayın gelirleri (key "in") ya da giderleri ("out"); kaydı olmayan ay 0, eskiden yeniye.
static func _recent_income(s: SimState, n: int, key: String = "in") -> Array[float]:
	var now: int = s.clock.year() * 12 + s.clock.month() - 1
	var by_month: Dictionary = {}
	for rec: Dictionary in s.finance_months:
		by_month[int(rec["m"])] = float(rec[key])
	var out: Array[float] = []
	for k: int in range(now - n + 1, now + 1):
		out.append(float(by_month.get(k, 0.0)))
	return out


func _summary_item(icon_name: String, icon_color: Color, name: String, value: String, value_color: Color) -> void:
	var item: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_S)
	item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item.add_child(UiUtil.icon(icon_name, 30, icon_color))
	var col: VBoxContainer = UiUtil.vbox(0)
	col.add_child(UiUtil.label(name, 13, CozyTheme.MUTED))
	var v: Label = UiUtil.label(value, 18, value_color)
	v.add_theme_font_override("font", CozyTheme.strong_font(800))
	col.add_child(v)
	item.add_child(col)
	if _summary.get_child_count() > 0:
		_summary.add_child(VSeparator.new())
	_summary.add_child(item)


func _row(icon_name: String, name: String, value: String, color: Color = CozyTheme.TEXT, extra: Control = null) -> void:
	var row: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_S)
	row.add_child(UiUtil.icon(icon_name, 20, CozyTheme.FOREST_LIGHT))
	var n: Label = UiUtil.label(name, 13, CozyTheme.TEXT)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(n)
	if extra != null:
		row.add_child(extra)
	if not value.is_empty():
		var v: Label = UiUtil.label(value, 13, color)
		v.add_theme_font_override("font", CozyTheme.strong_font(760))
		v.custom_minimum_size.x = 96.0 if extra != null else 0.0
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(v)
	_rows.add_child(row)


## Matbaalarla ilişki puanı ve aktif anlaşmalar (GDD 10.3).
func _refresh_suppliers(s: SimState) -> void:
	UiUtil.clear(_suppliers)
	var data: GameData = DataDB.data
	for id: String in data.supplier_ids:
		_suppliers.add_child(UiUtil.label(tr("UI_SUPPLIER_LINE") % [tr(data.suppliers[id]["name_key"]),
			int(GameState.sim.suppliers.relationship(s, id))], 15))
	for deal: Dictionary in s.supplier_deals:
		_suppliers.add_child(UiUtil.label("✓ %s: %s" % [tr(data.suppliers[deal["supplier"]]["name_key"]),
			UiUtil.supplier_offer_text(deal)], 15, CozyTheme.POSITIVE))


func refresh() -> void:
	var s: SimState = GameState.sim.state
	var data: GameData = DataDB.data
	_tab_buttons()
	var receivable: float = 0.0
	var next_due: int = -1
	for r: Dictionary in s.receivables:
		receivable += float(r["amount"])
		if next_due < 0 or int(r["due_week"]) < next_due:
			next_due = int(r["due_week"])
	var payable: float = 0.0
	for p: Dictionary in s.payables:
		payable += float(p["amount"])
	var totals: Vector2 = _period_totals(s)
	UiUtil.clear(_summary)
	_summary_item("wallet", CozyTheme.FOREST, tr("UI_FIN_CASH"), UiUtil.money(s.cash),
		CozyTheme.NEGATIVE if s.cash < 0.0 else CozyTheme.TEXT)
	_summary_item("arrow-up", CozyTheme.POSITIVE, tr("UI_FIN_INCOME"), UiUtil.money(totals.x), CozyTheme.TEXT)
	_summary_item("arrow-down", CozyTheme.NEGATIVE, tr("UI_FIN_EXPENSE"), UiUtil.money(totals.y), CozyTheme.TEXT)
	UiUtil.clear(_rows)
	if _costs_open:
		_cost_rows()
	else:
		_main_rows(s, data, receivable, next_due, payable)
	_chart.values = _recent_income(s, CHART_MONTHS)
	_chart.expenses = _recent_income(s, CHART_MONTHS, "out")
	_chart.months.clear()
	for k: int in CHART_MONTHS:
		var m: int = posmod(s.clock.month() - 1 - (CHART_MONTHS - 1 - k), 12) + 1
		_chart.months.append(tr("MONTH_%d" % m).substr(0, 3))
	_chart.empty_text = tr("UI_FIN_CHART_EMPTY")
	_chart.queue_redraw()
	_refresh_suppliers(s)
	_refresh_loan(s)
	if _view == "ledger":
		_ledger.refresh(s)


func _main_rows(s: SimState, data: GameData, receivable: float, next_due: int, payable: float) -> void:
	_row("receipt", tr("UI_FIN_RECEIVABLE"), "%s (%d)" % [UiUtil.money(receivable), s.receivables.size()])
	_row("calendar", tr("UI_FIN_NEXT_DUE"), tr("UI_WEEKS") % (next_due - s.clock.week_index) if next_due >= 0 else "—")
	_row("speakerphone", tr("UI_FIN_PAYABLE"), "%s (%d)" % [UiUtil.money(payable), s.payables.size()])
	var projected: float = s.cash + receivable - payable
	_row("building-bank", tr("UI_FIN_PROJECTED"), UiUtil.money(projected),
		CozyTheme.NEGATIVE if projected < 0.0 else CozyTheme.TEXT)
	# S8: aylık giderin tamamı (maaş, kira, abonelik, bakım, kredi); basınca döküm açılır. Nakit kaç ay yeter.
	var monthly: float = MonthlyCosts.total(GameState.sim)
	var open: Button = UiUtil.button("%s  ›" % UiUtil.money(monthly), func() -> void:
		_costs_open = true
		refresh())
	Cards.compact(open)
	_row("building", tr("UI_FIN_MONTHLY"), "", CozyTheme.TEXT, open)
	var runway: String = "—" if monthly <= 0.0 else tr("UI_FIN_RUNWAY_MONTHS") % UiUtil.num(maxf(0.0, projected) / monthly, 1)
	_row("clock", tr("UI_FIN_RUNWAY"), runway,
		CozyTheme.NEGATIVE if monthly > 0.0 and projected < monthly * data.balf("cashflow.runway_warn_months") else CozyTheme.TEXT)
	var profit: float = s.year_income - s.year_expense
	_row("chart-bar", tr("UI_FIN_YEAR_PROFIT"), UiUtil.money(profit),
		CozyTheme.NEGATIVE if profit < 0.0 else (CozyTheme.POSITIVE if profit > 0.0 else CozyTheme.TEXT))
	_row("alert-triangle", tr("UI_FIN_RED_WEEKS"), "%d / %d" % [s.red_weeks, data.bali("cashflow.red_weeks_to_bankrupt")],
		CozyTheme.NEGATIVE if s.red_weeks > 0 else CozyTheme.TEXT)


## Aylık gider dökümü: her kalem, tutarı ve toplamdaki payı (ince çubuk); üstte geri düğmesi.
func _cost_rows() -> void:
	var b: Dictionary = MonthlyCosts.breakdown(GameState.sim)
	var total: float = MonthlyCosts.total(GameState.sim)
	var back: Button = UiUtil.button("‹  " + tr("UI_FIN_COSTS_TITLE") % UiUtil.money(total), func() -> void:
		_costs_open = false
		refresh())
	Cards.compact(back)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_rows.add_child(back)
	for k: String in MonthlyCosts.ORDER:
		var v: float = float(b[k])
		if v <= 0.0 and k != "payroll":
			continue
		var bar: ProgressBar = ProgressBar.new()
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(70.0, 8.0)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.value = 100.0 * v / maxf(1.0, total)
		_row(str(COST_ICONS[k]), tr("UI_FIN_COST_" + k.to_upper()), UiUtil.money(v), CozyTheme.TEXT, bar)


## Kredi: varsa kalan borç, taksit ve erken kapatma; yoksa tutar ve vade seçip çekme (taksit önizlemesiyle).
func _refresh_loan(s: SimState) -> void:
	var loans: LoanSystem = GameState.sim.loans
	var sig: String = "%s|%d" % [str(s.loan), int(loans.max_amount(s) / 1000.0)]
	if sig == _sig:
		return
	_sig = sig
	UiUtil.clear(_loan)
	if loans.has_loan(s):
		_loan.add_child(UiUtil.wrapped(tr("UI_LOAN_ACTIVE") % [UiUtil.money(float(s.loan["balance"])),
			UiUtil.money(float(s.loan["monthly"])), int(s.loan["months_left"])], 15))
		var b: Button = UiUtil.button(tr("UI_LOAN_REPAY") % UiUtil.money(loans.repay_cost(s)), func() -> void: _run(LoanActionCommand.new("repay")))
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_loan.add_child(b)
		return
	var max_amount: float = loans.max_amount(s)
	_loan.add_child(UiUtil.wrapped(tr("UI_LOAN_HINT") % [UiUtil.money(max_amount),
		UiUtil.percent(100.0 * DataDB.data.balf("loans.annual_interest"))], 14, CozyTheme.MUTED))
	var steps: Array = DataDB.data.bal("loans.amount_steps")
	var terms: Array = DataDB.data.bal("loans.terms_months")
	# S8: tutar ve vade açılır menü değil, yan yana düğmeler; seçince taksit hemen güncellenir.
	if _loan_amount < 0 or _loan_amount >= steps.size():
		_loan_amount = steps.size() - 1
	_loan_term = clampi(_loan_term, 0, terms.size() - 1)
	var amounts: Array = []
	for i: int in steps.size():
		amounts.append([str(i), UiUtil.money(max_amount * float(steps[i]))])
	var term_tabs: Array = []
	for i: int in terms.size():
		term_tabs.append([str(i), tr("UI_LOAN_TERM") % int(terms[i])])
	var pick_again: Callable = func() -> void:
		_sig = ""
		refresh()
	_loan.add_child(_loan_choice(tr("UI_LOAN_AMOUNT"), UiUtil.segmented(amounts, str(_loan_amount), func(id: String) -> void:
		_loan_amount = int(id)
		pick_again.call())))
	_loan.add_child(_loan_choice(tr("UI_LOAN_TERM_LABEL"), UiUtil.segmented(term_tabs, str(_loan_term), func(id: String) -> void:
		_loan_term = int(id)
		pick_again.call())))
	var amount: float = max_amount * float(steps[_loan_amount])
	var row: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_M)
	var preview: Label = UiUtil.label(tr("UI_LOAN_PREVIEW") % UiUtil.money(GameState.sim.loans.monthly_payment(amount,
		int(terms[_loan_term]))), 15, CozyTheme.FOREST)
	preview.add_theme_font_override("font", CozyTheme.strong_font())
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(preview)
	var take: Button = UiUtil.button(tr("UI_LOAN_TAKE"), func() -> void:
		_run(LoanActionCommand.new("take", amount, int(terms[_loan_term]))))
	take.theme_type_variation = "PrimaryButton"
	row.add_child(take)
	_loan.add_child(row)


func _loan_choice(title: String, seg: Control) -> HBoxContainer:
	var row: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_M)
	var l: Label = UiUtil.label(title, 13, CozyTheme.MUTED)
	l.custom_minimum_size.x = 70.0
	row.add_child(l)
	seg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(seg)
	return row


func _run(cmd: RefCounted) -> void:
	var err: String = GameState.execute(cmd)
	if not err.is_empty():
		EventBus.notification.emit(err, [], "bad")
	_sig = ""
	refresh()
