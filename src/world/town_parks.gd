class_name TownParks
extends RefCounted
## Mahallenin dolgu parçaları (K-161/K-162, OfficeTown'dan ayrıldı): park parselleri, parsellere sığmayan artık
## şeritlerde küçük ağaçlıklar ve binaların önündeki bahçe süsleri (yürüme yolu, çalı). Yalnızca plana kayıt ekler;
## sahneyi OfficeTown.build kurar. Ayarlar data/models.json "neighborhood" → "park", "pocket", "yard".
##
## Parsel içi koordinat: u yol boyunca (u0–u1), d yoldan içeri (0 = kaldırım kenarı, ld = parselin arkası).
## at(u, v) dünyaya çevirir; v = front − face × d.

## Park parseli (K-162): yoldan giren taş yol, parkın içinde kapalı yürüyüş halkası, ortada çeşmeli taş meydan,
## meydanı halkaya bağlayan iki yan yol (hiçbir yol çimende bitmez); meydanda çiçek tarhları ve çeşmeye bakan banklar,
## arka çeyreklerden birinde oyun alanı, kenarlarda ağaç, önde çalı, halkanın içinde dağınık ağaç.
static func park(out: Dictionary, at: Callable, c: Dictionary, u0: float, u1: float, front: float, face: float,
		ld: float, along: Vector2, toward_road: Vector2, h: int) -> void:
	var p: Dictionary = c["park"]
	var w: float = u1 - u0
	var uc: float = (u0 + u1) * 0.5
	var dc: float = ld * 0.5
	var pw: float = float(p["path_width"])
	var li: float = float(p["loop_inset"])
	var plaza: float = float(p["plaza"])
	var pos := func(u: float, d: float) -> Vector2: return at.call(u, front - face * d)
	var inward: Vector2 = (-toward_road).abs()
	var road_yaw: float = rad_to_deg(atan2(toward_road.x, toward_road.y))
	var path := func(u: float, d: float, dir: Vector2, length: float, width: float) -> void:
		out["paths"].append({"center": pos.call(u, d), "along": dir, "length": length, "width": width})
	# Halka (dört kenar), girişten halkaya ve halkadan meydana yol, meydan, iki yan yol.
	path.call(uc, li, along, w - li * 2.0 + pw, pw)
	path.call(uc, ld - li, along, w - li * 2.0 + pw, pw)
	path.call(u0 + li, dc, inward, ld - li * 2.0 + pw, pw)
	path.call(u1 - li, dc, inward, ld - li * 2.0 + pw, pw)
	path.call(uc, li * 0.5, inward, li, pw)
	var plaza_front: float = dc - plaza * 0.5
	path.call(uc, (li + plaza_front) * 0.5, inward, plaza_front - li, pw)
	path.call(uc, dc, along, plaza, plaza)
	for s: float in [-1.0, 1.0]:
		var a: float = uc + s * plaza * 0.5
		var b: float = u0 + li if s < 0.0 else u1 - li
		path.call((a + b) * 0.5, dc, along, absf(b - a), pw)
	out["props"].append({"group": "town", "id": "fountain", "center": pos.call(uc, dc), "yaw": 0.0})
	var ring: float = float(p["ring_radius"])
	for k: int in 4:
		var ang: float = TAU * (float(k) + 0.5) / 4.0
		var fp: Vector2 = pos.call(uc + cos(ang) * ring, dc + sin(ang) * ring)
		var to_c: Vector2 = (pos.call(uc, dc) as Vector2) - fp
		out["props"].append({"group": "town", "id": "flower_bed" if k % 2 == 0 else "flower_bed_b", "center": fp,
			"yaw": rad_to_deg(atan2(to_c.x, to_c.y))})
	# Banklar: meydanın arka kenarında çeşmeye bakar; halkanın ön kenarında parka bakar.
	for s: float in [-1.0, 1.0]:
		var bp: Vector2 = pos.call(uc + s * float(p["bench_offset"]), dc + plaza * 0.5 - 0.6)
		var look: Vector2 = (pos.call(uc, dc) as Vector2) - bp
		var bench: Dictionary = {"group": "street", "id": "bench", "center": bp, "yaw": rad_to_deg(atan2(look.x, look.y))}
		out["props"].append(bench)
		out["benches"].append(bench)
		out["lamps"].append({"center": pos.call(uc + s * (pw * 0.5 + 0.5), li + 1.2), "yaw": road_yaw})
	# Oyun alanı: arka çeyreklerden birinde, meydanın ve yolların dışında.
	var play_size: Vector2 = OfficeDressing._v2(DataDB.data.models["town"]["playground"]["size"])
	var side: float = 1.0 if h % 2 == 0 else -1.0
	var inner_u: float = w * 0.5 - li - pw * 0.5
	var play: Vector2 = Vector2(uc + side * minf(w * 0.25, inner_u - play_size.x * 0.5 - 0.3),
		dc + pw * 0.5 + 0.4 + play_size.y * 0.5)
	out["props"].append({"group": "town", "id": "playground", "center": pos.call(play.x, play.y), "yaw": road_yaw})
	# K-163: öbür arka çeyrekte tahterevalli; geniş parkta ön çeyrekte küçük göl; halkanın ön köşelerinde bank ve çöp kutusu.
	var town: Dictionary = DataDB.data.models["town"]
	var saw_size: Vector2 = OfficeDressing._v2(town["seesaw"]["size"])
	var saw: Vector2 = Vector2(uc - side * (plaza * 0.5 + 1.0 + saw_size.x * 0.5), dc + pw * 0.5 + 0.6 + saw_size.y * 0.5)
	out["props"].append({"group": "town", "id": "seesaw", "center": pos.call(saw.x, saw.y), "yaw": road_yaw})
	var pond_r: float = float(town["pond"]["size"][0]) * 0.5
	var pond: Vector2 = Vector2(INF, INF)
	if w >= float(p["pond_min_width"]):
		pond = Vector2(uc + side * (pw * 0.5 + 1.0 + pond_r), (li + dc) * 0.5)
		out["props"].append({"group": "town", "id": "pond", "center": pos.call(pond.x, pond.y), "yaw": 0.0})
	for s2: float in [-1.0, 1.0]:
		var bu: float = uc + s2 * (inner_u - 1.2)
		var bp2: Vector2 = pos.call(bu, li + pw * 0.5 + 0.55)
		var look2: Vector2 = (pos.call(bu, dc) as Vector2) - bp2
		var bench2: Dictionary = {"group": "street", "id": "bench", "center": bp2, "yaw": rad_to_deg(atan2(look2.x, look2.y))}
		out["props"].append(bench2)
		out["benches"].append(bench2)
		out["props"].append({"group": "town", "id": "trash_bin", "center": pos.call(bu - s2 * 1.2, li + pw * 0.5 + 0.4),
			"yaw": bench2["yaw"]})
	# Kenarlar: önde alçak çalı (park yoldan görünsün), arkada ve yanlarda ağaç.
	var edge: float = float(p["edge_inset"])
	var step: float = float(p["edge_step"])
	var eu: float = u0 + edge
	while eu <= u1 - edge + 0.01:
		if absf(eu - uc) > pw:
			out["props"].append({"group": "street", "id": "bush", "center": pos.call(eu, edge), "yaw": float((h + roundi(eu)) % 360)})
		out["trees"].append(pos.call(eu, ld - edge))
		eu += step
	var ed: float = edge + step
	while ed < ld - edge - step * 0.5:
		out["trees"].append(pos.call(u0 + edge, ed))
		out["trees"].append(pos.call(u1 - edge, ed))
		ed += step
	# Halkanın içi: dağınık ağaç ve çalı (yollardan, meydandan, oyun alanından uzak).
	var grid: float = float(p["scatter_step"])
	var lo: Vector2 = Vector2(u0 + li + pw * 0.5 + 1.0, li + pw * 0.5 + 1.0)
	var hi: Vector2 = Vector2(u1 - li - pw * 0.5 - 1.0, ld - li - pw * 0.5 - 1.0)
	var gu: float = lo.x
	while gu <= hi.x:
		var gd: float = lo.y
		while gd <= hi.y:
			var gh: int = absi(hash(Vector3i(roundi(gu * 10.0), roundi(gd * 10.0), h)))
			var g: Vector2 = Vector2(gu, gd) + Vector2(float(gh % 100) / 100.0 - 0.5, float((gh / 100) % 100) / 100.0 - 0.5) * grid * 0.4
			var clear: bool = absf(g.y - dc) > pw * 0.5 + 1.2 and not (absf(g.x - uc) < pw * 0.5 + 1.2 and g.y < dc) \
				and (absf(g.x - uc) > plaza * 0.5 + 1.2 or absf(g.y - dc) > plaza * 0.5 + 1.2) \
				and (absf(g.x - play.x) > play_size.x * 0.5 + 1.2 or absf(g.y - play.y) > play_size.y * 0.5 + 1.2) 				and (absf(g.x - saw.x) > saw_size.x * 0.5 + 1.2 or absf(g.y - saw.y) > saw_size.y * 0.5 + 1.2) 				and g.distance_to(pond) > pond_r + 1.2 and absf(g.y - (li + pw * 0.5 + 0.55)) > 1.5
			if clear:
				if gh % 4 == 0:
					out["props"].append({"group": "street", "id": "bush", "center": pos.call(g.x, g.y), "yaw": float(gh % 360)})
				else:
					out["trees"].append(pos.call(g.x, g.y))
			gd += grid
		gu += grid


## Parsele sığmayan artık şerit (ara sokağın ya da ofis parselinin önünde): seyrek ağaç ve çalı.
static func pocket(out: Dictionary, at: Callable, c: Dictionary, u0: float, u1: float, front: float, face: float, ld: float) -> void:
	var p: Dictionary = c["pocket"]
	if u1 - u0 < float(p["min_width"]):
		return
	var step: float = float(p["step"])
	var u: float = u0 + minf(step, u1 - u0) * 0.5
	while u < u1:
		var d: float = step * 0.5
		while d < ld - 0.5:
			var h: int = absi(hash(Vector3i(roundi(u * 10.0), roundi(d * 10.0), roundi(front * 10.0))))
			var j: Vector2 = Vector2(float(h % 100) / 100.0 - 0.5, float((h / 100) % 100) / 100.0 - 0.5) * float(p["jitter"])
			var pu: float = clampf(u + j.x, u0 + 0.8, u1 - 0.8)
			var at_p: Vector2 = at.call(pu, front - face * (d + j.y))
			if h % 3 == 0:
				out["props"].append({"group": "street", "id": "bush", "center": at_p, "yaw": float(h % 360)})
			else:
				out["trees"].append(at_p)
			d += step
		u += step


## Binanın önü: kaldırımdan kapıya yürüme yolu. Evlerde kapının bir yanında çiçek tarhı; öbür yanında ya araba yolu ve
## park etmiş araba (her drive_every evde bir) ya da çalı. Dönüş: araba yolunun u'su (çit orada açılır), yoksa INF.
## no_drive: önünde otobüs durağı olan evde araba yolu yok.
static func yard(out: Dictionary, at: Callable, c: Dictionary, bu: float, bsize: Vector2, front: float, face: float,
		setback: float, toward_road: Vector2, house: bool, h: int, no_drive: bool = false) -> float:
	var y: Dictionary = c["yard"]
	var pw: float = float(y["house_path"] if house else y["path"])
	out["paths"].append({"center": at.call(bu, front - face * setback * 0.5), "along": toward_road.abs(), "length": setback,
		"width": pw})
	if not house:
		return INF
	var s: float = 1.0 if h % 2 == 0 else -1.0
	var yaw: float = rad_to_deg(atan2(toward_road.x, toward_road.y))
	out["props"].append({"group": "town", "id": "flower_bed" if h % 2 == 0 else "flower_bed_b", "center": at.call(bu - s * bsize.x * 0.27,
		front - face * (setback - 0.6)), "yaw": yaw})
	if no_drive or (h / 13) % int(y["drive_every"]) != 0:
		out["props"].append({"group": "street", "id": "bush", "center": at.call(bu + s * (bsize.x * 0.5 - 0.7),
			front - face * (setback - 0.7)), "yaw": float(h % 360)})
		return INF
	var du: float = bu + s * (bsize.x * 0.5 - float(y["drive_inset"]))
	out["drives"].append({"center": at.call(du, front - face * setback * 0.5), "along": toward_road.abs(), "length": setback,
		"width": float(y["drive_width"])})
	var cars: Array = c["parked_cars"]  # araba yoluna sığanlar (minibüs değil)
	# Araba modelinin önü yerel +X: burnu yola (ya da eve) bakar.
	var nose: Vector2 = toward_road if h % 3 != 0 else -toward_road
	out["cars"].append({"id": str(cars[(h / 7) % cars.size()]), "center": at.call(du, front - face * setback * 0.5),
		"yaw": rad_to_deg(atan2(-nose.y, nose.x))})
	return du
