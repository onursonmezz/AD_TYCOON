extends GutTest
## K-156: özel işler — çerçeve ve kriz iletişimi.

var data: GameData


func before_all() -> void:
	data = GameData.load_from()


func _sim(seed_value: int) -> Simulation:
	var sim: Simulation = Simulation.new(data, seed_value)
	sim.state.clock.week_index = data.bali("special_jobs.first_week") + 10
	sim.state.cash = 1.0e7
	return sim


func _client(sim: Simulation) -> Dictionary:
	return sim.state.clients.values()[0]


func test_offer_makes_one_urgent_crisis_brief() -> void:
	var sim: Simulation = _sim(1101)
	var b: Dictionary = SpecialJobs.offer(sim, "crisis", _client(sim))
	assert_false(b.is_empty())
	assert_eq(str(b["special"]["type"]), "crisis")
	assert_eq(str(b["objective"]), "csr", "hedef sabit: itibar")
	assert_between(int(b["deadline_weeks"]), 2, 3)
	assert_eq(int(b["expires_week"]), sim.state.clock.week_index + int(data.special_jobs["crisis"]["expiry_weeks"]), "acil: kısa sürede kabul edilmeli")
	assert_true(sim.state.inbox.has(b))
	assert_true(SpecialJobs.offer(sim, "crisis", _client(sim)).is_empty(), "aynı anda tek özel iş")


func test_weekly_waits_for_first_week_and_gap() -> void:
	var bal: Dictionary = data.bal("special_jobs")
	var saved: float = float(bal["weekly_chance"])
	bal["weekly_chance"] = 1.0
	var sim: Simulation = _sim(1102)
	sim.state.clock.week_index = int(bal["first_week"]) - 1
	SpecialJobs.weekly(sim)
	assert_false(SpecialJobs.has_open(sim.state), "ilk haftadan önce gelmez")
	sim.state.clock.week_index = int(bal["first_week"])
	SpecialJobs.weekly(sim)
	assert_true(SpecialJobs.has_open(sim.state))
	sim.state.inbox.clear()
	sim.state.clock.week_index += int(bal["min_gap_weeks"]) - 1
	SpecialJobs.weekly(sim)
	assert_false(SpecialJobs.has_open(sim.state), "aralık dolmadan ikincisi gelmez")
	sim.state.clock.week_index += 1
	SpecialJobs.weekly(sim)
	assert_true(SpecialJobs.has_open(sim.state))
	bal["weekly_chance"] = saved


func test_crisis_forbids_slow_channels() -> void:
	var sim: Simulation = _sim(1103)
	var b: Dictionary = SpecialJobs.offer(sim, "crisis", _client(sim))
	b["media_budget"] = 1.0e6
	var choices: Dictionary = {"audience": "adult", "tone": "emotional", "mix": [{"channel": "national_tv", "share": 1.0}],
		"team": [sim.state.founder()["id"]]}
	assert_eq(str(sim.start_campaign(str(b["id"]), choices)["error"]), "ERR_SPECIAL_CHANNEL")
	assert_false(SpecialJobs.channel_allowed(data, b["special"], "billboard"))
	assert_true(SpecialJobs.channel_allowed(data, b["special"], "pr_press"))
	choices["mix"] = [{"channel": "newspaper", "share": 1.0}]
	var r: Dictionary = sim.start_campaign(str(b["id"]), choices)
	assert_true(r["ok"], str(r.get("error", "")))
	var setup: Dictionary = sim.state.find_campaign(str(r["campaign_id"]))["setup"]
	assert_eq(str(setup["special"]["type"]), "crisis")
	assert_eq(str(setup["objective"]), "csr")


func _camp(client: Dictionary, score: float) -> Dictionary:
	return {"id": "cp_t", "report": {"score": score},
		"setup": {"special": {"type": "crisis", "story": "x"}, "fee": 10000.0, "client_id": client["id"]}}


func test_success_pays_extra_fee_and_builds_trust() -> void:
	var sim: Simulation = _sim(1104)
	var c: Dictionary = _client(sim)
	c["trust"] = 40.0
	var camp: Dictionary = _camp(c, 8.0)
	var parts: Dictionary = {}
	var before: int = sim.state.receivables.size()
	var extra: float = SpecialJobs.settle(sim, camp, c, parts, 3.0)
	assert_almost_eq(extra, float(data.special_jobs["crisis"]["success_satisfaction"]), 0.001)
	assert_eq(sim.state.receivables.size(), before + 1, "ek ücret faturası")
	assert_almost_eq(float(sim.state.receivables[-1]["amount"]), 10000.0, 0.01)
	assert_almost_eq(float(c["trust"]), 50.0, 0.001)
	assert_eq(str(camp["special_result"]["outcome"]), "success")


func test_failure_makes_client_leave() -> void:
	var sim: Simulation = _sim(1105)
	var c: Dictionary = _client(sim)
	c["satisfaction"] = 70.0
	var camp: Dictionary = _camp(c, 4.0)
	var parts: Dictionary = {}
	var extra: float = SpecialJobs.settle(sim, camp, c, parts, -5.0)
	sim.clients.apply_result(c, "cp_t", 4.0, "csr", 1991, -5.0 + extra)
	assert_almost_eq(float(c["satisfaction"]), 0.0, 0.001)
	assert_eq(str(camp["special_result"]["outcome"]), "fail")
	var lost: Array[String] = sim.clients.remove_unhappy(sim.state)
	assert_true(lost.has(str(c["id"])), "müşteri ajansı bırakır")


func test_middle_score_is_neutral() -> void:
	var sim: Simulation = _sim(1106)
	var c: Dictionary = _client(sim)
	var camp: Dictionary = _camp(c, 6.0)
	assert_almost_eq(SpecialJobs.settle(sim, camp, c, {}, 0.0), 0.0, 0.001)
	assert_eq(str(camp["special_result"]["outcome"]), "neutral")


func test_client_scandal_can_bring_crisis_job() -> void:
	var sim: Simulation = _sim(1107)
	var c: Dictionary = _client(sim)
	EventEffects.apply(sim, {"id": "client_scandal", "ctx": {"client_id": c["id"]}}, {"client.crisis_job": true})
	assert_true(SpecialJobs.has_open(sim.state))
	assert_eq(str(sim.state.inbox[-1]["client_id"]), str(c["id"]))


func test_special_state_survives_save() -> void:
	var sim: Simulation = _sim(1108)
	SpecialJobs.offer(sim, "crisis", _client(sim))
	var back: SimState = SimState.from_dict(data, sim.state.to_dict())
	assert_eq(int(back.special["last_week"]), sim.state.clock.week_index)
	assert_true(SpecialJobs.has_open(back))


func test_short_job_target_scales_with_duration() -> void:
	var span: Array = data.bal("briefs.deadline_weeks")["small"]
	var normal: float = (float(span[0]) + float(span[1])) / 2.0
	assert_almost_eq(SpecialJobs.target_mult(data, {"size": "small", "deadline_weeks": 2}), 2.0 / normal, 0.0001)
	assert_almost_eq(SpecialJobs.target_mult(data, {"size": "small", "deadline_weeks": 11}), 11.0 / normal, 0.0001, "uzun iş hedefi büyür")
	assert_almost_eq(SpecialJobs.target_mult(data, {"size": "small", "deadline_weeks": 400}), 3.0, 0.0001, "üst sınır")
	var scoring: Scoring = Scoring.new(data)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var full: Dictionary = scoring.final_score(100.0, 0, 1990, "small", 0.0, rng)
	var half: Dictionary = scoring.final_score(100.0, 0, 1990, "small", 0.0, rng, 0.5)
	assert_almost_eq(float(half["target"]), float(full["target"]) * 0.5, 0.0001)


func _race(sim: Simulation, rival_rep: float) -> Dictionary:
	var b: Dictionary = SpecialJobs.offer(sim, "launch_race", _client(sim))
	sim.state.rivals[str(b["special"]["rival"])]["reputation"] = rival_rep
	return b


func test_launch_race_brief_names_a_rival() -> void:
	var sim: Simulation = _sim(1110)
	var b: Dictionary = _race(sim, 30.0)
	assert_eq(str(b["objective"]), "launch")
	assert_true(sim.rivals.alive_ids(sim.state).has(str(b["special"]["rival"])))
	assert_false(SpecialBand.story_text(b, "X").is_empty())


func test_launch_race_win_and_loss() -> void:
	var sim: Simulation = _sim(1111)
	var b: Dictionary = _race(sim, 0.0)  # rakip en çok 6,0 alabilir
	var c: Dictionary = _client(sim)
	var rid: String = str(b["special"]["rival"])
	var rep: float = sim.state.reputation
	var camp: Dictionary = {"id": "cp_r", "report": {"score": 8.0},
		"setup": {"special": b["special"].duplicate(), "fee": 5000.0, "client_id": c["id"], "sector": c["sector"]}}
	var extra: float = SpecialJobs.settle(sim, camp, c, {}, 0.0)
	assert_eq(str(camp["special_result"]["outcome"]), "success")
	assert_almost_eq(extra, float(data.special_jobs["launch_race"]["success_satisfaction"]), 0.001)
	assert_gt(sim.state.reputation, rep, "kazanınca itibar")
	assert_lt(float(sim.state.rivals[rid]["reputation"]), 0.001, "rakibin itibarı düşer (sıfırın altına inmez)")
	camp["report"]["score"] = 2.0
	assert_almost_eq(SpecialJobs.settle(sim, camp, c, {}, 0.0), float(data.special_jobs["launch_race"]["fail_satisfaction"]), 0.001)
	assert_eq(str(camp["special_result"]["outcome"]), "fail")


## Haziran 1994 (Dünya Kupası) başlangıç haftası.
func _cup_week(sim: Simulation) -> int:
	var clock: SimClock = sim.state.clock
	return (1994 - clock.start_year) * clock.weeks_per_year() + 5 * clock.weeks_per_month


func test_big_event_found_only_in_lead_window() -> void:
	var sim: Simulation = _sim(1120)
	var rec: Dictionary = data.special_jobs["big_event"]
	sim.state.clock.week_index = _cup_week(sim) - 10
	var ev: Dictionary = SpecialJobs.upcoming_event(sim, rec)
	assert_eq(str(ev.get("id", "")), "world_cup")
	sim.state.clock.week_index = _cup_week(sim) - 2
	assert_true(SpecialJobs.upcoming_event(sim, rec).is_empty(), "olaya çok az kala gelmez")


func test_big_event_deadline_counts_down_to_the_event() -> void:
	var sim: Simulation = _sim(1121)
	var cup: int = _cup_week(sim)
	sim.state.clock.week_index = cup - 10
	var b: Dictionary = SpecialJobs.offer(sim, "big_event", _client(sim))
	assert_eq(int(b["deadline_weeks"]), 10)
	assert_lte(int(b["expires_week"]), cup - int(data.special_jobs["big_event"]["min_weeks"]))
	sim.state.clock.week_index += 2
	var setup: Dictionary = {"size": b["size"], "deadline_weeks": b["deadline_weeks"], "category_er_mult": {}}
	SpecialJobs.prepare(data, b, setup, sim.state.clock.week_index)
	assert_eq(int(setup["deadline_weeks"]), 8, "geç kabul edilen işin süresi kısalır")
	assert_almost_eq(float(setup["category_er_mult"]["sponsorship"]), 1.3, 0.0001)


func test_big_event_late_fails_on_time_succeeds() -> void:
	var sim: Simulation = _sim(1122)
	sim.state.clock.week_index = _cup_week(sim) - 10
	var b: Dictionary = SpecialJobs.offer(sim, "big_event", _client(sim))
	var c: Dictionary = _client(sim)
	var camp: Dictionary = {"id": "cp_e", "report": {"score": 8.0},
		"setup": {"special": b["special"].duplicate(), "fee": 5000.0, "client_id": c["id"], "sector": c["sector"], "late_weeks": 1}}
	SpecialJobs.settle(sim, camp, c, {}, 0.0)
	assert_eq(str(camp["special_result"]["outcome"]), "fail")
	assert_true(bool(camp["special_result"]["late"]))
	camp["setup"]["late_weeks"] = 0
	SpecialJobs.settle(sim, camp, c, {}, 0.0)
	assert_eq(str(camp["special_result"]["outcome"]), "success")


func test_big_event_comes_once_per_event_on_its_own_calendar() -> void:
	var rec: Dictionary = data.special_jobs["big_event"]
	var saved: float = float(rec["offer_chance"])
	rec["offer_chance"] = 1.0
	var sim: Simulation = _sim(1123)
	sim.state.clock.week_index = _cup_week(sim) - 12
	sim.state.special["last_week"] = sim.state.clock.week_index  # genel aralık dolmamış olsa da gelir
	SpecialJobs.weekly(sim)
	assert_true(SpecialJobs.has_open(sim.state))
	assert_eq(str(sim.state.inbox[-1]["special"]["type"]), "big_event")
	sim.state.inbox.clear()
	sim.state.clock.week_index += 1
	SpecialJobs.weekly(sim)
	assert_false(SpecialJobs.has_open(sim.state), "aynı olay için ikinci kez gelmez")
	rec["offer_chance"] = saved
