extends GutTest
## M6-B: inşa modu (GDD 12.2–12.3) — mobilya, masa kalitesi, oda çizme, oda kalitesi ve oda etkileri.

var data: GameData


func before_all() -> void:
	data = GameData.load_from()


func _sim(level: int = 1) -> Simulation:
	var sim: Simulation = Simulation.new(data, 4)
	sim.state.office_level = level
	sim.state.cash = 5000000.0
	sim.build.refresh(sim.state)
	return sim


## Boş bir köşe (ev odasında masaların sağında).
func _free_spot(sim: Simulation, id: String) -> Vector2:
	var l: OfficeLayout = sim.build.layout(sim.state)
	for x: int in int(l.size.x * 2.0):
		for z: int in int(l.size.y * 2.0):
			var p: Vector2 = Vector2(x * 0.5, z * 0.5)
			if sim.build.place_error(sim.state, id, p, 0) == "":
				return p
	return Vector2.INF


func test_no_furniture_keeps_old_room_quality() -> void:
	for level: int in range(1, data.max_office_level() + 1):
		var sim: Simulation = _sim(level)
		assert_almost_eq(sim.state.room_quality, float(data.office(level)["room_quality"]), 0.001,
			"seviye %d: mobilyasız kalite eski sabit değer (denge korunur)" % level)


func test_furniture_raises_quality_costs_money_and_sells_for_half() -> void:
	var sim: Simulation = _sim(2)
	var q0: float = sim.state.room_quality
	var cash0: float = sim.state.cash
	var p: Vector2 = _free_spot(sim, "plant_big")
	assert_ne(p, Vector2.INF)
	assert_eq(PlaceFurnitureCommand.new("plant_big", p, 0).execute(sim), "")
	var cost: float = sim.build.furniture_cost(sim.state, "plant_big")
	assert_almost_eq(cash0 - sim.state.cash, cost, 0.01)
	assert_gt(sim.state.room_quality, q0)
	assert_eq(sim.build.place_error(sim.state, "plant_big", p, 0), "ERR_PLACE_BLOCKED", "aynı yere ikinci eşya konmaz")
	assert_true(SellFurnitureCommand.new(0).execute(sim))
	assert_almost_eq(sim.state.cash, cash0 - cost * 0.5, 0.01, "yarı fiyatına satılır")
	assert_almost_eq(sim.state.room_quality, q0, 0.001)


func test_furniture_cannot_block_paths_or_exceed_limit() -> void:
	var sim: Simulation = _sim(2)
	var l: OfficeLayout = sim.build.layout(sim.state)
	var door: Vector2 = Vector2.INF
	for room: Dictionary in l.rooms:
		if room["type"] == "kitchen":
			door = room["door_pos"]  # K-168: mutfağın kapısı koridora (güney) açılır
	# Büyük saksı (1 × 0,5) kapının hemen dışında, koridor tarafında: kapı boşluğunu kapatır.
	assert_eq(sim.build.place_error(sim.state, "plant_big", door + Vector2(-0.4, 0.1), 0), "ERR_PLACE_PATH", "mutfak kapısı kapatılamaz")
	assert_eq(PlaceFurnitureCommand.new("office_cat", _free_spot(sim, "office_cat"), 0).execute(sim), "")
	assert_eq(sim.build.place_error(sim.state, "office_cat", _free_spot(sim, "plant_small"), 0), "ERR_FURNITURE_LIMIT")
	assert_eq(sim.build.place_error(sim.state, "espresso", Vector2(1, 1), 0), "ERR_FURNITURE", "1990'da espresso makinesi yok")


## Halı için, üstüne (p + 0,5) bitki de konabilecek bir yer: halının bir köşesi sandalyeye denk gelmesin (OF-2 adaları).
func _rug_spot(sim: Simulation) -> Vector2:
	var l: OfficeLayout = sim.build.layout(sim.state)
	for x: int in int(l.size.x * 2.0):
		for z: int in int(l.size.y * 2.0):
			var p: Vector2 = Vector2(x * 0.5, z * 0.5)
			if sim.build.place_error(sim.state, "round_rug", p, 0) == "" 					and sim.build.place_error(sim.state, "plant_small", p + Vector2(0.5, 0.5), 0) == "":
				return p
	return Vector2.INF


func test_rug_is_walkable_and_takes_furniture_on_top() -> void:
	var sim: Simulation = _sim(3)  # K-173: pasajda 2×2 boş köşe kalmadı
	var p: Vector2 = _rug_spot(sim)
	assert_ne(p, Vector2.INF)
	assert_eq(PlaceFurnitureCommand.new("round_rug", p, 0).execute(sim), "")
	var l: OfficeLayout = sim.build.layout(sim.state)
	var center: Vector2 = p + Vector2(1.0, 1.0)
	assert_true(l.is_walkable(center), "halının üstünden yürünür")
	assert_eq(sim.build.place_error(sim.state, "plant_small", p + Vector2(0.5, 0.5), 0), "", "halının üstüne bitki konur")


func test_remove_picks_item_on_top_of_rug_and_shows_refund() -> void:
	var sim: Simulation = _sim(3)
	var p: Vector2 = _rug_spot(sim)
	assert_eq(PlaceFurnitureCommand.new("round_rug", p, 0).execute(sim), "")
	assert_eq(PlaceFurnitureCommand.new("plant_small", p + Vector2(0.5, 0.5), 0).execute(sim), "")
	var l: OfficeLayout = sim.build.layout(sim.state)
	assert_eq(str(l.furniture_at(p + Vector2(0.7, 0.7))["id"]), "plant_small", "üstteki bitki önce seçilir")
	assert_eq(str(l.furniture_at(p + Vector2(1.6, 1.6))["id"]), "round_rug", "bitkinin dışında halı")
	var paid: float = sim.build.furniture_cost(sim.state, "plant_small")
	assert_almost_eq(sim.build.refund(sim.state, 1), paid * float(data.bal("build.sell_refund")), 0.01)
	assert_eq(sim.build.refund(sim.state, 9), 0.0)


func test_furniture_turns_four_ways() -> void:
	var def: Dictionary = data.furniture["bookshelf"]
	for rot: int in 4:
		var r: Rect2 = OfficeLayout.furniture_rect(def, Vector2.ZERO, rot)
		var want: Vector2 = Vector2(1.5, 0.5) if rot % 2 == 0 else Vector2(0.5, 1.5)
		assert_eq(r.size, want, "dönüş %d" % rot)


func test_desk_tier_upgrade() -> void:
	var sim: Simulation = _sim(2)
	var q0: float = sim.state.room_quality
	var cost: float = sim.build.desk_tier_cost(sim.state, "ergonomic")
	assert_almost_eq(cost, 1500.0 * sim.build.layout(sim.state).desks.size(), 0.01, "masa başına bedel (1990)")
	assert_eq(SetDeskTierCommand.new("adjustable").execute(sim), "ERR_DESK_TIER", "2005'ten önce yok")
	assert_eq(SetDeskTierCommand.new("ergonomic").execute(sim), "")
	assert_gt(sim.state.room_quality, q0)


func test_crowding_lowers_quality() -> void:
	var sim: Simulation = _sim(1)
	var q0: float = sim.state.room_quality
	for i: int in 6:
		var emp: Dictionary = sim.state.founder().duplicate(true)
		emp["id"] = "x%d" % i
		emp["is_founder"] = false
		sim.state.staff[emp["id"]] = emp
	sim.build.refresh(sim.state)
	assert_lt(sim.state.room_quality, q0, "25 m²'ye 7 kişi kalabalık")


func test_rooms_only_from_enlarged_office_on_empty_space() -> void:
	var sim: Simulation = _sim(2)
	assert_eq(sim.build.room_error(sim.state, "brainstorm", Rect2(0, 0, 4, 4)), "ERR_ROOM_LEVEL")
	sim = _sim(3)
	var empty: Rect2 = replaceable_room(sim)
	assert_true(empty.has_area(), "üstüne oda çizilebilen alan var (K-168: dinlenme odası)")
	assert_eq(sim.build.room_error(sim.state, "brainstorm", Rect2(empty.position, Vector2(2, 2))), "ERR_ROOM_SMALL")
	assert_eq(sim.build.room_error(sim.state, "brainstorm", Rect2(0, 0, 4, 4)), "ERR_ROOM_NOT_EMPTY", "çalışma alanına çizilmez")
	var rect: Rect2 = Rect2(empty.position + Vector2(0.5, 0.5), Vector2(3, 3))
	assert_false(sim.state.office_effects.has("focus_mult"))
	assert_eq(BuildRoomCommand.new("brainstorm", rect).execute(sim), "")
	assert_eq(float(sim.state.office_effects["focus_mult"]["concept"]), 1.1, "beyin fırtınası odası konsepte +%10")
	assert_eq(sim.build.room_error(sim.state, "lounge", rect.grow(1.0)), "ERR_ROOM_OVERLAP")
	assert_true(sim.build.layout(sim.state).all_reachable())
	assert_true(DemolishRoomCommand.new(0).execute(sim))
	assert_false(sim.state.office_effects.has("focus_mult"))


## K-168: üstüne oda çizilebilen en büyük hazır alan (room_types "replaceable").
static func replaceable_room(sim: Simulation) -> Rect2:
	var best: Rect2 = Rect2()
	for room: Dictionary in sim.build.layout(sim.state).rooms:
		if bool(sim.data.room_types[room["type"]].get("replaceable", false)) and not bool(room["custom"]) \
				and (room["rect"] as Rect2).get_area() > best.get_area():
			best = room["rect"]
	return best


func test_room_effects_come_from_closed_rooms() -> void:
	var home: Simulation = _sim(1)
	assert_false(home.state.office_effects.has("burnout_recovery_mult"), "ev odasındaki minder köşesi etki vermez")
	assert_false(home.state.office_effects.has("energy_rest_mult"))
	var small: Simulation = _sim(2)
	assert_eq(float(small.state.office_effects["energy_rest_mult"]), 1.25, "küçük ofisin mutfağı")
	assert_eq(float(small.state.office_effects["satisfaction"]), 2.0, "küçük ofisin toplantı odası")


func test_moving_sells_furniture_for_half() -> void:
	var sim: Simulation = _sim(1)
	sim.state.clock.week_index = 48 * 3
	sim.state.office_level = 1
	sim.build.refresh(sim.state)
	assert_eq(PlaceFurnitureCommand.new("plant_small", _free_spot(sim, "plant_small"), 0).execute(sim), "")
	var paid: float = sim.build.furniture_cost(sim.state, "plant_small")
	var cash0: float = sim.state.cash
	assert_eq(MoveOfficeCommand.new().execute(sim), "")
	assert_almost_eq(sim.state.cash, cash0 - sim.offices.move_cost(sim.state, sim.offices.current(sim.state)) + paid * 0.5, 0.01)
	assert_true((sim.state.build["furniture"] as Array).is_empty())


func test_build_survives_save() -> void:
	var sim: Simulation = _sim(2)
	assert_eq(PlaceFurnitureCommand.new("whiteboard", _free_spot(sim, "whiteboard"), 0).execute(sim), "")
	var errors: Array[String] = []
	var loaded: Simulation = SaveCodec.decode(data, SaveCodec.encode(sim), errors)
	assert_eq(errors.size(), 0)
	assert_eq((loaded.state.build["furniture"] as Array).size(), 1)
	assert_almost_eq(loaded.state.room_quality, sim.state.room_quality, 0.001, "kalite yüklemede yeniden hesaplanır")


## S6: eşya duvara yaslanabilir (eskiden arada yarım metre kalıyordu); duvarın gövdesine giremez.
func test_furniture_can_touch_a_wall_but_not_enter_it() -> void:
	var sim: Simulation = _sim(1)
	var l: OfficeLayout = sim.build.layout(sim.state)
	var t: float = data.balf("build.wall_thickness")
	var flush: Vector2 = Vector2.INF
	for z: int in range(2, int(l.size.y * 2.0) - 2):
		var p: Vector2 = Vector2(t * 0.5, z * 0.5)  # batı dış duvarının iç yüzü
		if sim.build.place_error(sim.state, "plant_small", p, 0) == "":
			flush = p
			break
	assert_ne(flush, Vector2.INF, "duvara yaslı bir yer bulunur")
	assert_eq(sim.build.place_error(sim.state, "plant_small", flush - Vector2(0.05, 0.0), 0), "ERR_PLACE_BLOCKED",
		"duvarın içine giremez")


func test_wall_snap_pulls_item_to_the_wall() -> void:
	var sim: Simulation = _sim(1)
	var l: OfficeLayout = sim.build.layout(sim.state)
	var t: float = data.balf("build.wall_thickness")
	var r: Rect2 = l.snap_to_walls(Rect2(Vector2(0.3, 3.0), Vector2(0.5, 0.5)), t, data.balf("build.wall_snap_distance"))
	assert_almost_eq(r.position.x, t * 0.5, 0.001, "yakındaki duvarın yüzüne yaslanır")


func test_hanging_plant_hangs_over_floor_items_and_on_walls() -> void:
	var sim: Simulation = _sim(1)
	var l: OfficeLayout = sim.build.layout(sim.state)
	var desk: Rect2 = Rect2()
	for prop: Dictionary in l.props:
		if prop["kind"] == "desk":
			desk = prop["rect"]
			break
	assert_ne(desk, Rect2(), "ofiste masa var")
	var over: Vector2 = desk.get_center() - Vector2(0.25, 0.25)
	assert_eq(sim.build.place_error(sim.state, "hanging_plant", over, 0), "", "asılı saksı masanın üstüne asılır")
	assert_eq(sim.build.place_error(sim.state, "plant_small", over, 0), "ERR_PLACE_BLOCKED", "yerdeki saksı masaya giremez")
	assert_eq(sim.build.place(sim.state, sim.economy, "hanging_plant", over, 0), "")
	assert_eq(sim.build.place_error(sim.state, "hanging_plant", over, 0), "ERR_PLACE_BLOCKED", "iki saksı aynı yere asılmaz")
	var t: float = data.balf("build.wall_thickness")
	var on_wall: Rect2 = l.snap_to_walls(Rect2(Vector2(0.3, 3.0), Vector2(0.5, 0.5)), t, data.balf("build.wall_snap_distance"))
	assert_eq(sim.build.place_error(sim.state, "hanging_plant", on_wall.position, 0), "", "duvara asılır")
