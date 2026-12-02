class_name SpecialBand
extends RefCounted
## Özel işin şeridi (K-156): ikon, "Özel iş · tür", olayın hikâyesi ve tek ek kural. Gelen kutusu kartında ve sihirbazda.


static func is_special(brief: Dictionary) -> bool:
	return brief.has("special") and not (brief["special"] as Dictionary).is_empty()


static func title(brief: Dictionary) -> String:
	var rec: Dictionary = DataDB.data.special_jobs[str(brief["special"]["type"])]
	return TranslationServer.translate(str(rec["name_key"]))


## Metin değişkenleri veriden ("story_args" / "rule_args"): client, rival, puan sınırları.
static func _args(brief: Dictionary, names: Array, client_name: String) -> Array:
	var rec: Dictionary = DataDB.data.special_jobs[str(brief["special"]["type"])]
	var out: Array = []
	for n: Variant in names:
		match str(n):
			"client":
				out.append(client_name)
			"rival":
				out.append(rival_name(str(brief["special"].get("rival", ""))))
			"event":
				out.append(TranslationServer.translate(str(brief["special"].get("event_key", ""))))
			_:
				out.append(UiUtil.score_text(float(rec[str(n)])))
	return out


static func rival_name(rival_id: String) -> String:
	var rec: Dictionary = DataDB.data.rivals.get(rival_id, {})
	return TranslationServer.translate(str(rec.get("name_key", "UI_EVENT_A_RIVAL")))


## Kural metni; puan sınırları ve rakip adı veriden yazılır.
static func rule_text(brief: Dictionary) -> String:
	var rec: Dictionary = DataDB.data.special_jobs[str(brief["special"]["type"])]
	return TranslationServer.translate(str(rec["rule_key"])) % _args(brief, rec.get("rule_args", []), "")


static func story_text(brief: Dictionary, client_name: String) -> String:
	var rec: Dictionary = DataDB.data.special_jobs[str(brief["special"]["type"])]
	return TranslationServer.translate(str(brief["special"]["story"])) % _args(brief, rec.get("story_args", ["client"]), client_name)


## width: metnin sarılacağı en küçük genişlik.
static func build(brief: Dictionary, client_name: String, width: float = 400.0) -> PanelContainer:
	var rec: Dictionary = DataDB.data.special_jobs[str(brief["special"]["type"])]
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", CozyTheme.box(CozyTheme.TERRA_SOFT, 10, CozyTheme.TERRA, 1, false,
		Vector2(CozyTheme.SPACE_M, CozyTheme.SPACE_S)))
	var row: HBoxContainer = UiUtil.hbox(CozyTheme.SPACE_S)
	p.add_child(row)
	row.add_child(Cards.tile(str(rec["icon"]), 34.0, CozyTheme.CREAM))
	var col: VBoxContainer = UiUtil.vbox(2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	var head: Label = UiUtil.label(TranslationServer.translate("UI_SPECIAL_BADGE") + " · " + title(brief), 14, CozyTheme.TERRA)
	head.add_theme_font_override("font", CozyTheme.strong_font())
	col.add_child(head)
	col.add_child(UiUtil.wrapped(story_text(brief, client_name), 13, CozyTheme.TEXT, width))
	col.add_child(UiUtil.wrapped(rule_text(brief), 12, CozyTheme.WOOD, width))
	return p


## Rapor satırı: sonuç (başarı / nötr / başarısız) ve rengi.
static func result_line(camp: Dictionary) -> Array:
	var r: Dictionary = camp.get("special_result", {})
	if r.is_empty():
		return []
	var rec: Dictionary = DataDB.data.special_jobs[str(r["type"])]
	var name: String = TranslationServer.translate(str(rec["name_key"]))
	if r.has("rival"):  # lansman yarışı: iki puan yan yana
		var key: String = "UI_SPECIAL_RACE_WON" if str(r["outcome"]) == "success" else "UI_SPECIAL_RACE_LOST"
		var args: Array = [rival_name(str(r["rival"])), UiUtil.score_text(float(r["rival_score"])), UiUtil.score_text(float(r["score"]))]
		if str(r["outcome"]) == "success":
			args.append(UiUtil.money(float(r["bonus"])))
		return [TranslationServer.translate(key) % args, UiUtil.SAGE_DARK if str(r["outcome"]) == "success" else UiUtil.TERRACOTTA]
	if bool(r.get("late", false)):  # büyük olay: yetişmedi
		return [TranslationServer.translate("UI_SPECIAL_EVENT_LATE") % [name, TranslationServer.translate(str(camp["setup"]["special"].get("event_key", "")))],
			UiUtil.TERRACOTTA]
	match str(r["outcome"]):
		"success":
			return [TranslationServer.translate("UI_SPECIAL_RESULT_SUCCESS") % [name, UiUtil.money(float(r["bonus"]))], UiUtil.SAGE_DARK]
		"fail":
			return [TranslationServer.translate("UI_SPECIAL_RESULT_FAIL") % name, UiUtil.TERRACOTTA]
	return [TranslationServer.translate("UI_SPECIAL_RESULT_NEUTRAL") % [name, UiUtil.score_text(float(rec["success_score"]))], UiUtil.WOOD]


## Rapor altbilgisindeki kısa etiket: tür adı ve ✓ / ✗ / –.
static func result_chip(camp: Dictionary) -> Control:
	var r: Dictionary = camp.get("special_result", {})
	if r.is_empty():
		return null
	var name: String = TranslationServer.translate(str(DataDB.data.special_jobs[str(r["type"])]["name_key"]))
	match str(r["outcome"]):
		"success":
			return Cards.chip(name + " ✓", CozyTheme.SAGE_SOFT, CozyTheme.FOREST)
		"fail":
			return Cards.chip(name + " ✗", CozyTheme.TERRA_SOFT, CozyTheme.NEGATIVE)
	return Cards.chip(name + " –", CozyTheme.CREAM, CozyTheme.TEXT)
