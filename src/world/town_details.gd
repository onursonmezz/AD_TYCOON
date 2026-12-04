class_name TownDetails
extends RefCounted
## Mahallenin ayrıntıları (K-163): kaldırım eşyaları (çöp kutusu, saksı, lamba, yangın musluğu, bisiklet park yeri,
## posta kutusu), otobüs durağı, kavşaklarda sokak adı levhaları ve yerde çeşitlilik (rögar kapağı, asfalt yaması,
## yağmur ızgarası, çimde toprak lekesi ve çiçek kümeleri). Yalnızca görünüş; konumlar noktanın özetinden (hash) gelir.
## Ayarlar data/models.json "neighborhood" → furniture, bus_stop, street_sign, ground; adlar strings.csv STREET_NAME_n.

## Kaldırım eşyaları (plana ekler): her yolun iki kaldırımında, arsa tarafındaki kenarda (yayaların yürüdüğü çizgiden
## uzakta), kavşaklardan, ofisin önünden, bahçe/araba yollarından ve ağaçlardan uzak.
static func furniture(out: Dictionary, c: Dictionary, sl: Dictionary) -> void:
	var fc: Dictionary = c["furniture"]
	var rw: float = float(sl["road_width"])
	var sw: float = float(sl["sidewalk_width"])
	var band: float = rw + sw * 2.0
	var center: Vector2 = out["center"]
	var reach: float = float(out["life_radius"]) * float(fc["reach_mult"])
	var step: float = float(fc["step"])
	var items: Array = fc["items"]
	var plot: Rect2 = (out["plot"] as Rect2).grow(2.0)
	var blocked: Array[Rect2] = []
	for key: String in ["paths", "drives"]:
		for p: Dictionary in out[key]:
			blocked.append(path_rect(p).grow(float(fc["path_clear"])))
	var points: Array = (out["street_trees"] as Array).duplicate()
	for l: Dictionary in out["lamps"]:
		points.append(l["center"])
	for road: Dictionary in out["roads"]:
		var mid: Vector2 = road["mid"]
		var along: Vector2 = road["along"]
		var across: Vector2 = Vector2(along.y, along.x)
		var length: float = float(road["length"])
		for s: float in [-1.0, 1.0]:
			var x: float = -length * 0.5 + step * 0.5
			while x < length * 0.5:
				var p: Vector2 = mid + along * x + across * s * (rw * 0.5 + sw - float(fc["edge"]))
				x += step
				if p.distance_to(center) > reach or plot.has_point(p) or not _clear_of_cuts(road["cuts"], x - step, band):
					continue
				if _inside_any(blocked, p) or _near_any(points, p, float(fc["tree_clear"])):
					continue
				var h: int = absi(hash(Vector2i(roundi(p.x * 10.0), roundi(p.y * 10.0))))
				var id: String = str(items[h % items.size()])
				var face: Vector2 = -across * s
				var yaw: float = rad_to_deg(atan2(face.x, face.y))
				if id == "lamp":
					out["lamps"].append({"center": p, "yaw": yaw, "y": 1.0})
				else:
					out["props"].append({"group": "town", "id": id, "center": p, "yaw": yaw, "y": 1.0})


## Otobüs durağı (plana ekler): arsanın yola bakan önünde, taş zeminli; bankı yayalar için oturulacak yer.
static func bus_stop(out: Dictionary, at: Callable, c: Dictionary, su: float, front: float, face: float, f: Vector2) -> void:
	var bc: Dictionary = c["bus_stop"]
	var pad: Vector2 = OfficeDressing._v2(bc["pad"])
	var d: float = float(bc["setback"])
	var center: Vector2 = at.call(su, front - face * d)
	var along: Vector2 = Vector2(f.y, f.x).abs()
	out["paths"].append({"center": at.call(su, front - face * pad.y * 0.5), "along": along, "length": pad.x, "width": pad.y,
		"surface": "sidewalk"})
	var yaw: float = rad_to_deg(atan2(f.x, f.y))
	out["props"].append({"group": "town", "id": "bus_stop", "center": center, "yaw": yaw})
	var seat: Vector2 = center - f * float(bc["seat_back"])
	var bench_forward: float = float(c["life"]["bench_forward"])
	out["benches"].append({"center": seat - f * bench_forward, "yaw": yaw})
	out["bus_stops"].append(center)


static func path_rect(p: Dictionary) -> Rect2:
	var along: Vector2 = p["along"]
	var across: Vector2 = Vector2(along.y, along.x)
	var half: Vector2 = (along * float(p["length"]) * 0.5 + across * float(p["width"]) * 0.5).abs()
	return Rect2((p["center"] as Vector2) - half, half * 2.0)


static func _clear_of_cuts(cuts: Array, x: float, band: float) -> bool:
	for cut: float in cuts:
		if absf(x - cut) < band * 0.5 + 1.5:
			return false
	return true


static func _inside_any(rects: Array[Rect2], p: Vector2) -> bool:
	for r: Rect2 in rects:
		if r.has_point(p):
			return true
	return false


static func _near_any(points: Array, p: Vector2, dist: float) -> bool:
	for q: Vector2 in points:
		if q.distance_to(p) < dist:
			return true
	return false


# --- sahne --------------------------------------------------------------------

## Sokak adı levhaları ve yerdeki ayrıntılar.
static func build(parent: Node3D, plan: Dictionary) -> void:
	var c: Dictionary = DataDB.data.models["neighborhood"]
	var sl: Dictionary = DataDB.data.models["street_layout"]
	_signs(parent, plan, c)
	_road_marks(parent, plan, c, sl)
	_lawn(parent, plan, c)


## Kavşak köşesinde sokak adı levhası: üstteki levha dünya X'i boyunca giden yolun, alttaki Z boyunca gidenin adı.
static func _signs(parent: Node3D, plan: Dictionary, c: Dictionary) -> void:
	var sc: Dictionary = c["street_sign"]
	var center: Vector2 = plan["center"]
	var radius: float = float(plan["life_radius"])
	var top: float = TownStreets.sidewalk_top()
	var batch: ModelBatch = ModelBatch.new()
	var def: Dictionary = DataDB.data.models["town"]["street_sign"]
	for ix: Dictionary in plan["intersections"]:
		var p: Vector2 = ix["p"]
		if p.distance_to(center) > radius:
			continue
		var pos: Vector2 = p + ((ix["a"] as Vector2) + (ix["b"] as Vector2)) * float(sc["corner"])
		batch.add_def(def, pos, 0.0, 1.0, top)
		# X boyunca giden yolun z'si sabit, Z boyunca gidenin x'i.
		var name_x: String = TranslationServer.translate("STREET_NAME_%d" % (absi(hash(Vector2i(roundi(p.y * 10.0), 0))) % int(sc["names"]) + 1))
		var name_z: String = TranslationServer.translate("STREET_NAME_%d" % (absi(hash(Vector2i(roundi(p.x * 10.0), 1))) % int(sc["names"]) + 1))
		var off: float = float(sc["blade_half"]) + 0.005
		for side: float in [-1.0, 1.0]:
			_label(parent, sc, name_x, Vector3(pos.x, top + float(sc["upper"]), pos.y + side * off), 0.0 if side > 0.0 else PI)
			_label(parent, sc, name_z, Vector3(pos.x + side * off, top + float(sc["lower"]), pos.y), PI * 0.5 * side)
	batch.flush(parent)


static func _label(parent: Node3D, sc: Dictionary, text: String, pos: Vector3, yaw: float) -> void:
	var l: Label3D = Label3D.new()
	l.text = text
	l.font_size = int(sc["font_size"])
	l.pixel_size = float(sc["pixel_size"])
	l.modulate = OfficeDressing.color_of(sc["color"])
	l.outline_modulate = OfficeDressing.color_of(sc["outline"])
	l.outline_size = 6
	l.double_sided = false
	l.position = pos
	l.rotation.y = yaw
	parent.add_child(l)


## Yolda rögar kapakları, asfalt yamaları ve kavşak girişlerinde kaldırım dibinde yağmur ızgaraları.
static func _road_marks(parent: Node3D, plan: Dictionary, c: Dictionary, sl: Dictionary) -> void:
	var g: Dictionary = c["ground"]
	var rw: float = float(sl["road_width"])
	var band: float = rw + float(sl["sidewalk_width"]) * 2.0
	var center: Vector2 = plan["center"]
	var reach: float = float(plan["life_radius"]) * float(c["furniture"]["reach_mult"])
	var holes: Array[Transform3D] = []
	var patches: Array[Transform3D] = []
	var drains: Array[Transform3D] = []
	var step: float = float(g["manhole_step"])
	var psize: Vector2 = OfficeDressing._v2(g["patch_size"])
	for road: Dictionary in plan["roads"]:
		var mid: Vector2 = road["mid"]
		var along: Vector2 = road["along"]
		var length: float = float(road["length"])
		var yaw: float = atan2(along.x, along.y)
		var x: float = -length * 0.5
		var k: int = 0
		while x < length * 0.5:
			var p: Vector2 = mid + along * x
			var h: int = absi(hash(Vector2i(roundi(p.x * 10.0), roundi(p.y * 10.0))))
			if p.distance_to(center) < reach and _clear_of_cuts(road["cuts"], x, band):
				var side: float = 1.0 if k % 2 == 0 else -1.0
				var lane: Vector2 = p + TownStreets.right_of(along * side) * rw * 0.25
				holes.append(Transform3D(Basis.IDENTITY, Vector3(lane.x, 0.012, lane.y)))
				if float(h % 100) / 100.0 < float(g["patch_chance"]):
					var q: Vector2 = p + along * (step * 0.4) - TownStreets.right_of(along * side) * rw * 0.2
					var b: Basis = Basis(Vector3.UP, yaw + float(h % 7 - 3) * 0.05).scaled(Vector3(psize.y, 1.0, psize.x))
					patches.append(Transform3D(b, Vector3(q.x, 0.011, q.y)))
			x += step
			k += 1
	var dsize: Vector2 = OfficeDressing._v2(g["drain_size"])
	for ix: Dictionary in plan["intersections"]:
		var p: Vector2 = ix["p"]
		if p.distance_to(center) > reach:
			continue
		for h: Vector2 in [ix["a"], -(ix["a"] as Vector2), ix["b"], -(ix["b"] as Vector2)]:
			var d: Vector2 = p - h * (band * 0.5 + 1.2) + TownStreets.right_of(h) * (rw * 0.5 - dsize.y * 0.5 - 0.02)
			drains.append(Transform3D(Basis(Vector3.UP, atan2(h.x, h.y)).scaled(Vector3(dsize.y, 1.0, dsize.x)),
				Vector3(d.x, 0.013, d.y)))
	var disc: CylinderMesh = CylinderMesh.new()
	disc.top_radius = float(g["manhole_radius"])
	disc.bottom_radius = disc.top_radius
	disc.height = 0.01
	disc.radial_segments = 16
	_multi(parent, disc, holes, OfficeDressing.color_of(g["manhole_color"]))
	var unit: BoxMesh = BoxMesh.new()
	unit.size = Vector3(1.0, 0.005, 1.0)
	_multi(parent, unit, patches, OfficeDressing.color_of(g["patch_color"]))
	_multi(parent, unit, drains, OfficeDressing.color_of(g["drain_color"]))


## Çimende toprak lekeleri ve küçük çiçek kümeleri: parsellerin ve parkların çimenlik yerlerinde (binalar ve yollar dışı).
static func _lawn(parent: Node3D, plan: Dictionary, c: Dictionary) -> void:
	var g: Dictionary = c["ground"]
	var center: Vector2 = plan["center"]
	var reach: float = float(plan["life_radius"]) * float(c["furniture"]["reach_mult"])
	var solid: Array[Rect2] = []
	for lot: Dictionary in plan["lots"]:
		solid.append((lot["rect"] as Rect2).grow(0.4))
	for key: String in ["paths", "drives"]:
		for p: Dictionary in plan[key]:
			solid.append(path_rect(p).grow(0.3))
	var areas: Array[Rect2] = []
	for lot: Dictionary in plan["lots"]:
		areas.append(lot["lot"])
	for park: Rect2 in plan["parks"]:
		areas.append(park)
	var dirt: Array[Transform3D] = []
	var colors: Array = g["flower_colors"]
	var flowers: Array = []
	for i: int in colors.size():
		flowers.append([] as Array[Transform3D])
	var dr: Vector2 = OfficeDressing._v2(g["dirt_radius"])
	for area: Rect2 in areas:
		if area.get_center().distance_to(center) > reach:
			continue
		var m2: float = area.get_area() / 100.0
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = hash(Vector2i(roundi(area.position.x * 10.0), roundi(area.position.y * 10.0)))
		for i: int in roundi(m2 * float(g["dirt_per_100m2"])):
			var p: Vector2 = area.position + Vector2(rng.randf(), rng.randf()) * area.size
			if not _inside_any(solid, p):
				var r: float = rng.randf_range(dr.x, dr.y)
				dirt.append(Transform3D(Basis.from_scale(Vector3(r, 1.0, r * rng.randf_range(0.6, 1.0))), Vector3(p.x, -0.007, p.y)))
		for i: int in roundi(m2 * float(g["flowers_per_100m2"])):
			var p: Vector2 = area.position + Vector2(rng.randf(), rng.randf()) * area.size
			if _inside_any(solid, p):
				continue
			var ci: int = rng.randi_range(0, colors.size() - 1)
			for k: int in int(g["flower_count"]):
				var q: Vector2 = p + Vector2(rng.randf_range(-0.4, 0.4), rng.randf_range(-0.4, 0.4))
				(flowers[ci] as Array[Transform3D]).append(Transform3D(Basis.IDENTITY, Vector3(q.x, 0.06 + rng.randf() * 0.05, q.y)))
	var disc: CylinderMesh = CylinderMesh.new()
	disc.top_radius = 1.0
	disc.bottom_radius = 1.0
	disc.height = 0.004
	disc.radial_segments = 12
	_multi(parent, disc, dirt, OfficeDressing.color_of(g["dirt_color"]))
	var ball: SphereMesh = SphereMesh.new()
	ball.radius = float(g["flower_radius"])
	ball.height = ball.radius * 2.0
	ball.radial_segments = 6
	ball.rings = 3
	for i: int in colors.size():
		_multi(parent, ball, flowers[i], OfficeDressing.color_of(colors[i]))


static func _multi(parent: Node3D, mesh: Mesh, xforms: Array[Transform3D], color: Color) -> void:
	if xforms.is_empty():
		return
	var m: Mesh = mesh.duplicate()
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.95
	(m as PrimitiveMesh).material = mat
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = xforms.size()
	for i: int in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var inst: MultiMeshInstance3D = MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(inst)
