extends GutTest
## K-153: ajans tarihçesi ve 2035 karnesi.

var data: GameData


func before_all() -> void:
	data = GameData.load_from()


func test_years_are_recorded_and_report_opens_once_at_end_year() -> void:
	var end_year: int = data.bali("time.end_year")
	data.balance["time"]["end_year"] = data.bali("time.start_year") + 3
	var sim: Simulation = Simulation.new(data, 801)
	var bot: SmartBot = SmartBot.new()
	var opened: Array = []
	sim.final_report.connect(func() -> void: opened.append(sim.state.clock.year()))
	for week: int in 4 * sim.state.clock.weeks_per_year() + 2:
		bot.decide(sim)
		sim.step_week()
		while not EventSystem.pending(sim.state).is_empty():
			var inst: Dictionary = EventSystem.pending(sim.state)
			sim.events.resolve(sim, inst["uid"], int(inst["options"][0]))
	data.balance["time"]["end_year"] = end_year
	assert_eq(opened, [data.bali("time.start_year") + 3], "karne bitiş yılının başında bir kez açılır")
	assert_eq(sim.state.year_history.size(), 4, "her yıl bir satır")
	assert_eq(int(sim.state.year_history[0]["y"]), data.bali("time.start_year"))
	var campaigns: int = 0
	for row: Dictionary in sim.state.year_history:
		campaigns += int(row["campaigns"])
	var closed: int = 0
	for h: Dictionary in sim.state.history:
		if int(h["year"]) < data.bali("time.start_year") + 4:
			closed += 1
	assert_eq(campaigns, closed, "kapanan yılların kampanyaları = tarihçe")
	var sum: Dictionary = AgencyRecord.summary(data, sim.state, 3, 3)
	assert_eq((sum["income"] as Array).size(), 4)
	assert_lte((sum["best"] as Array).size(), 3)
	if (sum["best"] as Array).size() >= 2:
		assert_gte(float(sum["best"][0]["score"]), float(sum["best"][1]["score"]), "en iyi önce")
	assert_false((sum["legends"] as Array).is_empty(), "en az kurucu efsane listesinde")


func test_departed_employee_stays_in_legends() -> void:
	var sim: Simulation = Simulation.new(data, 802)
	var emp: Dictionary = sim.staff.search(sim.state, sim.economy, "copywriter", "job_ad", "tr")[0]
	emp["name"] = "Ayşe"
	sim.state.staff[emp["id"]] = emp
	for i: int in 3:
		sim.state.history.append({"campaign": "c%d" % i, "score": 8.0, "year": 1990, "team": [emp["id"]]})
	sim.staff_life.remove_employee(sim.state, str(emp["id"]))
	var legends: Array[Dictionary] = AgencyRecord.legends(sim.state, 3)
	assert_eq(str(legends[0]["name"]), "Ayşe", "ayrılan da efsane olur")
	assert_false(bool(legends[0]["active"]))
	assert_eq(int(legends[0]["campaigns"]), 3)


func test_history_survives_save() -> void:
	var sim: Simulation = Simulation.new(data, 803)
	sim.state.year_history.append({"y": 1990, "income": 5.0})
	sim.state.alumni["x"] = {"name": "A"}
	sim.state.final_report_shown = true
	var back: SimState = SimState.from_dict(data, sim.state.to_dict())
	assert_eq(back.year_history.size(), 1)
	assert_eq(str(back.alumni["x"]["name"]), "A")
	assert_true(back.final_report_shown)
