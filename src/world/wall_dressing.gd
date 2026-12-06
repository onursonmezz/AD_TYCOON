class_name WallDressing
extends RefCounted
## K-175 duvar giydirme (örnek görsel: Orgo'nun 2026-12-06 hedefi). WallBuilder her duvar parçası için çağırır:
## iç yüzlerde süpürgelik, aplik lamba, bölme duvarlarında çerçeveli tablo; dış duvarda kaide (taban bandı), cephede
## pencereler, giriş cephesinde tenteler ve zemin katta pencere altında çiçek kasaları. Yalnızca görünüş.
## Duvar kesilince boyundan yüksekte kalan parçalar gizlenir (WallBuilder.apply_height "lamps").
## Ayarlar data/look.json "sconce", "wall_art", "facade".

## Dönüş: duvar kesilince gizlenecek düğümler.
static func dress(holder: Node3D, layout: OfficeLayout, seg: Dictionary, a: Vector2, b: Vector2, mid: Vector2,
		length: float, t: float) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var d: Vector2 = (b - a).normalized()
	var normal: Vector2 = Vector2(-d.y, d.x)  # yerel +Z dünyada
	if bool(seg["outer"]):
		var inward: float = WallBuilder._inward_sign(layout, a, b, mid)
		baseboard(holder, length, t, inward)
		out.append_array(_sconces(holder, layout, mid, normal, length, t, inward, true))
		out.append_array(_facade(holder, layout, seg, length, t, -inward))
	else:
		for side: float in [1.0, -1.0]:
			baseboard(holder, length, t, side)
			var art: Node3D = _art(holder, layout, mid, normal, length, t, side)
			if art != null:
				out.append(art)
			out.append_array(_sconces(holder, layout, mid, normal, length, t, side, false))
	return out


## Süpürgelik: duvarın dibinde, yüzden biraz taşan koyu ahşap şerit.
static func baseboard(holder: Node3D, length: float, t: float, side: float) -> void:
	var w: Dictionary = WorldLook.cfg()["walls"]
	var bh: float = float(w["baseboard_height"])
	OfficeDressing.box(holder, Vector3(0, bh * 0.5, side * (t * 0.5 + 0.012)), Vector3(length, bh, 0.024), WorldLook.col(w["baseboard_color"]))


## Yüzün önünde (0,6 m içinde) verilen boydan yüksek eşya var mı (kitaplık, beyaz tahta: tablo/aplik onun içine girmesin).
static func _tall_in_front(layout: OfficeLayout, p: Vector2, inward: Vector2, half: float, above: float) -> bool:
	var area: Rect2 = Rect2(p, Vector2.ZERO).expand(p + inward * 0.6).grow(half)
	var props: Dictionary = DataDB.data.models["props"]
	for prop: Dictionary in layout.props:
		if not (prop["rect"] as Rect2).intersects(area):
			continue
		var h: float = float(DataDB.data.furniture[prop["id"]]["height"]) if prop["kind"] == "furniture" \
			else float(props.get(prop["kind"], {}).get("height", 0.0))
		if h > above:
			return true
	return false


## Aplik lambalar: dış duvarda uçlara yakın iki tane (ortada poster, yanda raf), bölmede aralıklı (ortada tablo).
static func _sconces(holder: Node3D, layout: OfficeLayout, mid: Vector2, normal: Vector2, length: float, t: float,
		side: float, outer: bool) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var c: Dictionary = WorldLook.cfg().get("sconce", {})
	if c.is_empty() or length < float(c["min_wall"]):
		return out
	var inward: Vector2 = normal * side
	var face: Dictionary = WorldLook.face_look(layout, mid + inward * 0.35)
	if str(face["room"]).is_empty() or (c["skip_rooms"] as Array).has(face["room"]):
		return out
	var xs: Array[float] = []
	if outer:
		xs = [-length * float(c["outer_from_center"]), length * float(c["outer_from_center"])]
	else:
		var n: int = maxi(2, int(length / float(c["step"])))
		for i: int in n:
			xs.append(-length * 0.5 + (i + 0.5) * length / n)
	var along: Vector2 = Vector2(normal.y, -normal.x)  # yerel +X dünyada
	var plate: Vector3 = WorldLook.v3(c["plate"])
	var shade: Vector3 = WorldLook.v3(c["shade"])
	for x: float in xs:
		if _tall_in_front(layout, mid + along * x, inward, 0.2, float(c["height"]) - 0.3):
			continue
		var lamp: Node3D = Node3D.new()
		lamp.position = Vector3(x, float(c["height"]), side * (t * 0.5 + plate.z * 0.5))
		holder.add_child(lamp)
		OfficeDressing.box(lamp, Vector3.ZERO, plate, WorldLook.col(c["plate_color"]))
		var bulb: MeshInstance3D = OfficeDressing.box(lamp, Vector3(0, 0.02, side * (plate.z * 0.5 + shade.z * 0.5)), shade,
			WorldLook.col(c["shade_color"]))
		var mat: StandardMaterial3D = bulb.material_override as StandardMaterial3D
		mat.emission_enabled = true
		mat.emission = WorldLook.col(c["shade_color"])
		mat.emission_energy_multiplier = float(c["glow"])
		out.append(lamp)
	return out


## Bölme duvarının bir yüzünün ortasında çerçeveli tablo (üç resimden biri, yerine göre hep aynısı).
static func _art(holder: Node3D, layout: OfficeLayout, mid: Vector2, normal: Vector2, length: float, t: float,
		side: float) -> Node3D:
	var c: Dictionary = WorldLook.cfg().get("wall_art", {})
	if c.is_empty() or length < float(c["min_wall"]):
		return null
	var inward: Vector2 = normal * side
	var face: Dictionary = WorldLook.face_look(layout, mid + inward * 0.35)
	if str(face["room"]).is_empty() or (c["skip_rooms"] as Array).has(face["room"]):
		return null
	if _tall_in_front(layout, mid, inward, 0.55, float(c["bottom"])):
		return null
	var items: Array = c["items"]
	var key: String = str(items[absi(roundi(mid.x * 7.0 + mid.y * 3.0 + side)) % items.size()])
	var def: Dictionary = DataDB.data.models["decor"][key]
	var node: Node3D = Node3D.new()
	node.position = Vector3(0, float(c["bottom"]), side * (t * 0.5 + 0.03))
	node.rotation.y = 0.0 if side > 0.0 else PI  # model ön yüzü yerel +Z'ye bakar: odaya çevir
	holder.add_child(node)
	OfficeDressing.thing(node, str(def["model"]), Vector2.ZERO, WorldLook.v2(def["size"]), float(def["height"]),
		OfficeDressing.color_of(def["color"]))
	return node


## Dış cephe: kaide bandı; pencereler (cephe boyunca aralıklı, giriş cephesinde üstlerinde tente); zemin katta pencere
## altında yerde çiçek kasası. out_side: dışa bakan yerel Z işareti.
static func _facade(holder: Node3D, layout: OfficeLayout, seg: Dictionary, length: float, t: float, out_side: float) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var f: Dictionary = WorldLook.cfg().get("facade", {})
	if f.is_empty():
		return out
	var ph: float = float(f["plinth_height"])
	OfficeDressing.box(holder, Vector3(0, ph * 0.5, out_side * (t * 0.5 + float(f["plinth_proud"]) * 0.5)),
		Vector3(length + float(f["plinth_proud"]) * 2.0, ph, float(f["plinth_proud"])), WorldLook.col(f["plinth_color"]))
	var n: int = int(length / float(f["window_step"]))
	if n <= 0:
		return out
	var win: Dictionary = DataDB.data.models["decor"]["window"]
	var awn: Dictionary = DataDB.data.models["decor"]["awning"]
	var street: bool = str(seg["side"]) == OfficeOutdoor.entrance_side(layout)
	for i: int in n:
		var x: float = -length * 0.5 + (i + 0.5) * length / n
		var holder_win: Node3D = Node3D.new()
		holder_win.position = Vector3(x, float(f["window_bottom"]), out_side * (t * 0.5 + 0.02))
		holder_win.rotation.y = 0.0 if out_side > 0.0 else PI  # model ön yüzü dışarı
		holder.add_child(holder_win)
		OfficeDressing.thing(holder_win, str(win["model"]), Vector2.ZERO, WorldLook.v2(win["size"]), float(win["height"]),
			OfficeDressing.color_of(win["color"]))
		if street:
			OfficeDressing.thing(holder_win, str(awn["model"]), Vector2(0, float(awn["size"][1]) * 0.5), WorldLook.v2(awn["size"]), float(awn["height"]),
				OfficeDressing.color_of(awn["color"]), 0.0, float(win["height"]) + 0.05)
		out.append(holder_win)
		if layout.floor == 0:
			var box: Dictionary = DataDB.data.furniture["flower_box"]
			var fb: Node3D = Node3D.new()
			fb.position = Vector3(x, 0.0, out_side * (t * 0.5 + float(f["plinth_proud"]) + 0.3))
			fb.rotation.y = holder_win.rotation.y
			holder.add_child(fb)
			OfficeDressing.thing(fb, str(box["model"]), Vector2.ZERO, Vector2(1.0, 0.5), float(box["height"]),
				OfficeDressing.color_of(box["color"]))
	return out
