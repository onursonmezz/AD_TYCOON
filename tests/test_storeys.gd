extends GutTest
## K-168/K-169: kat planlarına göre ofisler, kampüsün iki katı, katlar arası yol (merdiven/asansör), kat seçimi,
## gezintide merdiven ve eski kayıtların yeni plana uydurulması.

var data: GameData


func before_all() -> void:
	data = GameData.load_from()


func _campus() -> OfficeLayout:
	return OfficeLayout.build(data.office_layouts["office_5"], {}, data.furniture, data.models["props"])


func test_campus_has_two_floors_with_planned_desks() -> void:
	var l: OfficeLayout = _campus()
	assert_eq(l.floors().size(), 2, "zemin ve üst kat")
	var per_floor: Array[int] = [0, 0]
	for d: Dictionary in l.desks:
		per_floor[int(d.get("floor", 0))] += 1
	assert_eq(per_floor, [45, 55], "plandaki gibi 45 + 55 masa")
	assert_eq(int(data.office(5)["capacity"]), 100)
	assert_true(bool(l.desks[0].get("founder", false)), "kurucunun masası ilk sırada")
	assert_eq(int(l.desks[0].get("floor", 0)), 0, "kurucu zemin kattaki müdür odasında")
	var founders: int = 0
	for d: Dictionary in l.desks:
		founders += int(bool(d.get("founder", false)))
	assert_eq(founders, 1, "üst kattaki oda kurucunun değil")
	assert_true(l.all_reachable(), "iki kattaki her masa ve nokta ulaşılabilir")
	assert_false(l.floor_layout(1).is_walkable(Vector2(3, 17)), "saha boşluğunun üstüne basılmaz")


func test_route_between_floors_uses_stairs_or_elevator() -> void:
	var l: OfficeLayout = _campus()
	var upper_desk: Dictionary = {}
	for d: Dictionary in l.desks:
		if int(d.get("floor", 0)) == 1:
			upper_desk = d
			break
	var legs: Array[Dictionary] = FloorRoute.legs(l, 0, l.entrance, 1, upper_desk["seat"], 4.0)
	assert_eq(legs.size(), 3, "kat → geçit → kat")
	assert_eq(str(legs[1]["link"]["kind"]), "stairs", "kısa yolda merdiven")
	# Asansörün kapısının dibinden üst kattaki asansör kapısına: bekleme bedava olunca asansör seçilir.
	var door: Vector2 = Vector2(28.75, 10.2)
	var lift: Array[Dictionary] = FloorRoute.legs(l, 0, door, 1, door, 0.0)
	assert_eq(str(lift[1]["link"]["kind"]), "elevator")
	var pts: PackedVector3Array = FloorRoute.link_points(lift[1]["link"], 0, 1, 3.0)
	assert_almost_eq(pts[pts.size() - 1].y, 3.0, 0.001, "asansör üst kata çıkar")
	var stairs: PackedVector3Array = FloorRoute.link_points(legs[1]["link"], 1, 0, 3.0)
	assert_almost_eq(stairs[0].y, 3.0, 0.001, "inerken üstten başlar")
	assert_almost_eq(stairs[stairs.size() - 1].y, 0.0, 0.001)
	assert_eq(FloorRoute.legs(l, 0, l.entrance, 0, l.desks[0]["seat"], 4.0).size(), 1, "aynı katta tek bacak")


func test_spots_know_their_floor() -> void:
	var l: OfficeLayout = _campus()
	var lounge: Array = l.spot_list("lounge")
	var upper: int = 0
	for i: int in lounge.size():
		upper += int(l.spot_floor("lounge", i) == 1)
	assert_gt(upper, 0, "üst kattaki dinlenme odası ve bahçenin noktaları")
	assert_lt(upper, lounge.size(), "zemindeki bahçe bankı da")
	assert_true(l.has_closed_room("lounge"), "üst kattaki dinlenme odası etkisini verir")


func test_floor_hole_cut_out_of_tiles() -> void:
	var parts: Array[Rect2] = OfficeStoreys.minus(Rect2(0, 0, 10, 10), [Rect2(4, 4, 2, 2)] as Array[Rect2])
	var area: float = 0.0
	for p: Rect2 in parts:
		area += p.get_area()
		assert_false(p.intersects(Rect2(4, 4, 2, 2)))
	assert_almost_eq(area, 96.0, 0.001)


func test_tour_climbs_the_stairs() -> void:
	var l: OfficeLayout = _campus()
	assert_almost_eq(TourCollision.on_ramp(l, Vector2(26.3, 12.2)), 0.0, 0.01, "merdivenin dibi kapıya bakıyor (K-171)")
	assert_almost_eq(TourCollision.on_ramp(l, Vector2(26.3, 7.9)), 1.0, 0.01, "merdivenin başı")
	assert_eq(TourCollision.on_ramp(l, Vector2(20.0, 10.0)), -1.0)
	var up: OfficeLayout = l.floor_layout(1)
	assert_true(TourCollision.blocked(up, Vector2(4.0, 17.5), 0.3, 0.0), "üst katta saha boşluğuna yürünmez")
	assert_false(TourCollision.blocked(up, Vector2(26.3, 11.0), 0.3, 0.0), "merdiven boşluğunda merdivenin üstü yürünür")


func test_old_save_fits_new_plan_and_refunds() -> void:
	var sim: Simulation = Simulation.new(data, 4)
	sim.state.office_level = 5
	sim.state.cash = 1000.0
	sim.state.build["layout_rev"] = 1
	sim.state.build["wall_ops"] = [{"op": "add", "a": [35.0, 5.0], "b": [35.0, 9.0]}]
	sim.state.build["rooms"] = [{"type": "brainstorm", "rect": [2.0, 25.0, 6.0, 5.0]}]
	sim.state.build["furniture"] = [{"id": "plant_big", "pos": [40.0, 30.0], "rot": 0, "paid": 500.0},
		{"id": "plant_small", "pos": [0.5, 3.5], "rot": 0, "paid": 100.0}]
	var back: float = LayoutMigration.run(sim.state, data, sim.build)
	assert_gt(back, 500.0, "dışarıda kalan eşya, oda ve duvar parası döndü")
	assert_eq(int(sim.state.build["layout_rev"]), int(data.office_layouts["office_5"]["rev"]))
	assert_true((sim.state.build["wall_ops"] as Array).is_empty())
	assert_true((sim.state.build["rooms"] as Array).is_empty(), "eski boş alandaki oda yeni planda dışarıda")
	assert_eq((sim.state.build["furniture"] as Array).size(), 1, "yeri uyan saksı kaldı")
	assert_almost_eq(LayoutMigration.run(sim.state, data, sim.build), 0.0, 0.001, "ikinci kez bir şey yapmaz")


func test_world_shows_selected_floor_and_sends_staff_upstairs() -> void:
	GameState.new_game(21)
	var s: SimState = GameState.sim.state
	s.office_level = 5
	for i: int in 50:
		var p: Dictionary = GameState.sim.staff._blank(s, "copywriter", 1)
		s.staff[p["id"]] = p
	GameState.sim.build.refresh(s)
	var view: OfficeView = OfficeView.new()
	add_child_autofree(view)
	await wait_physics_frames(2)
	var world: OfficeWorld = view.world
	assert_eq(world.floor_count(), 2)
	world.set_view_floor(1)
	assert_eq(world.view_floor, 1)
	world.set_view_floor(5)
	assert_eq(world.view_floor, 1, "en üst kattan öteye gidilmez")
	world.set_view_floor(0)
	var upper: Node3D = world.get("_level_nodes")[1]
	assert_false(upper.visible, "zemin kat seçiliyken üst kat gizli")
	var climbed: int = 0
	var h: float = OfficeStoreys.height()
	for id: String in world.character_ids():
		var path: PackedVector3Array = world.character(id).get("_path")
		if not path.is_empty() and absf(path[path.size() - 1].y - h) < 0.01:
			climbed += 1
	assert_gt(climbed, 0, "üst kattaki masaya gidenlerin yolu üst katta bitiyor")
	GameState.end_game()


## K-170: geliştirici kısayolu (F9) ofisleri sırayla gezer, sonuncudan sonra garaja döner; oyuncu yapımlarını bırakır.
func test_dev_shortcut_cycles_offices() -> void:
	var sim: Simulation = Simulation.new(data, 4)
	sim.state.build["furniture"] = [{"id": "plant_small", "pos": [1.0, 2.0], "rot": 0, "paid": 100.0}]
	var cash: float = sim.state.cash
	var seen: Array[int] = []
	for i: int in data.max_office_level():
		assert_eq(DevCycleOfficeCommand.new().execute(sim), "")
		seen.append(sim.state.office_level)
	assert_eq(seen, [2, 3, 4, 5, 1], "sırayla, sonra başa")
	assert_true((sim.state.build["furniture"] as Array).is_empty())
	assert_eq(sim.state.cash, cash, "para almaz, vermez")
	assert_true(sim.build.layout(sim.state).all_reachable())


## K-172: kampüsün üst katına da eşya konur; eşya kendi katında durur, satılır, konfor verir.
func test_furniture_on_upper_floor() -> void:
	var sim: Simulation = Simulation.new(data, 4)
	sim.state.office_level = 5
	sim.state.cash = 1.0e7
	sim.build.refresh(sim.state)
	var q0: float = sim.state.room_quality
	var spot: Vector2 = Vector2(0.5, 5.5)  # üst katın koridoru, batı ucu
	assert_eq(sim.build.place_error(sim.state, "plant_big", Vector2(4.0, 17.0), 0, true, 1), "ERR_PLACE_BLOCKED",
		"üst katta saha boşluğunun üstüne konmaz")
	assert_eq(PlaceFurnitureCommand.new("plant_big", spot, 0, 1).execute(sim), "")
	var l: OfficeLayout = sim.build.layout(sim.state)
	assert_false(l.floor_layout(1).furniture_at(spot + Vector2(0.2, 0.2)).is_empty(), "eşya üst katta")
	assert_true(l.floor_layout(0).furniture_at(spot + Vector2(0.2, 0.2)).is_empty(), "zemin katta değil")
	assert_eq(int(sim.state.build["furniture"][0]["floor"]), 1)
	assert_gt(sim.state.room_quality, q0, "üst kattaki eşya da kaliteyi artırır")
	assert_eq(sim.build.place_error(sim.state, "plant_big", spot, 0, true, 0), "", "zeminde aynı yer boş")
	assert_true(sim.build.sell(sim.state, int(l.floor_layout(1).furniture_at(spot + Vector2(0.2, 0.2))["index"])))
	assert_true((sim.state.build["furniture"] as Array).is_empty())


## K-174: kamera binanın uzun yüzüne karşıdan bakar; ön dış duvar zemine iner, enine bölmeler alçak, arka ve paralel
## duvarlar tam boy.
func test_front_view_cuts_walls_like_a_dollhouse() -> void:
	GameState.new_game(31)
	GameState.sim.state.office_level = 3
	GameState.sim.build.refresh(GameState.sim.state)
	var view: OfficeView = OfficeView.new()
	add_child_autofree(view)
	await wait_physics_frames(2)
	var world: OfficeWorld = view.world
	assert_true(world.rig.view_dir().is_equal_approx(Vector2(0, 1)), "kamera güneyden, karşıdan")
	var w: Dictionary = WorldLook.cfg()["walls"]
	var seen: Dictionary = {}
	for wall: Dictionary in world.get("_walls"):
		var h: float = ((wall["mesh"] as MeshInstance3D).mesh as BoxMesh).size.y
		var key: String = ("outer_" if bool(wall["outer"]) else "inner_") + str(wall["side"])
		seen[key] = h
	assert_almost_eq(float(seen["outer_s"]), float(w["cut_height"]), 0.01, "ön dış duvar kesik")
	assert_almost_eq(float(seen["outer_n"]), float(w["outer_height"]), 0.01, "arka dış duvar tam boy")
	assert_almost_eq(float(seen["inner_n"]), float(w["partition_height"]), 0.01, "enine bölme alçak")
	assert_almost_eq(float(seen["inner_w"]), float(w["outer_height"]), 0.01, "kameraya paralel bölme tam boy")
	GameState.end_game()
