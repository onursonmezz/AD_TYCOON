class_name OfficeTown
extends RefCounted
## Mahalle (K-160): ofis bir sokağın üstünde, çevresi komşu parsellerle dolu; kamera sınırında da ekranın kenarına
## kadar yol, bina, ağaç görünür (Sims'teki gibi). Uzaktakiler sise karışır.
## Düzen bir ızgara: binanın önündeki ana yola paralel yollar (aralarında sırt sırta iki parsel sırası) ve onları
## dik kesen ara sokaklar. Her parselde yola bakan bir komşu bina (ofis seviyesine göre karışım), evlerde ön çit,
## bahçede ağaç; kaldırım kenarında park etmiş arabalar. Konumlar noktanın kendi özetinden (hash) gelir: her açılışta
## aynı, oyunun zarına dokunmaz. Ayarlar data/models.json "neighborhood" ve "town"; yol dokuları look.json "street".
##
## Yerel çerçeve: u ana yol boyunca, v binanın önünden dışarı (n). Bina u ∈ [−L/2, L/2], v ∈ [−D, 0].

static func _n() -> Dictionary:
	return DataDB.data.models["neighborhood"]


## Yol bandı: kaldırım + yol + kaldırım.
static func _band(sl: Dictionary) -> float:
	return float(sl["sidewalk_width"]) * 2.0 + float(sl["road_width"])


## Mahallenin binanın önünden her yöne uzandığı mesafe (m): ofis büyüdükçe kamera da uzaklaşır.
static func reach(layout: OfficeLayout) -> float:
	var c: Dictionary = _n()
	return layout.size.length() * float(c["reach_factor"]) + float(c["reach_add"])


## Mahallenin planı (saf hesap, test edilir), dünya koordinatında:
## { roads: [{mid, along, length, cuts}], lots: [{id, center, size, yaw, rect, lot}], cars: [{id, center, yaw}],
##   trees: [Vector2], lamps: [{center, yaw}], fences: [{center, yaw}], parks: [Rect2],
##   props: [{group, id, center, yaw}] (models.json grubu: çeşme, bank, çalı…), paths: [{center, along, length, width}],
##   plot: Rect2 }.
## cuts: yolu dik kesen yolların bu yol boyunca yerleri (kaldırım orada kesilir, şerit çizgisi çizilmez).
static func plan(layout: OfficeLayout, level: int) -> Dictionary:
	var c: Dictionary = _n()
	var sl: Dictionary = DataDB.data.models["street_layout"]
	var town: Dictionary = DataDB.data.models["town"]
	var n: Vector2 = OfficeDressing.OUTWARD[OfficeOutdoor.entrance_side(layout)]
	var t: Vector2 = Vector2(-n.y, n.x).abs()
	var half_len: float = (layout.size.x if t.x > 0.5 else layout.size.y) * 0.5
	var depth: float = layout.size.y if t.x > 0.5 else layout.size.x
	var origin: Vector2 = layout.size * 0.5 + n * (layout.size * 0.5).dot(n.abs())
	var sw: float = float(sl["sidewalk_width"])
	var band: float = _band(sl)
	var r: float = reach(layout)
	var ld: float = float(c["lot_depth"])
	var pm: float = float(c["plot_margin"])
	var period: float = band + ld * 2.0
	var back: float = maxf(ld * 2.0, depth + pm + ld)
	var at := func(u: float, v: float) -> Vector2: return origin + t * u + n * v
	var out: Dictionary = {"roads": [], "lots": [], "cars": [], "trees": [], "lamps": [], "fences": [], "parks": [],
		"props": [], "paths": []}
	# Paralel yollar (bandın başladığı v): ana yol 0, öne doğru period aralıkla; arkada ofisin arkasından sonra.
	var roads_v: Array[float] = []
	var v: float = 0.0
	while v < r:
		roads_v.append(v)
		v += period
	v = -back - band
	while v + band > -r:
		roads_v.append(v)
		v -= period
	# Ara sokaklar (bandın ortası, u): ofisin iki yanında first_cross ötede, sonra block_length aralıkla.
	var cross_u: Array[float] = []
	var cu: float = half_len + pm + float(c["first_cross"]) + band * 0.5
	while cu - band * 0.5 < r:
		cross_u.append(cu)
		cross_u.append(-cu)
		cu += float(c["block_length"]) + band
	var road_centers: Array[float] = []
	for a: float in roads_v:
		road_centers.append(a + band * 0.5)
	for a: float in roads_v:
		out["roads"].append({"mid": at.call(0.0, a + band * 0.5), "along": t, "length": r * 2.0, "cuts": cross_u.duplicate()})
	for u: float in cross_u:
		out["roads"].append({"mid": at.call(u, 0.0), "along": n, "length": r * 2.0, "cuts": road_centers.duplicate()})
	var plot: Rect2 = _rect(at.call(-half_len - pm, -depth - pm), at.call(half_len + pm, 0.0))
	out["plot"] = plot
	# Parsel sıraları: her paralel yolun iki yanında, yola bakan (face: +1 yolu v yönünde görür).
	var mix: Dictionary = c["mix"].get(str(level), c["mix"]["default"])
	var total: float = 0.0
	for id: String in mix:
		total += float(mix[id])
	var gaps: Array = c["side_gap"]
	var setback: float = float(c["setback"])
	var park_w: float = float(c["park"]["width"])
	for a: float in roads_v:
		for face: float in [1.0, -1.0]:
			var front: float = a if face > 0.0 else a + band
			var v_far: float = front - face * ld
			var f: Vector2 = n * face
			var yaw: float = rad_to_deg(atan2(f.x, f.y))
			# Engeller (u aralığı): ara sokak bantları ve sıra ofis parselinin hizasındaysa parsel.
			var blocks: Array[Vector2] = []
			for cu2: float in cross_u:
				blocks.append(Vector2(cu2 - band * 0.5, cu2 + band * 0.5))
			if minf(front, v_far) < -0.01 and maxf(front, v_far) > -depth - pm + 0.01:
				blocks.append(Vector2(-half_len - pm, half_len + pm))
			# Ofisin hemen arkasındaki sıra: iki yan yolun arasındaki blok bütünüyle park (ofisten bakınca arka boş kalmasın).
			var behind: bool = face < 0.0 and is_equal_approx(front, -back)
			var park_block: Vector2 = Vector2(-cross_u[0] + band * 0.5, cross_u[0] - band * 0.5) if not cross_u.is_empty() 				else Vector2(-half_len - pm, half_len + pm)
			var u: float = -r
			while u < r:
				if behind and absf(u - park_block.x) < 0.01:
					TownParks.park(out, at, c, park_block.x, park_block.y, front, face, ld, t, f, 1)
					out["parks"].append(_rect(at.call(park_block.x, front), at.call(park_block.y, v_far)))
					u = park_block.y
					continue
				var h: int = absi(hash(Vector3i(roundi(u * 10.0), roundi(front * 10.0), 7)))
				var id: String = _pick(mix, total, float(h % 10000) / 10000.0)
				var is_park: bool = id == "park"
				var def: Dictionary = {} if is_park else town[id]
				var bsize: Vector2 = Vector2(park_w, ld) if is_park else OfficeDressing._v2(def["size"])
				var gap: float = 0.0 if is_park else lerpf(float(gaps[0]), float(gaps[1]), float((h / 10000) % 100) / 100.0)
				var u0: float = u
				var u1: float = u + bsize.x + gap
				# Sığmıyorsa engele kadarki artık şerit ağaçlık olur, engelin ötesinden devam.
				var stop: Vector2 = _next_block(blocks, u0)
				if u1 > stop.x:
					TownParks.pocket(out, at, c, u0, stop.x, front, face, ld)
					u = stop.y
					continue
				var lot: Rect2 = _rect(at.call(u0, front), at.call(u1, v_far))
				if is_park:
					TownParks.park(out, at, c, u0, u1, front, face, ld, t, f, h)
					out["parks"].append(lot)
					u = u1
					continue
				var bu: float = (u0 + u1) * 0.5
				var bv: float = front - face * (setback + bsize.y * 0.5)
				out["lots"].append({"id": id, "center": at.call(bu, bv), "size": bsize, "yaw": yaw, "lot": lot,
					"rect": _rect(at.call(bu - bsize.x * 0.5, bv - bsize.y * 0.5), at.call(bu + bsize.x * 0.5, bv + bsize.y * 0.5))})
				var house: bool = bool(def.get("house", false))
				TownParks.yard(out, at, c, bu, bsize, front, face, setback, f, house, h)
				var near: float = maxf(absf(bu) - half_len, 0.0) + maxf(absf(bv) - depth, 0.0)
				if house and near < float(c["fence_reach"]):
					_fence(out, at, c, u0, u1, bu, front - face * float(c["fence_inset"]), yaw)
					# Arka bahçe çiti: sırt sırta iki sıranın ortak sınırına yalnız bir sıra koyar (+v'ye bakan ve ofisin
					# arkasındaki sıra), çitler üst üste binmesin.
					if face > 0.0 or behind:
						_fence(out, at, c, u0, u1, INF, v_far + face * float(c["fence_inset"]), yaw)
				if (h / 1000000) % int(c["tree_every"]) == 0:
					var tu: float = u0 + float(c["yard_tree_inset"]) if h % 2 == 0 else u1 - float(c["yard_tree_inset"])
					out["trees"].append(at.call(tu, front - face * float(c["yard_tree_depth"])))
				# Arka bahçe: binanın arkasında yer varsa bir ağaç daha (arka sıradan bakınca da bahçe dolu görünsün).
				var back_room: float = ld - setback - bsize.y
				if back_room >= float(c["back_tree_room"]):
					var bd: float = v_far + face * back_room * 0.5
					out["trees"].append(at.call(bu - bsize.x * 0.28, bd))
					out["trees"].append(at.call(bu + bsize.x * 0.28, bd))
					out["props"].append({"group": "street", "id": "bush", "center": at.call(bu, bd), "yaw": float(h % 360)})
				# Geniş yan boşlukta çalı (binaya değmesin diye ağaç değil).
				if gap >= float(c["side_bush_gap"]):
					for sx: float in [u0 + gap * 0.25, u1 - gap * 0.25]:
						out["props"].append({"group": "street", "id": "bush", "center": at.call(sx, bv), "yaw": float((h / 7) % 360)})
				if (h / 100) % int(c["car_every"]) == 0:
					var cars: Array = c["cars"]
					out["cars"].append({"id": str(cars[h % cars.size()]), "center": at.call(bu, front + face * (sw + float(c["car_offset"]))),
						"yaw": rad_to_deg(atan2(t.x, t.y)) + (90.0 if h % 3 == 0 else -90.0)})
				u = u1
	# Ana yolun iki kaldırımı boyunca ağaç ve lamba (binanın önündeki kısmı OfficeDressing._street dizer).
	var step: float = float(c["street_tree_step"])
	var keep: float = half_len + float(c["street_keep"])
	for sv: float in [sw - 0.6, band - sw + 0.6]:
		var su: float = -r + step * 0.5
		var k: int = 0
		while su < r:
			if _cross_hit(cross_u, su - 1.5, su + 1.5, band) == -INF and (sv > sw or absf(su) > keep):
				if k % 3 == 1:
					var face_n: Vector2 = n if sv < sw else -n
					out["lamps"].append({"center": at.call(su, sv), "yaw": rad_to_deg(atan2(face_n.x, face_n.y))})
				else:
					out["trees"].append(at.call(su, sv))
				k += 1
			su += step
	return out


## Ağırlıklı seçim (x ∈ [0, 1)).
static func _pick(mix: Dictionary, total: float, x: float) -> String:
	var left: float = x * total
	for id: String in mix:
		left -= float(mix[id])
		if left <= 0.0:
			return id
	return str(mix.keys()[-1])


## Evin önünde, kaldırım tarafında çit sırası; kapının önünde yol boşluğu.
static func _fence(out: Dictionary, at: Callable, c: Dictionary, u0: float, u1: float, bu: float, fv: float, yaw: float) -> void:
	var fs: float = float(c["fence_step"])
	var fu: float = u0 + fs * 0.5
	while fu + fs * 0.5 <= u1 + 0.01:
		if absf(fu - bu) > float(c["path_gap"]):
			out["fences"].append({"center": at.call(fu, fv), "yaw": yaw})
		fu += fs


## u'dan sonraki ilk engel (başı, sonu); yoksa (INF, INF).
static func _next_block(blocks: Array[Vector2], u: float) -> Vector2:
	var best: Vector2 = Vector2(INF, INF)
	for b: Vector2 in blocks:
		if b.y > u + 0.01 and b.x < best.x:
			best = b
	return best


## u0–u1 aralığı bir ara sokağın bandına değiyorsa o sokağın ortası; değmiyorsa −INF.
static func _cross_hit(cross_u: Array[float], u0: float, u1: float, band: float) -> float:
	for cu: float in cross_u:
		if u1 > cu - band * 0.5 and u0 < cu + band * 0.5:
			return cu
	return -INF


static func _rect(p: Vector2, q: Vector2) -> Rect2:
	return Rect2(Vector2(minf(p.x, q.x), minf(p.y, q.y)), (p - q).abs())


## Mahalleyi sahneye kurar. Dönüş: bahçe ağaçlarının girmemesi gereken alanlar (yollar ve komşu parseller).
static func build(parent: Node3D, layout: OfficeLayout, level: int) -> Array[Rect2]:
	var p: Dictionary = plan(layout, level)
	var sl: Dictionary = DataDB.data.models["street_layout"]
	var c: Dictionary = _n()
	var town: Dictionary = DataDB.data.models["town"]
	var street: Dictionary = DataDB.data.models["street"]
	var sw: float = float(sl["sidewalk_width"])
	var rw: float = float(sl["road_width"])
	var band: float = _band(sl)
	var blocked: Array[Rect2] = []
	var dashes: Array[Transform3D] = []
	var zebra: Array[Transform3D] = []
	var dash: Vector2 = OfficeDressing._v2(c["lane_dash"])
	var road_color: Color = OfficeDressing.color_of(sl["road_color"])
	var walk_color: Color = OfficeDressing.color_of(sl["sidewalk_color"])
	for road: Dictionary in p["roads"]:
		var mid: Vector2 = road["mid"]
		var along: Vector2 = road["along"]
		var across: Vector2 = Vector2(along.y, along.x)
		var length: float = float(road["length"])
		var cuts: Array = road["cuts"]
		var yaw: float = atan2(along.x, along.y)
		OfficeOutdoor.strip(parent, mid, along, length, rw, 0.01, road_color, "road")
		# Kaldırım kesişen yolun şeridinde kesilir (yaya geçidi orada).
		var x0: float = -length * 0.5
		for cut: float in _sorted(cuts) + [length * 0.5 + rw]:
			var x1: float = minf(cut - rw * 0.5, length * 0.5)
			if x1 > x0 + 0.05:
				for s: float in [-1.0, 1.0]:
					OfficeOutdoor.strip(parent, mid + along * (x0 + x1) * 0.5 + across * s * (rw + sw) * 0.5, along, x1 - x0, sw,
						0.03, walk_color, "sidewalk")
			x0 = cut + rw * 0.5
		var x: float = -length * 0.5
		while x < length * 0.5:
			if _far_from(cuts, x, band * 0.5 + 0.3):
				var pos: Vector2 = mid + along * x
				dashes.append(Transform3D(Basis(Vector3.UP, yaw), Vector3(pos.x, 0.012, pos.y)))
			x += dash.x + dash.y
		for cut: float in cuts:
			# Yaya geçidi: kesişmenin iki yanında, bu yolun şeridi boyunca uzanan beyaz çubuklar.
			for s: float in [-1.0, 1.0]:
				var zc: Vector2 = mid + along * (cut + s * (band * 0.5 + float(c["zebra_offset"])))
				var k: float = -rw * 0.5 + 0.4
				while k < rw * 0.5 - 0.2:
					var zp: Vector2 = zc + across * k
					zebra.append(Transform3D(Basis(Vector3.UP, yaw), Vector3(zp.x, 0.013, zp.y)))
					k += float(c["zebra_step"])
		blocked.append(_rect(mid - along * length * 0.5 - across * band * 0.5, mid + along * length * 0.5 + across * band * 0.5))
	var lane: Color = OfficeDressing.color_of(c["lane_color"])
	_multi_box(parent, dashes, Vector3(0.14, 0.01, dash.x), lane)
	_multi_box(parent, zebra, Vector3(float(c["zebra_width"]), 0.01, float(c["zebra_length"])), lane)
	# Binalar, arabalar, ağaçlar, çalılar, çitler, lambalar: aynı model tek çizimle (ModelBatch).
	var batch: ModelBatch = ModelBatch.new()
	for lot: Dictionary in p["lots"]:
		var def: Dictionary = town[lot["id"]]
		batch.add(str(def["model"]), lot["center"], lot["size"], float(def["height"]), OfficeDressing.color_of(def["color"]),
			float(lot["yaw"]))
		blocked.append(lot["lot"])
	for path: Dictionary in p["paths"]:
		OfficeOutdoor.strip(parent, path["center"], path["along"], float(path["length"]), float(path["width"]), 0.02,
			walk_color, "sidewalk")
	for prop: Dictionary in p["props"]:
		batch.add_def(DataDB.data.models[prop["group"]][prop["id"]], prop["center"], float(prop["yaw"]))
	for park: Rect2 in p["parks"]:
		blocked.append(park)
	for car: Dictionary in p["cars"]:
		batch.add_def(town[car["id"]], car["center"], float(car["yaw"]))
	for pos: Vector2 in p["trees"]:
		var h: int = absi(hash(Vector2i(roundi(pos.x * 10.0), roundi(pos.y * 10.0))))
		batch.add_def(street["tree"], pos, float(h % 360), 0.85 + float(h % 40) / 100.0)
	for f: Dictionary in p["lamps"]:
		batch.add_def(street["lamp"], f["center"], float(f["yaw"]))
	for f: Dictionary in p["fences"]:
		batch.add_def(street["fence"], f["center"], float(f["yaw"]))
	batch.flush(parent)
	return blocked


static func _sorted(a: Array) -> Array:
	var b: Array = a.duplicate()
	b.sort()
	return b


static func _far_from(cuts: Array, x: float, dist: float) -> bool:
	for cut: float in cuts:
		if absf(x - cut) < dist:
			return false
	return true


## Çok sayıda aynı kutu (şerit çizgileri, yaya geçidi) tek çizimle.
static func _multi_box(parent: Node3D, xforms: Array[Transform3D], size: Vector3, color: Color) -> void:
	if xforms.is_empty():
		return
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	mesh.material = mat
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i: int in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var inst: MultiMeshInstance3D = MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(inst)
