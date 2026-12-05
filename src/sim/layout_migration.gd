class_name LayoutMigration
extends RefCounted
## K-168: kat planları değişince (office_layouts.json "rev") eski kayıtlardaki oyuncu yapımları yeni plana uydurulur.
## Duvar işlemleri ve yeni planda yeri kalmayan çizilmiş odalar düşer; eşyalar yerinde kalabiliyorsa kalır, kalamıyorsa
## kaldırılır. Düşen her şeyin bedeli balance.json "build.layout_change_refund" oranında geri ödenir.
## Kayıt state.build["layout_rev"] ile hangi plana göre yapıldığını tutar.

## Kayıt güncel plana göre değilse uydurur; geri ödenen tutarı döndürür (değişiklik yoksa 0).
static func run(state: SimState, data: GameData, build: BuildSystem) -> float:
	var rec: Dictionary = data.office_layouts["office_%d" % state.office_level]
	var rev: int = int(rec.get("rev", 1))
	if int(state.build.get("layout_rev", 1)) == rev:
		return 0.0
	var rate: float = float(data.bal("build.layout_change_refund"))
	var year_mult: float = Economy.inflation(data, state.clock.year())
	var refund: float = 0.0
	# Duvarlar: eski plandaki duvar çizgilerine göre kaydedildi; yeni planda anlamsız. Oyuncunun ödediği kısım iade.
	var ops: Array = state.build.get("wall_ops", [])
	var owned: Dictionary = OfficeWalls.owned(ops.filter(func(op: Dictionary) -> bool: return not bool(op.get("free", false))))
	refund += OfficeWalls.length(owned) * float(data.bal("build.wall_cost_per_m_1990")) * year_mult * rate
	state.build["wall_ops"] = []
	# Odalar: yeni planda boş/yerine oda çizilebilen bir alanın içinde kalan ve yolu kesmeyen oda kalır.
	var rooms: Array = state.build.get("rooms", [])
	state.build["rooms"] = []
	var furniture: Array = state.build.get("furniture", [])
	state.build["furniture"] = []
	state.build["layout_rev"] = rev
	state.build["version"] = int(state.build.get("version", 0)) + 1
	for r: Dictionary in rooms:
		var rect: Rect2 = OfficeLayout._rect(r["rect"])
		if build.room_fits(state, rect):
			(state.build["rooms"] as Array).append(r)
		else:
			refund += build.room_cost(state, str(r["type"]), rect) * rate
	# Eşyalar: sırayla yeniden konur; yeri dolu ya da yolu kesiyorsa kaldırılır.
	for f: Dictionary in furniture:
		var def: Dictionary = data.furniture.get(f["id"], {})
		if def.is_empty():
			continue
		var pos: Vector2 = Vector2(float(f["pos"][0]), float(f["pos"][1]))
		var whole: OfficeLayout = build.trial_layout(state, state.build)
		var k: int = int(f.get("floor", 0))  # K-172: eşyanın katı (yeni planda o kat yoksa kalkar)
		var ok: bool = k < whole.floors().size() and whole.floor_layout(k).furniture_free(
			OfficeLayout.furniture_rect(def, pos, int(f.get("rot", 0))), float(data.bal("build.wall_thickness")),
			bool(def.get("hanging", false)))
		if ok:
			var trial: Dictionary = state.build.duplicate(true)
			(trial["furniture"] as Array).append(f)
			ok = build.trial_layout(state, trial).all_reachable()
		if ok:
			(state.build["furniture"] as Array).append(f)
		else:
			refund += float(f.get("paid", 0.0)) * rate
	state.build["version"] = int(state.build.get("version", 0)) + 1
	if refund > 0.0:
		state.cash += refund
		state.log_cash(refund, "refund")
	return refund
