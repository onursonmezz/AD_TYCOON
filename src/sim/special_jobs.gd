class_name SpecialJobs
extends RefCounted
## Özel işler (K-156..): arada bir gelen, tek bir ek kuralı olan brief'ler. Türler data/special_jobs.json'da.
## Brief'te ve kampanya kurulumunda "special": { "type", "story", ["rival"] } olarak taşınır; sonuç camp["special_result"].
## Sonucu belirleyen "outcome": "score" (puan eşikleri, kriz), "rival" (rakip ajansın puanıyla yarış, lansman yarışı).


## Hafta sonu: aralık dolduysa ve sırada özel iş yoksa, şansa bağlı olarak bir özel iş gelir.
static func weekly(sim: Simulation) -> void:
	var state: SimState = sim.state
	var data: GameData = sim.data
	var bal: Dictionary = data.bal("special_jobs")
	var week: int = state.clock.week_index
	_refresh_event_briefs(state)
	if _event_offer(sim):
		return
	if week < int(bal["first_week"]) or week - int(state.special.get("last_week", -9999)) < int(bal["min_gap_weeks"]):
		return
	if has_open(state) or not state.rng.chance("special", float(bal["weekly_chance"])):
		return
	var types: Array[String] = []
	var weights: Array = []
	for id: String in data.special_job_ids:
		var rec: Dictionary = data.special_jobs[id]
		if state.clock.year() >= int(rec["available_from"]) and not _pick_client(sim, id).is_empty() 				and not rec.has("events"):  # olay işleri kendi takvimiyle gelir (_event_offer)
			types.append(id)
			weights.append(float(rec["weight"]))
	if types.is_empty():
		return
	var type_id: String = types[state.rng.pick_weighted_index("special", weights)]
	offer(sim, type_id, _pick_client(sim, type_id))


## Büyük olay işleri genel zara bağlı değil: her olay için pencere açılınca bir kez "offer_chance" ile gelir
## (ilk ölçümde genel zarla 10 yılda koşu başına 0,1 iş geliyordu). Dönüş: iş geldi mi.
static func _event_offer(sim: Simulation) -> bool:
	var state: SimState = sim.state
	if has_open(state):
		return false
	for id: String in sim.data.special_job_ids:
		var rec: Dictionary = sim.data.special_jobs[id]
		if not rec.has("events") or state.clock.year() < int(rec["available_from"]):
			continue
		var ev: Dictionary = upcoming_event(sim, rec)
		if ev.is_empty():
			continue
		var key: String = "%s_%d" % [ev["id"], int(ev["week"])]
		var seen: Array = state.special.get_or_add("events_seen", [])
		if seen.has(key):
			continue
		seen.append(key)
		if state.rng.chance("special", float(rec["offer_chance"])):
			return not offer(sim, id, _pick_client(sim, id)).is_empty()
	return false


## Gelen kutusunda ya da üretimde/yayında özel iş var mı (aynı anda bir tane).
static func has_open(state: SimState) -> bool:
	for b: Dictionary in state.inbox:
		if b.has("special"):
			return true
	for c: Dictionary in state.campaigns:
		if (c["setup"] as Dictionary).has("special"):
			return true
	return false


## Türün müşterisi: portföyde, ayrılmak üzere olmayan, beklemede brief'i olmayan (tür "sectors" verdiyse o sektörlerden).
static func _pick_client(sim: Simulation, type_id: String) -> Dictionary:
	var sectors: Array = sim.data.special_jobs[type_id].get("sectors", [])
	var pool: Array = []
	for c: Dictionary in sim.state.clients.values():
		if not sim.clients.is_leaving(c) and not _in_inbox(sim.state, str(c["id"])) \
				and (sectors.is_empty() or sectors.has(c["sector"])):
			pool.append(c)
	if pool.is_empty():
		return {}
	pool.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["id"]) < str(b["id"]))
	return sim.state.rng.pick("special", pool)


static func _in_inbox(state: SimState, client_id: String) -> bool:
	for b: Dictionary in state.inbox:
		if b["client_id"] == client_id:
			return true
	return false


## Özel iş brief'i üretir ve gelen kutusuna koyar. Olaylar da çağırır (müşteri skandalında "yanında dur").
static func offer(sim: Simulation, type_id: String, client: Dictionary) -> Dictionary:
	var state: SimState = sim.state
	var rec: Dictionary = sim.data.special_jobs[type_id]
	if client.is_empty() or has_open(state):
		return {}
	var brief: Dictionary = sim.briefs.make_brief(state, client, {})
	var stories: Array = rec["stories"]
	brief["special"] = {"type": type_id, "story": state.rng.pick("special", stories) if not stories.is_empty() else ""}
	if str(rec["outcome"]) == "rival":
		var rival: String = _pick_rival(sim, str(client["sector"]))
		if rival.is_empty():
			return {}
		brief["special"]["rival"] = rival
	if rec.has("objective"):
		brief["objective"] = str(rec["objective"])
	if rec.has("deadline_weeks"):
		var span: Array = rec["deadline_weeks"]
		brief["deadline_weeks"] = state.rng.range_i("special", int(span[0]), int(span[1]))
	brief["fee"] = roundf(float(brief["fee"]) * float(rec.get("fee_mult", 1.0)))
	brief["media_budget"] = roundf(float(brief["media_budget"]) * float(rec.get("media_mult", 1.0)))
	brief["expires_week"] = state.clock.week_index + int(rec["expiry_weeks"])
	if rec.has("events"):  # büyük olay: süre olayın başlangıcına kadar; kabul gecikirse süre kısalır
		var ev: Dictionary = upcoming_event(sim, rec)
		if ev.is_empty():
			return {}
		brief["special"]["story"] = ev["story"]
		brief["special"]["event_key"] = ev["name_key"]
		brief["special"]["event_week"] = ev["week"]
		brief["deadline_weeks"] = int(ev["week"]) - state.clock.week_index
		brief["expires_week"] = mini(int(brief["expires_week"]), int(ev["week"]) - int(rec["min_weeks"]))
	state.inbox.append(brief)
	state.special["last_week"] = state.clock.week_index
	state.special["offered"] = int(state.special.get("offered", 0)) + 1
	return brief


## Yarışılacak rakip ajans: müşterinin sektöründe uzman olan açık rakiplerden biri, yoksa güce göre.
static func _pick_rival(sim: Simulation, sector: String) -> String:
	var experts: Array = []
	for id: String in sim.rivals.alive_ids(sim.state):
		if (sim.data.rivals[id]["sectors"] as Array).has(sector):
			experts.append(id)
	if not experts.is_empty():
		experts.sort()
		return sim.state.rng.pick("special", experts)
	return sim.rivals.pick_by_power(sim.state)


## Kanal bu özel işte kullanılabilir mi (kriz: yavaş kanallar yasak). special: brief ya da kurulumdaki sözlük.
static func channel_allowed(data: GameData, special: Dictionary, channel_id: String) -> bool:
	if special.is_empty():
		return true
	var allowed: Array = data.special_jobs[str(special["type"])].get("allowed_categories", [])
	return allowed.is_empty() or allowed.has(str(data.channels[channel_id]["category"]))


## Kurulumdaki karışım özel işin kuralına uyuyor mu; uymuyorsa hata anahtarı.
static func validate_mix(data: GameData, setup: Dictionary) -> String:
	var special: Dictionary = setup.get("special", {})
	for entry: Dictionary in setup.get("mix", []):
		var ch: String = str(entry.get("channel", ""))
		if data.channels.has(ch) and not channel_allowed(data, special, ch):
			return "ERR_SPECIAL_CHANNEL"
	return ""


## Kurulum (CampaignStarter): özel işi taşır; olay işinde süre olaya kadar kalan hafta; kanal çarpanları;
## kısa işte puan hedefini küçültür.
static func prepare(data: GameData, brief: Dictionary, setup: Dictionary, week: int) -> void:
	if not brief.has("special"):
		return
	var rec: Dictionary = data.special_jobs[str(brief["special"]["type"])]
	setup["special"] = (brief["special"] as Dictionary).duplicate()
	if brief["special"].has("event_week"):
		setup["deadline_weeks"] = maxi(1, int(brief["special"]["event_week"]) - week)
	var mults: Dictionary = rec.get("channel_mult", {})
	for cat: String in mults:
		setup["category_er_mult"][cat] = float(setup["category_er_mult"].get(cat, 1.0)) * float(mults[cat])
	if bool(rec.get("short_job", false)):
		setup["target_mult"] = target_mult(data, setup)


## Sıradaki büyük olay: başlangıcı "lead_weeks" aralığında olan ilk olay. Dönüş: olay kaydı + "week" ya da {}.
static func upcoming_event(sim: Simulation, rec: Dictionary) -> Dictionary:
	var clock: SimClock = sim.state.clock
	var span: Array = rec["lead_weeks"]
	var best: Dictionary = {}
	for ev: Dictionary in rec["events"]:
		for year: int in [clock.year(), clock.year() + 1]:
			if year < int(ev["first_year"]) or (year - int(ev["first_year"])) % int(ev["every"]) != 0:
				continue
			var w: int = (year - clock.start_year) * clock.weeks_per_year() + (int(ev["month"]) - 1) * clock.weeks_per_month
			var ahead: int = w - clock.week_index
			if ahead >= int(span[0]) and ahead <= int(span[1]) and (best.is_empty() or w < int(best["week"])):
				best = ev.duplicate()
				best["week"] = w
	return best


## Gelen kutusundaki olay işinin süresi her hafta kısalır (kartta doğru kalan hafta görünsün).
static func _refresh_event_briefs(state: SimState) -> void:
	for b: Dictionary in state.inbox:
		if b.has("special") and (b["special"] as Dictionary).has("event_week"):
			b["deadline_weeks"] = maxi(1, int(b["special"]["event_week"]) - state.clock.week_index)


## Rakip ajansın bu işteki puanı (1–10): itibarla artar, sektör uzmanına ek, biraz şans.
static func rival_score(sim: Simulation, rec: Dictionary, rival_id: String, sector: String) -> float:
	var cfg: Dictionary = rec["rival_score"]
	var rep: float = float(sim.state.rivals.get(rival_id, {}).get("reputation", 0.0))
	var v: float = float(cfg["base"]) + rep * float(cfg["per_reputation"])
	if (sim.data.rivals[rival_id]["sectors"] as Array).has(sector):
		v += float(cfg["specialist_bonus"])
	v += sim.state.rng.range_f("special", -float(cfg["noise"]), float(cfg["noise"]))
	return snappedf(clampf(v, sim.data.balf("scoring.min_score"), sim.data.balf("scoring.max_score")), 0.1)


## Yayın bitti (Simulation._finish): sonucu yazar, memnuniyete eklenecek farkı döndürür (parts["special"]).
static func settle(sim: Simulation, camp: Dictionary, client: Dictionary, parts: Dictionary, delta: float) -> float:
	var setup: Dictionary = camp["setup"]
	var special: Dictionary = setup.get("special", {})
	if special.is_empty() or client.is_empty():
		return 0.0
	var rec: Dictionary = sim.data.special_jobs[str(special["type"])]
	var score: float = float(camp["report"]["score"])
	var result: Dictionary = {"type": special["type"], "outcome": "neutral", "bonus": 0.0, "score": score}
	match str(rec["outcome"]):
		"score":
			if score >= float(rec["success_score"]):
				result["outcome"] = "success"
			elif score < float(rec["fail_score"]):
				result["outcome"] = "fail"
		"rival":
			var rid: String = str(special["rival"])
			result["rival"] = rid
			result["rival_score"] = rival_score(sim, rec, rid, str(setup["sector"]))
			result["outcome"] = "success" if score > float(result["rival_score"]) else "fail"
		"deadline":
			if int(setup.get("late_weeks", 0)) > 0:
				result["outcome"] = "fail"
				result["late"] = true
			elif score >= float(rec["success_score"]):
				result["outcome"] = "success"
	var extra: float = _apply(sim, rec, result, setup, client, delta)
	camp["special_result"] = result
	for i: int in range(sim.state.history.size() - 1, -1, -1):  # geçmişte de görünsün (karne, denge ölçümü)
		if sim.state.history[i]["campaign"] == camp["id"]:
			sim.state.history[i]["special"] = result["outcome"]
			sim.state.history[i]["special_type"] = result["type"]
			break
	parts["special"] = extra
	return extra


## Sonucun etkileri (veriden): başarıda ek ücret, memnuniyet, güven, itibar, rakibin itibarı;
## başarısızlıkta memnuniyet ya da müşterinin gitmesi. Dönüş: memnuniyete eklenecek fark.
static func _apply(sim: Simulation, rec: Dictionary, result: Dictionary, setup: Dictionary, client: Dictionary,
		delta: float) -> float:
	var state: SimState = sim.state
	match str(result["outcome"]):
		"success":
			var bonus: float = roundf(float(setup["fee"]) * float(rec.get("success_fee_mult", 0.0)))
			if bonus > 0.0:
				sim.economy.invoice(state, client, bonus, bonus)
			result["bonus"] = bonus
			client["trust"] = clampf(float(client.get("trust", 0.0)) + float(rec.get("success_trust", 0.0)), 0.0, 100.0)
			state.reputation = clampf(state.reputation + float(rec.get("success_reputation", 0.0)),
				sim.data.balf("reputation.min"), sim.data.balf("reputation.max"))
			if result.has("rival") and state.rivals.has(result["rival"]):
				var r: Dictionary = state.rivals[result["rival"]]
				r["reputation"] = clampf(float(r["reputation"]) + float(rec.get("success_rival_reputation", 0.0)), 0.0, 100.0)
			return float(rec.get("success_satisfaction", 0.0))
		"fail":
			if bool(rec.get("fail_client_leaves", false)):
				return -(float(client["satisfaction"]) + delta)  # sonuç tam sıfır: müşteri iş bitince gider
			return float(rec.get("fail_satisfaction", 0.0))
	return 0.0


## Özel işte puan hedefi süreyle orantılı: aynı büyüklükteki sıradan işin ortalama süresine oranı (kısa işte küçülür,
## uzun olay işinde büyür; yoksa uzun süre bedava puan verirdi: K-158 ölçümünde rastgele bot olay işlerinin %74ünü başarıyordu).
## Yoksa 2–3 haftalık kriz işi, iyi oynansa da yarı emekle yarı puan alırdı (K-156 ölçümü: bilgili botta %94 başarısız).
static func target_mult(data: GameData, setup: Dictionary) -> float:
	var spans: Dictionary = data.bal("briefs.deadline_weeks")
	var span: Array = spans.get(str(setup["size"]), spans["large"])  # mega işin ayrı süresi yok
	if span.is_empty():
		return 1.0
	var normal: float = (float(span[0]) + float(span[1])) / 2.0
	return clampf(float(setup["deadline_weeks"]) / normal, 0.1, 3.0)  # uzun olay işinde hedef büyür (K-158)
