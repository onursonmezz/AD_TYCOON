extends GutTest
## K-152: kasa hareketleri defteri ("Son hareketler") ve müşteri uyarısı.

var data: GameData


func before_all() -> void:
	data = GameData.load_from()


func _sum(sim: Simulation) -> float:
	var total: float = 0.0
	for e: Dictionary in sim.state.ledger:
		total += float(e["a"])
	return total


func test_ledger_matches_every_cash_change_over_three_years() -> void:
	# Defter budanmasın diye pencere çok uzun: 3 yılda kasadaki her değişim defterde olmalı.
	data.balance["cashflow"]["ledger_weeks"] = 100000
	var sim: Simulation = Simulation.new(data, 701)
	var bot: SmartBot = SmartBot.new()
	var start: float = sim.state.cash
	for week: int in 3 * sim.state.clock.weeks_per_year():
		bot.decide(sim)
		sim.step_week()
		if sim.state.bankrupt:
			break
	data.balance["cashflow"]["ledger_weeks"] = 4
	assert_gt(sim.state.ledger.size(), 20, "hareket var")
	assert_almost_eq(_sum(sim), sim.state.cash - start, 0.5, "defterin toplamı = kasadaki değişim")
	var kinds: Dictionary = {}
	for e: Dictionary in sim.state.ledger:
		kinds[e["k"]] = true
	for k: String in ["payroll", "collect", "base"]:
		assert_true(kinds.has(k), "tür var: " + k)


func test_ledger_keeps_only_recent_weeks() -> void:
	var sim: Simulation = Simulation.new(data, 702)
	for week: int in 20:
		sim.step_week()
	var oldest: int = sim.state.clock.week_index - data.bali("cashflow.ledger_weeks")
	for e: Dictionary in sim.state.ledger:
		assert_gt(int(e["w"]), oldest, "eski hareket silinir")


func test_same_week_entries_merge() -> void:
	var sim: Simulation = Simulation.new(data, 703)
	sim.state.ledger.clear()
	sim.economy.pay(sim.state, 100.0, "build")
	sim.economy.pay(sim.state, 50.0, "build")
	sim.economy.pay(sim.state, 10.0, "research")
	assert_eq(sim.state.ledger.size(), 2)
	assert_almost_eq(float(sim.state.ledger[0]["a"]), -150.0, 0.01)
	assert_eq(int(sim.state.ledger[0]["n"]), 2)


func test_ledger_survives_save() -> void:
	var sim: Simulation = Simulation.new(data, 704)
	sim.economy.pay(sim.state, 100.0, "build")
	var back: SimState = SimState.from_dict(data, sim.state.to_dict())
	assert_eq(back.ledger.size(), sim.state.ledger.size())
	assert_eq(str(back.ledger[-1]["k"]), "build")


func test_client_risk_warning_fires_once_and_rearms() -> void:
	var sim: Simulation = Simulation.new(data, 705)
	var c: Dictionary = sim.state.clients.values()[0]
	c["satisfaction"] = data.balf("clients.risk_threshold") - 5.0
	var notes: Array[Dictionary] = sim.clients.risk_notes(sim.state)
	assert_eq(notes.size(), 1)
	assert_eq(str(notes[0]["key"]), "NOTE_CLIENT_AT_RISK")
	assert_true(sim.clients.risk_notes(sim.state).is_empty(), "her hafta tekrarlamaz")
	c["satisfaction"] = data.balf("clients.leave_threshold") - 1.0
	notes = sim.clients.risk_notes(sim.state)
	assert_eq(str(notes[0]["key"]), "NOTE_CLIENT_LEAVING_SOON", "ayrılma sınırının altı ayrıca söylenir")
	c["satisfaction"] = data.balf("clients.risk_threshold") + 1.0
	assert_true(sim.clients.risk_notes(sim.state).is_empty())
	c["satisfaction"] = data.balf("clients.risk_threshold") - 1.0
	assert_eq(sim.clients.risk_notes(sim.state).size(), 1, "toparlanıp yeniden düşerse yine uyarır")


func test_every_ledger_kind_has_text() -> void:
	for kind: String in FinanceLedger.ICONS.keys() + ["monthly", "other"]:
		var key: String = "LEDGER_" + kind.to_upper()
		assert_ne(TranslationServer.translate(key), key, "çeviri var: " + key)
