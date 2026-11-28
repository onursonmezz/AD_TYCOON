class_name AgencyReportDialog
extends Control
## 2035 ajans karnesi (GDD 18 "Final raporu", K-153): ajansın tarihçesi tek sayfada; oyun bitmez, "Devam et" ile sürer.
## "Karneyi kaydet" pencerenin resmini Resimler/Ajans Tycoon klasörüne PNG olarak yazar (paylaşmak için).
## Sayılar AgencyRecord.summary'den; ölçüler ui_layout.json (dialogs.agency_report, agency_report).

var _box: Control  # pencere gövdesi (altbilgi buraya)
var _foot: HBoxContainer
var save_dir: String = ""  # boşsa Resimler/Ajans Tycoon (araçlar başka klasör verebilir)


func _ready() -> void:
	var data: GameData = DataDB.data
	var s: SimState = GameState.sim.state
	var lay: Dictionary = data.raw["ui_layout.json"]["agency_report"]
	var sum: Dictionary = AgencyRecord.summary(data, s, int(lay["best"]), int(lay["legends"]))
	var col: VBoxContainer = UiUtil.modal_frame(self, UiUtil.dialog_size("agency_report"))
	_box = UiUtil.modal_outer(col)
	col.add_child(UiUtil.heading(tr("UI_REPORT_CARD_TITLE") % [int(sum["founded"]), int(sum["year"])], "trophy"))
	col.add_child(_hero(sum))
	col.add_child(Cards.facts([
		Cards.fact("building", tr("UI_REPORT_CARD_OFFICE"), tr(data.office(int(sum["office"]))["name_key"])),
		Cards.fact("users", tr("UI_REPORT_CARD_TEAM"), str(int(sum["staff"]))),
		Cards.fact("star", tr("UI_REPORT_CARD_REP"), str(int(float(sum["reputation"])))),
		Cards.fact("wallet", tr("UI_REPORT_CARD_CASH"), UiUtil.money(float(sum["cash"])))]))
	var cols: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_L)
	cols.add_child(_best(sum))
	cols.add_child(VSeparator.new())
	cols.add_child(_legends(sum))
	col.add_child(cols)
	col.add_child(_awards(data, sum))
	col.add_child(_chart(sum, float(lay["chart_height"])))
	_box.add_child(HSeparator.new())
	var foot: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_S)
	_foot = foot
	foot.add_child(UiUtil.button(tr("UI_REPORT_CARD_SAVE"), _save_picture))
	foot.add_child(UiUtil.spacer())
	var go: Button = UiUtil.button(tr("UI_REPORT_CARD_CONTINUE"), queue_free)
	go.theme_type_variation = "PrimaryButton"
	go.custom_minimum_size.x = 140.0
	foot.add_child(go)
	_box.add_child(foot)


func _hero(sum: Dictionary) -> HBoxContainer:
	var hero: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_L)
	var years: Label = UiUtil.label(str(int(sum["year"])), 40, CozyTheme.TERRA)
	years.add_theme_font_override("font", CozyTheme.title_font(700))
	hero.add_child(years)
	var words: VBoxContainer = UiUtil.vbox(2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name: Label = UiUtil.label(str(sum["agency"]) if not str(sum["agency"]).is_empty() else tr("UI_DEFAULT_AGENCY"), 22,
		CozyTheme.FOREST)
	name.add_theme_font_override("font", CozyTheme.title_font(700))
	words.add_child(name)
	words.add_child(UiUtil.label(tr("UI_REPORT_CARD_SUB") % [int(sum["year"]) - int(sum["founded"]), int(sum["campaigns"]), UiUtil.score_text(float(sum["avg_score"]))],
		14, CozyTheme.TEXT))
	hero.add_child(words)
	return hero


func _column(title: String, icon_name: String) -> VBoxContainer:
	var c: VBoxContainer = UiUtil.vbox(CozyTheme.SPACE_S)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.add_child(Cards.section(title, "", icon_name))
	return c


func _best(sum: Dictionary) -> VBoxContainer:
	var c: VBoxContainer = _column(tr("UI_REPORT_CARD_BEST"), "speakerphone")
	if (sum["best"] as Array).is_empty():
		c.add_child(UiUtil.label(tr("UI_REPORT_CARD_NONE"), 13, CozyTheme.MUTED))
	for h: Dictionary in sum["best"]:
		var row: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_S)
		row.add_child(Cards.chip(UiUtil.score_text(float(h["score"])), CozyTheme.SAGE_SOFT, CozyTheme.FOREST))
		var title: String = str(h.get("name", ""))
		var text: String = (title + " · " if not title.is_empty() else "") + str(h.get("client_name", ""))
		var l: Label = UiUtil.label(text, 13, CozyTheme.TEXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.clip_text = true
		l.tooltip_text = text
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(l)
		row.add_child(UiUtil.label(str(int(h["year"])), 12, CozyTheme.MUTED))
		c.add_child(row)
	return c


func _legends(sum: Dictionary) -> VBoxContainer:
	var c: VBoxContainer = _column(tr("UI_REPORT_CARD_LEGENDS"), "users")
	for e: Dictionary in sum["legends"]:
		var row: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_S)
		row.add_child(Cards.avatar(e["info"], 26.0))
		var words: VBoxContainer = UiUtil.vbox(0)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name: String = str(e["name"]) if not str(e["name"]).is_empty() else tr("UI_YOU")
		var role: String = tr(str(DataDB.data.positions.get(e["role"], {}).get("name_key", "")))
		words.add_child(UiUtil.label(name + ("" if bool(e["active"]) else " " + tr("UI_REPORT_CARD_ALUMNI")), 13,
			CozyTheme.FOREST))
		words.add_child(UiUtil.label(tr("UI_REPORT_CARD_LEGEND_LINE") % [role, int(e["campaigns"]), UiUtil.score_text(float(e["avg"]))],
			12, CozyTheme.MUTED))
		row.add_child(words)
		c.add_child(row)
	return c


func _awards(data: GameData, sum: Dictionary) -> HFlowContainer:
	var row: HFlowContainer = Cards.flow_row()
	row.add_child(UiUtil.label(tr("UI_REPORT_CARD_AWARDS"), 13, CozyTheme.FOREST))
	var levels: Array = data.bal("awards.levels")
	var any: bool = false
	for i: int in range(levels.size() - 1, -1, -1):
		var n: int = int((sum["awards"] as Dictionary).get(levels[i], 0))
		if n > 0:
			any = true
			row.add_child(Cards.chip("%s × %d" % [tr("LEVEL_" + str(levels[i]).to_upper()), n], CozyTheme.CREAM, CozyTheme.TEXT))
	if not any:
		row.add_child(UiUtil.label(tr("UI_REPORT_CARD_NONE"), 13, CozyTheme.MUTED))
	elif int(sum["first_award"]) > 0:
		row.add_child(UiUtil.label(tr("UI_REPORT_CARD_FIRST_AWARD") % int(sum["first_award"]), 12, CozyTheme.MUTED))
	return row


## Yıllık gelir: her yıl bir sütun, beş yılda bir yıl yazılır.
func _chart(sum: Dictionary, height: float) -> VBoxContainer:
	var c: VBoxContainer = UiUtil.vbox(4)
	c.add_child(UiUtil.label(tr("UI_REPORT_CARD_CHART"), 13, CozyTheme.MUTED))
	var chart: FinanceChart = FinanceChart.new()
	chart.custom_minimum_size = Vector2(0.0, height)
	chart.gap_ratio = 0.004
	chart.values.assign(sum["income"])
	for y: int in sum["years"]:
		chart.months.append(str(y) if y % 5 == 0 else "")
	chart.empty_text = tr("UI_FIN_CHART_EMPTY")
	c.add_child(chart)
	return c


## Resim başlık bandıyla birlikte alınır; düğmeler o an gizlenir.
func _save_picture() -> void:
	_foot.modulate.a = 0.0
	await RenderingServer.frame_post_draw
	var full: Image = get_viewport().get_texture().get_image()
	# Pencere ölçeklenmiş olabilir: denetim koordinatlarını gerçek piksele çevir.
	var k: Vector2 = Vector2(full.get_size()) / get_viewport().get_visible_rect().size
	var panel: Control = _box
	while panel != null and not panel is PanelContainer:
		panel = panel.get_parent() as Control
	var rect: Rect2 = (panel if panel != null else _box).get_global_rect()
	var shot: Image = full.get_region(Rect2i(Vector2i(rect.position * k), Vector2i(rect.size * k)))
	var dir: String = save_dir if not save_dir.is_empty() else OS.get_system_dir(OS.SYSTEM_DIR_PICTURES).path_join("Ajans Tycoon")
	DirAccess.make_dir_recursive_absolute(dir)
	var path: String = dir.path_join("ajans_karnesi_%d.png" % GameState.sim.state.clock.year())
	var ok: bool = shot.save_png(path) == OK
	_foot.modulate.a = 1.0
	EventBus.notification.emit("NOTE_REPORT_CARD_SAVED" if ok else "NOTE_REPORT_CARD_FAILED", [path], "good" if ok else "bad")
