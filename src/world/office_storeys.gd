class_name OfficeStoreys
extends RefCounted
## K-169: çok katlı binanın görünüşü. Her kat kendi düğümünde (k × kat yüksekliği): zemin döşemesi (üst katlarda
## kalın döşeme; boşluklarda delik), duvarlar ve kapılar, eşyalar. Sims gibi kat seçilir: seçili katın üstündekiler
## gizlenir. Yol bulma FloorRoute'ta (saf); burada noktalar yüksekliğe çevrilir. Ayarlar data/look.json "walls"
## (floor_height, slab, rail_height) ve "storeys".

static func height() -> float:
	return float(WorldLook.cfg()["walls"].get("floor_height", 3.0))


static func slab() -> float:
	return float(WorldLook.cfg()["walls"].get("slab", 0.3))


## Alt katların dış duvar boyu: üst katın döşemesinin altına kadar (arada boşluk kalmasın).
static func lower_wall_height() -> float:
	return height() - slab()


## Bir katın düğümü (zemin kat için parent'ın kendisi).
static func level_node(parent: Node3D, k: int) -> Node3D:
	if k == 0:
		return parent
	var n: Node3D = Node3D.new()
	n.name = "Floor%d" % k
	n.position.y = k * height()
	parent.add_child(n)
	return n


## Bütün katların zemini, duvarları ve kapıları; alt katların dış duvarı üst katın döşemesine kadar uzar.
## walls/doors/nodes doldurulur (her kayıtta "floor"); dönüş: kat kat duvar listeleri.
static func build_geometry(building: Node3D, layout: OfficeLayout, walls: Array[Dictionary], doors: Array[Dictionary],
		nodes: Array[Node3D]) -> Array:
	var levels: Array[OfficeLayout] = layout.floors()
	var per_floor: Array = []
	for lv: OfficeLayout in levels:
		var node: Node3D = level_node(building, lv.floor)
		nodes.append(node)
		floor_tiles(node, lv)
		var outer_h: float = lower_wall_height() if lv.floor < levels.size() - 1 else -1.0
		var mine: Array[Dictionary] = []
		for seg: Dictionary in WallBuilder.wall_segments(lv, outer_h):
			var w: Dictionary = WallBuilder.build_wall(node, lv, seg)
			w["floor"] = lv.floor
			mine.append(w)
			walls.append(w)
		for door: Dictionary in WallBuilder.doorways(lv):
			door["wall_height"] = outer_h if outer_h >= 0.0 else float(WorldLook.cfg()["walls"]["outer_height"])
			var d: Dictionary = WallBuilder.build_door(node, lv, door)
			d["floor"] = lv.floor
			doors.append(d)
		per_floor.append(mine)
	return per_floor


## Oda zeminleri. Zemin katta ince karo; üst katlarda alttaki katın tavanı da olan kalın döşeme, boşluklar delik.
static func floor_tiles(node: Node3D, lv: OfficeLayout) -> void:
	var thick: float = 0.04 if lv.floor == 0 else slab()
	for room: Dictionary in lv.rooms:
		for r: Rect2 in minus(room["rect"], lv.voids):
			var tile: MeshInstance3D = OfficeDressing.box(node, Vector3(r.get_center().x, 0.02 - thick * 0.5, r.get_center().y),
				Vector3(r.size.x, thick, r.size.y), Color.WHITE)
			tile.material_override = WorldLook.floor_material(room["type"])


## Dikdörtgenden delikleri çıkarır (eksene paralel; her delik en çok dört parça bırakır).
static func minus(r: Rect2, holes: Array[Rect2]) -> Array[Rect2]:
	var parts: Array[Rect2] = [r]
	for h: Rect2 in holes:
		var next: Array[Rect2] = []
		for p: Rect2 in parts:
			var cut: Rect2 = p.intersection(h)
			if not cut.has_area():
				next.append(p)
				continue
			if cut.position.y > p.position.y:
				next.append(Rect2(p.position.x, p.position.y, p.size.x, cut.position.y - p.position.y))
			if cut.end.y < p.end.y:
				next.append(Rect2(p.position.x, cut.end.y, p.size.x, p.end.y - cut.end.y))
			if cut.position.x > p.position.x:
				next.append(Rect2(p.position.x, cut.position.y, cut.position.x - p.position.x, cut.size.y))
			if cut.end.x < p.end.x:
				next.append(Rect2(cut.end.x, cut.position.y, p.end.x - cut.end.x, cut.size.y))
		parts = next
	return parts


## Döşemesiz alanların kenarındaki korkuluk: üstte ahşap tutamak, altta ince dikmeler (yalnız görünüş; yürüme
## ızgarasında boşluk zaten dolu).
static func rails(node: Node3D, lv: OfficeLayout) -> void:
	var w: Dictionary = WorldLook.cfg()["walls"]
	var h: float = float(w.get("rail_height", 1.0))
	var col: Color = WorldLook.col(w.get("rail_color", [0.42, 0.29, 0.19]))
	for v: Dictionary in lv.void_rails:
		var r: Rect2 = OfficeLayout._rect(v["rect"])
		var sides: String = str(v.get("rail", "nswe"))
		var edges: Dictionary = {"n": [r.position, Vector2(r.end.x, r.position.y)], "s": [Vector2(r.position.x, r.end.y), r.end],
			"w": [r.position, Vector2(r.position.x, r.end.y)], "e": [Vector2(r.end.x, r.position.y), r.end]}
		for side: String in edges:
			if not sides.contains(side):
				continue
			var a: Vector2 = edges[side][0]
			var b: Vector2 = edges[side][1]
			var mid: Vector2 = (a + b) * 0.5
			var length: float = a.distance_to(b)
			var along_x: bool = is_equal_approx(a.y, b.y)
			var size: Vector3 = Vector3(length, 0.06, 0.08) if along_x else Vector3(0.08, 0.06, length)
			OfficeDressing.box(node, Vector3(mid.x, h, mid.y), size, col)
			OfficeDressing.box(node, Vector3(mid.x, 0.1, mid.y), Vector3(size.x, 0.05, size.z), col)
			var n: int = maxi(1, int(length / 0.5))
			for i: int in n + 1:
				var p: Vector2 = a.lerp(b, float(i) / n)
				OfficeDressing.box(node, Vector3(p.x, h * 0.5, p.y), Vector3(0.04, h, 0.04), col)


## K-171: zemin kattaki merdiven boşluğu (plaza: kulenin alt katlarına inen merdiven): boşluğun dört yanı ve dibi
## kat boyu derinliğinde koyu kuyu; çimen zemin boşluğun altında kesilir (OfficeWorld).
static func pits(node: Node3D, lv: OfficeLayout) -> void:
	var depth: float = height()
	var col: Color = WorldLook.col(WorldLook.cfg()["walls"].get("pit_color", [0.55, 0.52, 0.48]))
	for v: Dictionary in lv.void_rails:
		if not bool(v.get("pit", false)):
			continue
		var r: Rect2 = OfficeLayout._rect(v["rect"])
		var c: Vector2 = r.get_center()
		OfficeDressing.box(node, Vector3(c.x, -depth - 0.05, c.y), Vector3(r.size.x, 0.1, r.size.y), col)
		for side: Array in [[Vector2(c.x, r.position.y), Vector3(r.size.x, depth, 0.1)], [Vector2(c.x, r.end.y), Vector3(r.size.x, depth, 0.1)],
				[Vector2(r.position.x, c.y), Vector3(0.1, depth, r.size.y)], [Vector2(r.end.x, c.y), Vector3(0.1, depth, r.size.y)]]:
			var p: Vector2 = side[0]
			OfficeDressing.box(node, Vector3(p.x, -depth * 0.5, p.y), side[1], col)


## Zemin katın altındaki kuyuların alanı (çimen buralarda kesilir).
static func pit_rects(lv: OfficeLayout) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for v: Dictionary in lv.void_rails:
		if bool(v.get("pit", false)):
			out.append(OfficeLayout._rect(v["rect"]))
	return out


## İki nokta arası yürüyüş, gerekirse katlar arası geçitten; noktalar (x, kat yüksekliği, z). Yol yoksa boş.
static func route(layout: OfficeLayout, f0: int, p0: Vector2, f1: int, p1: Vector2) -> PackedVector3Array:
	var h: float = height()
	var cost: float = float(WorldLook.cfg().get("storeys", {}).get("elevator_cost", 4.0))
	var out: PackedVector3Array = PackedVector3Array()
	for leg: Dictionary in FloorRoute.legs(layout, f0, p0, f1, p1, cost):
		if leg.has("link"):
			out.append_array(FloorRoute.link_points(leg["link"], int(leg["from"]), int(leg["to"]), h))
			continue
		var y: float = int(leg["floor"]) * h
		for p: Vector2 in leg["path"]:
			out.append(Vector3(p.x, y, p.y))
	return out
