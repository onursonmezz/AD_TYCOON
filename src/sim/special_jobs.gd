class_name SpecialJobs
extends RefCounted
## Özel işler (K-156..): arada bir gelen, tek bir ek kuralı olan brief'ler. Türler data/special_jobs.json'da.
## Brief'te ve kampanya kurulumunda "special": { "type", "story" } olarak taşınır; sonuç camp["special_result"].


## Hafta sonu: aralık dolduysa ve sırada özel iş yoksa, şansa bağlı olarak bir özel iş gelir.
static func weekly(sim: Simulation) -> void:
	var state: SimState = sim.state
	var data: GameData = sim.data
	var bal: Dictionary = data.bal("special_jobs")
	var week: int = state.clock.week_index
	if week < int(bal["first_week"]) or week - int(state.special.get("last_week", -9999)) < int(bal["min_gap_weeks"]):
		return
	if has_open(state) or not state.rng.chance("special", float(bal["weekly_chance"])):
		return
	var types: Array[String] = []
	var weights: Array = []
	for id: String in data.special_job_ids:
		var rec: Dictionary = data.special_jobs[id]
		if state.clock.year() >= int(rec["available_from"]) and _possible(sim, id):
			types.append(id)
			weights.append(float(rec["weight"]))
	if types.is_empty():
		return
	var type_id: String = types[state.rng.pick_weighted_index("special", weights)]
	offer(sim, type_id, _pick_client(sim, type_id))


static func _possible(sim: Simulation, type_id: String) -> bool:
	for c: Dictionary in sim.state.clients.values():
		if _client_ok(sim, type_id, c):
			return true
	return false


static func _client_ok(sim: Simulation, type_id: String, c: Dictionary) -> bool:
	if type_id == "crisis":
		return not sim.clients.is_leaving(c) and not _in_inbox(sim.state, str(c["id"]))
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


## Türün müşterisi. Kriz: portföydeki, ayrılmak üzere olmayan, beklemede brief'i olmayan bir müşteri.
static func _pick_client(sim: Simulation, type_id: String) -> Dictionary:
	var pool: Array = []
	for c: Dictionary in sim.state.clients.values():
		if _client_ok(sim, type_id, c):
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
	var story: String = state.rng.pick("special", rec["stories"])
	brief["special"] = {"type": type_id, "story": story}
	brief["objective"] = str(rec["objective"])
	var span: Array = rec["deadline_weeks"]
	brief["deadline_weeks"] = state.rng.range_i("special", int(span[0]), int(span[1]))
	brief["expires_week"] = state.clock.week_index + int(rec["expiry_weeks"])
	state.inbox.append(brief)
	state.special["last_week"] = state.clock.week_index
	state.special["offered"] = int(state.special.get("offered", 0)) + 1
	return brief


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


## Yayın bitti (Simulation._finish): sonucu yazar, memnuniyete eklenecek farkı döndürür (parts["special"]).
## Başarı: ek ücret faturası + güven. Başarısızlık (kriz): memnuniyet sıfırlanır, müşteri ajansı bırakır.
static func settle(sim: Simulation, camp: Dictionary, client: Dictionary, parts: Dictionary, delta: float) -> float:
	var setup: Dictionary = camp["setup"]
	var special: Dictionary = setup.get("special", {})
	if special.is_empty() or client.is_empty():
		return 0.0
	var rec: Dictionary = sim.data.special_jobs[str(special["type"])]
	var score: float = float(camp["report"]["score"])
	var result: Dictionary = {"type": special["type"], "outcome": "neutral", "bonus": 0.0}
	var extra: float = 0.0
	if score >= float(rec["success_score"]):
		result["outcome"] = "success"
		var bonus: float = roundf(float(setup["fee"]) * float(rec.get("success_fee_mult", 0.0)))
		if bonus > 0.0:
			sim.economy.invoice(sim.state, client, bonus, bonus)
		result["bonus"] = bonus
		extra = float(rec.get("success_satisfaction", 0.0))
		client["trust"] = clampf(float(client.get("trust", 0.0)) + float(rec.get("success_trust", 0.0)), 0.0, 100.0)
	elif score < float(rec["fail_score"]):
		result["outcome"] = "fail"
		if bool(rec.get("fail_client_leaves", false)):
			extra = -(float(client["satisfaction"]) + delta)  # sonuç tam sıfır: müşteri iş bitince gider
	camp["special_result"] = result
	for i: int in range(sim.state.history.size() - 1, -1, -1):  # geçmişte de görünsün (karne, denge ölçümü)
		if sim.state.history[i]["campaign"] == camp["id"]:
			sim.state.history[i]["special"] = result["outcome"]
			break
	parts["special"] = extra
	return extra


## Kısa süreli özel işte puan hedefi süreyle orantılı küçülür: aynı büyüklükteki sıradan işin ortalama süresine oranı.
## Yoksa 2–3 haftalık kriz işi, iyi oynansa da yarı emekle yarı puan alırdı (K-156 ölçümü: bilgili botta %94 başarısız).
static func target_mult(data: GameData, setup: Dictionary) -> float:
	var spans: Dictionary = data.bal("briefs.deadline_weeks")
	var span: Array = spans.get(str(setup["size"]), spans["large"])  # mega işin ayrı süresi yok
	if span.is_empty():
		return 1.0
	var normal: float = (float(span[0]) + float(span[1])) / 2.0
	return clampf(float(setup["deadline_weeks"]) / normal, 0.1, 1.0)
