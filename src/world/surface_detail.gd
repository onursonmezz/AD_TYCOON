class_name SurfaceDetail
extends RefCounted
## K-180 malzeme dokuları: kodla yapılmış modellerin ortak "palette" malzemesini, renk karesine göre ahşap / metal /
## kumaş… dokusu katan tek bir gölgelendiriciyle değiştirir (surface_detail.gdshader). Dokular
## assets/textures/surfaces/mat_*.png (tools/prepare_textures.gd), kare adları assets/textures/palette_names.json
## (Blender common.write_palette_names), eşleme ve güç data/look.json "surface_detail".
## Model önbelleğe ilk yüklenince bir kez yapılır (ModelLibrary.scene); mesh'ler ortak olduğundan bütün kopyalar alır.

const SHADER: String = "res://src/world/surface_detail.gdshader"
const NAMES: String = "res://assets/textures/palette_names.json"

static var _material: ShaderMaterial = null
static var _ready: bool = false


static func cfg() -> Dictionary:
	return WorldLook.cfg().get("surface_detail", {})


## Bu model yolu dokulanır mı (açık, klasörü listede, yaprak kartlı değil).
static func wants(rel: String) -> bool:
	var c: Dictionary = cfg()
	if c.is_empty() or not bool(c.get("enabled", false)):
		return false
	if DataDB.data.models.get("foliage", {}).has(rel):
		return false
	return (c.get("folders", []) as Array).has(rel.get_slice("/", 0))


## Ortak malzeme; dokular ya da kare adları yoksa null (modeller eski düz renkte kalır).
static func material() -> ShaderMaterial:
	if _ready:
		return _material
	_ready = true
	var c: Dictionary = cfg()
	if c.is_empty() or not FileAccess.file_exists(NAMES):
		return null
	var names: Array = JSON.parse_string(FileAccess.get_file_as_string(NAMES))
	var mats: Dictionary = c["materials"]
	var keys: Array = mats.keys()
	var size: int = int(c["texture_size"])
	var images: Array[Image] = []
	var tiles: PackedFloat32Array = []
	var contrasts: PackedFloat32Array = []
	var means: PackedFloat32Array = []
	var spreads: PackedFloat32Array = []
	var roughs: PackedFloat32Array = []
	var layer_index: Dictionary = {}
	for key: String in keys:
		var m: Dictionary = mats[key]
		var path: String = WorldLook.SURFACES.path_join(str(m["texture"]) + ".png")
		if not ResourceLoader.exists(path):
			continue
		var img: Image = (load(path) as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		img.clear_mipmaps()
		img.convert(Image.FORMAT_L8)
		img.resize(size, size, Image.INTERPOLATE_LANCZOS)
		var stats: Vector2 = _stats(img)
		img.generate_mipmaps()
		layer_index[key] = images.size()
		images.append(img)
		tiles.append(float(m["tile"]))
		contrasts.append(float(m["contrast"]))
		means.append(stats.x)
		spreads.append(stats.y)
		roughs.append(float(m.get("roughness", c["roughness"])))
	if images.is_empty():
		return null
	var layers: PackedInt32Array = []
	layers.resize(64)
	layers.fill(-1)
	var by_color: Dictionary = c["colors"]
	for i: int in mini(names.size(), 64):
		var key: String = str(by_color.get(names[i], ""))
		if layer_index.has(key):
			layers[i] = int(layer_index[key])
	for arr: PackedFloat32Array in [tiles, contrasts, means, spreads, roughs]:
		arr.resize(16)
	var tex: Texture2DArray = Texture2DArray.new()
	tex.create_from_images(images)
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = load(SHADER) as Shader
	mat.resource_name = "palette_detail"
	mat.set_shader_parameter("palette", load(str(c["palette"])) as Texture2D)
	mat.set_shader_parameter("detail", tex)
	mat.set_shader_parameter("layer_of", layers)
	mat.set_shader_parameter("tile_of", tiles)
	mat.set_shader_parameter("contrast_of", contrasts)
	mat.set_shader_parameter("mean_of", means)
	mat.set_shader_parameter("spread_of", spreads)
	mat.set_shader_parameter("roughness_of", roughs)
	mat.set_shader_parameter("base_roughness", float(c["roughness"]))
	mat.set_shader_parameter("blend_sharpness", float(c["blend_sharpness"]))
	_material = mat
	return mat


## Parlaklığın ortalaması ve standart sapması (64×64 küçültülmüş kopyada).
static func _stats(img: Image) -> Vector2:
	var small: Image = img.duplicate() as Image
	small.resize(64, 64, Image.INTERPOLATE_BILINEAR)
	var sum: float = 0.0
	var sq: float = 0.0
	for y: int in 64:
		for x: int in 64:
			var v: float = small.get_pixel(x, y).r
			sum += v
			sq += v * v
	var mean: float = sum / 4096.0
	return Vector2(mean, sqrt(maxf(sq / 4096.0 - mean * mean, 0.0)))


## Paketteki "palette" malzemeli yüzeyleri ortak gölgelendiriciye çevirir. Dönüş: değişen yüzey sayısı.
static func patch(packed: PackedScene, rel: String) -> int:
	if packed == null or not wants(rel):
		return 0
	var mat: ShaderMaterial = material()
	if mat == null:
		return 0
	var root: Node = packed.instantiate()
	var n: int = 0
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (node as MeshInstance3D).mesh
		if mesh == null:
			continue
		for i: int in mesh.get_surface_count():
			var cur: Material = mesh.surface_get_material(i)
			if cur != null and (cur.resource_name == "palette" or cur.resource_name == "palette_detail"):
				mesh.surface_set_material(i, mat)
				n += 1
	root.free()
	return n


## Test ve ayar değişikliği için: malzemeyi yeniden kurdurur.
static func reset() -> void:
	_material = null
	_ready = false
