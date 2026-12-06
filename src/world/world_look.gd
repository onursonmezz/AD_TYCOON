class_name WorldLook
extends RefCounted
## Ofisin görünüşü (G1, docs/art-direction.md 4–7): ortam (ton eşleme, SSAO, SSIL, glow), sıcak güneş ve soğuk dolgu
## ışığı, kamera alan derinliği (tilt-shift), duvar parçaları (yuvarlak dış köşeler), zemin desenleri.
## Sayılar data/look.json'da; ince ayar için kod gerekmez.

static var _floor_textures: Dictionary = {}
const SURFACES: String = "res://assets/textures/surfaces"


static func cfg() -> Dictionary:
	return DataDB.data.raw.get("look.json", {})


static func col(a: Array, alpha: float = 1.0) -> Color:
	return Color(float(a[0]), float(a[1]), float(a[2]), alpha)


# --- ortam ve ışık -----------------------------------------------------------------

static func make_environment() -> WorldEnvironment:
	var c: Dictionary = cfg()["environment"]
	var e: Environment = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = col(c["background"])
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = col(c["ambient_color"])
	e.ambient_light_energy = float(c["ambient_energy"])
	e.tonemap_mode = {"aces": Environment.TONE_MAPPER_ACES, "agx": Environment.TONE_MAPPER_AGX}.get(str(c["tonemap"]),
		Environment.TONE_MAPPER_FILMIC)
	e.tonemap_exposure = float(c["exposure"])
	e.tonemap_white = float(c["white"])
	var ao: Dictionary = c["ssao"]
	e.ssao_enabled = bool(ao["enabled"])
	e.ssao_radius = float(ao["radius"])
	e.ssao_intensity = float(ao["intensity"])
	e.ssao_power = float(ao["power"])
	e.ssao_detail = float(ao["detail"])
	var il: Dictionary = c["ssil"]
	e.ssil_enabled = bool(il["enabled"])
	e.ssil_radius = float(il["radius"])
	e.ssil_intensity = float(il["intensity"])
	var gl: Dictionary = c["glow"]
	e.glow_enabled = bool(gl["enabled"])
	e.glow_intensity = float(gl["intensity"])
	e.glow_strength = float(gl["strength"])
	e.glow_bloom = float(gl["bloom"])
	e.glow_hdr_threshold = float(gl["hdr_threshold"])
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	var adj: Dictionary = c["adjustments"]
	e.adjustment_enabled = true
	e.adjustment_brightness = float(adj["brightness"])
	e.adjustment_contrast = float(adj["contrast"])
	e.adjustment_saturation = float(adj["saturation"])
	if c.has("grade"):
		e.adjustment_color_correction = _grade(c["grade"])
	if c.has("fog"):
		_fog(e, c["fog"])
	WorldQuality.apply_environment(e)
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = e
	return we


static func make_sun() -> DirectionalLight3D:
	var s: Dictionary = cfg()["sun"]
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.light_color = col(s["color"])
	sun.light_energy = float(s["energy"])
	sun.rotation_degrees = Vector3(float(s["pitch"]), float(s["yaw"]), 0.0)
	sun.shadow_enabled = true
	sun.shadow_blur = float(s["shadow_blur"])
	# K-174: güneşin görünen boyu (derece): gölge kenarları uzaklaştıkça yumuşar.
	sun.light_angular_distance = float(s.get("angular_distance", 0.0))
	sun.shadow_opacity = float(s["shadow_opacity"])
	sun.shadow_bias = float(s["shadow_bias"])
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = float(s["shadow_max_distance"])
	return sun


## Gölgesiz, soğuk dolgu ışığı: gölgeli yüzler simsiyah olmasın, hafif mavi-yeşil kalsın.
static func make_fill() -> DirectionalLight3D:
	var f: Dictionary = cfg()["fill"]
	var l: DirectionalLight3D = DirectionalLight3D.new()
	l.light_color = col(f["color"])
	l.light_energy = float(f["energy"])
	l.rotation_degrees = Vector3(float(f["pitch"]), float(f["yaw"]), 0.0)
	l.shadow_enabled = false
	return l


## Tilt-shift: odak ofisin ortası; uzaklaştıkça yumuşak bulanıklık (kamera mesafesi değişince güncellenir).
static func apply_camera(camera: Camera3D, distance: float) -> void:
	var c: Dictionary = cfg()["camera"]
	var attrs: CameraAttributesPractical = camera.attributes as CameraAttributesPractical
	if attrs == null:
		attrs = CameraAttributesPractical.new()
		camera.attributes = attrs
	var far: Dictionary = c["dof_far"]
	attrs.dof_blur_far_enabled = bool(far["enabled"]) and WorldQuality.dof()
	attrs.dof_blur_far_distance = distance * float(far["distance_factor"])
	attrs.dof_blur_far_transition = distance * float(far["transition_factor"])
	attrs.dof_blur_amount = float(far["amount"])
	var near: Dictionary = c["dof_near"]
	attrs.dof_blur_near_enabled = bool(near["enabled"]) and WorldQuality.dof()
	# Yakın bulanıklık kamera mesafesine göre (maket hissi: ekranın alt kenarı da hafif yumuşar).
	attrs.dof_blur_near_distance = distance * float(near["distance_factor"]) if near.has("distance_factor") else float(near["distance"])
	attrs.dof_blur_near_transition = distance * float(near["transition_factor"]) if near.has("transition_factor") else float(near["transition"])
	# Sis kamerayla uzaklaşır (K-160): büyük ofiste en uzaktan bakınca da ofis ve mahalle sisin içinde kaybolmasın.
	var f: Dictionary = cfg()["environment"]["fog"]
	if f.has("follow_begin") and camera.is_inside_tree():
		var env: Environment = camera.get_world_3d().environment
		if env != null:
			env.fog_depth_begin = maxf(float(f["begin"]), distance * float(f["follow_begin"]))
			env.fog_depth_end = maxf(float(f["end"]), distance * float(f["follow_end"]))


## Kenar kararması (vinyet): 3D görüntünün üstüne yarı saydam radyal katman.
static func make_vignette() -> ColorRect:
	var v: Dictionary = cfg()["vignette"]
	var shader: Shader = Shader.new()
	shader.code = """
shader_type canvas_item;
uniform float strength = 0.3;
uniform float radius = 0.85;
uniform vec3 tint = vec3(0.06, 0.1, 0.07);
void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.0, 0.75);
	float d = length(p) * 1.6;
	float k = smoothstep(radius * 0.55, radius, d);
	COLOR = vec4(tint, k * strength);
}
"""
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("strength", float(v["strength"]))
	mat.set_shader_parameter("radius", float(v["radius"]))
	if v.has("color"):
		var vc: Color = col(v["color"])
		mat.set_shader_parameter("tint", Vector3(vc.r, vc.g, vc.b))
	var r: ColorRect = ColorRect.new()
	r.material = mat
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


# --- zemin ----------------------------------------------------------------------

## Oda türüne göre desenli zemin malzemesi: tahta (planks), karo (tiles), halı (carpet), beton (concrete).
## Dünya koordinatına göre desen (triplanar), böylece her oda boyunda aynı ölçek.
static func ground_material() -> StandardMaterial3D:
	var g: Dictionary = cfg()["ground"]
	return surface_material(g) if has_surface(g) else pattern_material(g["grass"], str(g.get("pattern", "concrete")), 0.08)


static func floor_material(room_type: String) -> StandardMaterial3D:
	var f: Dictionary = cfg()["floors"].get(room_type, {"color": [0.8, 0.8, 0.8], "pattern": "concrete"})
	if has_surface(f):
		return surface_material(f)
	return pattern_material(f["color"], str(f["pattern"]), 0.5 if str(f["pattern"]) == "planks" else 0.6)


## Görsel AI dokusu (assets/textures/surfaces/<texture>.png, tools/prepare_textures.gd) tanımlı ve dosyası var mı.
static func has_surface(entry: Dictionary) -> bool:
	return entry.has("texture") and ResourceLoader.exists(SURFACES.path_join(str(entry["texture"]) + ".png"))


## Dokulu yüzey: dünya koordinatında döşenir (tile = bir tekrarın metre cinsinden boyu); tint varsa dokuyu boyar.
static func surface_material(entry: Dictionary) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = WorldQuality.mipmapped(SURFACES.path_join(str(entry["texture"]) + ".png"))
	mat.albedo_color = col(entry["tint"]) if entry.has("tint") else Color.WHITE
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3.ONE / maxf(0.1, float(entry.get("tile", 2.0)))
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.roughness = 0.9
	return mat


static func pattern_material(color: Array, pattern: String, scale: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = col(color)
	mat.albedo_texture = _pattern(pattern)
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3.ONE * scale
	mat.roughness = 0.85
	return mat


static func _pattern(kind: String) -> ImageTexture:
	if _floor_textures.has(kind):
		return _floor_textures[kind]
	if kind == "grass":
		# Dikişsiz gürültü: tekrar eden kare izi olmasın.
		var noise: FastNoiseLite = FastNoiseLite.new()
		noise.seed = 7
		noise.frequency = 0.035
		noise.fractal_octaves = 4
		var nimg: Image = noise.get_seamless_image(256, 256)
		nimg.convert(Image.FORMAT_RGB8)
		for y: int in 256:
			for x: int in 256:
				var g: float = 0.72 + 0.45 * nimg.get_pixel(x, y).r
				nimg.set_pixel(x, y, Color(g, g, g))
		var gtex: ImageTexture = ImageTexture.create_from_image(nimg)
		_floor_textures[kind] = gtex
		return gtex
	var n: int = 128
	var img: Image = Image.create(n, n, false, Image.FORMAT_RGB8)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = kind.hash()
	for y: int in n:
		for x: int in n:
			var v: float = 1.0
			match kind:
				"planks":
					# 4 tahta sırası; her tahta biraz farklı ton, aralarında koyu derz, kaydırmalı uç birleşimleri.
					var row: int = y * 4 / n
					var offset: int = (row * 37) % n
					var plank: int = ((x + offset) % n) * 2 / n
					var seed_v: float = float((row * 7 + plank * 13) % 5) / 5.0
					v = 0.9 + 0.12 * seed_v + 0.03 * sin(float(x) * 0.35 + row)
					if y % (n / 4) < 2 or (x + offset) % (n / 2) < 2:
						v = 0.62
				"tiles":
					v = 1.0 if (x % (n / 4) > 2 and y % (n / 4) > 2) else 0.78
				"carpet":
					v = 0.93 + 0.07 * rng.randf()
				_:
					v = 0.9 + 0.08 * rng.randf()
			img.set_pixel(x, y, Color(v, v, v))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_floor_textures[kind] = tex
	return tex


# --- duvarlar ---------------------------------------------------------------------

## Duvar parçaları ve kapı kasaları: WallBuilder (K-159).

## Duvar kâğıdı: dış duvarın yanındaki odanın türüne göre look.json "wallpapers" (yoksa boş sözlük, düz renk kalır).
static func wallpaper(layout: OfficeLayout, seg: Dictionary) -> Dictionary:
	if not bool(seg["outer"]):
		return {}
	var mid: Vector2 = ((seg["a"] as Vector2) + (seg["b"] as Vector2)) * 0.5
	var inward: Vector2 = (layout.size * 0.5 - mid).normalized()
	var room: Dictionary = layout.room_at(mid + inward * 0.6)
	if room.is_empty():
		return {}
	var papers: Dictionary = cfg().get("wallpapers", {})
	var entry: Dictionary = papers.get(room["type"], papers.get("default", {}))  # K-175: kâğıtsız odada varsayılan
	return entry if has_surface(entry) else {}


## K-175: bir duvar yüzünün görünüşü p noktasındaki odaya göre: { "color", "paper" (yoksa {}), "room" }.
## Duvar kâğıdı look.json "wallpapers" (oda türü yoksa "default"); renk walls_by_room.
static func face_look(layout: OfficeLayout, p: Vector2) -> Dictionary:
	var w: Dictionary = cfg()["walls"]
	var room: Dictionary = layout.room_at(p)
	var type: String = str(room.get("type", ""))
	var papers: Dictionary = cfg().get("wallpapers", {})
	var paper: Dictionary = papers.get(type, papers.get("default", {})) if not room.is_empty() else {}
	return {"color": col(cfg()["walls_by_room"].get(type, w["color"])), "paper": paper if has_surface(paper) else {},
		"room": type}


## Duvarın iç yüzünün rengi: duvarın yanındaki odanın türüne göre (dış duvar); bölme duvarı krem.
static func wall_color(layout: OfficeLayout, seg: Dictionary) -> Color:
	var w: Dictionary = cfg()["walls"]
	if not bool(seg["outer"]):
		return col(w["color"])
	var mid: Vector2 = ((seg["a"] as Vector2) + (seg["b"] as Vector2)) * 0.5
	var inward: Vector2 = (layout.size * 0.5 - mid).normalized()
	var room: Dictionary = layout.room_at(mid + inward * 0.6)
	if room.is_empty():
		return col(w["color"])
	return col(cfg()["walls_by_room"].get(room["type"], w["color"]))


# --- renk derecelendirme ve sis (B2) -------------------------------------------------

## Renk derecelendirme: her kanal için ton eğrisi (gölge → orta → parlak). Gölgeleri hafif soğuk ve kaldırılmış,
## parlakları sıcak yapar; "minyatür" sıcaklığını tek yerden ayarlamak için. look.json environment.grade.
static func _grade(g: Dictionary) -> GradientTexture1D:
	var gr: Gradient = Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	gr.colors = PackedColorArray([col(g["shadows"]), col(g["mids"]), col(g["highs"])])
	var tex: GradientTexture1D = GradientTexture1D.new()
	tex.gradient = gr
	tex.width = 256
	return tex


## Derinlik sisi: sahnenin kenarları arka plan rengine yumuşakça karışır (dünya keskin bir kenarla bitmesin).
static func _fog(e: Environment, f: Dictionary) -> void:
	e.fog_enabled = bool(f["enabled"])
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_light_color = col(f["color"])
	e.fog_density = float(f["density"])
	e.fog_depth_begin = float(f["begin"])
	e.fog_depth_end = float(f["end"])
	e.fog_depth_curve = float(f["curve"])
	e.fog_sky_affect = 0.0


static func v3(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


static func v2(a: Array) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))
