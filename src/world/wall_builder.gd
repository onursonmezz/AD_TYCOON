class_name WallBuilder
extends RefCounted
## 3D duvarlar (K-159): keskin köşeli kutu duvarlar, dış duvarda iki katman (içe bakan yüz odanın rengi/kâğıdı,
## dışa bakan yüz cephe rengi) ve kapı boşluklarına ahşap kasa. Ölçüler ve renkler data/look.json "walls" ve
## "door_frame". Geometri hesabı (wall_segments, doorways) saf; düğüm kuran kısım build_wall / build_door.

## Duvar parçaları: { a, b, side, outer, height, ext_a, ext_b }. Bina köşelerinde kuzey/güney dış duvarlarının
## cephe katmanı yarım kalınlık uzar (ext_*), köşe dik ve boşluksuz kapanır; doğu/batı köşeye kadar gider.
## outer_height >= 0: dış duvar boyu (K-169: çok katlıda alt katların duvarı üst katın döşemesine kadar).
static func wall_segments(layout: OfficeLayout, outer_height: float = -1.0) -> Array[Dictionary]:
	var w: Dictionary = WorldLook.cfg()["walls"]
	var half: float = float(w["thickness"]) * 0.5
	var size: Vector2 = layout.size
	var corners: Array[Vector2] = [Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]
	var out: Array[Dictionary] = []
	for wall: Dictionary in layout.walls:
		var a: Vector2 = wall["a"]
		var b: Vector2 = wall["b"]
		if a.distance_to(b) < 0.02:
			continue
		var outer: bool = bool(wall["outer"])
		var horizontal: bool = str(wall["side"]) == "n" or str(wall["side"]) == "s"
		var ext_a: float = 0.0
		var ext_b: float = 0.0
		if outer and horizontal:
			for c: Vector2 in corners:
				if a.distance_to(c) < 0.01:
					ext_a = half
				if b.distance_to(c) < 0.01:
					ext_b = half
		out.append({"a": a, "b": b, "side": wall["side"], "outer": outer, "ext_a": ext_a, "ext_b": ext_b,
			# K-171: bölme duvarları da tam boy kurulur (gezintide tavana değer); kuşbakışında OfficeWorld onları
			# partition_height'a indirir (Sims'teki kesik duvar görünümü).
			"height": outer_height if outer_height >= 0.0 else float(w["outer_height"])})
	return out


## Kapı boşlukları: aynı çizgideki iki duvar parçasının arasındaki door_frame.min_gap–max_gap genişliğinde boşluk
## (giriş, hazır oda kapıları, oyuncunun açtığı kapılar). Boşluğun içinden başka duvar geçiyorsa kapı sayılmaz.
## Dönüş: [{ a, b, mid, width, outer, side }] (a, b boşluğun iki ucu).
static func doorways(layout: OfficeLayout) -> Array[Dictionary]:
	var f: Dictionary = WorldLook.cfg()["door_frame"]
	var groups: Dictionary = {}
	for wall: Dictionary in layout.walls:
		var s: Dictionary = OfficeWalls.seg(wall["a"], wall["b"])
		if s.is_empty():
			continue
		var key: String = "%s|%s" % [s["key"], bool(wall["outer"])]
		var list: Array = groups.get(key, [])
		list.append([float(s["t0"]), float(s["t1"]), wall])
		groups[key] = list
	var out: Array[Dictionary] = []
	for key: String in groups:
		var list: Array = groups[key]
		list.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
		var line: String = key.get_slice("|", 0)
		for i: int in list.size() - 1:
			var gap0: float = float(list[i][1])
			var gap1: float = float(list[i + 1][0])
			var width: float = gap1 - gap0
			if width < float(f["min_gap"]) or width > float(f["max_gap"]):
				continue
			var e: Array[Vector2] = OfficeWalls.ends(line, gap0, gap1)
			var mid: Vector2 = (e[0] + e[1]) * 0.5
			if _crossed(layout, mid, list[i][2], list[i + 1][2]):
				continue
			# K-169: iki ucunda da dik duvar biten boşluk kapı değil, koridorun odalar arasından geçtiği açıklık.
			if not bool(list[i][2]["outer"]) and _corner(layout, e[0], list[i][2]) and _corner(layout, e[1], list[i + 1][2]):
				continue
			var wall: Dictionary = list[i][2]
			out.append({"a": e[0], "b": e[1], "mid": mid, "width": width, "outer": bool(wall["outer"]),
				"side": wall["side"]})
	return out


## Noktada (boşluğun ucu) bu çizgiye dik başka bir duvar var mı (oda köşesi).
static func _corner(layout: OfficeLayout, p: Vector2, own: Dictionary) -> bool:
	var along: Vector2 = ((own["b"] as Vector2) - (own["a"] as Vector2)).normalized()
	for wall: Dictionary in layout.walls:
		var d: Vector2 = (wall["b"] as Vector2) - (wall["a"] as Vector2)
		if d.length() < 0.01 or absf(d.normalized().dot(along)) > 0.1:
			continue
		if Geometry2D.get_closest_point_to_segment(p, wall["a"], wall["b"]).distance_to(p) < 0.05:
			return true
	return false


static func _crossed(layout: OfficeLayout, p: Vector2, skip_a: Dictionary, skip_b: Dictionary) -> bool:
	for wall: Dictionary in layout.walls:
		if wall == skip_a or wall == skip_b:
			continue
		if Geometry2D.get_closest_point_to_segment(p, wall["a"], wall["b"]).distance_to(p) < 0.05:
			return true
	return false


## Bir duvar parçası. Dış duvar: iç katman ("mesh", odanın rengi) + dış katman ("facade", cephe rengi), her biri yarım
## kalınlık. Bölme duvarı tek kutu. Üstte köşeli ahşap pervaz; kesilince hepsi birlikte alçalır (apply_height).
static func build_wall(parent: Node3D, layout: OfficeLayout, seg: Dictionary) -> Dictionary:
	var w: Dictionary = WorldLook.cfg()["walls"]
	var t: float = float(w["thickness"])
	var a: Vector2 = seg["a"]
	var b: Vector2 = seg["b"]
	var mid: Vector2 = (a + b) * 0.5
	var length: float = a.distance_to(b)
	var height: float = float(seg["height"])
	var holder: Node3D = _holder(parent, a, b, mid)
	var parts: Array[MeshInstance3D] = []
	var room_color: Color = WorldLook.wall_color(layout, seg)
	var paper: Dictionary = WorldLook.wallpaper(layout, seg)
	var body: MeshInstance3D
	var facade: MeshInstance3D = null
	var ext_a: float = float(seg.get("ext_a", 0.0))
	var ext_b: float = float(seg.get("ext_b", 0.0))
	if bool(seg["outer"]):
		var inward: float = _inward_sign(layout, a, b, mid)
		body = OfficeDressing.box(holder, Vector3(0, height * 0.5, inward * t * 0.25), Vector3(length, height, t * 0.5),
			room_color)
		var flen: float = length + ext_a + ext_b
		facade = OfficeDressing.box(holder, Vector3((ext_b - ext_a) * 0.5, height * 0.5, -inward * t * 0.25),
			Vector3(flen, height, t * 0.5), WorldLook.col(w["facade_color"]))
		var fsurf: Dictionary = w.get("facade", {})
		if WorldLook.has_surface(fsurf):
			facade.material_override = WorldLook.surface_material(fsurf)
		parts.append(facade)
	else:
		# K-175: bölme duvarı iki yarım katman; her yüz kendi odasının duvar kâğıdını alır (eskiden düz krem panoydu).
		var d: Vector2 = (b - a).normalized()
		var normal: Vector2 = Vector2(-d.y, d.x)  # yerel +Z dünyada
		var plus: Dictionary = WorldLook.face_look(layout, mid + normal * 0.35)
		var minus: Dictionary = WorldLook.face_look(layout, mid - normal * 0.35)
		body = _face(holder, height, length, t, 1.0, plus)
		facade = _face(holder, height, length, t, -1.0, minus)
		paper = {}
	if not paper.is_empty():
		body.material_override = WorldLook.surface_material(paper)
	parts.push_front(body)
	# K-175: süpürgelik, aplik, tablo; dış duvarda kaide, pencere, tente, çiçek kasası (WallDressing).
	var lamps: Array[Node3D] = WallDressing.dress(holder, layout, seg, a, b, mid, length, t)
	var trim: Node3D = Node3D.new()
	holder.add_child(trim)
	var tw: float = float(w["trim_width"])
	var th: float = float(w["trim_height"])
	# Pervaz duvardan her yana (tw − t)/2 taşar; uçlarda da aynı kadar, köşede iki pervaz boşluksuz üst üste biner.
	var over: float = (tw - t) * 0.5
	OfficeDressing.box(trim, Vector3((ext_b - ext_a) * 0.5, th * 0.5, 0), Vector3(length + ext_a + ext_b + over * 2.0, th, tw),
		WorldLook.col(w["trim_color"]))
	trim.position.y = height
	return {"mesh": body, "facade": facade, "trim": trim, "side": seg["side"], "outer": seg["outer"],
		"height": height, "mid": mid, "length": length, "lamps": lamps}


## Bölme duvarının bir yüzü (yarım kalınlık): side +1 yerel +Z, −1 yerel −Z.
static func _face(holder: Node3D, height: float, length: float, t: float, side: float, look: Dictionary) -> MeshInstance3D:
	var m: MeshInstance3D = OfficeDressing.box(holder, Vector3(0, height * 0.5, side * t * 0.25), Vector3(length, height, t * 0.5),
		look["color"])
	if not (look["paper"] as Dictionary).is_empty():
		m.material_override = WorldLook.surface_material(look["paper"])
	return m


## Kapı kasası: boşluğun iki ucunda duvarın üstüne oturan dikmeler ve üstte başlık (door_frame.height boyunda,
## bölme duvarından yüksek). Dış duvarda başlığın üstü duvar boyuna kadar lentoyla kapanır (iç yüz odanın, dış yüz
## cephenin rengi). Dönüş: { jambs, top, outer, side } (kesilince dikmeler alçalır, başlık ve lento gizlenir).
static func build_door(parent: Node3D, layout: OfficeLayout, door: Dictionary) -> Dictionary:
	var f: Dictionary = WorldLook.cfg()["door_frame"]
	var w: Dictionary = WorldLook.cfg()["walls"]
	var t: float = float(w["thickness"])
	var a: Vector2 = door["a"]
	var b: Vector2 = door["b"]
	var mid: Vector2 = door["mid"]
	var width: float = float(door["width"])
	var holder: Node3D = _holder(parent, a, b, mid)
	var jw: float = float(f["jamb_width"])
	var depth: float = t + float(f["proud"]) * 2.0
	var fh: float = float(f["height"])
	var hh: float = float(f["head_height"])
	var color: Color = WorldLook.col(f["color"])
	# Dikmeler boşluğa inset kadar girer: duvarın uç yüzüyle aynı düzlemde kalıp titremesin.
	var inset: float = float(f["inset"])
	var jambs: Array[MeshInstance3D] = []
	for s: float in [-1.0, 1.0]:
		jambs.append(OfficeDressing.box(holder, Vector3(s * ((width + jw) * 0.5 - inset), fh * 0.5, 0), Vector3(jw, fh, depth), color))
	var top: Node3D = Node3D.new()
	holder.add_child(top)
	OfficeDressing.box(top, Vector3(0, fh - hh * 0.5, 0), Vector3(width + (jw - inset) * 2.0, hh, depth), color)
	var wall_h: float = float(door.get("wall_height", w["outer_height"]))
	var lh: float = wall_h - fh
	if not bool(door["outer"]) and lh > 0.01:
		# K-171: iç kapının üstü de duvar boyuna kadar dolu (gezintide kapı başlığının üstü boş kalıyordu).
		var seg_in: Dictionary = {"a": a, "b": b, "outer": false, "side": door["side"]}
		OfficeDressing.box(top, Vector3(0, fh + lh * 0.5, 0), Vector3(width, lh, t), WorldLook.wall_color(layout, seg_in))
		OfficeDressing.box(top, Vector3(0, wall_h + float(w["trim_height"]) * 0.5, 0),
			Vector3(width, float(w["trim_height"]), float(w["trim_width"])), WorldLook.col(w["trim_color"]))
	if bool(door["outer"]):
		if lh > 0.01:
			var seg: Dictionary = {"a": a, "b": b, "outer": true, "side": door["side"]}
			var inward: float = _inward_sign(layout, a, b, mid)
			var inner: MeshInstance3D = OfficeDressing.box(top, Vector3(0, fh + lh * 0.5, inward * t * 0.25),
				Vector3(width, lh, t * 0.5), WorldLook.wall_color(layout, seg))
			var paper: Dictionary = WorldLook.wallpaper(layout, seg)
			if not paper.is_empty():
				inner.material_override = WorldLook.surface_material(paper)
			var outer_face: MeshInstance3D = OfficeDressing.box(top, Vector3(0, fh + lh * 0.5, -inward * t * 0.25),
				Vector3(width, lh, t * 0.5), WorldLook.col(w["facade_color"]))
			var fsurf: Dictionary = w.get("facade", {})
			if WorldLook.has_surface(fsurf):
				outer_face.material_override = WorldLook.surface_material(fsurf)
			var tw: float = float(w["trim_width"])
			var th: float = float(w["trim_height"])
			OfficeDressing.box(top, Vector3(0, wall_h + th * 0.5, 0), Vector3(width, th, tw), WorldLook.col(w["trim_color"]))
	# K-174: kesik bölme duvarında açıklığın üstünden geçen ahşap kiriş (iki yandaki duvar kapağıyla aynı hizada).
	var cap: MeshInstance3D = OfficeDressing.box(holder, Vector3(0, 0, 0),
		Vector3(width + (jw - inset) * 2.0, float(w["trim_height"]), float(w["trim_width"])), WorldLook.col(w["trim_color"]))
	cap.visible = false
	return {"jambs": jambs, "top": top, "cap": cap, "outer": door["outer"], "side": door["side"], "height": fh}


## Duvarın görünen boyu (kesik duvar: diz hizası). Katmanlar ve pervaz birlikte iner.
static func apply_height(w: Dictionary, h: float) -> void:
	for key: String in ["mesh", "facade"]:
		var m: MeshInstance3D = w.get(key) as MeshInstance3D
		if m == null:
			continue
		(m.mesh as BoxMesh).size.y = h
		m.position.y = h * 0.5
	(w["trim"] as Node3D).position.y = h
	for lamp: Node3D in w.get("lamps", []):
		lamp.visible = h > lamp.position.y + 0.15  # K-175: kesik duvarda aplik havada kalmasın


## Kesilen duvardaki kapı (kesik dış duvar; K-171: kuşbakışında alçak bölme duvarı): dikmeler kesik boya iner,
## başlık ve lento gizlenir.
static func apply_door_cut(d: Dictionary, cut: bool, cut_h: float) -> void:
	var h: float = cut_h if cut else float(d["height"])
	for j: MeshInstance3D in d["jambs"]:
		(j.mesh as BoxMesh).size.y = h
		j.position.y = h * 0.5
	(d["top"] as Node3D).visible = not cut
	var cap: MeshInstance3D = d.get("cap") as MeshInstance3D
	if cap != null:
		cap.visible = cut and not bool(d["outer"])  # giriş eşiğine kiriş konmaz
		cap.position.y = h + float(WorldLook.cfg()["walls"]["trim_height"]) * 0.5


static func _holder(parent: Node3D, a: Vector2, b: Vector2, mid: Vector2) -> Node3D:
	var holder: Node3D = Node3D.new()
	holder.position = Vector3(mid.x, 0.0, mid.y)
	holder.rotation.y = -atan2(b.y - a.y, b.x - a.x)
	parent.add_child(holder)
	return holder


## Yerel +Z (duvara dik) binanın içine mi bakıyor: +1 içeri, −1 dışarı. Yerel +Z dünyada (−dy, dx) yönüdür.
static func _inward_sign(layout: OfficeLayout, a: Vector2, b: Vector2, mid: Vector2) -> float:
	var d: Vector2 = (b - a).normalized()
	var normal: Vector2 = Vector2(-d.y, d.x)
	return 1.0 if normal.dot(layout.size * 0.5 - mid) >= 0.0 else -1.0
