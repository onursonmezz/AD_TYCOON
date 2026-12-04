extends GutTest
## K-160: ofisin çevresindeki mahalle (OfficeTown.plan): yollar ekranın ötesine uzanır, komşu binalar ofise, yollara
## ve birbirine girmez, her açılışta aynı yerleşir.

var data: GameData


func before_all() -> void:
	data = GameData.load_from()


func _layout(level: int) -> OfficeLayout:
	var sim: Simulation = Simulation.new(data, 4)
	sim.state.office_level = level
	sim.build.refresh(sim.state)
	return sim.build.layout(sim.state)


func _bands(plan: Dictionary) -> Array[Rect2]:
	var band: float = float(data.models["street_layout"]["sidewalk_width"]) * 2.0 + float(data.models["street_layout"]["road_width"])
	var out: Array[Rect2] = []
	for road: Dictionary in plan["roads"]:
		var along: Vector2 = road["along"]
		var across: Vector2 = Vector2(along.y, along.x)
		var half: Vector2 = (along * float(road["length"]) * 0.5 + across * band * 0.5).abs()
		out.append(Rect2((road["mid"] as Vector2) - half, half * 2.0))
	return out


func test_neighbours_stay_out_of_office_roads_and_each_other() -> void:
	for level: int in [1, 2, 3, 4, 5]:
		var layout: OfficeLayout = _layout(level)
		var plan: Dictionary = OfficeTown.plan(layout, level)
		var lots: Array = plan["lots"]
		assert_gt(lots.size(), 10, "mahallede komşu var (ofis %d)" % level)
		var office: Rect2 = Rect2(Vector2.ZERO, layout.size)
		var bands: Array[Rect2] = _bands(plan)
		var bad: int = 0
		for i: int in lots.size():
			var r: Rect2 = lots[i]["rect"]
			assert_true(data.models["town"].has(lots[i]["id"]))
			bad += int(r.intersects(office) or r.intersects(plan["plot"]))
			bad += int(not (lots[i]["lot"] as Rect2).grow(0.01).encloses(r))
			for b: Rect2 in bands:
				bad += int(r.intersects(b))
			for j: int in range(i + 1, lots.size()):
				bad += int(r.intersects(lots[j]["rect"]))
		assert_eq(bad, 0, "bina ofise, yola, başka binaya girmiyor ve parselinde (ofis %d)" % level)
		# K-161: parklar da yola, ofise ve binalara girmez; ofisin arkasında bir park var.
		var parks: Array = plan["parks"]
		assert_gt(parks.size(), 0, "mahallede park var (ofis %d)" % level)
		var behind: bool = false
		for pk: Rect2 in parks:
			bad += int(pk.intersects(plan["plot"]))
			for b: Rect2 in bands:
				bad += int(pk.grow(-0.05).intersects(b))
			for lot: Dictionary in lots:
				bad += int(pk.grow(-0.05).intersects(lot["lot"]))
			behind = behind or pk.has_point(_behind_point(layout))
		assert_eq(bad, 0, "park yola, ofise ve parsellere girmiyor (ofis %d)" % level)
		assert_true(behind, "ofisin arkası park (ofis %d)" % level)


## Ofisin arkasında, parselin 10 m ötesinde bir nokta (giriş güneyde: arkası kuzey).
func _behind_point(layout: OfficeLayout) -> Vector2:
	var n: Vector2 = OfficeDressing.OUTWARD[OfficeOutdoor.entrance_side(layout)]
	var back_edge: Vector2 = layout.size * 0.5 - n * (layout.size * 0.5).dot(n.abs())
	return back_edge - n * (float(data.models["neighborhood"]["plot_margin"]) + 10.0)


func test_side_road_runs_past_the_office() -> void:
	var layout: OfficeLayout = _layout(2)
	var plan: Dictionary = OfficeTown.plan(layout, 2)
	var n: Vector2 = OfficeDressing.OUTWARD[OfficeOutdoor.entrance_side(layout)]
	var nearest: float = INF
	for road: Dictionary in plan["roads"]:
		if (road["along"] as Vector2).is_equal_approx(n.abs()):
			var t: Vector2 = Vector2(-n.y, n.x).abs()
			nearest = minf(nearest, absf(((road["mid"] as Vector2) - layout.size * 0.5).dot(t)))
	var half: float = layout.size.x * 0.5 if absf(n.y) > 0.5 else layout.size.y * 0.5
	assert_lt(nearest - half, 12.0, "ofisin yanından arkaya giden yol binaya yakın")


func test_streets_reach_past_the_view() -> void:
	var layout: OfficeLayout = _layout(2)
	var plan: Dictionary = OfficeTown.plan(layout, 2)
	var r: float = OfficeTown.reach(layout)
	assert_gt(r, layout.size.length() * 2.0 + 6.0, "mahalle en uzak kameranın baktığı yerden öteye uzanıyor")
	var main: Dictionary = plan["roads"][0]
	assert_almost_eq(float(main["length"]), r * 2.0, 0.01)
	var cross: int = 0
	for road: Dictionary in plan["roads"]:
		cross += int((road["along"] as Vector2).is_equal_approx(Vector2(0, 1)))
	assert_gte(cross, 2, "ofisin iki yanında ara sokak")
	assert_gt((plan["cars"] as Array).size(), 0)
	assert_gt((plan["trees"] as Array).size(), 10)


func test_same_town_every_time() -> void:
	var layout: OfficeLayout = _layout(3)
	var a: Dictionary = OfficeTown.plan(layout, 3)
	var b: Dictionary = OfficeTown.plan(layout, 3)
	assert_eq(var_to_str(a["lots"]), var_to_str(b["lots"]))
	assert_eq(var_to_str(a["cars"]), var_to_str(b["cars"]))


func test_bigger_office_bigger_buildings() -> void:
	var small: Array = OfficeTown.plan(_layout(1), 1)["lots"]
	var big: Array = OfficeTown.plan(_layout(5), 5)["lots"]
	var houses: int = 0
	for lot: Dictionary in small:
		houses += int(bool(data.models["town"][lot["id"]].get("house", false)))
	var towers: int = 0
	for lot: Dictionary in big:
		towers += int(str(lot["id"]).begins_with("apartment") or lot["id"] == "office_block")
	assert_gt(float(houses) / small.size(), 0.6, "garaj çevresi çoğunlukla ev")
	assert_gt(float(towers) / big.size(), 0.6, "plaza çevresi çoğunlukla apartman ve iş binası")


func test_town_models_exist() -> void:
	var root: String = str(data.models["root"])
	for id: String in data.models["town"]:
		assert_true(ResourceLoader.exists(root + str(data.models["town"][id]["model"])), id)


## K-163: kaldırım eşyaları kaldırımda ve yayaların yürüdüğü çizgiden uzak; ana yolda otobüs durağı; dükkânlar çeşitli.
func test_street_furniture_leaves_the_walkway_free() -> void:
	var sl: Dictionary = data.models["street_layout"]
	var rw: float = float(sl["road_width"])
	var k: float = (rw + float(sl["sidewalk_width"])) * 0.5
	for level: int in [2, 5]:
		var layout: OfficeLayout = _layout(level)
		var plan: Dictionary = OfficeTown.plan(layout, level)
		var on_walk: int = 0
		var count: int = 0
		for prop: Dictionary in plan["props"]:
			if float(prop.get("y", 0.0)) < 0.5:
				continue
			count += 1
			var best: float = INF
			for road: Dictionary in plan["roads"]:
				var along: Vector2 = road["along"]
				var off: float = absf(((prop["center"] as Vector2) - (road["mid"] as Vector2)).dot(Vector2(along.y, along.x)))
				best = minf(best, off)
			on_walk += int(best < rw * 0.5 or absf(best - k) < 0.4)
		assert_gt(count, 10, "kaldırımda eşya var (ofis %d)" % level)
		assert_eq(on_walk, 0, "eşyalar yolda ya da yürüme çizgisinde değil (ofis %d)" % level)
		assert_gt((plan["bus_stops"] as Array).size(), 0, "otobüs durağı var (ofis %d)" % level)


func test_shops_come_in_kinds() -> void:
	var kinds: Dictionary = {}
	for level: int in [2, 3]:
		for lot: Dictionary in OfficeTown.plan(_layout(level), level)["lots"]:
			if str(lot["id"]).begins_with("shop"):
				kinds[lot["id"]] = true
	assert_false(kinds.has("shop"), "düz dükkân yerine çeşitler")
	assert_gt(kinds.size(), 1, "birden çok dükkân çeşidi")


## K-165: yaprak kartlı bitkilerin içi dolu (koyu yeşil dolgu) ve kartlar iki yüzlü.
func test_foliage_is_filled_and_double_sided() -> void:
	for rel: String in data.models["foliage"]:
		var node: Node3D = ModelLibrary.instance(rel, Vector2(2, 2), 3.0)
		if node == null:
			continue
		var fills: int = 0
		for child: Node in node.get_children():
			fills += int(child is MeshInstance3D and (child as MeshInstance3D).mesh is SphereMesh)
		assert_eq(fills, (data.models["foliage"][rel]["fill"] as Array).size(), "%s dolgu kütleleri" % rel)
		for mi: Node in node.find_children("*", "MeshInstance3D", true, false):
			var mesh: Mesh = (mi as MeshInstance3D).mesh
			if mesh is ArrayMesh:
				for i: int in mesh.get_surface_count():
					var mat: BaseMaterial3D = mesh.surface_get_material(i) as BaseMaterial3D
					if mat != null:
						assert_eq(mat.cull_mode, BaseMaterial3D.CULL_DISABLED, "%s iki yüzlü" % rel)
		node.free()
