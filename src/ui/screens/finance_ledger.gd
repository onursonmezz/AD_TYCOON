class_name FinanceLedger
extends HBoxContainer
## Finans → "Son hareketler" (K-152): son cashflow.ledger_weeks haftada kasaya giren ve çıkan para.
## Solda türe göre toplam (para nereye gitti / nereden geldi), sağda tarih sırasıyla son hareketler (en yeni üstte).
## Kaydırma yok (K-122): sağ liste ui_layout.json finance_ledger_rows satırla sınırlı, kalanı tek satırda sayılır.

const ICONS: Dictionary = {
	"collect": "coins", "advance": "wallet", "loan_in": "building-bank", "pitch": "speakerphone", "refund": "rotate-left",
	"event": "bell", "bonus": "star", "payroll": "users", "rent": "building", "tools": "device-desktop",
	"equipment": "tool", "base": "receipt", "media": "speakerphone", "tax": "currency-lira", "loan": "building-bank",
	"build": "hammer", "rental": "tool", "research": "flask", "office": "door", "award": "trophy", "fine": "alert-triangle",
	"hire": "user", "severance": "logout", "training": "users-group", "software": "device-desktop", "gear": "tool", "holding": "building-bank", "holding_income": "coins",
}

var _kinds: VBoxContainer
var _list: VBoxContainer
var _sig: String = ""


func _init() -> void:
	add_theme_constant_override("separation", CozyTheme.SPACE_M)
	_kinds = _column(0.8)
	add_child(VSeparator.new())
	_list = _column(1.6)


func _column(ratio: float) -> VBoxContainer:
	var col: VBoxContainer = UiUtil.vbox(CozyTheme.SPACE_S)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_stretch_ratio = ratio
	add_child(col)
	return col


func refresh(s: SimState) -> void:
	var sig: String = "%d|%d|%s" % [s.clock.week_index, s.ledger.size(), str(s.ledger[-1]) if not s.ledger.is_empty() else ""]
	if sig == _sig:
		return
	_sig = sig
	UiUtil.clear(_kinds)
	UiUtil.clear(_list)
	var weeks: int = DataDB.data.bali("cashflow.ledger_weeks")
	if s.ledger.is_empty():
		_kinds.add_child(UiUtil.wrapped(tr("UI_LEDGER_EMPTY"), 13, CozyTheme.MUTED, 300.0))
		return
	# Türe göre toplam: giriş ve çıkış ayrı satır (tahsilat ile iade aynı türde değil zaten).
	var totals: Dictionary = {}
	var money_in: float = 0.0
	var money_out: float = 0.0
	for e: Dictionary in s.ledger:
		var a: float = float(e["a"])
		var key: String = "%s%s" % [e["k"], "+" if a > 0.0 else "-"]
		totals[key] = float(totals.get(key, 0.0)) + a
		if a > 0.0:
			money_in += a
		else:
			money_out -= a
	_kinds.add_child(UiUtil.label(tr("UI_LEDGER_BY_KIND") % weeks, 13, CozyTheme.MUTED))
	var head: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_S)
	head.add_child(UiUtil.label(tr("UI_LEDGER_IN"), 13, CozyTheme.TEXT))
	head.add_child(_amount_label(money_in, 15))
	head.add_child(UiUtil.spacer())
	head.add_child(UiUtil.label(tr("UI_LEDGER_OUT"), 13, CozyTheme.TEXT))
	head.add_child(_amount_label(-money_out, 15))
	_kinds.add_child(head)
	var keys: Array = totals.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return absf(float(totals[a])) > absf(float(totals[b])))
	var biggest: float = absf(float(totals[keys[0]]))
	for key: String in keys.slice(0, int(_layout("finance_ledger_kinds"))):
		_kinds.add_child(_kind_row(key.left(-1), float(totals[key]), biggest))
	_list.add_child(UiUtil.label(tr("UI_LEDGER_RECENT"), 13, CozyTheme.MUTED))
	var cap: int = int(_layout("finance_ledger_rows"))
	var shown: int = 0
	for i: int in range(s.ledger.size() - 1, -1, -1):
		if shown >= cap:
			_list.add_child(UiUtil.label(tr("UI_LEDGER_MORE") % (i + 1), 12, CozyTheme.MUTED))
			break
		_list.add_child(_entry_row(s, s.ledger[i]))
		shown += 1


static func _layout(key: String) -> float:
	return float(DataDB.data.raw["ui_layout.json"][key])


## Satır adı: türün adı; birden çok birleşmişse "(×3)", ayrıntı (müşteri, olay) varsa " · ayrıntı".
static func entry_text(e: Dictionary) -> String:
	var text: String = TranslationServer.translate("LEDGER_" + str(e["k"]).to_upper())
	if int(e.get("n", 1)) > 1:
		text += " (×%d)" % int(e["n"])
	var detail: String = str(e.get("x", ""))
	if not detail.is_empty():
		text += " · " + TranslationServer.translate(detail)
	return text


func _kind_row(kind: String, amount: float, biggest: float) -> Control:
	var col: VBoxContainer = UiUtil.vbox(1)
	var row: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_S)
	row.add_child(UiUtil.icon(str(ICONS.get(kind, "receipt")), 16, CozyTheme.FOREST_LIGHT))
	var name: Label = UiUtil.label(tr("LEDGER_" + kind.to_upper()), 13, CozyTheme.TEXT)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.clip_text = true
	name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(name)
	row.add_child(_amount_label(amount, 13))
	col.add_child(row)
	# İnce pay çubuğu: dolu kısım türün payı, kalanı boş (ProgressBar teması koyu zemin çiziyordu).
	var share: float = clampf(absf(amount) / biggest if biggest > 0.0 else 0.0, 0.02, 1.0)
	var bar: HBoxContainer = UiUtil.hbox(0)
	bar.custom_minimum_size.y = 3.0
	var fill: ColorRect = ColorRect.new()
	fill.color = CozyTheme.POSITIVE if amount > 0.0 else CozyTheme.TERRA
	fill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fill.size_flags_stretch_ratio = share
	bar.add_child(fill)
	if share < 1.0:
		var rest: Control = Control.new()
		rest.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rest.size_flags_stretch_ratio = 1.0 - share
		bar.add_child(rest)
	col.add_child(bar)
	return col


func _entry_row(s: SimState, e: Dictionary) -> Control:
	var row: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_S)
	row.add_child(UiUtil.icon(str(ICONS.get(str(e["k"]), "receipt")), 16, CozyTheme.FOREST_LIGHT))
	var name: Label = UiUtil.label(entry_text(e), 13, CozyTheme.TEXT)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.clip_text = true
	name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name.tooltip_text = name.text
	name.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(name)
	var w: int = int(e["w"])
	var when: Label = UiUtil.label(tr("UI_LEDGER_WEEK") % [w % s.clock.weeks_per_month + 1,
		tr("MONTH_%d" % ((w % s.clock.weeks_per_year()) / s.clock.weeks_per_month + 1)).substr(0, 3)], 12, CozyTheme.MUTED)
	when.custom_minimum_size.x = 58.0
	row.add_child(when)
	var amount: Label = _amount_label(float(e["a"]), 13)
	amount.custom_minimum_size.x = 92.0
	row.add_child(amount)
	return row


static func _amount_label(amount: float, size: int) -> Label:
	var sign: String = "+" if amount > 0.0 else ("−" if amount < 0.0 else "")
	var l: Label = UiUtil.label(sign + UiUtil.money(absf(amount)), size,
		CozyTheme.POSITIVE if amount > 0.0 else (CozyTheme.NEGATIVE if amount < 0.0 else CozyTheme.MUTED))
	l.add_theme_font_override("font", CozyTheme.strong_font(760))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l
