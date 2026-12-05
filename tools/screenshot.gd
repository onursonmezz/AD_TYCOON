extends Node
## Görsel karşılaştırma aracı (G1, docs/art-direction.md): sabit tohumlu örnek bir ajans kurar, ofisi ve ana ekranı
## sabit açılardan çeker, docs/screenshots/ altına kaydeder. Her görsel değişiklikten sonra çalıştırılıp
## referanslarla (C:\Users\osonm\Documents\reference) karşılaştırılır.
## Çalıştırma (pencere açılır): godot --path . res://tools/screenshot.tscn -- [--out=docs/screenshots] [--tag=ad]
##   [--samples] (deneme modelleriyle) [--level=2] [--year=2020] [--no-era-lock] (kadro her dönemden)
##   [--tour] (yalnızca gezinti modu, K-148: giriş, dönüş, çalışma alanı, canlılık, sokak)
##   [--closeup] (gezintide göz hizasından: bina önü, çit çalısı, mutfak lavabosu, karşıdan çatı; K-166/K-167)
##   [--edge] (yalnızca kamera sınırı: en uzak yakınlıkta dört köşeye kaydırılmış kuşbakışı)
##   [--plan] (K-168: tam tepeden dik çekim, örnek eşya yok; kat planıyla yan yana koymak için → plan.png)
##   [--floor=1] (K-169: çok katlı binada gösterilecek kat) [--staff=60] (ek çalışan: üst kattaki masalar da dolsun)
##   [--settle=40] (ilk çekimden önce çalışanlar yerine yürüsün diye fazladan bekleme, sn)

const W: int = 1920
const H: int = 1080

var _out: String = "res://docs/screenshots"
var _tag: String = ""
var _samples: bool = false
var _level: int = 2
var _tour: bool = false
var _edge: bool = false
var _closeup: bool = false
var _plan: bool = false
var _floor: int = 0
var _staff: int = 0
var _settle: float = 0.0
var _year: int = 2000  # başlangıç yılı (--year=2020: kadro karakterlerini görmek için)


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
		elif arg.begins_with("--tag="):
			_tag = arg.trim_prefix("--tag=") + "_"
		elif arg == "--samples":
			_samples = true
		elif arg.begins_with("--level="):
			_level = int(arg.trim_prefix("--level="))
		elif arg.begins_with("--year="):
			_year = int(arg.trim_prefix("--year="))
		elif arg == "--tour":
			_tour = true
		elif arg == "--edge":
			_edge = true
		elif arg.begins_with("--settle="):
			_settle = float(arg.trim_prefix("--settle="))
		elif arg.begins_with("--staff="):
			_staff = int(arg.trim_prefix("--staff="))
		elif arg.begins_with("--floor="):
			_floor = int(arg.trim_prefix("--floor="))
		elif arg == "--plan":
			_plan = true
		elif arg == "--closeup":
			_closeup = true
		elif arg == "--no-era-lock":
			StaffSystem.era_lock = false
	if not _out.begins_with("res://") and not _out.begins_with("user://") and not _out.is_absolute_path():
		_out = "res://" + _out
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_out))
	get_window().size = Vector2i(W, H)
	_run.call_deferred()


func _run() -> void:
	Settings.persist = false
	Clock.playtime.persist = false
	Settings.set_value("tutorial", false)
	Settings.set_value("autosave", false)
	TranslationServer.set_locale("tr")
	if _samples:
		var s: GDScript = preload("res://tools/sample_models.gd")
		ModelLibrary.overrides = s.make_all("user://shot_samples")
		ModelLibrary.overrides.merge(s.make_characters("user://shot_samples", DataDB.data))
	_make_agency()
	if _tour:
		await _tour_shots()
		get_tree().quit()
		return
	if _closeup:
		await _closeup_shots()
		get_tree().quit()
		return
	if _edge:
		await _edge_shots()
		get_tree().quit()
		return
	if _plan:
		await _plan_shot()
		get_tree().quit()
		return
	# 1) Yalnızca dünya (referanslar gibi tam ekran 3D).
	var view: OfficeView = OfficeView.new()
	add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.world.set_view_floor(_floor)
	if _settle > 0.0:
		Clock.set_speed(2)
	await _wait(3.0 + _settle)
	await _shot("world_default")
	view.world.rig.rotate_quarter(1)
	await _wait(1.0)
	await _shot("world_rotated")
	view.world.rig.rotate_quarter(-1)
	view.world.rig.zoom(-4.0)
	await _wait(1.2)
	await _shot("world_close")
	view.queue_free()
	# 2) Ana ekran (arayüzle birlikte).
	var screen: Control = load("res://src/ui/screens/main.tscn").instantiate()
	add_child(screen)
	await _wait(3.0)
	await _shot("ui_main")
	screen.call("show_panel", "team")
	await _wait(0.6)
	await _shot("ui_panel")
	print("Ekran görüntüleri: %s" % ProjectSettings.globalize_path(_out))
	get_tree().quit()



## Göz hizasından yakın çekimler (gezinti kamerası): binanın önündeki ağaç ve çalı, mutfak lavabosu.
func _closeup_shots() -> void:
	var screen: Control = load("res://src/ui/screens/main.tscn").instantiate()
	add_child(screen)
	await _wait(3.0)
	screen.call("enter_tour")
	var world: OfficeWorld = (screen.get("_office") as OfficeView).world
	var cam: TourCamera = world.tour
	var size: Vector2 = world.layout.size
	# Yolun öbür yanından binanın önündeki kaldırım ağacına doğru, biraz yukarı (artı eğim yukarı bakar).
	cam.position = Vector3(size.x * 0.5 - 4.6, cam.position.y, size.y + 4.0)
	cam.set("_yaw", deg_to_rad(-10.0))
	cam.set("_pitch", deg_to_rad(10.0))
	cam.look(Vector2.ZERO)
	await _wait(1.0)
	await _shot("close_front")
	cam.set("_pitch", deg_to_rad(-35.0))
	cam.look(Vector2.ZERO)
	await _wait(0.5)
	await _shot("close_hedge")
	var kitchen: Rect2 = world.layout.room_rect("kitchen")
	if kitchen.size.x > 0.0:
		cam.position = Vector3(kitchen.get_center().x, cam.position.y, kitchen.end.y - 0.6)
		cam.set("_yaw", 0.0)
		cam.set("_pitch", deg_to_rad(-28.0))
		cam.look(Vector2.ZERO)
		await _wait(0.8)
		await _shot("close_sink")
	# Yolun karşısından binanın tamamı (gezintide çatı görünür, K-167).
	cam.position = Vector3(size.x * 0.5 + 3.0, cam.position.y, size.y + 9.5)
	cam.set("_yaw", deg_to_rad(-15.0))
	cam.set("_pitch", deg_to_rad(6.0))
	cam.look(Vector2.ZERO)
	await _wait(0.8)
	await _shot("close_roof")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Kamera sınırı: en uzaktan, bakılan nokta kaydırma sınırının dört köşesinde (çevre boş kalıyor mu).
func _edge_shots() -> void:
	var view: OfficeView = OfficeView.new()
	add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await _wait(2.0)
	var rig: CameraRig = view.world.rig
	# Sokak hayatı (K-162) dağılsın: saat birkaç saniye aksın, sonra dursun.
	Clock.set_speed(0)
	await _wait(8.0)
	Clock.set_paused(true)
	rig.zoom(40.0)
	await _wait(1.5)
	await _shot("edge_far")
	var dirs: Array[Vector2] = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for i: int in dirs.size():
		rig.pan(dirs[i] * 1000.0)
		await _wait(1.5)
		await _shot("edge_%d" % i)
	# Ofisin arkası (ekranın yukarısı): yan yollar ve park (K-161).
	rig.frame(view.world.layout.size)
	rig.zoom(40.0)
	rig.pan(Vector2(0.0, -1000.0))
	await _wait(1.5)
	await _shot("edge_back")
	view.queue_free()


## K-168: binanın tamamı tam tepeden, dik (ortografik) kamerayla; kuzey ekranın üstünde, kat planı gibi.
func _plan_shot() -> void:
	var view: OfficeView = OfficeView.new()
	add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await _wait(2.0)
	view.world.set_view_floor(_floor)
	await _wait(4.0)
	Clock.set_paused(true)
	var size: Vector2 = view.world.layout.size
	var cam: Camera3D = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(size.y, size.x * float(H) / float(W)) * 1.12
	cam.far = 200.0
	view.world.add_child(cam)
	cam.global_position = Vector3(size.x * 0.5, 60.0, size.y * 0.5)
	cam.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	cam.make_current()
	await _wait(1.5)
	await _shot("plan")
	view.queue_free()


## Gezinti modu (K-148): ana ekrandan F ile girilmiş gibi; bakış ve konum elle verilir.
func _tour_shots() -> void:
	var screen: Control = load("res://src/ui/screens/main.tscn").instantiate()
	add_child(screen)
	await _wait(3.0)
	screen.call("enter_tour")
	var world: OfficeWorld = (screen.get("_office") as OfficeView).world
	var cam: TourCamera = world.tour
	await _wait(1.0)
	await _shot("tour_entrance")
	cam.look(Vector2(-500.0, 0.0))
	await _wait(0.3)
	await _shot("tour_turn")
	cam.look(Vector2(500.0, 0.0))
	for i: int in 25:
		cam.walk(Vector2(0.0, -1.0), false, 1.0 / 30.0)
	cam.look(Vector2(0.0, 40.0))
	await _wait(1.0)
	await _shot("tour_inside")
	var spots: Array = world.layout.spot_list("kitchen") + world.layout.spot_list("lounge")
	if not spots.is_empty():
		var d: Vector2 = (spots[0] as Vector2) - cam.ground_pos()
		cam.set("_yaw", atan2(-d.x, -d.y))
		cam.set("_pitch", deg_to_rad(-8.0))
		cam.look(Vector2.ZERO)
	await _wait(14.0)  # zaman durmuşken biri kahveye kalksın
	await _shot("tour_life")
	var size: Vector2 = world.layout.size
	cam.position = Vector3(size.x * 0.5, cam.position.y, size.y + 4.0)
	cam.set("_yaw", 0.0)
	cam.set("_pitch", deg_to_rad(8.0))
	cam.look(Vector2.ZERO)
	await _wait(0.5)
	await _shot("tour_street")
	if world.floor_count() > 1:  # K-169: merdivenden üst kata
		var foot: Dictionary = world.layout.links[0]
		cam.position = Vector3(float(foot["a"][0]), cam.position.y, float(foot["a"][1]))
		var up: Vector2 = Vector2(float(foot["hi"][0]), float(foot["hi"][1])) - Vector2(float(foot["lo"][0]), float(foot["lo"][1]))
		cam.set("_yaw", atan2(-up.x, -up.y))
		cam.set("_pitch", deg_to_rad(10.0))
		cam.look(Vector2.ZERO)
		await _wait(0.5)
		await _shot("tour_stairs_foot")
		for i: int in 40:
			cam.walk(Vector2(0.0, -1.0), false, 1.0 / 30.0)
		await _wait(0.5)
		await _shot("tour_stairs")
		for i: int in 80:
			cam.walk(Vector2(0.0, -1.0), false, 1.0 / 30.0)
		cam.set("_yaw", atan2(-up.x, -up.y) + PI)
		cam.set("_pitch", deg_to_rad(-5.0))
		cam.look(Vector2.ZERO)
		await _wait(0.5)
		await _shot("tour_upstairs")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Sabit tohumlu örnek ajans: 2005, ofis seviyesi _level, 8 çalışan, mobilyalar, birkaç biten kampanya (posterler).
func _make_agency() -> void:
	GameState.new_game(4242, "", _year)
	var sim: Simulation = GameState.sim
	sim.pause_on_phase = false
	sim.state.clock.week_index = 5 * sim.state.clock.weeks_per_year()
	sim.state.cash = 2.0e6
	sim.state.reputation = 30.0
	sim.state.office_level = _level
	sim.state.hardware = "g4"
	var roles: Array[String] = ["art_director", "copywriter", "account", "planner", "producer", "graphic_designer", "media_planner"]
	for i: int in _staff:
		roles.append(roles[i % 7])
	for i: int in roles.size():
		var p: Dictionary = sim.staff._blank(sim.state, roles[i], 3)
		p["stats"] = {"strategy": 55.0, "creative": 60.0, "technical": 50.0, "communication": 55.0, "speed": 50.0, "attention": 50.0}
		p["hidden"] = {"potential": 80.0}
		p["salary"] = 1000.0
		p["gender"] = ["female", "male", "neutral"][i % 3]
		p["name"] = "Ekip %d" % i
		sim.state.staff[p["id"]] = p
	sim.build.refresh(sim.state)
	var placed: int = 0
	for id: String in [] if _plan else ["plant_big", "bookshelf", "whiteboard", "plant_small", "water_cooler", "mood_board", "plant_small", "record_player"]:
		for y: int in range(1, 30):
			var done: bool = false
			for x: int in range(1, 40):
				var p: Vector2 = Vector2(x * 0.5, y * 0.5)
				if sim.build.place_error(sim.state, id, p, 0, true, _floor).is_empty():  # K-172: --floor ile o kata
					PlaceFurnitureCommand.new(id, p, 0, _floor).execute(sim)
					placed += 1
					done = true
					break
			if done:
				break
	for i: int in 3:
		sim.state.finished.append({"id": "shot_%d" % i, "setup": {"client_name": ["Pusula", "Mavi Fil", "Lezzetçi"][i],
			"name": ["Yaz Serinliği", "Bir Yudum Mutluluk", "Sabah Keyfi"][i], "sector": DataDB.data.sector_ids[i]},
			"report": {"score": 8.0 - i}})
	EventBus.state_changed.emit()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var path: String = _out.path_join(_tag + name + ".png")
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path(path))
