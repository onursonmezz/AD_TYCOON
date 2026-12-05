class_name FloorRoute
extends RefCounted
## K-169: çok katlı binada iki nokta arası yol, katlar arası geçitten (merdiven ya da asansör) geçerek.
## Dönüş: bacaklar listesi; her bacak ya bir kattaki yürüyüş { "floor", "path": PackedVector2Array } ya da bir geçit
## { "link", "from", "to" }. Aynı kattaysa tek bacak. Yol yoksa boş liste.
## Seçim: toplam yürüme uzunluğu en kısa olan geçit; asansöre binmek elevator_cost metre yürümek sayılır (beklemesi),
## yani kısa yolda merdiven, merdiven uzak düşünce asansör. Sayı data/look.json "storeys.elevator_cost".

static func legs(l: OfficeLayout, f0: int, p0: Vector2, f1: int, p1: Vector2, elevator_cost: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if f0 == f1:
		var p: PackedVector2Array = l.floor_layout(f0).path(p0, p1)
		if not p.is_empty():
			out.append({"floor": f0, "path": p})
		return out
	var best: float = INF
	for link: Dictionary in l.links:
		if not (OfficeLayout.link_has(link, f0) and OfficeLayout.link_has(link, f1)):
			continue
		var first: PackedVector2Array = l.floor_layout(f0).path(p0, OfficeLayout.link_end(link, f0))
		var second: PackedVector2Array = l.floor_layout(f1).path(OfficeLayout.link_end(link, f1), p1)
		if first.is_empty() or second.is_empty():
			continue
		var cost: float = length(first, p0) + length(second, OfficeLayout.link_end(link, f1)) \
			+ (elevator_cost if link["kind"] == "elevator" else 0.0)
		if cost < best:
			best = cost
			out = [{"floor": f0, "path": first}, {"link": link, "from": f0, "to": f1}, {"floor": f1, "path": second}]
	return out


static func length(path: PackedVector2Array, start: Vector2) -> float:
	var d: float = 0.0
	var prev: Vector2 = start
	for p: Vector2 in path:
		d += prev.distance_to(p)
		prev = p
	return d


## Geçidin içinden geçen noktalar (x, kat yüksekliği, z): merdivende ayak → ilk basamak → son basamak → varış,
## asansörde kapı → kabin → (kat değişir) kabin → kapı. height: bir katın yüksekliği (m).
static func link_points(link: Dictionary, from: int, to: int, height: float) -> PackedVector3Array:
	var y0: float = from * height
	var y1: float = to * height
	var pts: PackedVector3Array = PackedVector3Array()
	if link["kind"] == "elevator":
		var door: Vector2 = _v(link["door"])
		var inside: Vector2 = _v(link["inside"])
		pts.append_array([Vector3(door.x, y0, door.y), Vector3(inside.x, y0, inside.y), Vector3(inside.x, y1, inside.y),
			Vector3(door.x, y1, door.y)])
		return pts
	var lower: int = int(link["floors"][0])
	var a: Vector2 = _v(link["a"])
	var lo: Vector2 = _v(link["lo"])
	var hi: Vector2 = _v(link["hi"])
	var b: Vector2 = _v(link["b"])
	var up: Array[Vector3] = [Vector3(a.x, lower * height, a.y), Vector3(lo.x, lower * height, lo.y),
		Vector3(hi.x, (lower + 1) * height, hi.y), Vector3(b.x, (lower + 1) * height, b.y)]
	if from > to:
		up.reverse()
	pts.append_array(up)
	return pts


static func _v(a: Array) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))
