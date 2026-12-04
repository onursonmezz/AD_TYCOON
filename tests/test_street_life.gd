extends GutTest
## K-162: sokak hayatı. Trafik ışıkları iki ekseni aynı anda yeşil yakmaz; arabalar hep şeritte kalır (kaldırıma
## çıkmaz) ve kırmızıda (sarıda karar vermiş olmadıkça) kavşağa girmez; yayalar ve arabalar oyunun durumuna ve zarına dokunmaz.

var data: GameData


func before_all() -> void:
	data = GameData.load_from()


func _life(level: int) -> Dictionary:
	GameState.new_game(5)
	GameState.sim.state.office_level = level
	GameState.sim.build.refresh(GameState.sim.state)
	var layout: OfficeLayout = GameState.sim.build.layout(GameState.sim.state)
	var plan: Dictionary = OfficeTown.plan(layout, level)
	var root: Node3D = Node3D.new()
	add_child_autofree(root)
	var traffic: TownTraffic = TownTraffic.new()
	traffic.setup(plan, level)
	root.add_child(traffic)
	var walkers: TownWalkers = TownWalkers.new()
	walkers.setup(plan, level, traffic)
	root.add_child(walkers)
	return {"plan": plan, "traffic": traffic, "walkers": walkers}


func after_each() -> void:
	GameState.end_game()


func test_lights_never_green_both_ways() -> void:
	var life: Dictionary = _life(2)
	var traffic: TownTraffic = life["traffic"]
	assert_gt(traffic.crossings.size(), 0)
	var key: Vector2i = traffic.crossings.keys()[0]
	var seen: Dictionary = {}
	for i: int in 300:
		traffic.clock = float(i) * 0.1
		var a: int = traffic.axis_state(key, 0)
		var b: int = traffic.axis_state(key, 1)
		assert_true(a == TownTraffic.AXIS_RED or b == TownTraffic.AXIS_RED, "bir eksen hep kırmızı")
		seen[a] = true
	assert_eq(seen.size(), 3, "yeşil, sarı ve kırmızı sırayla yanıyor")


func test_cars_stay_in_lanes_and_stop_on_red() -> void:
	var life: Dictionary = _life(3)
	var traffic: TownTraffic = life["traffic"]
	await wait_physics_frames(1)
	assert_gt(traffic.car_count(), 0, "arabalar var")
	var rw: float = float(data.models["street_layout"]["road_width"])
	var band: float = rw + float(data.models["street_layout"]["sidewalk_width"]) * 2.0
	var cars: Array = traffic.get("_cars")
	var inside: Dictionary = {}
	var off_lane: int = 0
	var ran_red: int = 0
	for i: int in 900:
		traffic.step(0.1)
		for car: Dictionary in cars:
			var g: Vector2 = traffic._ground(car)
			var best: float = INF
			for road: Dictionary in traffic.roads:
				var along: Vector2 = road["along"]
				var rel: Vector2 = g - (road["mid"] as Vector2)
				best = minf(best, absf(rel.dot(Vector2(along.y, along.x))))
			off_lane += int(best > rw * 0.5)
			# Kavşağa giriş anı: girerken kendi ekseninin ışığı kırmızı olmamalı.
			var road: Dictionary = traffic.roads[int(car["road"])]
			var now_in: bool = false
			for cut: float in road["cuts"]:
				if absf(float(car["x"]) - cut) < band * 0.5:
					now_in = true
					if not bool(inside.get(car["node"], false)):
						var p: Vector2 = (road["mid"] as Vector2) + (road["along"] as Vector2) * cut
						# Sarıda girmeye karar veren yavaş araba kırmızının ilk anında girebilir; bir saniyedir kırmızıysa ihlal.
						var key: Vector2i = traffic.crossing_key(p)
						var red: bool = traffic.axis_state(key, int(road["axis"])) == TownTraffic.AXIS_RED
						traffic.clock -= 1.0
						red = red and traffic.axis_state(key, int(road["axis"])) == TownTraffic.AXIS_RED
						traffic.clock += 1.0
						ran_red += int(red)
			inside[car["node"]] = now_in
	assert_eq(off_lane, 0, "arabalar kaldırıma çıkmıyor")
	assert_eq(ran_red, 0, "kırmızıda kavşağa giren yok")


func test_life_does_not_touch_the_game() -> void:
	var life: Dictionary = _life(2)
	await wait_physics_frames(2)
	var walkers: TownWalkers = life["walkers"]
	assert_gt(walkers.walker_count(), 0, "yayalar var")
	var before: String = var_to_str(GameState.sim.state.to_dict())
	var rng_before: String = var_to_str(GameState.sim.state.rng.to_dict())
	(life["traffic"] as TownTraffic).step(30.0)
	await wait_physics_frames(5)
	assert_eq(var_to_str(GameState.sim.state.rng.to_dict()), rng_before, "oyunun zarı değişmedi")
	assert_eq(var_to_str(GameState.sim.state.to_dict()), before, "kayıt değişmedi")


func test_paused_game_freezes_street() -> void:
	var life: Dictionary = _life(2)
	Clock.set_paused(true)
	assert_eq((life["traffic"] as TownTraffic).life_speed(), 0.0, "duraklatınca sokak durur")
	Clock.set_speed(0)
	assert_gt((life["traffic"] as TownTraffic).life_speed(), 0.0)
	Clock.set_paused(true)
