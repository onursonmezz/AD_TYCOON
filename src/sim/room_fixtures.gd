class_name RoomFixtures
extends RefCounted
## K-168: kat planından gelen hazır oda eşyaları. data/office_layouts.json'da bir odanın "desks" ve "items" alanları
## masaları ve sabit eşyaları plandaki yerlerine koyar (koordinatlar bina köşesinden metre, x ve z).
## desks: [x, z, turn] | [x, z, turn, "founder"] | {"row": [x0, z, adet, adım, turn]} | {"pairs": [x0, z, adet, adım]}
##   turn: masanın dönüşü (derece); 0 = oturan güneyde (kuzeye bakar), 180 = kuzeyde, 90 = doğuda.
##   pairs: karşılıklı ada; kuzey sırası z'de (turn 180), güney sırası z + masa derinliğinde (turn 0).
## items: { "kind", "rect": [x, z, en, derinlik], "turn", "seats", "seat_sides", "spots" }
##   kind data/models.json "props" anahtarı; rect eşyanın kapladığı alan (dönmüş hâli). turn ön yüzün baktığı yön.
##   table: seats kişilik sandalye (uzun kenarlara), oturma noktaları odanın türüne ("spots" ile başka türe) yazılır.
##   sofa / bench / counter / foosball: önünde (foosball iki yanında) bekleme noktaları; sofa/bench "spot_gap": önündeki
##   boşluk (önünde sehpa varsa kısa). spots "" ise nokta üretilmez.
##   wall: true (models.json) eşyalar duvarda asılı: yürüme ızgarasını kapatmaz.
## Yalnızca konum hesabı; Node kullanmaz.

const SPOT_GAP: float = 0.5
const SEAT_GAP: float = 0.45
const SOFA_SEAT: float = 0.8


## Odayı döşer: masalar layout.desks'e, eşyalar layout.props'a, noktalar layout.spots'a. skip(rect) true ise o eşya
## konmaz (oyuncunun üstüne oda çizdiği yer).
static func apply(l: OfficeLayout, room: Dictionary, rec: Dictionary, prop_defs: Dictionary, skip: Callable) -> void:
	var type: String = str(room["type"])
	# K-169: kampüsün üst katındaki ikinci oda ("founder": false) kurucunun değil.
	for d: Dictionary in desks_of(rec.get("desks", []), type == "manager" and bool(rec.get("founder", true))):
		var fp: Vector2 = OfficeLayout.DESK_SIZE if int(d["turn"]) % 180 == 0 else Vector2(OfficeLayout.DESK_SIZE.y, OfficeLayout.DESK_SIZE.x)
		var r: Rect2 = Rect2((d["pos"] as Vector2) - fp * 0.5, fp)
		if skip.call(r):
			continue
		l.desks.append(d)
		l.props.append({"kind": "desk", "rect": r, "flip": d["flip"], "turn": d["turn"], "founder": d["founder"]})
	for item: Dictionary in rec.get("items", []):
		var r: Rect2 = OfficeLayout._rect(item["rect"])
		if skip.call(r):
			continue
		var kind: String = str(item["kind"])
		var def: Dictionary = prop_defs.get(kind, {})
		var turn: float = float(item.get("turn", 0.0))
		var prop: Dictionary = {"kind": kind, "rect": r, "turn": turn, "fixture": true,
			"flat": bool(def.get("wall", false)) or bool(def.get("flat", false)), "y": float(item.get("y", 0.0))}
		var key: String = str(item.get("spots", type))
		var list: Array[Vector2] = []
		match kind:
			"table":
				prop["seats"] = _table_seats(r, int(item.get("seats", 4)), str(item.get("seat_sides", "ns")))
				if type == "meeting":  # K-175: toplantı masasının altında kilim
					l.props.append({"kind": "rug_rect", "rect": r.grow(0.9), "turn": 0.0,
						"flat": true, "fixture": true})
				for s: Dictionary in prop["seats"]:
					list.append(s["pos"])
			"sofa", "bench":
				list = _front(r, turn, SOFA_SEAT, float(item.get("spot_gap", SPOT_GAP)))
			"counter", "reception":
				list = _front(r, turn, 1.0, SPOT_GAP + 0.1)
			"foosball":
				list = _front(r, turn, 0.7, SPOT_GAP)
				list.append_array(_front(r, turn + 180.0, 0.7, SPOT_GAP))
		l.props.append(prop)
		if not key.is_empty() and not list.is_empty():
			(l.spots.get_or_add(key, []) as Array).append_array(list)


## Masa listesini açar. manager: odadaki ilk masa kurucunun.
static func desks_of(entries: Array, manager: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Variant in entries:
		if e is Array:
			var a: Array = e
			out.append(desk(Vector2(float(a[0]), float(a[1])), float(a[2]), a.size() > 3 and str(a[3]) == "founder"))
		elif (e as Dictionary).has("row"):
			var r: Array = e["row"]
			for i: int in int(r[2]):
				out.append(desk(Vector2(float(r[0]) + i * float(r[3]), float(r[1])), float(r[4]), false))
		elif (e as Dictionary).has("pairs"):
			var p: Array = e["pairs"]
			for i: int in int(p[2]):
				var x: float = float(p[0]) + i * float(p[3])
				out.append(desk(Vector2(x, float(p[1])), 180.0, false))
				out.append(desk(Vector2(x, float(p[1]) + OfficeLayout.DESK_SIZE.y), 0.0, false))
	if manager and not out.is_empty():
		out[0]["founder"] = true
	return out


static func desk(pos: Vector2, turn: float, founder: bool) -> Dictionary:
	var to_seat: Vector2 = turned(Vector2(0, 1), turn)
	return {"pos": pos, "seat": pos + to_seat * OfficeLayout.SEAT_OFFSET, "face": -to_seat, "flip": is_equal_approx(turn, 180.0),
		"turn": turn, "founder": founder}


## OfficeLights.turned ile aynı: (0, 1) yönünü turn derece çevirir (0 → güney, 90 → doğu, 180 → kuzey).
static func turned(v: Vector2, degrees: float) -> Vector2:
	var t: float = deg_to_rad(degrees)
	return Vector2(v.x * cos(t) + v.y * sin(t), -v.x * sin(t) + v.y * cos(t)).snappedf(0.0001)


## Eşyanın ön yüzü önünde, aralarında step kadar boşlukla bekleme noktaları.
static func _front(r: Rect2, turn: float, step: float, gap: float) -> Array[Vector2]:
	var n: Vector2 = turned(Vector2(0, 1), turn)
	var along: Vector2 = Vector2(absf(n.y), absf(n.x))
	var length: float = absf(r.size.dot(along))
	var depth: float = absf(r.size.dot(n.abs()))
	var count: int = maxi(1, floori(length / step))
	var out: Array[Vector2] = []
	for i: int in count:
		var t: float = (i + 0.5) * length / count - length * 0.5
		out.append(r.get_center() + n * (depth * 0.5 + gap) + along * t)
	return out


## Masanın uzun kenarlarına eşit aralıklı sandalyeler: { "pos", "face" } (face: oturanın baktığı yön, masaya).
static func _table_seats(r: Rect2, seats: int, sides: String) -> Array[Dictionary]:
	var wide: bool = r.size.x >= r.size.y
	var out: Array[Dictionary] = []
	var dirs: Array[Vector2] = []
	if sides.contains("n"):
		dirs.append(Vector2(0, -1) if wide else Vector2(-1, 0))
	if sides.contains("s"):
		dirs.append(Vector2(0, 1) if wide else Vector2(1, 0))
	if dirs.is_empty():
		return out
	var per: int = ceili(float(seats) / dirs.size())
	var length: float = r.size.x if wide else r.size.y
	for d: Vector2 in dirs:
		for i: int in per:
			if out.size() >= seats:
				break
			var t: float = (i + 0.5) * length / per - length * 0.5
			var along: Vector2 = Vector2(t, 0) if wide else Vector2(0, t)
			var half: float = (r.size.y if wide else r.size.x) * 0.5
			out.append({"pos": r.get_center() + along + d * (half + SEAT_GAP), "face": -d})
	return out


## Masası ve eşyası planda verilmemiş oda (oyuncunun çizdiği odalar, eski biçim): kendiliğinden döşenir.
## (K-168'e kadar OfficeLayout._furnish idi.)
static func auto(l: OfficeLayout, room: Dictionary) -> void:
	var r: Rect2 = room["rect"]
	var list: Array[Vector2] = []
	match str(room["type"]):
		"work":
			# OF-2: karşılıklı masa adaları (DeskLayout); masa adedi eski dizilişle aynı.
			for d: Dictionary in DeskLayout.work_desks(r, func(rect: Rect2) -> bool: return _near_door(l, rect)):
				l.desks.append(d)
				var footprint: Vector2 = OfficeLayout.DESK_SIZE if int(d.get("turn", 0.0)) % 180 == 0 else Vector2(OfficeLayout.DESK_SIZE.y, OfficeLayout.DESK_SIZE.x)
				l.props.append({"kind": "desk", "rect": Rect2((d["pos"] as Vector2) - footprint * 0.5, footprint), "flip": d["flip"],
					"turn": float(d.get("turn", 0.0)), "founder": bool(d.get("founder", false))})
		"kitchen":
			l.props.append({"kind": "counter", "rect": Rect2(r.position + Vector2(0.3, 0.2), Vector2(r.size.x - 0.6, 0.6))})
			list = _row(r.position.x + 0.8, r.end.x - 0.8, minf(r.position.y + 1.4, r.end.y - 0.6))
		"meeting", "brainstorm", "rd_lab", "studio":
			var table: Rect2 = Rect2(r.get_center() - r.size * Vector2(0.25, 0.15), r.size * Vector2(0.5, 0.3))
			l.props.append({"kind": "table", "rect": table})
			list = _row(table.position.x + 0.4, table.end.x - 0.4, table.position.y - 0.6)
			list.append_array(_row(table.position.x + 0.4, table.end.x - 0.4, table.end.y + 0.6))
		"corridor":
			# K-175: koridor boyunca yolluk (yere serili, üstünden yürünür).
			var long_x: bool = r.size.x >= r.size.y
			var run: float = maxf(0.0, (r.size.x if long_x else r.size.y) - 2.0)
			if run > 1.0:
				var c: Vector2 = r.get_center()
				var size: Vector2 = Vector2(run, 0.9) if long_x else Vector2(0.9, run)
				l.props.append({"kind": "runner", "rect": Rect2(c - size * 0.5, size), "turn": 90.0 if long_x else 0.0, "flat": true,
					"fixture": true})
		"lounge", "award_lobby":
			l.props.append({"kind": "sofa", "rect": Rect2(r.position + Vector2(0.4, 0.3), Vector2(minf(r.size.x - 0.8, 3.0), 0.8))})
			list = _row(r.position.x + 0.8, r.end.x - 0.8, minf(r.position.y + 1.7, r.end.y - 0.6))
	if not list.is_empty():
		(l.spots.get_or_add(room["type"], []) as Array).append_array(list.slice(0, OfficeLayout.MAX_SPOTS))


static func _near_door(l: OfficeLayout, r: Rect2) -> bool:
	for d: Vector2 in l._doors:
		if r.grow(OfficeLayout.DOOR_KEEP_CLEAR).has_point(d):
			return true
	return false


static func _row(x0: float, x1: float, z: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var x: float = x0
	while x <= x1 + 0.001:
		out.append(Vector2(x, z))
		x += OfficeLayout.SPOT_STEP
	return out
