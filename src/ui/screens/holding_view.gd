class_name HoldingView
extends RefCounted
## Ofis → Holding görünümü (K-155): yan şirket kartları (üç sütun). Plaza katından önce kilitli ama görünür (hedef olsun).

const ART: float = 34.0


## parent'a görünümü kurar; on_change satın alımdan sonra paneli yeniler.
static func build(parent: VBoxContainer, on_change: Callable, on_back: Callable) -> void:
	var sim: Simulation = GameState.sim
	var s: SimState = sim.state
	var data: GameData = DataDB.data
	var open: bool = sim.holding.unlocked(s)
	var profit: float = 0.0
	for id: String in s.holding:
		profit += sim.holding.monthly_profit(s, id)
	var head: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_M)
	var back: Button = UiUtil.button("‹ " + tr_("UI_OFFICE_VIEW_OFFICE"), on_back)
	Cards.compact(back)
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(back)
	var intro: Label = UiUtil.wrapped(tr_(("UI_HOLDING_INTRO" if open else "UI_HOLDING_LOCKED")), 13,
		CozyTheme.TEXT if open else CozyTheme.MUTED, 400.0)
	intro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(intro)
	head.add_child(Cards.chip(tr_("UI_HOLDING_SUMMARY") % [s.holding.size(), data.subsidiary_ids.size(), UiUtil.money(profit)]))
	parent.add_child(head)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", CozyTheme.SPACE_S)
	grid.add_theme_constant_override("v_separation", CozyTheme.SPACE_S)
	for id: String in data.subsidiary_ids:
		grid.add_child(_card(sim, s, data, id, on_change))
	parent.add_child(grid)


static func tr_(key: String) -> String:
	return TranslationServer.translate(key)


static func _card(sim: Simulation, s: SimState, data: GameData, id: String, on_change: Callable) -> PanelContainer:
	var rec: Dictionary = data.subsidiaries[id]
	var owned: bool = sim.holding.owns(s, id)
	var card: PanelContainer = UiUtil.card()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var col: VBoxContainer = UiUtil.vbox(4)
	card.add_child(col)
	var top: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_S)
	top.add_child(Cards.tile(str(rec["icon"]), ART, CozyTheme.SAGE_SOFT if owned else CozyTheme.CREAM))
	var words: VBoxContainer = UiUtil.vbox(0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name: Label = UiUtil.label(tr_(str(rec["name_key"])), 14, CozyTheme.FOREST)
	name.add_theme_font_override("font", CozyTheme.strong_font())
	words.add_child(name)
	words.add_child(UiUtil.label(tr_("UI_HOLDING_PROFIT") % UiUtil.money(sim.holding.monthly_profit(s, id)), 12, CozyTheme.MUTED))
	top.add_child(words)
	col.add_child(top)
	col.add_child(UiUtil.wrapped(tr_(str(rec["desc_key"])), 12, CozyTheme.TEXT, 200.0))
	if owned:
		var tag: PanelContainer = Cards.chip("✓ " + tr_("UI_HOLDING_OWNED"))
		tag.size_flags_horizontal = Control.SIZE_SHRINK_END
		col.add_child(tag)
		return card
	var reason: String = sim.holding.block_reason(s, id)
	var text: String = tr_("UI_HOLDING_FROM") % int(rec["available_from"]) if reason == "ERR_HOLDING_YEAR" \
		else tr_("UI_HOLDING_BUY") % UiUtil.money(sim.holding.price(s, id))
	var buy: Button = UiUtil.button(text, func() -> void:
		var err: String = GameState.execute(BuySubsidiaryCommand.new(id))
		if err.is_empty():
			EventBus.notification.emit("NOTE_HOLDING_BOUGHT", [rec["name_key"]], "good")
		else:
			EventBus.notification.emit(err, [], "bad")
		on_change.call())
	Cards.compact(buy, reason.is_empty())
	buy.disabled = not reason.is_empty()
	buy.tooltip_text = tr_(reason) if not reason.is_empty() and reason != "ERR_HOLDING_YEAR" else ""
	buy.size_flags_horizontal = Control.SIZE_SHRINK_END
	col.add_child(buy)
	return card
