class_name OfficeLayout
extends LayoutGrid
## Bir ofisin yerleşimi (GDD 12.1–12.3), saf veri: hazır odalar + oyuncunun çizdiği odalar, duvar parçaları, masalar,
## mobilyalar, mutfak/toplantı/dinlenme noktaları ve yürüme ızgarası (AStarGrid2D, K-060).
## Hem simülasyon (yerleştirme kuralları, oda kalitesi) hem 3D sahne kullanır. Koordinatlar metre, Vector2(x, z).
## Yürüme ızgarası ve eşya sığdırma LayoutGrid'de (K-168: dosya bölündü).

const DOOR_WIDTH: float = 1.6
const ENTRANCE_WIDTH: float = 2.0
const DESK_SIZE: Vector2 = Vector2(1.4, 0.7)
const DESK_STEP: Vector2 = Vector2(2.0, 2.5)
const DESK_MARGIN: float = 1.0
const SEAT_OFFSET: float = 0.8
const SPOT_STEP: float = 1.0
const MAX_SPOTS: int = 8
const SIDES: Array[String] = ["n", "w", "e", "s"]

var entrance: Vector2 = Vector2.ZERO
## Kapalı odaların kapı ortaları: masalar bunların önüne dizilmez (yol kapanmasın).
var _doors: Array[Vector2] = []
const DOOR_KEEP_CLEAR: float = 1.4
## Bir odanın kenarında kapalı sayılmak için en fazla duvarsız uzunluk (bir kapı boşluğu + pay).
const CLOSED_MAX_GAP: float = 2.0
## İç duvarlar çizgi tablosu olarak (OfficeWalls); silme ve kapı araçları buradan bakar.
var wall_lines: Dictionary = {}
## K-169: çok katlı binada zemin katın düzeninde bütün katlar (0 = kendisi); tek katlıda boş.
## Zemin katın desks listesi bütün katların masalarını taşır ("floor" alanıyla); duvar, eşya ve noktalar her katın kendi düzeninde.
var levels: Array[OfficeLayout] = []
## Katlar arası geçitler (office_layouts.json "links"): merdiven { a, lo, hi, b }, asansör { door, inside }.
var links: Array = []
## Döşemesiz alanların kayıtları ({ rect, rail }: korkuluk hangi kenarlarda).
var void_rails: Array = []


## custom: { "rooms": [{type, rect: [x, z, w, d]}], "furniture": [{id, pos: [x, z], rot}] }; furniture_defs: id → kayıt.
## prop_defs: data/models.json "props" (K-168: duvara asılı hazır eşyalar yürüme yolunu kapatmaz).
static func build(rec: Dictionary, custom: Dictionary = {}, furniture_defs: Dictionary = {}, prop_defs: Dictionary = {}) -> OfficeLayout:
	if rec.has("floors"):
		return _build_floors(rec, custom, furniture_defs, prop_defs)
	var l: OfficeLayout = OfficeLayout.new()
	l.size = Vector2(float(rec["size"][0]), float(rec["size"][1]))
	for v: Dictionary in rec.get("voids", []):
		l.voids.append(_rect(v["rect"]))
		l.void_rails.append(v)
	for r: Dictionary in rec["rooms"]:
		l.rooms.append({"type": r["type"], "rect": _rect(r["rect"]), "open": bool(r.get("open", false)),
			"door": str(r.get("door", "")), "custom": false, "rec": r,
			"door_at": float(r.get("door_at", -1.0)), "door_width": float(r.get("door_width", DOOR_WIDTH))})
	for r: Dictionary in custom.get("rooms", []):
		var rect: Rect2 = _rect(r["rect"])
		l.rooms.append({"type": r["type"], "rect": rect, "open": false, "door": l._auto_door(rect), "custom": true,
			"door_at": -1.0, "door_width": DOOR_WIDTH})
	l._outer_walls(str(rec.get("entrance", "s")), float(rec.get("entrance_at", -1.0)))
	for room: Dictionary in l.rooms:
		room["door_pos"] = Vector2.INF
		if not bool(room["open"]) and not str(room["door"]).is_empty():
			room["door_pos"] = l.door_mid(room)
			l._doors.append(room["door_pos"])
	var custom_rects: Array[Rect2] = []
	for room: Dictionary in l.rooms:
		if bool(room["custom"]):
			custom_rects.append(room["rect"])
	var skip: Callable = func(r: Rect2) -> bool:
		for c: Rect2 in custom_rects:
			if c.intersects(r):
				return true
		return false
	for room: Dictionary in l.rooms:
		if not bool(room["open"]):
			l._room_walls(room)
		if bool(room["type"] == "empty") or l._covered(room):
			continue
		var rec_room: Dictionary = room.get("rec", {})
		if rec_room.has("desks") or rec_room.has("items"):
			RoomFixtures.apply(l, room, rec_room, prop_defs, skip)
		else:
			RoomFixtures.auto(l, room)
	l._founder_first()
	l._apply_wall_ops(custom.get("wall_ops", []))
	# K-172: oyuncunun eşyaları kendi katında ("floor", yoksa zemin). index bütün listedeki sıra (satış onu kullanır).
	var want: int = int(custom.get("_floor", 0))
	var i: int = 0
	for f: Dictionary in custom.get("furniture", []):
		if furniture_defs.has(f["id"]) and int(f.get("floor", 0)) == want:
			l.props.append({"kind": "furniture", "id": f["id"], "index": i, "rot": int(f.get("rot", 0)),
				"flat": bool(furniture_defs[f["id"]].get("flat", false)), "hanging": bool(furniture_defs[f["id"]].get("hanging", false)),
				"rect": furniture_rect(furniture_defs[f["id"]], Vector2(float(f["pos"][0]), float(f["pos"][1])), int(f.get("rot", 0)))})
		i += 1
	l._build_grid()
	# Küçük odalarda duvara çok yakın düşen bekleme noktaları atılır.
	for kind: Variant in l.spots.keys():
		l.spots[kind] = (l.spots[kind] as Array).filter(func(p: Vector2) -> bool: return l.is_walkable(p))
	return l


## K-169: çok katlı bina. Oyuncunun yapımları (custom) yalnız zemin katta. Üst katın "kapısı" (taşkın doldurmanın
## başladığı yer) merdivenin vardığı nokta.
static func _build_floors(rec: Dictionary, custom: Dictionary, furniture_defs: Dictionary, prop_defs: Dictionary) -> OfficeLayout:
	var floors: Array = rec["floors"]
	var base: Dictionary = rec.duplicate()
	base.erase("floors")
	base["rooms"] = floors[0]["rooms"]
	base["voids"] = floors[0].get("voids", [])
	var g: OfficeLayout = build(base, custom, furniture_defs, prop_defs)
	g.links = rec.get("links", [])
	g.levels = [g]
	for k: int in range(1, floors.size()):
		var up: Dictionary = {"size": rec["size"], "rooms": floors[k]["rooms"], "voids": floors[k].get("voids", []), "entrance": ""}
		var lv: OfficeLayout = build(up, {"furniture": custom.get("furniture", []), "_floor": k}, furniture_defs, prop_defs)
		lv.floor = k
		lv.links = g.links
		lv.doorway = g.arrival(k)
		lv.entrance = lv.doorway
		g.levels.append(lv)
		for d: Dictionary in lv.desks:
			d["floor"] = k
			g.desks.append(d)
	return g


## Kat listesi (tek katlıda yalnız kendisi).
func floors() -> Array[OfficeLayout]:
	if levels.is_empty():
		return [self]
	return levels


func floor_layout(k: int) -> OfficeLayout:
	var all: Array[OfficeLayout] = floors()
	return all[clampi(k, 0, all.size() - 1)]


## Geçit bu katlar arasında mı (JSON sayıları ondalık gelir; Array.has tür duyarlı).
static func link_has(link: Dictionary, k: int) -> bool:
	for f: Variant in link["floors"]:
		if int(f) == k:
			return true
	return false


## Geçidin o kattaki ucu: merdivende alt katta a, üst katta b; asansörde kapının önü.
static func link_end(link: Dictionary, k: int) -> Vector2:
	var at: Array = link["door"] if link["kind"] == "elevator" else (link["a"] if k == int(link["floors"][0]) else link["b"])
	return Vector2(float(at[0]), float(at[1]))


## Bir kata ilk varılan yer (ilk geçidin o kattaki ucu).
func arrival(k: int) -> Vector2:
	for link: Dictionary in links:
		if link_has(link, k):
			return link_end(link, k)
	return entrance


## Çok katlıda her kat kendi başlangıcından, geçitlerin uçları da kendi katından ulaşılabilir olmalı.
func all_reachable() -> bool:
	if not super():
		return false
	for lv: OfficeLayout in levels.slice(1):
		if not lv.all_reachable():
			return false
	for link: Dictionary in links:
		for k: Variant in link["floors"]:
			var lv: OfficeLayout = floor_layout(int(k))
			if lv.path(lv.doorway, link_end(link, int(k))).is_empty():
				return false
	return true


static func _rect(a: Array) -> Rect2:
	return Rect2(float(a[0]), float(a[1]), float(a[2]), float(a[3]))


## Mobilyanın kapladığı alan; pos = sol üst köşe (ızgaraya oturur), rot 1 = 90°.
static func furniture_rect(def: Dictionary, pos: Vector2, rot: int) -> Rect2:
	var s: Vector2 = Vector2(float(def["size"][0]), float(def["size"][1]))
	if rot % 2 == 1:
		s = Vector2(s.y, s.x)
	return Rect2(pos, s)


## Hazır bir odanın üstüne oyuncu oda çizdiyse (boş alan), alttaki oda döşenmez.
func _covered(room: Dictionary) -> bool:
	if bool(room["custom"]):
		return false
	for other: Dictionary in rooms:
		if bool(other["custom"]) and (other["rect"] as Rect2).encloses(room["rect"]):
			return true
	return false


# --- duvarlar --------------------------------------------------------------------

## at: girişin kenar boyunca konumu (x ya da z, metre); verilmezse kenarın ortası (K-168: koridorun ucu).
func _outer_walls(entrance_side: String, at: float = -1.0) -> void:
	var r: Rect2 = Rect2(Vector2.ZERO, size)
	for side: String in SIDES:
		var seg: Array[Vector2] = _edge(r, side)
		if side == entrance_side:
			var mid: Vector2 = _point_on(seg, at)
			entrance = mid + _inward(side) * 0.6
			doorway = mid + _inward(side) * 0.25
			_add_with_gap(seg[0], seg[1], mid, ENTRANCE_WIDTH, true, side)
		else:
			walls.append({"a": seg[0], "b": seg[1], "outer": true, "side": side})


## Kapalı odanın bina kenarında olmayan kenarlarına bölme duvarı; kapı tarafında ortada boşluk.
func _room_walls(room: Dictionary) -> void:
	var r: Rect2 = room["rect"]
	for side: String in SIDES:
		var seg: Array[Vector2] = _edge(r, side)
		if _on_perimeter(seg[0], seg[1]):
			continue
		if side == room["door"]:
			_add_with_gap(seg[0], seg[1], door_mid(room), float(room.get("door_width", DOOR_WIDTH)), false, side)
		else:
			walls.append({"a": seg[0], "b": seg[1], "outer": false, "side": side})


## Çizilen odanın kapısı: dışarısı bina içinde ve başka kapalı odada olmayan ilk kenar (önce kuzey).
func _auto_door(r: Rect2) -> String:
	for side: String in SIDES:
		var seg: Array[Vector2] = _edge(r, side)
		var outside: Vector2 = (seg[0] + seg[1]) * 0.5 - _inward(side) * 0.6
		if Rect2(Vector2.ZERO, size).has_point(outside) and not _in_closed_room(outside):
			return side
	return "n"


func _in_closed_room(p: Vector2) -> bool:
	for room: Dictionary in rooms:
		if not bool(room["open"]) and (room["rect"] as Rect2).has_point(p):
			return true
	return false


## Odanın kapı ortası: door_at (kenar boyunca x ya da z) verilmişse orası, yoksa kenarın ortası.
func door_mid(room: Dictionary) -> Vector2:
	return _point_on(_edge(room["rect"], room["door"]), float(room.get("door_at", -1.0)))


func _point_on(seg: Array[Vector2], at: float) -> Vector2:
	if at < 0.0:
		return (seg[0] + seg[1]) * 0.5
	return Vector2(at, seg[0].y) if is_equal_approx(seg[0].y, seg[1].y) else Vector2(seg[0].x, at)


## K-168: kurucunun masası her zaman ilk masa (allocate_desks 0 numarayı ona ayırır); müdür odasındaysa oradaki.
## Hiçbir masa işaretli değilse sıra değişmez (eski davranış: ilk masa kurucunun).
func _founder_first() -> void:
	for i: int in desks.size():
		if bool(desks[i].get("founder", false)):
			if i > 0:
				var d: Dictionary = desks[i]
				desks.remove_at(i)
				desks.push_front(d)
			return


func _edge(r: Rect2, side: String) -> Array[Vector2]:
	match side:
		"n":
			return [r.position, Vector2(r.end.x, r.position.y)]
		"s":
			return [Vector2(r.position.x, r.end.y), r.end]
		"w":
			return [r.position, Vector2(r.position.x, r.end.y)]
	return [Vector2(r.end.x, r.position.y), r.end]


func _inward(side: String) -> Vector2:
	return {"n": Vector2(0, 1), "s": Vector2(0, -1), "w": Vector2(1, 0), "e": Vector2(-1, 0)}[side]


func _on_perimeter(a: Vector2, b: Vector2) -> bool:
	return (is_zero_approx(a.x) and is_zero_approx(b.x)) or (is_zero_approx(a.y) and is_zero_approx(b.y)) \
		or (is_equal_approx(a.x, size.x) and is_equal_approx(b.x, size.x)) \
		or (is_equal_approx(a.y, size.y) and is_equal_approx(b.y, size.y))


## K-116: oyuncunun duvar işlemleri (ekle / sil / kapı) hazır iç duvarların üstüne uygulanır; sonra her odanın
## kapalı olup olmadığı duvarlardan yeniden hesaplanır (bina kenarında olmayan her kenarı, en çok bir kapılık boşlukla
## duvarla çevriliyse kapalı).
func _apply_wall_ops(ops: Array) -> void:
	var outer: Array[Dictionary] = []
	var inner: Array[Dictionary] = []
	for w: Dictionary in walls:
		(outer if bool(w["outer"]) else inner).append(w)
	wall_lines = OfficeWalls.lines_from(inner)
	OfficeWalls.apply(wall_lines, ops)
	walls = outer
	walls.append_array(OfficeWalls.to_walls(wall_lines))
	for room: Dictionary in rooms:
		room["open"] = not _closed(room["rect"])


func _closed(r: Rect2) -> bool:
	var inner_edges: int = 0
	for side: String in SIDES:
		var seg: Array[Vector2] = _edge(r, side)
		if _on_perimeter(seg[0], seg[1]):
			continue
		inner_edges += 1
		var cov: float = OfficeWalls.covered(wall_lines, seg[0], seg[1])
		if cov < OfficeWalls.EPS or seg[0].distance_to(seg[1]) - cov > CLOSED_MAX_GAP:
			return false
	return inner_edges > 0


func is_on_perimeter(a: Vector2, b: Vector2) -> bool:
	return _on_perimeter(a, b)


func _add_with_gap(a: Vector2, b: Vector2, mid: Vector2, width: float, outer: bool, side: String) -> void:
	var dir: Vector2 = (b - a).normalized()
	walls.append({"a": a, "b": mid - dir * width * 0.5, "outer": outer, "side": side})
	walls.append({"a": mid + dir * width * 0.5, "b": b, "outer": outer, "side": side})


# --- noktalar ---------------------------------------------------------------------

## Bekleme noktaları; çok katlıda bütün katlarınki art arda (hangi katta olduğu spot_floor).
func spot_list(kind: String) -> Array:
	if levels.is_empty():
		return spots.get(kind, [])
	var out: Array = []
	for lv: OfficeLayout in levels:
		out.append_array(lv.spots.get(kind, []))
	return out


func spot_floor(kind: String, index: int) -> int:
	var i: int = index
	for lv: OfficeLayout in floors():
		var n: int = (lv.spots.get(kind, []) as Array).size()
		if i < n:
			return lv.floor
		i -= n
	return 0


func room_rect(kind: String) -> Rect2:
	for room: Dictionary in rooms:
		if room["type"] == kind and not _covered(room):
			return room["rect"]
	return Rect2()


## Noktanın bulunduğu oda (önce oyuncunun çizdikleri); yoksa {}.
func room_at(p: Vector2) -> Dictionary:
	for pass_custom: bool in [true, false]:
		for room: Dictionary in rooms:
			if bool(room["custom"]) == pass_custom and (room["rect"] as Rect2).has_point(p):
				return room
	return {}


## Noktaya en yakın masanın (toplantı/mutfak masası) ortası; masa yoksa noktanın bulunduğu odanın ortası.
func table_near(p: Vector2, k: int = 0) -> Vector2:
	if k != floor:
		return floor_layout(k).table_near(p, k)
	var best: Vector2 = Vector2.INF
	for prop: Dictionary in props:
		if prop["kind"] == "table":
			var c: Vector2 = (prop["rect"] as Rect2).get_center()
			if c.distance_to(p) < best.distance_to(p):
				best = c
	if best == Vector2.INF:
		var room: Dictionary = room_at(p)
		return (room["rect"] as Rect2).get_center() if not room.is_empty() else p + Vector2(0, -1)
	return best


func has_room(kind: String) -> bool:
	return room_rect(kind).has_area()


## Oda etkileri yalnızca kapalı (kapılı) odalardan gelir; ev odasındaki açık köşeler süstür (K-062).
func has_closed_room(kind: String) -> bool:
	for lv: OfficeLayout in floors():
		for room: Dictionary in lv.rooms:
			if room["type"] == kind and not bool(room["open"]) and not lv._covered(room):
				return true
	return false


## Kalabalık ve mobilya konforu için çalışma alanı (m²). K-168: types (room_types "work_area") türlerinin toplamı;
## plan odalara bölününce çalışma odaları küçüldü, koridor ve müdür odası da yaşanan alan sayılır.
func work_area(types: Array = ["work"]) -> float:
	var a: float = 0.0
	for lv: OfficeLayout in floors():
		a += lv._own_work_area(types)
	return a


func _own_work_area(types: Array) -> float:
	var a: float = 0.0
	for room: Dictionary in rooms:
		if types.has(room["type"]) and not _covered(room):
			a += (room["rect"] as Rect2).get_area()
	return a
