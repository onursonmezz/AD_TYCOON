extends Node
## Pencere çekimi (UI-3): panel_shots'ın açılır pencere karşılığı. Sabit tohumlu bir oyunda bir kampanyayı bitirir, sonra
## rapor sekmelerini, yankıları, Sektör sekmelerini, Ayarlar sekmelerini ve Gelen Kutusu'nu tek tek çeker.
## Çalıştırma: godot --path . res://tools/dialog_shots.tscn --resolution 1672x941 -- --out=<klasör> [--lang=en]

const WARMUP_DAYS: int = 400

var _out: String = "user://dialog_shots"
var _audit: UiAudit = UiAudit.new()  # S11
var _lang: String = "tr"
var _screen: Control


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
		elif arg.begins_with("--lang="):
			_lang = arg.trim_prefix("--lang=")
	DirAccess.make_dir_recursive_absolute(_out)
	_run.call_deferred()


func _step() -> void:
	var sim: Simulation = GameState.sim
	while not EventSystem.pending(sim.state).is_empty():
		var inst: Dictionary = EventSystem.pending(sim.state)
		sim.events.resolve(sim, inst["uid"], int(inst["options"][0]))
	GameState.step_day()


func _shot(name: String) -> void:
	await get_tree().create_timer(0.8).timeout
	_audit.check(get_tree().root, name)
	get_viewport().get_texture().get_image().save_png(_out.path_join(name + ".png"))


func _clear() -> void:
	for c: Node in (_screen.get("_modal_layer") as Control).get_children():
		c.queue_free()
	await get_tree().process_frame


func _open(dialog: Control) -> Control:
	await _clear()
	_screen.call("open_modal", dialog)
	return dialog


## K-156: özel iş (kriz iletişimi) gelen kutusunda, sihirbazda ve raporda.
func _special_shots(sim: Simulation, done: Dictionary) -> void:
	var week: int = sim.state.clock.week_index
	for type_id: String in DataDB.data.special_job_ids:
		if DataDB.data.special_jobs[type_id].has("events"):  # büyük olay: saati Haziran 1992 (Avrupa Şampiyonası) öncesine al
			sim.state.clock.week_index = 2 * sim.state.clock.weeks_per_year() + 5 * sim.state.clock.weeks_per_month - 10
		var brief: Dictionary = SpecialJobs.offer(sim, type_id, sim.state.clients.values()[0])
		if brief.is_empty():
			continue
		var tag: String = "special_" + type_id
		_screen.call("show_panel", "inbox")
		await _shot(tag + "_inbox")
		_screen.call("close_panel")
		await _open(WizardDialog.new(brief, _screen))
		await _shot(tag + "_wizard")
		await _clear()
		for outcome: String in ["success", "fail"]:
			var camp: Dictionary = done.duplicate(true)
			camp["setup"]["special"] = brief["special"].duplicate()
			camp["special_result"] = {"type": type_id, "outcome": outcome, "bonus": float(brief["fee"]),
				"score": float(camp["report"]["score"])}
			if brief["special"].has("event_week") and outcome == "fail":
				camp["special_result"]["late"] = true
			if brief["special"].has("rival"):
				camp["special_result"]["rival"] = brief["special"]["rival"]
				camp["special_result"]["rival_score"] = float(camp["report"]["score"]) + (-0.8 if outcome == "success" else 0.9)
			camp["satisfaction_parts"]["special"] = 12.0 if outcome == "success" else -6.0
			var report: ReportDialog = await _open(ReportDialog.new(camp))
			report.call("_show_tab", "income")
			await _shot(tag + "_report_" + outcome)
		await _clear()
		sim.state.inbox.erase(brief)
		sim.state.special.erase("last_week")
		sim.state.clock.week_index = week


func _run() -> void:
	Settings.persist = false
	Clock.playtime.persist = false
	Settings.set_value("tutorial", false)
	Settings.set_value("autosave", false)
	TranslationServer.set_locale(_lang)
	GameState.new_game(7, "marketing_manager", 0, "", {"name": "Defne", "avatar": "kadin_02"})
	_screen = load("res://src/ui/screens/main.tscn").instantiate()
	add_child(_screen)
	var sim: Simulation = GameState.sim
	var days: int = 0
	while sim.state.inbox.is_empty() and days < WARMUP_DAYS:
		_step()
		days += 1
	await _clear()
	_screen.call("show_panel", "inbox")
	await _shot("inbox")
	_screen.call("close_panel")
	var wizard: WizardDialog = await _open(WizardDialog.new(sim.state.inbox[0], _screen))
	wizard.call("start_auto")
	var before: int = sim.state.finished.size()
	while sim.state.finished.size() == before and days < WARMUP_DAYS * 2:
		if GameState.is_waiting():
			ToolUnblock.unblock(0.6)
		_step()
		days += 1
	_screen.call("close_panel")
	var camp: Dictionary = sim.state.finished[sim.state.finished.size() - 1]
	await _open(EchoDialog.new(camp, func() -> void: pass))
	await _shot("echo")
	var report: ReportDialog = await _open(ReportDialog.new(camp))
	for tab: String in ["summary", "why", "reviews", "income"]:
		report.call("_show_tab", tab)
		await _shot("report_" + tab)
	var client: Dictionary = sim.state.clients.get(str(camp["setup"].get("client_id", "")), {})
	if client.is_empty():
		client = sim.state.clients.values()[0]
	await _open(ClientDialog.new(client, _screen))
	await _shot("client")
	await _open(ClientDialog.new(sim.state.clients.values()[sim.state.clients.size() - 1], _screen))
	await _shot("client_empty")
	await _clear()
	await _special_shots(sim, camp)
	_screen.call("show_panel", "industry")
	var industry: Control = _screen.get("_panel")
	for tab: String in ["awards", "rankings", "rivals"]:
		industry.set("_tab", tab)
		industry.call("rebuild")
		await _shot("industry_" + tab)
	_screen.call("close_panel")
	var settings: SettingsDialog = await _open(SettingsDialog.new())
	for tab: String in ["audio", "game", "display", "language", "tempo"]:
		settings.set("_tab", tab)
		settings.call("_build")
		await _shot("settings_" + tab)
	await _clear()
	# Taslağı olmayan pencereler (UI-3 dili).
	await _open(ScandalDialog.new({"id": "sc_shot", "influencer": "@moda_ece"}))
	await _shot("scandal")
	await _open(AwardEntryDialog.new("golden_apple", func() -> void: pass))
	await _shot("award_entry")
	await _open(EraDialog.new("mobile"))
	await _shot("era")
	var emp: Dictionary = sim.state.staff.values()[0]
	await _open(OfferDialog.new({"id": "of_shot", "employee_id": emp["id"], "offer_salary": float(emp["salary"]) * 1.4,
		"rival": "mavi_ok"}))
	await _shot("offer")
	await _open(NegotiationDialog.new("renkli_baski", 20000.0, func(_d: float) -> void: pass))
	await _shot("negotiation")
	await _open(PitchInviteDialog.new({"id": "pi_shot", "client": sim.clients.create_client(sim.state, "soft_drinks", 2),
		"rivals": ["mavi_ok", "kivilcim"], "prep_weeks": 2, "participation_fee": 34242.0}))
	await _shot("pitch_invite")
	await _open(ConfirmDialog.new("UI_UNSAVED_TITLE", "UI_UNSAVED_TEXT", [["UI_SAVE_AND_EXIT", Callable()],
		["UI_EXIT_NO_SAVE", Callable()], ["UI_CANCEL", Callable()]]))
	await _shot("confirm")
	_fake_record(sim)
	await _open(AgencyReportDialog.new())
	await _shot("agency_report")
	await _open(GameOverDialog.new(func() -> void: pass))
	await _shot("game_over")
	var fake: Dictionary = {"award": "golden_apple", "year": sim.state.clock.year(), "rivals": [{"rival": "mavi_ok", "level": "gold"}],
		"player": [{"name": "Yaz Kampanyası", "client_name": "HayalEt Köfte", "level": "silver"}],
		"grand_prix": {"who": "kivilcim", "campaign": ""}}
	await _open(CeremonyDialog.new(fake))
	await get_tree().create_timer(3.5).timeout
	await _shot("ceremony")
	await _clear()
	print("Pencere çekimleri: %s" % _out)
	_audit.save(_out.path_join("audit.txt"))
	get_tree().quit()


## K-153: karne dolu görünsün diye 45 yıllık sahte tarihçe (yalnız çekim için; kayda gitmez).
func _fake_record(sim: Simulation) -> void:
	var s: SimState = sim.state
	s.year_history.clear()
	for i: int in 45:
		var income: float = 120000.0 * pow(1.13, i) * (0.85 + 0.3 * float((i * 7) % 5) / 4.0)
		s.year_history.append({"y": 1990 + i, "income": income, "profit": income * 0.2, "cash": income, "staff": 2 + i,
			"office": mini(5, 1 + i / 9), "rep": 50.0, "campaigns": 4, "awards": 1})
	var team: Array = [str(s.founder()["id"])]
	var names: Array = [["Altın Yaprak", "Anadolu Moda"], ["Sabah Kahvesi", "Kuzey Kahve"], ["Bir Dilim Yaz", "HayalEt Köfte"]]
	for i: int in names.size():
		s.history.append({"campaign": "fake%d" % i, "score": 9.6 - 0.3 * i, "year": 2004 + 7 * i, "team": team,
			"name": names[i][0], "client_name": names[i][1]})
	s.alumni["em_fake"] = {"id": "em_fake", "name": "Selin Aydın", "role": "art_director", "gender": "f"}
	for i: int in 30:
		s.history.append({"campaign": "f%d" % i, "score": 7.5, "year": 2000, "team": ["em_fake"]})
	for level: String in ["gold", "gold", "silver", "bronze", "bronze", "bronze", "grand_prix"]:
		s.award_history.append({"year": 1997, "level": level})
	s.clock.week_index = 45 * s.clock.weeks_per_year()
