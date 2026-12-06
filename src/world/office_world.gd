class_name OfficeWorld
extends Node3D
## 3D ofis (M6; M8 modeller; G1 görünüş): bina, odalar, çalışanlar ve baloncuklar. Eşyalar, sokak ve kampanya
## görselleri OfficeDressing'de; ışık, ortam, duvar ve zemin görünüşü WorldLook'ta (data/look.json).
## Simülasyona yalnızca okuma ile bağlanır (GameState.sim.state + EventBus); hiçbir şeyi değiştirmez (GDD 24).

## Duvar kalınlığı: posterler (OfficeDressing) duvarın iç yüzüne bunu kullanarak oturur.
const WALL_THICKNESS: float = 0.18

var rig: CameraRig
## Gezinti modu (K-148) açıkken göz hizası kamerası; kapalıyken null.
var tour: TourCamera = null
var _life: TourLife = null
var layout: OfficeLayout
var _level: int = 0
var _build_version: int = -1
var _building: Node3D
var _dressing: OfficeDressing
## Görünüşü değiştiren ama düzeni değiştirmeyen durum (bilgisayar kuşağı, kuru bitkiler): değişince yeniden çizilir.
var _look_sig: String = ""
var _walls: Array[Dictionary] = []
## Kapı kasaları (K-159, WallBuilder.build_door): kesik dış duvarda onlar da alçalır.
var _doors: Array[Dictionary] = []
var _chars: Dictionary = {}
var _desk_of: Dictionary = {}
var _place_of: Dictionary = {}
var _last_day: int = -1
var _last_errors: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _environment: WorldEnvironment
## K-169: seçili kat (Sims gibi); üstündeki katlar ve oradaki çalışanlar gizlenir. Katların düğümleri (0 = _building).
var view_floor: int = 0
var _level_nodes: Array[Node3D] = []


## Grafik kalitesi değişince ortam efektlerini yeniden uygular (kamera her karede kendini günceller).
func refresh_quality() -> void:
	if _environment != null:
		WorldQuality.apply_environment(_environment.environment)


func _ready() -> void:
	_environment = WorldLook.make_environment()
	add_child(_environment)
	add_child(WorldLook.make_sun())
	add_child(WorldLook.make_fill())
	rig = CameraRig.new()
	add_child(rig)
	rig.yaw_changed.connect(func(_y: float) -> void: _update_cut())
	EventBus.state_changed.connect(sync)
	EventBus.notification.connect(_on_notification)
	sync()


# --- bina ---------------------------------------------------------------------

## Bina geometrisi. Yalnızca düzen değiştiyse (mobilya, oda) çalışanlar yerinde kalır ve yeniden yol bulur;
## taşınınca hepsi kapıdan yeniden girer.
func _build(level: int) -> void:
	var moved: bool = level != _level
	_level = level
	_build_version = int(GameState.sim.state.build.get("version", 0))
	if _building != null:
		_building.queue_free()
	if moved:
		for c: OfficeCharacter in _chars.values():
			c.queue_free()
		_chars.clear()
		_desk_of.clear()
	_place_of.clear()
	_walls.clear()
	_doors.clear()
	_level_nodes.clear()
	if moved:
		view_floor = 0
	_building = Node3D.new()
	add_child(_building)
	layout = GameState.sim.build.layout(GameState.sim.state)
	var look: Dictionary = WorldLook.cfg()
	var margin: Array = look["ground"]["margin"]
	# Çimen mahallenin sonuna kadar (K-160): kamera sınırında da kenar görünmesin.
	var town: float = OfficeTown.reach(layout) * 2.0 + float(look["ground"]["town_pad"])
	# K-171: merdiven kuyusunun altında çimen kesilir.
	var whole: Rect2 = Rect2(layout.size * 0.5, Vector2.ZERO).grow_individual(
		(layout.size.x + maxf(float(margin[0]), town)) * 0.5, (layout.size.y + maxf(float(margin[1]), town)) * 0.5,
		(layout.size.x + maxf(float(margin[0]), town)) * 0.5, (layout.size.y + maxf(float(margin[1]), town)) * 0.5)
	for part: Rect2 in OfficeStoreys.minus(whole, OfficeStoreys.pit_rects(layout)):
		var ground: MeshInstance3D = _box(Vector3(part.get_center().x, -0.06, part.get_center().y), Vector3(part.size.x, 0.1, part.size.y),
			Color.WHITE)
		ground.material_override = WorldLook.ground_material()
	# K-169: her kat kendi düğümünde (zeminler, duvarlar, kapılar).
	var levels: Array[OfficeLayout] = layout.floors()
	var per_floor: Array = OfficeStoreys.build_geometry(_building, layout, _walls, _doors, _level_nodes)
	_dressing = OfficeDressing.new()
	_dressing.build(_building, layout, GameState.sim.state, per_floor[0])
	for k: int in range(1, levels.size()):
		_dressing.build_level(_level_nodes[k], levels[k], GameState.sim.state, per_floor[k])
	if moved:
		# K-174: kamera binanın uzun yüzünün karşısında (bina ekranda yatay, örnek görseldeki gibi); girişler çoğu ofiste kısa
		# kenarda, girişe bakınca bina ekranın derinliğine uzanıyordu.
		rig.face_side("s" if layout.size.x >= layout.size.y else "e")
		rig.frame(layout.size)
	set_view_floor(view_floor)


## K-169: kaç kat var (tek katlı ofiste 1).
func floor_count() -> int:
	return layout.floors().size() if layout != null else 1


## Kat seçimi: üst katlar gizlenir, kamera o katın yüksekliğine çıkar, o katın kameraya bakan dış duvarları alçalır.
func set_view_floor(k: int) -> void:
	view_floor = clampi(k, 0, floor_count() - 1)
	for i: int in _level_nodes.size():
		_level_nodes[i].visible = i <= view_floor or tour != null
	rig.set_floor_y(view_floor * OfficeStoreys.height())
	_update_cut()
	_update_floor_visibility()


## Seçili katın üstündeki çalışanlar görünmez (gezintide hepsi görünür); izindekiler zaten gizli.
func _update_floor_visibility() -> void:
	var h: float = OfficeStoreys.height()
	for c: OfficeCharacter in _chars.values():
		var present: bool = bool(c.get_meta("present", true))
		c.visible = present and (tour != null or c.floor_index(h) <= view_floor)


func _process(_delta: float) -> void:
	if floor_count() > 1:
		_update_floor_visibility()


func _box(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	return OfficeDressing.box(_building, pos, size, color)


## Dollhouse görünümü (21.1): kameraya bakan dış duvarlar diz hizasına iner; pervaz ve kapı kasası da onlarla iner.
func _update_cut() -> void:
	if rig == null:
		return
	var view: Vector2 = rig.view_dir()
	for d: Dictionary in _doors:
		var h: float = _cut_height(d, view)
		WallBuilder.apply_door_cut(d, h >= 0.0, maxf(h, 0.0))
	for w: Dictionary in _walls:
		var h: float = _cut_height(w, view)
		var cut: bool = h >= 0.0
		WallBuilder.apply_height(w, h if cut else float(w["height"]))
		if w.has("poster") and is_instance_valid(w["poster"]):
			(w["poster"] as Node3D).visible = not cut
		if w.has("decor") and is_instance_valid(w["decor"]):
			(w["decor"] as Node3D).visible = not cut


## K-174 kesik duvar (örnek görseldeki oyuncak ev, Sims'in kesik duvar görünümü): seçili katta kameraya bakan dış
## duvar cut_height'a (zemin hizası) iner, kameranın önünden enine geçen bölme duvarları partition_height'a; arka dış
## duvar ve kameraya paralel duvarlar tam boy. Alt katlar ve gezinti tam boy. Dönüş: kesik boy, kesilmiyorsa -1.
func _cut_height(w: Dictionary, view: Vector2) -> float:
	if tour != null or int(w.get("floor", 0)) != view_floor:
		return -1.0
	var walls_cfg: Dictionary = WorldLook.cfg()["walls"]
	var normals: Dictionary = {"n": Vector2(0, -1), "s": Vector2(0, 1), "w": Vector2(-1, 0), "e": Vector2(1, 0)}
	var n: Vector2 = normals[w["side"]]
	if bool(w["outer"]):
		return float(walls_cfg["cut_height"]) if n.dot(view) > 0.1 else -1.0
	return float(walls_cfg["partition_height"]) if absf(n.dot(view)) > 0.5 else -1.0


# --- çalışanlar -----------------------------------------------------------------

func sync() -> void:
	if not GameState.has_game():
		return
	var s: SimState = GameState.sim.state
	var look: String = "%s|%s" % [s.hardware, GameState.sim.build.plants_dry(s)]
	if s.office_level != _level or int(s.build.get("version", 0)) != _build_version or look != _look_sig:
		_look_sig = look
		_build(s.office_level)
	elif _dressing != null:
		_dressing.refresh_visuals(s)
	for id: String in _chars.keys():
		if not s.staff.has(id):
			(_chars[id] as OfficeCharacter).queue_free()
			_chars.erase(id)
			_desk_of.erase(id)
			_place_of.erase(id)
	for emp: Dictionary in s.staff.values():
		if not _chars.has(emp["id"]):
			_spawn(emp)
	_assign_places(s)
	var day: int = s.clock.week_index * s.clock.days_per_week + s.clock.day_in_week
	if day != _last_day:
		_last_day = day
		_daily_bubbles(s)
	var speed: float = float(Clock.speeds()[Clock.speed_index]) if Clock.is_running() else 1.0
	for c: OfficeCharacter in _chars.values():
		c.speed_mult = speed
	OfficeActivity.update(s, _chars, _place_of, _last_day)


func _spawn(emp: Dictionary) -> void:
	var c: OfficeCharacter = OfficeCharacter.new()
	var clock: SimClock = GameState.sim.state.clock
	c.setup(emp["id"], CharacterLook.make(DataDB.data, emp, clock.year(), CharacterLook.hire_year(clock, emp)),
		bool(emp.get("is_founder", false)))
	add_child(c)
	c.teleport(layout.entrance)
	_chars[emp["id"]] = c


## Nerede olmalı: izinde → görünmez; pitch'te → toplantı odası; yorgun → mutfak; yoksa masası.
func _assign_places(s: SimState) -> void:
	var week: int = s.clock.week_index
	var counters: Dictionary = {}
	var low_energy: float = DataDB.data.balf("energy.low_threshold")
	_desk_of = allocate_desks(_desk_of, s.staff.keys(), layout.desks.size(), str(s.founder().get("id", "")))
	for id: String in _chars:
		var emp: Dictionary = s.staff[id]
		var place: String = "desk"
		if int(emp.get("busy_until", -1)) > week:
			place = "away"
		elif int(emp.get("pitch_until", -1)) > week:
			place = "meeting"
		elif float(emp["energy"]) < low_energy:
			place = "kitchen"
		elif not _desk_of.has(id):
			place = "lounge"  # masası yok: dinlenme alanında bekler (eskiden 0 numaralı masaya yığılıyordu)
		if place != "desk" and place != "away" and layout.spot_list(place).is_empty():
			place = "lounge" if not layout.spot_list("lounge").is_empty() else "desk"
		var slot: int = int(counters.get(place, 0))
		counters[place] = slot + 1
		var key: String = "%s:%d" % [place, slot if place != "desk" else int(_desk_of.get(id, -1))]
		if _place_of.get(id, "") == key:
			continue
		_place_of[id] = key
		_go(_chars[id], id, place, slot)


## Her çalışana ayrı masa: geçerli eski atama korunur, masası olmayana ilk boş masa verilir; masa yoksa atanmaz.
## (Masa silinince ya da kişi masa sayısını aşınca birden çok kişi aynı masaya gidiyordu.)
## S5: founder_id verilirse 0 numaralı masa (kurucu masası) yalnızca onundur.
static func allocate_desks(current: Dictionary, staff_ids: Array, desk_count: int, founder_id: String = "") -> Dictionary:
	var out: Dictionary = {}
	var used: Dictionary = {}
	if not founder_id.is_empty() and staff_ids.has(founder_id) and desk_count > 0:
		out[founder_id] = 0
		used[0] = true
	for id: Variant in staff_ids:
		if out.has(id):
			continue
		var i: int = int(current.get(id, -1))
		if i >= 0 and i < desk_count and not used.has(i):
			out[id] = i
			used[i] = true
	var free: int = 0
	for id: Variant in staff_ids:
		if out.has(id):
			continue
		while free < desk_count and used.has(free):
			free += 1
		if free >= desk_count:
			break
		out[id] = free
		used[free] = true
	return out


func _go(c: OfficeCharacter, id: String, place: String, slot: int) -> void:
	c.set_meta("present", place != "away")
	c.visible = place != "away"
	if place == "away":
		c.teleport(layout.entrance, 0.0)
		return
	var target: Vector2
	var face: Vector2 = Vector2(0, -1)
	var sit: bool = true
	var to_floor: int = 0
	if place == "desk":
		if _desk_of.has(id):
			var desk: Dictionary = layout.desks[int(_desk_of[id])]
			target = desk["seat"]
			to_floor = int(desk.get("floor", 0))
			face = desk.get("face", face)  # karşılıklı adada kuzey sırası güneye bakar
		else:  # ne masa ne dinlenme alanı var: kapının yanında ayakta bekler
			target = layout.entrance
			sit = false
	else:
		var spots: Array = layout.spot_list(place)
		target = spots[slot % spots.size()]
		to_floor = layout.spot_floor(place, slot % spots.size())
		sit = place != "kitchen"
		if place == "meeting":
			face = (layout.table_near(target, to_floor) - target).normalized()  # K-168: oda ortası değil, en yakın masa
	# K-169: başka kattaysa merdivenden ya da asansörden gider (OfficeStoreys.route).
	var h: float = OfficeStoreys.height()
	var path: PackedVector3Array = OfficeStoreys.route(layout, c.floor_index(h), c.ground_pos(), to_floor, target)
	if path.is_empty():
		c.teleport(target, to_floor * h)
		path = PackedVector3Array([Vector3(target.x, to_floor * h, target.y)])
	if place == "desk" and sit:
		# Oturunca sandalyeyi masaya çeker (K-165): yürüme ızgarasındaki oturma noktası masadan uzak, eller klavyeye
		# yetişmiyordu. Yalnız görüntü; düzenin oturma noktası (sim) değişmez.
		var pulled: Vector2 = target + face * float(DataDB.data.models["props"]["desk"]["seat_pull"])
		path.append(Vector3(pulled.x, to_floor * h, pulled.y))
	c.walk3(path, face, sit)


# --- gezinti modu (K-148) -----------------------------------------------------------

## Göz hizası kamerasına geçer: bütün duvarlar tam boy, çalışanlar zaman dururken de dolaşır (TourLife).
func begin_tour() -> void:
	if tour != null or layout == null:
		return
	tour = TourCamera.new()
	add_child(tour)
	tour.start(layout, _environment.environment)
	_life = TourLife.new(self)
	add_child(_life)
	set_view_floor(view_floor)


## Kuşbakışına döner; gezintide kalkanlar gerçek yerlerine yürür, işleri simülasyondaki gibi olur.
func end_tour() -> void:
	if tour == null:
		return
	tour.queue_free()
	tour = null
	_life.queue_free()
	_life = null
	rig.camera.current = true
	set_view_floor(view_floor)
	_place_of.clear()
	sync()


func character(id: String) -> OfficeCharacter:
	return _chars.get(id, null)


func character_ids() -> Array:
	return _chars.keys()


## Çalışanın simülasyondaki yeri ("desk:3", "kitchen:0", "away:0"…); bilinmiyorsa "".
func home_place(id: String) -> String:
	return str(_place_of.get(id, ""))


## Yalnızca görüntü: çalışanı place'in slot numaralı yerine yürütür (_place_of değişmez).
func send(id: String, place: String, slot: int) -> void:
	if _chars.has(id):
		_go(_chars[id], id, place, slot)


## Gerçek yerine geri yürütür.
func go_home(id: String) -> void:
	var home: String = home_place(id)
	if _chars.has(id) and not home.is_empty():
		_go(_chars[id], id, home.get_slice(":", 0), int(home.get_slice(":", 1)))


# --- baloncuklar ------------------------------------------------------------------

## S3B: kampanya puan ve hata baloncukları artık arayüzde (PointBubbles): kafadan çıkıp üst şeritteki sayaca uçar.
func _daily_bubbles(s: SimState) -> void:
	_last_errors = int(s.active_campaign.get("errors", 0))


## Çalışanın başının üstü (dünya konumu); karakter yoksa ya da görünmüyorsa Vector3.INF.
func head_position(emp_id: String) -> Vector3:
	var c: OfficeCharacter = _chars.get(emp_id)
	if c == null or not c.visible or not c.is_inside_tree():
		return Vector3.INF
	return c.global_position + Vector3(0.0, c.head_height(), 0.0)


func _on_notification(key: String, args: Array, _kind: String) -> void:
	if not GameState.has_game() or not key.begins_with("NOTE_LEVEL_UP"):
		return
	for id: String in _chars:
		var emp: Dictionary = GameState.sim.state.staff.get(id, {})
		if (key == "NOTE_LEVEL_UP_FOUNDER" and bool(emp.get("is_founder", false))) \
				or (not args.is_empty() and str(emp.get("name", "")) == str(args[0])):
			(_chars[id] as OfficeCharacter).bubble("★", UiUtil.MUSTARD)
			(_chars[id] as OfficeCharacter).cheer()


## Ekrandaki bir noktadan tıklanan çalışan ("" = yok).
func pick(camera_ray_from: Vector3, camera_ray_dir: Vector3) -> String:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(camera_ray_from, camera_ray_from + camera_ray_dir * 500.0)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or not (hit["collider"] as Object).has_meta("employee_id"):
		return ""
	return str((hit["collider"] as Object).get_meta("employee_id"))


# --- inşa modu önizlemesi ------------------------------------------------------------

var _ghost: BuildGhost


## Yerleştirme/oda/kaldırma önizlemesi (BuildGhost): mode "ok" | "bad" | "remove"; item varsa eşyanın kendisi de görünür.
func show_ghost(rect: Rect2, height: float, mode: String, item: Dictionary = {}) -> void:
	if _ghost == null:
		_ghost = BuildGhost.new()
		add_child(_ghost)
	_ghost.position.y = view_floor * OfficeStoreys.height()  # K-172: seçili katta
	_ghost.show_at(rect, height, mode, item)


func hide_ghost() -> void:
	if _ghost != null:
		_ghost.hide_all()
