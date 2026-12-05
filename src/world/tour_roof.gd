class_name TourRoof
extends RefCounted
## Ofisin çatısı (K-167): yalnızca gezinti modunda (birinci şahıs) görünür; kuşbakışında bina üstten açık kalır
## (içerisi görünsün). Dört yanı eğimli kırma çatı: saçak taşkını, kiremit dokusu, alın tahtası, oluk, mahya.
## Gölge düşürmez (güneş içeriyi aydınlatmaya devam eder). Ayarlar data/look.json "tour" → "roof".

## Çatıyı kurar ve kökünü döndürür (TourCamera gezinti bitince siler).
## base_y: altındaki katların yüksekliği (K-169: çok katlıda çatı en üst katın üstünde).
static func build(parent: Node3D, size: Vector2, base_y: float = 0.0) -> Node3D:
	var r: Dictionary = TourCamera.cfg()["roof"]
	var walls: Dictionary = WorldLook.cfg()["walls"]
	var root: Node3D = Node3D.new()
	root.name = "TourRoof"
	parent.add_child(root)
	var ov: float = float(r["overhang"])
	var base: float = base_y + float(walls["outer_height"]) + float(walls["trim_height"]) + 0.01
	var x0: float = -ov
	var x1: float = size.x + ov
	var z0: float = -ov
	var z1: float = size.y + ov
	var tan_p: float = tan(deg_to_rad(float(r["pitch"])))
	var along_x: bool = (x1 - x0) >= (z1 - z0)
	var short: float = (z1 - z0) if along_x else (x1 - x0)
	var top: float = base + short * 0.5 * tan_p
	var e: Array[Vector3] = [Vector3(x0, base, z0), Vector3(x1, base, z0), Vector3(x1, base, z1), Vector3(x0, base, z1)]
	var r0: Vector3
	var r1: Vector3
	if along_x:
		r0 = Vector3(x0 + short * 0.5, top, (z0 + z1) * 0.5)
		r1 = Vector3(x1 - short * 0.5, top, (z0 + z1) * 0.5)
	else:
		r0 = Vector3((x0 + x1) * 0.5, top, z0 + short * 0.5)
		r1 = Vector3((x0 + x1) * 0.5, top, z1 - short * 0.5)
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if along_x:
		_quad(st, e[0], e[1], r1, r0)
		_quad(st, e[2], e[3], r0, r1)
		_tri(st, e[3], e[0], r0)
		_tri(st, e[1], e[2], r1)
	else:
		_quad(st, e[3], e[0], r0, r1)
		_quad(st, e[1], e[2], r1, r0)
		_tri(st, e[0], e[1], r0)
		_tri(st, e[2], e[3], r1)
	var tiles: StandardMaterial3D = WorldLook.surface_material({"texture": r["texture"], "tile": r["tile"], "tint": r["tint"]}) \
		if WorldLook.has_surface({"texture": r["texture"]}) else StandardMaterial3D.new()
	if not WorldLook.has_surface({"texture": r["texture"]}):
		tiles.albedo_color = WorldLook.col(r["tint"])
	tiles.cull_mode = BaseMaterial3D.CULL_DISABLED  # saçak altından bakınca da görünsün
	var roof: MeshInstance3D = MeshInstance3D.new()
	roof.mesh = st.commit()
	roof.material_override = tiles
	roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(roof)
	# Alın tahtası ve oluk saçak çevresinde; mahya üstte.
	var fh: float = float(r["fascia_height"])
	var fascia: Color = WorldLook.col(r["fascia"])
	var gutter: Color = WorldLook.col(r["gutter"])
	var w: float = x1 - x0
	var d: float = z1 - z0
	for side: Array in [[Vector3((x0 + x1) * 0.5, 0, z0), Vector3(w, 0, 0.06)], [Vector3((x0 + x1) * 0.5, 0, z1), Vector3(w, 0, 0.06)],
			[Vector3(x0, 0, (z0 + z1) * 0.5), Vector3(0.06, 0, d)], [Vector3(x1, 0, (z0 + z1) * 0.5), Vector3(0.06, 0, d)]]:
		var c: Vector3 = side[0]
		var sz: Vector3 = side[1]
		_box(root, Vector3(c.x, base - fh * 0.5, c.z), Vector3(maxf(sz.x, 0.06), fh, maxf(sz.z, 0.06)), fascia)
		var out: Vector3 = (c - Vector3(size.x * 0.5, 0, size.y * 0.5)) * Vector3(1, 0, 1)
		out = out.normalized() * 0.08
		_box(root, Vector3(c.x + out.x, base - fh - 0.02, c.z + out.z), Vector3(maxf(sz.x, 0.12), 0.1, maxf(sz.z, 0.12)), gutter)
	var mid: Vector3 = (r0 + r1) * 0.5
	var ridge_len: float = r0.distance_to(r1) + 0.3
	_box(root, mid + Vector3(0, 0.05, 0), Vector3(ridge_len if along_x else 0.26, 0.12, 0.26 if along_x else ridge_len),
		WorldLook.col(r["ridge"]))
	return root


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var n: Vector3 = (b - a).cross(c - a).normalized()
	if n.y < 0.0:
		var tmp: Vector3 = b
		b = c
		c = tmp
		n = -n
	for p: Vector3 in [a, b, c]:
		st.set_normal(n)
		st.add_vertex(p)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_tri(st, a, b, c)
	_tri(st, a, c, d)


static func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> void:
	var m: MeshInstance3D = OfficeDressing.box(parent, pos, size, color)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
