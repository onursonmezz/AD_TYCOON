class_name OfficeDressing
extends RefCounted
## Ofisin "giydirilmesi" (M8): mobilya ve sabit eşyalar (masa, sandalye, dönemsel bilgisayar), ofisin önündeki sokak,
## billboard ve duvar posterlerindeki kampanya görselleri. Model varsa .glb (ModelLibrary), yoksa gri kutu.
## OfficeWorld 400 satırı aşmasın diye ayrı; yalnızca okur.

const OUTWARD: Dictionary = {"n": Vector2(0, -1), "s": Vector2(0, 1), "w": Vector2(-1, 0), "e": Vector2(1, 0)}
## Billboard binanın köşesinden bu kadar ötede durur (m).
const BILLBOARD_GAP: float = 2.8

var _visual_root: Node3D
var _visual_sig: String = ""
var _walls: Array[Dictionary] = []
var _billboard_anchor: Transform3D = Transform3D.IDENTITY
var _layout: OfficeLayout


func _m() -> Dictionary:
	return DataDB.data.models


static func color_of(a: Array) -> Color:
	return Color(float(a[0]), float(a[1]), float(a[2]))


static func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var m: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	m.mesh = mesh
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	m.material_override = mat
	m.position = pos
	parent.add_child(m)
	return m


## Bir eşya: model varsa sığdırılmış model, yoksa taban × boy kutusu. base_y: eşyanın oturduğu yükseklik.
## Dönüş: eklenen düğüm ve modelden mi geldiği.
static func thing(parent: Node3D, rel: String, center: Vector2, footprint: Vector2, height: float, color: Color,
		yaw_deg: float = 0.0, base_y: float = 0.0, stretch: bool = false) -> Dictionary:
	var model: Node3D = ModelLibrary.instance(rel, footprint, height, yaw_deg, stretch)
	if model != null:
		model.position = Vector3(center.x, base_y, center.y)
		parent.add_child(model)
		return {"node": model, "model": true}
	var rotated: Vector2 = footprint if absi(roundi(yaw_deg / 90.0)) % 2 == 0 else Vector2(footprint.y, footprint.x)
	var b: MeshInstance3D = box(parent, Vector3(center.x, base_y + height * 0.5, center.y),
		Vector3(rotated.x * 0.9, height, rotated.y * 0.9), color)
	return {"node": b, "model": false}


# --- kurulum ---------------------------------------------------------------------

## walls: OfficeWorld'ün duvar kayıtları; posterler bunlara "poster" anahtarıyla bağlanır (kesik duvarda gizlenir).
func build(parent: Node3D, layout: OfficeLayout, state: SimState, walls: Array[Dictionary]) -> void:
	_layout = layout
	_walls = walls
	_props(parent, layout, state)
	_wall_decor(parent)
	_room_decor(parent)
	OfficeLights.rooms(parent, layout)
	_street(parent, layout)
	OfficeOutdoor.garden(parent, layout, OfficeTown.build(parent, layout, state.office_level))
	_visual_root = Node3D.new()
	_visual_root.name = "KeyVisuals"
	parent.add_child(_visual_root)
	_visual_sig = ""
	refresh_visuals(state)


func _props(parent: Node3D, layout: OfficeLayout, state: SimState) -> void:
	var data: GameData = DataDB.data
	var props: Dictionary = _m()["props"]
	var dry: bool = GameState.sim.build.plants_dry(state)
	var equip: Dictionary = _m()["equipment"].get(state.hardware, {})
	for prop: Dictionary in layout.props:
		var pr: Rect2 = prop["rect"]
		if prop["kind"] == "furniture":
			var def: Dictionary = data.furniture[prop["id"]]
			var withered: bool = dry and def["decor"] == "plant"
			var col: Color = color_of(_m()["dry_plant_color"]) if withered else color_of(def["color"])
			var t: Dictionary = thing(parent, str(def.get("model", "")), pr.get_center(),
				Vector2(float(def["size"][0]), float(def["size"][1])), float(def["height"]), col, -90.0 * int(prop.get("rot", 0)),
				float(def.get("mount_y", 0.0)))
			if withered and bool(t["model"]):
				ModelLibrary.multiply(t["node"], color_of(_m()["dry_plant_multiply"]))
			continue
		if prop["kind"] == "counter" and props.has("kitchen_sink"):
			_counter(parent, pr, props)
			continue
		var def2: Dictionary = props[prop["kind"]]
		var h: float = float(def2["height"])
		# OF-2: adanın kuzey sırası ters (180°); S5: kurucunun masası ekibe dönük (90°). turn yoksa flip'ten.
		var turn: float = float(prop.get("turn", 180.0 if bool(prop.get("flip", false)) else 0.0))
		var seat_dir: Vector2 = OfficeLights.turned(Vector2(0, 1), turn)  # masadan sandalyeye
		var unrotated: Vector2 = pr.size if int(turn) % 180 == 0 else Vector2(pr.size.y, pr.size.x)
		# K-165: bazı eşyalar (kanepe) karakterlere göre küçük kalıyordu; görüntüde büyür, arkası duvarda kalır
		# (merkez odaya doğru kayar). Düzendeki engel kutusu değişmez.
		var grow: float = float(def2.get("grow", 1.0))
		var at: Vector2 = pr.get_center() + seat_dir * unrotated.y * (grow - 1.0) * 0.5
		thing(parent, str(def2["model"]), at, unrotated * grow, h * grow, color_of(def2["color"]), float(def2.get("yaw", 0.0)) + turn)
		if prop["kind"] == "desk":
			var chair: Dictionary = props["chair"]
			var pull: float = float(def2.get("seat_pull", 0.0))
			thing(parent, str(chair["model"]), pr.get_center() + seat_dir * (OfficeLayout.SEAT_OFFSET - pull - 0.1),
				_v2(chair["size"]), float(chair["height"]), color_of(chair["color"]), float(chair.get("yaw", 0.0)) + turn)
			if not equip.is_empty():
				thing(parent, str(equip["model"]), pr.get_center() + seat_dir * float(def2.get("equip_toward_seat", -0.1)), _v2(equip["size"]),
					float(equip["height"]), color_of(equip["color"]), turn, h)
			OfficeLights.desk_lamp(parent, pr, h, turn)


## Mutfak tezgâhı: tezgâh modüllere bölünür; ortadaki lavabolu dolap, diğerleri düz tezgâh.
func _counter(parent: Node3D, pr: Rect2, props: Dictionary) -> void:
	var sink: Dictionary = props["kitchen_sink"]
	var unit: float = float(sink["size"][0])
	var n: int = maxi(1, roundi(pr.size.x / unit))
	var w: float = pr.size.x / n
	# Tek lavabo ortada; kalan modüller düz tezgâh (aynı renk ve yükseklikte kutu). Önceden her modül lavaboydu.
	var mid: int = n / 2
	# K-166: lavabo ve tezgâh karakterlere göre küçük kalıyordu; görüntüde grow kadar büyür (boy ve derinlik), arkası
	# duvarda kalır, odaya doğru taşar. Düzendeki engel kutusu değişmez.
	var grow: float = float(sink.get("grow", 1.0))
	var h: float = float(sink["height"]) * grow
	var depth: float = pr.size.y * grow
	var cy: float = pr.get_center().y + pr.size.y * (grow - 1.0) * 0.5
	# Lavabo modülü tam doldurur (orantılı sığdırınca yanındaki tezgâhtan alçak ve dar kalıyordu).
	# Modelin boyuna musluk da dahil: tezgâh yüzeyi top_ratio kadar yükseklikte, yan tezgâhlarla aynı hizaya gelsin.
	thing(parent, str(sink["model"]), Vector2(pr.position.x + w * (mid + 0.5), cy), Vector2(w, depth),
		h / float(sink["top_ratio"]), color_of(sink["color"]), 0.0, 0.0, true)
	var top: Color = color_of(sink["counter_color"])
	var body: Color = color_of(sink["cabinet_color"])
	var slab: float = float(sink["top_thickness"])
	for side: Vector2i in [Vector2i(0, mid), Vector2i(mid + 1, n)]:
		var span: float = w * (side.y - side.x)
		if span <= 0.0:
			continue
		var cx: float = pr.position.x + w * side.x + span * 0.5
		# Yan modüller: dolap gövdesi, kapak araları, kulplar ve taşkın tezgâh tablası (lavabo dolabıyla aynı dil).
		box(parent, Vector3(cx, (h - slab) * 0.5, cy - 0.02), Vector3(span - 0.02, h - slab, depth * 0.9), body)
		box(parent, Vector3(cx, h - slab * 0.5, cy), Vector3(span, slab, depth), top)
		box(parent, Vector3(cx, 0.05, cy + depth * 0.43), Vector3(span - 0.02, 0.1, 0.04), top)
		var doors: int = maxi(1, roundi(span / float(sink["door_width"])))
		for d: int in doors:
			var dx: float = cx - span * 0.5 + (d + 0.5) * span / doors
			box(parent, Vector3(dx - span / doors * 0.5, (h - slab) * 0.5, cy + depth * 0.43), Vector3(0.02, h - slab - 0.2, 0.02), top)
			box(parent, Vector3(dx + span / doors * 0.25, h - slab - 0.22, cy + depth * 0.44), Vector3(0.1, 0.025, 0.03), color_of(sink["handle_color"]))


## Duvar süsleri (G3): altıgen raf ve çıtalı panel, uzun dış duvarlarda posterin (duvar ortası) yanına,
## sırayla dönüşümlü asılır. Önünde boylu eşya varsa o duvar atlanır. Duvar kesilince posterler gibi gizlenir.
func _wall_decor(parent: Node3D) -> void:
	var cfg: Dictionary = _m()["wall_decor"]
	var decor: Dictionary = _m()["decor"]
	var items: Array = cfg["items"]
	var candidates: Array[Dictionary] = []
	for w: Dictionary in _walls:
		if bool(w["outer"]) and float(w["length"]) >= float(cfg["min_wall_length"]):
			candidates.append(w)
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["length"]) > float(b["length"]))
	var placed: int = 0
	for w: Dictionary in candidates:
		if placed >= int(cfg["max"]):
			break
		var def: Dictionary = decor[str(items[placed % items.size()])]
		var fp: Vector2 = _v2(def["size"])
		var inward: Vector2 = -(OUTWARD[w["side"]] as Vector2)
		var along: Vector2 = Vector2(inward.y, -inward.x)
		var spot: Vector2 = (w["mid"] as Vector2) + along * float(w["length"]) * float(cfg["offset_ratio"])
		var pos: Vector2 = spot + inward * (OfficeWorld.WALL_THICKNESS * 0.5 + fp.y * 0.5 + 0.01)
		var clear: float = float(cfg["clearance"])
		var area: Rect2 = Rect2(spot + inward * clear * 0.5, Vector2.ZERO).grow_individual(
			absf(along.x) * fp.x * 0.5 + absf(inward.x) * clear * 0.5, absf(along.y) * fp.x * 0.5 + absf(inward.y) * clear * 0.5,
			absf(along.x) * fp.x * 0.5 + absf(inward.x) * clear * 0.5, absf(along.y) * fp.x * 0.5 + absf(inward.y) * clear * 0.5)
		if _blocked(area, float(cfg["bottom"])):
			continue
		var t: Dictionary = thing(parent, str(def["model"]), pos, fp, float(def["height"]), color_of(def["color"]),
			rad_to_deg(atan2(inward.x, inward.y)), float(cfg["bottom"]))
		w["decor"] = t["node"]
		placed += 1


## Oda köşelerine kendiliğinden saksı (B3): odalar boş görünmesin. Yalnızca görünüş; simülasyona ve yürüme ızgarasına
## girmez. Köşe boşsa (eşya, masa, duvar yoksa) konur; kapı ağzındaki köşeler atlanır. Ayarlar models.json "room_decor".
func _room_decor(parent: Node3D) -> void:
	var cfg: Dictionary = _m().get("room_decor", {})
	if cfg.is_empty():
		return
	var items: Array = cfg["items"]
	var inset: float = float(cfg["inset"])
	var placed: int = 0
	for room: Dictionary in _layout.rooms:
		if not (cfg["rooms"] as Array).has(str(room["type"])):
			continue
		var r: Rect2 = room["rect"]
		var corners: Array[Vector2] = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
		var in_room: int = 0
		for i: int in corners.size():
			if in_room >= int(cfg["max_per_room"]):
				break
			var def: Dictionary = (_m()["decor"] as Dictionary).get(str(items[(placed + i) % items.size()]), {})
			if def.is_empty():
				continue
			var fp: Vector2 = _v2(def["size"])
			var c: Vector2 = corners[i]
			var center: Vector2 = c + Vector2(inset if c.x <= r.position.x + 0.01 else -inset, inset if c.y <= r.position.y + 0.01 else -inset)
			var area: Rect2 = Rect2(center - fp * 0.5, fp)
			# Yürüme ızgarası duvar diplerini hep dolu sayar; burada yalnızca eşya kutularına ve kapılara bakılır.
			if _overlaps_prop(area.grow(float(cfg["clearance"]))) or _near_entrance(center, float(cfg["door_clearance"])):
				continue
			thing(parent, str(def["model"]), center, fp, float(def["height"]), color_of(def["color"]), 45.0 * float(i))
			in_room += 1
			placed += 1


func _overlaps_prop(area: Rect2) -> bool:
	for prop: Dictionary in _layout.props:
		if (prop["rect"] as Rect2).intersects(area):
			return true
	for d: Dictionary in _layout.desks:
		if Rect2((d["seat"] as Vector2) - Vector2(0.4, 0.4), Vector2(0.8, 0.8)).intersects(area):
			return true
	return false


## Nokta, binanın girişine ya da bir kapıya fazla yakın mı (köşe saksısı yolu kapatmasın).
func _near_entrance(p: Vector2, keep: float) -> bool:
	if p.distance_to(_layout.entrance) < keep:
		return true
	for room: Dictionary in _layout.rooms:
		var r: Rect2 = room["rect"]
		var doors: Dictionary = {"n": Vector2(r.get_center().x, r.position.y), "s": Vector2(r.get_center().x, r.end.y),
			"w": Vector2(r.position.x, r.get_center().y), "e": Vector2(r.end.x, r.get_center().y)}
		var door: Vector2 = doors.get(str(room["door"]), Vector2.INF)
		if p.distance_to(door) < keep:
			return true
	return false


## Alanda, verilen yükseklikten uzun bir eşya var mı (duvar süsü onun içine girmesin).
func _blocked(area: Rect2, above: float) -> bool:
	var props: Dictionary = _m()["props"]
	for prop: Dictionary in _layout.props:
		if not (prop["rect"] as Rect2).intersects(area):
			continue
		var h: float = float(DataDB.data.furniture[prop["id"]]["height"]) if prop["kind"] == "furniture" \
			else float(props[prop["kind"]]["height"])
		if h > above:
			return true
	return false


static func _v2(a: Array) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))


## Girişin önündeki kaldırımda ağaçlar, lambalar, bank; köşede billboard (GDD 21.1, 21.4).
func _street(parent: Node3D, layout: OfficeLayout) -> void:
	var cfg: Dictionary = _m()["street_layout"]
	var street: Dictionary = _m()["street"]
	var side: String = OfficeOutdoor.entrance_side(layout)
	var n: Vector2 = OUTWARD[side]
	var t: Vector2 = Vector2(-n.y, n.x).abs()
	var edge_len: float = layout.size.x if t.x > 0.5 else layout.size.y
	var mid: Vector2 = layout.size * 0.5 + n * (layout.size * 0.5).dot(n.abs())
	var sw: float = float(cfg["sidewalk_width"])
	var length: float = edge_len + 12.0
	var yaw: float = rad_to_deg(atan2(n.x, n.y))
	# Kaldırım ve yol şeritlerini mahalle (TownStreets, K-162) çizer; burada binanın önündeki ağaç, lamba ve bank.
	# Kaldırım yoldan yüksek: üstündeki her şey onun üstünde durur.
	var top: float = TownStreets.sidewalk_top()
	var step: float = float(cfg["tree_step"])
	var k: int = 0
	var x: float = -length * 0.5 + step * 0.5
	while x < length * 0.5:
		if absf(x) > 3.5 and absf(x - (edge_len * 0.5 + BILLBOARD_GAP)) > 2.5:
			var p: Vector2 = mid + t * x + n * (sw - 0.6)
			var key: String = "lamp" if k % int(cfg["lamp_every"]) == 1 else "tree"
			var d: Dictionary = street[key]
			thing(parent, str(d["model"]), p, _v2(d["size"]), float(d["height"]), color_of(d["color"]), yaw, top)
			k += 1
		x += step
	var bench: Dictionary = street["bench"]
	thing(parent, str(bench["model"]), mid - t * 2.5 + n * (sw * 0.5), _v2(bench["size"]), float(bench["height"]),
		color_of(bench["color"]), yaw, top)
	OfficeOutdoor.greenery(parent, layout, mid, n, t, edge_len, yaw, top)
	# Billboard: binanın köşesinin ötesinde, kaldırımda, yola bakar.
	var bb: Dictionary = street["billboard"]
	var bb_pos: Vector2 = mid + t * (edge_len * 0.5 + BILLBOARD_GAP) + n * (sw * 0.5)
	var panel: Array = cfg["billboard_panel"]
	var bottom: float = float(cfg["billboard_panel_bottom"])
	var t_bb: Dictionary = thing(parent, str(bb["model"]), bb_pos, _v2(bb["size"]), float(bb["height"]), color_of(bb["color"]), yaw,
		top)
	if not bool(t_bb["model"]):
		# Yedek: kutu yerine iki direk ve çerçeve (panel önde görünsün).
		(t_bb["node"] as Node).queue_free()
		var frame: Node3D = Node3D.new()
		frame.position = Vector3(bb_pos.x, top, bb_pos.y)
		frame.rotation.y = deg_to_rad(yaw)
		parent.add_child(frame)
		var c: Color = color_of(bb["color"])
		for sx: float in [-1.0, 1.0]:
			box(frame, Vector3(sx * float(panel[0]) * 0.35, bottom * 0.5, -0.05), Vector3(0.15, bottom, 0.15), c)
		box(frame, Vector3(0.0, bottom + float(panel[1]) * 0.5, -0.08), Vector3(float(panel[0]) + 0.2, float(panel[1]) + 0.2, 0.12), c)
	_billboard_anchor = Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)),
		Vector3(bb_pos.x, top + bottom + float(panel[1]) * 0.5, bb_pos.y) + Vector3(n.x, 0.0, n.y) * 0.05)


# --- kampanya görselleri ----------------------------------------------------------

## Biten/yayındaki kampanyalar ya da ödüller değiştiyse billboard ve posterleri yeniden çizer.
func refresh_visuals(state: SimState) -> void:
	if _visual_root == null or not is_instance_valid(_visual_root):
		return
	var bb_camp: Dictionary = KeyVisual.billboard_campaign(state)
	var sig: String = "%s|%d|%d|%s" % [str(bb_camp.get("id", "")), state.finished.size(), state.award_history.size(),
		TranslationServer.get_locale()]
	if sig == _visual_sig:
		return
	_visual_sig = sig
	for child: Node in _visual_root.get_children():
		child.queue_free()
	for w: Dictionary in _walls:
		w.erase("poster")
	var kv: Dictionary = _m()["key_visual"]
	var awarded: Dictionary = KeyVisual.awarded_campaigns(state)
	var cfg: Dictionary = _m()["street_layout"]
	var panel: Vector2 = _v2(cfg["billboard_panel"])
	var bb: MeshInstance3D = _panel(KeyVisual.spec(DataDB.data, bb_camp, awarded), Vector2i(_v2(kv["pixels"])), panel)
	bb.transform = _billboard_anchor
	_poster_walls(state, awarded, kv)
	_visual_root.add_child(bb)


func _poster_walls(state: SimState, awarded: Dictionary, kv: Dictionary) -> void:
	var cfg: Dictionary = _m()["posters"]
	var candidates: Array[Dictionary] = []
	for w: Dictionary in _walls:
		if bool(w["outer"]) and float(w["length"]) >= float(cfg["min_wall_length"]):
			candidates.append(w)
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["length"]) > float(b["length"]))
	var camps: Array[Dictionary] = KeyVisual.poster_campaigns(state, mini(int(cfg["max"]), candidates.size()))
	var size: Vector2 = _v2(cfg["size"])
	for i: int in camps.size():
		var w: Dictionary = candidates[i]
		var inward: Vector2 = -(OUTWARD[w["side"]] as Vector2)
		var spec: Dictionary = KeyVisual.spec(DataDB.data, camps[i], awarded)
		var holder: Node3D = Node3D.new()
		var mid: Vector2 = w["mid"]
		var pos: Vector2 = mid + inward * (OfficeWorld.WALL_THICKNESS * 0.5 + 0.03)
		holder.position = Vector3(pos.x, float(cfg["center_height"]), pos.y)
		holder.rotation.y = atan2(inward.x, inward.y)
		var frame_color: Color = color_of(cfg["award_frame"] if not str(spec["award"]).is_empty() else cfg["frame"])
		box(holder, Vector3(0, 0, -0.005), Vector3(size.x + 0.1, size.y + 0.1, 0.02), frame_color)
		var quad: MeshInstance3D = _panel(spec, Vector2i(_v2(kv["poster_pixels"])), size)
		quad.position.z = 0.01
		holder.add_child(quad)
		_visual_root.add_child(holder)
		w["poster"] = holder


## Görseli çizen SubViewport'u ve onu gösteren düz yüzeyi kurar.
func _panel(spec: Dictionary, px: Vector2i, size: Vector2) -> MeshInstance3D:
	var vp: SubViewport = KeyVisual.make_viewport(spec, px)
	_visual_root.add_child(vp)
	var quad: MeshInstance3D = MeshInstance3D.new()
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = size
	quad.mesh = mesh
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = vp.get_texture()
	quad.material_override = mat
	return quad
