extends GutTest
## K-159: köşeli duvarlar, dış cephe katmanı ve kapı kasaları (WallBuilder).
## Ofis 2 (14×9): girişi güneyde; sağda kapısı batıda toplantı (üst) ve mutfak (alt).

var data: GameData


func before_all() -> void:
	data = GameData.load_from()


func _sim(level: int = 2) -> Simulation:
	var sim: Simulation = Simulation.new(data, 4)
	sim.state.office_level = level
	sim.state.cash = 5000000.0
	sim.build.refresh(sim.state)
	return sim


func test_no_rounded_corner_pieces() -> void:
	var layout: OfficeLayout = _sim().build.layout(_sim().state)
	var segs: Array[Dictionary] = WallBuilder.wall_segments(layout)
	assert_eq(segs.size(), layout.walls.size(), "köşe yayı yok: her duvar tek düz parça")
	var half: float = float(WorldLook.cfg()["walls"]["thickness"]) * 0.5
	var extended: int = 0
	for s: Dictionary in segs:
		var a: Vector2 = s["a"]
		var b: Vector2 = s["b"]
		assert_true(is_equal_approx(a.x, b.x) or is_equal_approx(a.y, b.y), "duvar eksene paralel")
		extended += int(is_equal_approx(float(s["ext_a"]), half)) + int(is_equal_approx(float(s["ext_b"]), half))
	assert_eq(extended, 4, "dört bina köşesi yarım kalınlıkla kapanıyor")


func test_doorways_found_for_entrance_and_rooms() -> void:
	for level: int in [1, 2, 3, 4, 5]:
		var sim: Simulation = _sim(level)
		var layout: OfficeLayout = sim.build.layout(sim.state)
		var doors: Array[Dictionary] = WallBuilder.doorways(layout)
		var outer: int = 0
		for d: Dictionary in doors:
			outer += int(bool(d["outer"]))
			assert_true(layout.is_walkable(d["mid"]) or bool(d["outer"]), "kapı ağzı yürünebilir (ofis %d)" % level)
		assert_eq(outer, 1, "girişin kasası var (ofis %d)" % level)
		var closed: int = 0
		for room: Dictionary in layout.rooms:
			if not bool(room["open"]) and not str(room["door"]).is_empty():
				closed += 1
		assert_gte(doors.size() - outer, closed, "her kapalı odanın kapısı çerçeveli (ofis %d)" % level)


func test_player_door_gets_frame() -> void:
	var sim: Simulation = _sim()
	var before: int = WallBuilder.doorways(sim.build.layout(sim.state)).size()
	# Müdür odası ile toplantı odası arasındaki duvara (x = 8.5) oyuncu kapısı; kurallar test_walls'ta, burada yalnız görünüş.
	var build: Dictionary = sim.state.build.duplicate(true)
	build["wall_ops"] = [{"op": "door", "a": [8.5, 6.6], "b": [8.5, 7.8]}]
	var layout: OfficeLayout = OfficeLayout.build(data.office_layouts["office_2"], build, data.furniture)
	var after: Array[Dictionary] = WallBuilder.doorways(layout)
	assert_eq(after.size(), before + 1, "oyuncunun açtığı kapı da kasalı")
	var found: bool = false
	for d: Dictionary in after:
		found = found or ((d["mid"] as Vector2).distance_to(Vector2(8.5, 7.2)) < 0.01 and is_equal_approx(float(d["width"]), 1.2))
	assert_true(found, "kasa kapının yerinde ve genişliğinde")


func test_outer_wall_has_room_side_and_facade() -> void:
	GameState.new_game(5)
	var view: OfficeView = OfficeView.new()
	add_child_autofree(view)
	await wait_physics_frames(2)
	var walls: Array = view.world.get("_walls")
	var facade_color: Color = WorldLook.col(WorldLook.cfg()["walls"]["facade_color"])
	var outer: int = 0
	for w: Dictionary in walls:
		if not bool(w["outer"]):
			# K-175: bölme duvarının iki yüzü de oda yüzü (cephe rengi yok); ikinci yüz "facade" anahtarında.
			var other: StandardMaterial3D = (w["facade"] as MeshInstance3D).material_override
			assert_ne(other.albedo_color, facade_color, "bölme duvarının yüzü cephe renginde değil")
			continue
		outer += 1
		var facade: MeshInstance3D = w["facade"]
		assert_not_null(facade)
		var mat: StandardMaterial3D = facade.material_override
		assert_eq(mat.albedo_color, facade_color, "dış yüz cephe renginde, iç duvar kâğıdı değil")
		assert_ne(facade, w["mesh"])
	assert_gt(outer, 0)
	var doors: Array = view.world.get("_doors")
	assert_gt(doors.size(), 0, "3D'de kapı kasaları kuruldu")
	GameState.end_game()
