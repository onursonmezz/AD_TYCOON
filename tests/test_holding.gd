extends GutTest
## K-155: holding (yan şirketler).

var data: GameData


func before_all() -> void:
	data = GameData.load_from()


func _plaza(seed_value: int, year: int = 2015) -> Simulation:
	var sim: Simulation = Simulation.new(data, seed_value)
	sim.state.office_level = data.bali("holding.min_office")
	sim.state.clock.week_index = (year - sim.state.clock.start_year) * sim.state.clock.weeks_per_year()
	sim.state.cash = 1.0e9
	return sim


func test_locked_before_plaza_and_by_year() -> void:
	var sim: Simulation = Simulation.new(data, 901)
	sim.state.cash = 1.0e9
	assert_eq(sim.holding.buy(sim.state, sim.economy, "production_house"), "ERR_HOLDING_LOCKED")
	sim = _plaza(902, 1996)
	assert_eq(sim.holding.buy(sim.state, sim.economy, "digital_agency"), "ERR_HOLDING_YEAR", "dijital ajans 2000'de")
	sim.state.cash = 10.0
	assert_eq(sim.holding.buy(sim.state, sim.economy, "production_house"), "ERR_NO_CASH")


func test_buy_pays_and_monthly_profit_comes_in() -> void:
	var sim: Simulation = _plaza(903)
	var before: float = sim.state.cash
	var price: float = sim.holding.price(sim.state, "media_agency")
	assert_eq(sim.holding.buy(sim.state, sim.economy, "media_agency"), "")
	assert_almost_eq(before - sim.state.cash, price, 0.01)
	assert_eq(sim.holding.buy(sim.state, sim.economy, "media_agency"), "ERR_HOLDING_OWNED")
	var cash: float = sim.state.cash
	sim.holding.monthly(sim.state, sim.economy)
	assert_almost_eq(sim.state.cash - cash, sim.holding.monthly_profit(sim.state, "media_agency"), 0.01)
	assert_eq(str(sim.state.ledger[-1]["k"]), "holding_income", "son hareketlerde görünür")


func test_effects_combine() -> void:
	var sim: Simulation = _plaza(904)
	for id: String in ["media_agency", "event_company", "pr_agency", "production_house", "influencer_mgmt", "digital_agency"]:
		assert_eq(sim.holding.buy(sim.state, sim.economy, id), "", id)
	var fx: Dictionary = HoldingSystem.effects(data, sim.state)
	assert_almost_eq(float(fx["commission_bonus"]), 0.02, 0.0001)
	assert_almost_eq(float(fx["event_rep_loss_mult"]), 0.5, 0.0001)
	assert_almost_eq(float(fx["category_er_mult"]["event"]), 1.2, 0.0001)
	assert_almost_eq(float(fx["category_er_mult"]["social"]), 1.15, 0.0001)


func test_media_agency_raises_commission_on_new_campaigns() -> void:
	var sim: Simulation = _plaza(905)
	sim.holding.buy(sim.state, sim.economy, "media_agency")
	sim.holding.buy(sim.state, sim.economy, "event_company")
	var client: Dictionary = sim.state.clients.values()[0]
	var b: Dictionary = sim.briefs.make_brief(sim.state, client, {})
	b["size"] = "small"
	sim.state.inbox.append(b)
	var r: Dictionary = sim.start_campaign(str(b["id"]), {"objective": "awareness", "audience": "adult", "tone": "emotional",
		"mix": [{"channel": "newspaper", "share": 1.0}], "team": [sim.state.founder()["id"]], "planned": true})
	assert_true(r["ok"], str(r.get("error", "")))
	var setup: Dictionary = sim.state.find_campaign(str(r["campaign_id"]))["setup"]
	assert_almost_eq(float(setup["commission_rate"]), data.balf("media_commission.default") + 0.02, 0.0001)
	assert_almost_eq(float(setup["category_er_mult"]["event"]), 1.2, 0.0001)


func test_pr_agency_halves_event_reputation_loss() -> void:
	var sim: Simulation = _plaza(906)
	sim.state.reputation = 50.0
	EventEffects.apply(sim, {"id": "t", "ctx": {}}, {"reputation": -4})
	assert_almost_eq(sim.state.reputation, 46.0, 0.001)
	sim.holding.buy(sim.state, sim.economy, "pr_agency")
	EventEffects.apply(sim, {"id": "t", "ctx": {}}, {"reputation": -4})
	assert_almost_eq(sim.state.reputation, 44.0, 0.001, "yarısı")
	EventEffects.apply(sim, {"id": "t", "ctx": {}}, {"reputation": 4})
	assert_almost_eq(sim.state.reputation, 48.0, 0.001, "kazanç değişmez")


func test_holding_survives_save() -> void:
	var sim: Simulation = _plaza(907)
	sim.holding.buy(sim.state, sim.economy, "pr_agency")
	var back: SimState = SimState.from_dict(data, sim.state.to_dict())
	assert_true(back.holding.has("pr_agency"))
