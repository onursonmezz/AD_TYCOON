class_name TownParks
extends RefCounted
## Mahallenin dolgu parçaları (K-161, OfficeTown'dan ayrıldı): park parselleri, parsellere sığmayan artık
## şeritlerde küçük ağaçlıklar ve binaların önündeki bahçe süsleri (yürüme yolu, çalı). Yalnızca plana kayıt ekler;
## sahneyi OfficeTown.build kurar. Ayarlar data/models.json "neighborhood" → "park", "pocket", "yard".
##
## Parsel içi koordinat: u yol boyunca (u0–u1), d yoldan içeri (0 = kaldırım kenarı, ld = parselin arkası).
## at(u, v) dünyaya çevirir; v = front − face × d.

## Park parseli: ortadan geçen artı biçimli yollar, ortada çeşme, yolların yanında banklar ve lambalar, köşelerde
## ağaç, önde çalılar, bir çeyrekte oyun alanı.
static func park(out: Dictionary, at: Callable, c: Dictionary, u0: float, u1: float, front: float, face: float,
		ld: float, along: Vector2, toward_road: Vector2, h: int) -> void:
	var p: Dictionary = c["park"]
	var w: float = u1 - u0
	var uc: float = (u0 + u1) * 0.5
	var dc: float = ld * 0.5
	var pw: float = float(p["path_width"])
	var pos := func(u: float, d: float) -> Vector2: return at.call(u, front - face * d)
	var road_yaw: float = rad_to_deg(atan2(toward_road.x, toward_road.y))
	out["paths"].append({"center": pos.call(uc, dc), "along": along, "length": w - 1.0, "width": pw})
	var inward: Vector2 = -toward_road
	out["paths"].append({"center": pos.call(uc, ld * 0.5), "along": inward.abs(), "length": ld - 0.5, "width": pw})
	out["props"].append({"group": "town", "id": "fountain", "center": pos.call(uc, dc), "yaw": 0.0})
	var bench_off: float = float(p["bench_offset"])
	for s: float in [-1.0, 1.0]:
		# Banklar çeşmeye bakar (yatay yolun iki yanında).
		var bp: Vector2 = pos.call(uc + s * bench_off, dc + pw * 0.5 + 0.7)
		var look: Vector2 = (pos.call(uc + s * bench_off, dc) as Vector2) - bp
		out["props"].append({"group": "street", "id": "bench", "center": bp, "yaw": rad_to_deg(atan2(look.x, look.y))})
		out["lamps"].append({"center": pos.call(uc + pw * 0.5 + 0.5, dc + s * float(p["lamp_offset"])), "yaw": road_yaw})
	var inset: float = float(p["tree_inset"])
	# Oyun alanı: yatay yolun arkasındaki çeyreklerden birinde, çiçek tarhlarının ötesinde.
	var play_size: Vector2 = OfficeDressing._v2(DataDB.data.models["town"]["playground"]["size"])
	var side: float = 1.0 if h % 2 == 0 else -1.0
	var play: Vector2 = Vector2(uc + side * minf(w * 0.27, w * 0.5 - play_size.x * 0.5 - inset),
		dc + pw * 0.5 + float(p["play_gap"]) + play_size.y * 0.5)
	# Kenar ağaç sırası (yolların girişinde boşluk) ve önde çalılar.
	var step: float = float(p["edge_step"])
	var eu: float = u0 + inset
	while eu <= u1 - inset + 0.01:
		if absf(eu - uc) > pw + 1.0:
			if absf(eu - play.x) > play_size.x * 0.5 + 1.0:
				out["trees"].append(pos.call(eu, ld - inset))
			out["props"].append({"group": "street", "id": "bush", "center": pos.call(eu, 0.9), "yaw": float((h + roundi(eu)) % 360)})
		eu += step
	var ed: float = inset + step
	while ed < ld - inset - 0.5:
		if absf(ed - dc) > pw + 1.0:
			out["trees"].append(pos.call(u0 + inset, ed))
			out["trees"].append(pos.call(u1 - inset, ed))
		ed += step
	# Çeşmenin çevresi: çapraz köşelerde çiçek tarhı (çeşmeye teğet) ve çalı; yolların ağzı açık.
	var ring: float = float(p["ring_radius"])
	var along_yaw: float = rad_to_deg(atan2(along.x, along.y))
	for k: int in 4:
		var ang: float = TAU * (float(k) + 0.5) / 4.0
		var fp: Vector2 = pos.call(uc + cos(ang) * ring, dc + sin(ang) * ring)
		var to_c: Vector2 = (pos.call(uc, dc) as Vector2) - fp
		out["props"].append({"group": "town", "id": "flower_bed", "center": fp, "yaw": rad_to_deg(atan2(to_c.x, to_c.y))})
		out["props"].append({"group": "street", "id": "bush", "center": pos.call(uc + cos(ang) * (ring + 1.6),
			dc + sin(ang) * (ring + 1.6)), "yaw": float(k * 90)})
	# Yatay yolun iki yanında, çeşmeden uzakça çiçek tarhları.
	for su: float in [-1.0, 1.0]:
		for sd: float in [-1.0, 1.0]:
			out["props"].append({"group": "town", "id": "flower_bed", "yaw": along_yaw + 90.0,
				"center": pos.call(uc + su * (ring + float(p["bed_offset"])), dc + sd * (pw * 0.5 + 0.6))})
	# Çeyreklerde dağınık ağaçlar: yollardan, çeşmeden ve oyun alanından uzak.
	var grid: float = float(p["scatter_step"])
	var gu: float = u0 + inset + grid
	while gu < u1 - inset - grid * 0.5:
		var gd: float = inset + grid * 0.8
		while gd < ld - inset - grid * 0.5:
			var gh: int = absi(hash(Vector3i(roundi(gu * 10.0), roundi(gd * 10.0), h)))
			var g: Vector2 = Vector2(gu, gd) + Vector2(float(gh % 100) / 100.0 - 0.5, float((gh / 100) % 100) / 100.0 - 0.5) * grid * 0.5
			var off_paths: bool = absf(g.x - uc) > pw * 0.5 + 1.6 and absf(g.y - dc) > pw * 0.5 + 1.6
			var near_beds: bool = absf(g.x - uc) < ring + float(p["bed_offset"]) + 1.6 and absf(g.y - dc) < pw * 0.5 + 2.2
			var off_fountain: bool = g.distance_to(Vector2(uc, dc)) > ring + 2.5 and not near_beds
			var off_play: bool = absf(g.x - play.x) > 4.2 or absf(g.y - play.y) > 3.4
			if off_paths and off_fountain and off_play:
				if gh % 4 == 0:
					out["props"].append({"group": "street", "id": "bush", "center": pos.call(g.x, g.y), "yaw": float(gh % 360)})
				else:
					out["trees"].append(pos.call(g.x, g.y))
			gd += grid
		gu += grid
	out["props"].append({"group": "town", "id": "playground", "center": pos.call(play.x, play.y), "yaw": road_yaw})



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


## Binanın önü: kaldırımdan kapıya yürüme yolu, evlerde kapının iki yanında çalı.
static func yard(out: Dictionary, at: Callable, c: Dictionary, bu: float, bsize: Vector2, front: float, face: float,
		setback: float, toward_road: Vector2, house: bool, h: int) -> void:
	var y: Dictionary = c["yard"]
	var pw: float = float(y["house_path"] if house else y["path"])
	out["paths"].append({"center": at.call(bu, front - face * setback * 0.5), "along": toward_road.abs(), "length": setback,
		"width": pw})
	if house:
		# Kapının bir yanında çalı, öbür yanında pencerenin altında çiçek tarhı.
		var s: float = 1.0 if h % 2 == 0 else -1.0
		out["props"].append({"group": "street", "id": "bush", "center": at.call(bu + s * (bsize.x * 0.5 - 0.7),
			front - face * (setback - 0.7)), "yaw": float(h % 360)})
		var yaw: float = rad_to_deg(atan2(toward_road.x, toward_road.y))
		out["props"].append({"group": "town", "id": "flower_bed", "center": at.call(bu - s * bsize.x * 0.27,
			front - face * (setback - 0.6)), "yaw": yaw})
