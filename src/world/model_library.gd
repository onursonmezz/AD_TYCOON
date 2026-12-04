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
	return _cache[path]


static func clear_cache() -> void:
	_cache.clear()


## Modeli taban (x, z) ve boy içine orantılı sığdırır; yaw derece (0 = ön yüz +Z). Model yoksa null.
static func instance(rel: String, footprint: Vector2, height: float, yaw_deg: float = 0.0) -> Node3D:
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
	inner.scale = Vector3.ONE * s
	inner.position = Vector3(-(box.position.x + box.size.x * 0.5) * s, -box.position.y * s, -(box.position.z + box.size.z * 0.5) * s)
	_foliage(rel, wrap, inner, box.size * s)
	wrap.rotation.y = deg_to_rad(yaw_deg)
	return wrap


## Yaprak kartlı bitkiler (K-165, data/models.json "foliage"): kartlar iki yüzlü çizilir (arkadan bakınca kaybolmasın)
## ve tepe/gövdenin içine koyu yeşil dolgu kütleleri konur (yapraklar arasından boşluk görünmesin). Dolgu konumu ve
## boyu sığdırılmış modelin ölçüsüne oranla: [x, y, z, en, boy, derinlik] (y tabandan).
static func _foliage(rel: String, wrap: Node3D, inner: Node3D, size: Vector3) -> void:
	var cfg: Dictionary = DataDB.data.models.get("foliage", {}).get(rel, {})
	if cfg.is_empty():
		return
	for node: Node in inner.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (node as MeshInstance3D).mesh
		if mesh == null:
			continue
		for i: int in mesh.get_surface_count():
			var mat: BaseMaterial3D = mesh.surface_get_material(i) as BaseMaterial3D
			if mat != null:
				mat.cull_mode = BaseMaterial3D.CULL_DISABLED  # önbellekteki ortak malzeme: bir kez yeter
	var fill: StandardMaterial3D = StandardMaterial3D.new()
	fill.albedo_color = Color(float(cfg["color"][0]), float(cfg["color"][1]), float(cfg["color"][2]))
	fill.roughness = 1.0
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 12
	sphere.rings = 6
	for blob: Array in cfg["fill"]:
		var m: MeshInstance3D = MeshInstance3D.new()
		m.mesh = sphere
		m.material_override = fill
		m.position = Vector3(float(blob[0]) * size.x, float(blob[1]) * size.y, float(blob[2]) * size.z)
		m.scale = Vector3(float(blob[3]) * size.x, float(blob[4]) * size.y, float(blob[5]) * size.z)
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
