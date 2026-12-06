class_name ModelLibrary
extends RefCounted
## 3D model kaydı (M8, GDD 21.3): data/furniture.json ve data/models.json'daki yollardan .glb yükler, modeli verilen
## tabana ve boya orantılı sığdırır (taban yerde, ortada). Dosya yoksa null döner; çağıran gri kutu çizer.
## Kural (art/style_bible.md): 1 birim = 1 m, taban Y = 0, ön yüz +Z (Blender'da −Y).

## Test ve ekran turu için: göreli yol → başka bir sahne yolu (ör. kodla üretilmiş deneme modeli).
static var overrides: Dictionary = {}
static var _cache: Dictionary = {}


static func full_path(rel: String) -> String:
	if overrides.has(rel):
		return str(overrides[rel])
	return str(DataDB.data.models.get("root", "res://assets/models/")) + rel


static func exists(rel: String) -> bool:
	return not rel.is_empty() and ResourceLoader.exists(full_path(rel))


static func scene(rel: String) -> PackedScene:
	var path: String = full_path(rel)
	if not _cache.has(path):
		_cache[path] = load(path) as PackedScene if ResourceLoader.exists(path) else null
		SurfaceDetail.patch(_cache[path], rel)  # K-180 malzeme dokuları (bir kez, ortak mesh'lere)
	return _cache[path]


static func clear_cache() -> void:
	_cache.clear()


## Modeli taban (x, z) ve boy içine orantılı sığdırır; yaw derece (0 = ön yüz +Z). Model yoksa null.
## stretch (K-166): her eksende ayrı ölçek; model verilen kutuyu tam doldurur (modüler tezgâh gibi).
static func instance(rel: String, footprint: Vector2, height: float, yaw_deg: float = 0.0, stretch: bool = false) -> Node3D:
	var packed: PackedScene = scene(rel) if not rel.is_empty() else null
	if packed == null:
		return null
	var inner: Node3D = packed.instantiate() as Node3D
	if inner == null:
		return null
	var box: AABB = bounds(inner)
	var wrap: Node3D = Node3D.new()
	wrap.name = rel.get_file().get_basename()
	wrap.add_child(inner)
	if box.size.x <= 0.0001 or box.size.y <= 0.0001 or box.size.z <= 0.0001:
		return wrap
	var s: float = minf(minf(footprint.x / box.size.x, footprint.y / box.size.z), height / box.size.y)
	var sv: Vector3 = Vector3(footprint.x / box.size.x, height / box.size.y, footprint.y / box.size.z) if stretch else Vector3.ONE * s
	inner.scale = sv
	inner.position = Vector3(-(box.position.x + box.size.x * 0.5) * sv.x, -box.position.y * sv.y, -(box.position.z + box.size.z * 0.5) * sv.z)
	_foliage(rel, wrap, inner, box.size * sv)
	wrap.rotation.y = deg_to_rad(yaw_deg)
	return wrap


## Yaprak kartlı bitkiler (K-165/K-166, data/models.json "foliage"): kartlar iki yüzlü çizilir ve içleri bitkinin kendi
## yapraklarıyla dolar: modelin küçültülmüş, döndürülmüş ve biraz koyulaştırılmış kopyaları (iç katmanlar) aynı doku ve
## renkle boşlukları kapatır. Ağaçta tepe tacının içine kabuk renginde dallar uzanır. Oranlar sığdırılmış modelin
## ölçüsüne göre: shells [en, boy, derinlik, dönüş°, koyuluk], pivot_y tepe merkezi; branches [yön°, yükselme°, boy].
static func _foliage(rel: String, wrap: Node3D, inner: Node3D, size: Vector3) -> void:
	var cfg: Dictionary = DataDB.data.models.get("foliage", {}).get(rel, {})
	if cfg.is_empty():
		return
	var parts: Array[Dictionary] = []
	for node: Node in inner.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = node
		if mi.mesh == null:
			continue
		for i: int in mi.mesh.get_surface_count():
			var mat: BaseMaterial3D = mi.mesh.surface_get_material(i) as BaseMaterial3D
			if mat != null:
				mat.cull_mode = BaseMaterial3D.CULL_DISABLED  # önbellekteki ortak malzeme: bir kez yeter
		var xf: Transform3D = mi.transform
		var p: Node = mi.get_parent()
		while p != null and p != wrap:
			if p is Node3D:
				xf = (p as Node3D).transform * xf
			p = p.get_parent()
		parts.append({"mesh": mi.mesh, "xform": xf})
	var pivot: Vector3 = Vector3(0.0, float(cfg.get("pivot_y", 0.5)) * size.y, 0.0)
	for shell: Array in cfg.get("shells", []):
		var shade: float = float(shell[4])
		var shape: Transform3D = Transform3D(Basis(Vector3.UP, deg_to_rad(float(shell[3]))).scaled(
			Vector3(float(shell[0]), float(shell[1]), float(shell[2]))), Vector3.ZERO)
		var around: Transform3D = Transform3D(Basis.IDENTITY, pivot) * shape * Transform3D(Basis.IDENTITY, -pivot)
		for part: Dictionary in parts:
			var mesh: Mesh = part["mesh"]
			var src: BaseMaterial3D = mesh.surface_get_material(0) as BaseMaterial3D
			var m: MeshInstance3D = MeshInstance3D.new()
			m.mesh = mesh
			if src != null:
				var dark: BaseMaterial3D = src.duplicate()
				dark.albedo_color = Color(src.albedo_color.r * shade, src.albedo_color.g * shade, src.albedo_color.b * shade,
					src.albedo_color.a)
				m.material_override = dark
			m.transform = around * (part["xform"] as Transform3D)
			wrap.add_child(m)
	var br: Dictionary = cfg.get("branches", {})
	if br.is_empty():
		return
	var bark: StandardMaterial3D = StandardMaterial3D.new()
	bark.albedo_color = Color(float(br["color"][0]), float(br["color"][1]), float(br["color"][2]))
	bark.roughness = 0.9
	var start: Vector3 = Vector3(0.0, float(br["from_y"]) * size.y, 0.0)
	for b: Array in br["list"]:
		var yaw: float = deg_to_rad(float(b[0]))
		var up: float = deg_to_rad(float(b[1]))
		var length: float = float(b[2]) * size.y
		var dir: Vector3 = Vector3(cos(up) * sin(yaw), sin(up), cos(up) * cos(yaw))
		var cyl: CylinderMesh = CylinderMesh.new()
		cyl.height = length
		cyl.bottom_radius = float(br["radius"]) * size.y
		cyl.top_radius = cyl.bottom_radius * 0.45
		cyl.radial_segments = 6
		cyl.rings = 1
		var m: MeshInstance3D = MeshInstance3D.new()
		m.mesh = cyl
		m.material_override = bark
		m.transform = Transform3D(Basis(Quaternion(Vector3.UP, dir)), start + dir * length * 0.5)
		wrap.add_child(m)


## Sahnedeki bütün mesh'lerin, kökün kendi koordinatlarındaki birleşik kutusu.
static func bounds(root: Node3D) -> AABB:
	return MeshBounds.bounds(root)


static func triangle_count(root: Node) -> int:
	return MeshBounds.triangle_count(root)


## Kuru bitki gibi durumlar için bütün mesh'lere yarı saydam renk katmanı.
## Rengi silmeden çarparak boyar (S6: kuru bitki; yapraklar sararır, ahşap ve saksı kendi rengini korur).
static func multiply(root: Node, color: Color) -> void:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).material_overlay = mat


static func tint(root: Node, color: Color) -> void:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).material_overlay = mat
