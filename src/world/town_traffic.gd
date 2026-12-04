class_name TownTraffic
extends Node3D
## Mahallenin trafiği (K-162): kavşaklarda sırayla yanan trafik ışıkları ve şeritlerinde giden, kırmızıda ve öndeki
## arabanın arkasında duran, kavşakta bazen dönen arabalar. Yalnızca görüntü: oyunun zarına (state.rng) ve kayda
## dokunmaz, kendi zarı var. Ofisin çevresinde life_radius içinde yaşar; dışarı çıkan araba kenardan yeniden girer.
## Oyuncu duraklatınca durur, hızlanınca hızlanır (speed_cap'e kadar); açık pencere ve gezintide normal hızda akar.
## Ayarlar data/models.json "neighborhood" → "life".

const AXIS_GREEN: int = 0
const AXIS_YELLOW: int = 1
const AXIS_RED: int = 2

## { mid, along, length, cuts: Array (sıralı), axis: 0 ana yola paralel | 1 ara sokak }
var roads: Array[Dictionary] = []
## kavşak anahtarı → { p, offset, roads: [paralel yol indeksi, ara sokak indeksi] }
var crossings: Dictionary = {}
var center: Vector2 = Vector2.ZERO
var radius: float = 40.0
var clock: float = 0.0
var _cfg: Dictionary = {}
var _cars: Array[Dictionary] = []
var _lights: Array[Dictionary] = []
var _lens_mats: Array[StandardMaterial3D] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _car_count: int = 0
var _rw: float = 4.0
var _band: float = 8.0
var _world: OfficeWorld = null


func setup(plan: Dictionary, level: int) -> void:
	name = "TownTraffic"
	_cfg = DataDB.data.models["neighborhood"]["life"]
	var sl: Dictionary = DataDB.data.models["street_layout"]
	_rw = float(sl["road_width"])
	_band = _rw + float(sl["sidewalk_width"]) * 2.0
	center = plan["center"]
	radius = float(plan["life_radius"])
	_rng.seed = int(_cfg["seed"])
	var counts: Array = _cfg["cars"]
	_car_count = int(counts[clampi(level - 1, 0, counts.size() - 1)])
	var t0: Vector2 = plan["roads"][0]["along"]
	for road: Dictionary in plan["roads"]:
		var cuts: Array = (road["cuts"] as Array).duplicate()
		cuts.sort()
		roads.append({"mid": road["mid"], "along": road["along"], "length": float(road["length"]), "cuts": cuts,
			"axis": 0 if (road["along"] as Vector2).is_equal_approx(t0) else 1})
	for i: int in roads.size():
		var road: Dictionary = roads[i]
		if int(road["axis"]) != 0:
			continue
		for j: int in roads.size():
			if int(roads[j]["axis"]) != 1:
				continue
			var p: Vector2 = _meet(road, roads[j])
			var key: Vector2i = key_of(p)
			var h: int = absi(hash(key))
			crossings[key] = {"p": p, "offset": float(h % 1000) / 1000.0 * cycle_length(), "roads": [i, j]}


static func key_of(p: Vector2) -> Vector2i:
	return Vector2i(roundi(p.x * 10.0), roundi(p.y * 10.0))


## Noktadaki kavşağın anahtarı (yuvarlama farkına karşı komşu anahtarlara da bakar); yoksa key_of(p).
func crossing_key(p: Vector2) -> Vector2i:
	var k: Vector2i = key_of(p)
	if crossings.has(k):
		return k
	for dx: int in [-1, 0, 1]:
		for dy: int in [-1, 0, 1]:
			if crossings.has(k + Vector2i(dx, dy)):
				return k + Vector2i(dx, dy)
	return k


## İki dik yolun kesiştiği nokta.
static func _meet(a: Dictionary, b: Dictionary) -> Vector2:
	var along_a: Vector2 = a["along"]
	var x: float = ((b["mid"] as Vector2) - (a["mid"] as Vector2)).dot(along_a)
	return (a["mid"] as Vector2) + along_a * x


func cycle_length() -> float:
	var c: Array = _cfg["light_cycle"]
	return 2.0 * (float(c[0]) + float(c[1]) + float(c[2]))


## Kavşakta bir eksenin ışığı (0 yeşil, 1 sarı, 2 kırmızı). axis: o eksen boyunca giden yol (0 paralel, 1 ara sokak).
func axis_state(key: Vector2i, axis: int) -> int:
	if not crossings.has(key):
		return AXIS_GREEN
	var c: Array = _cfg["light_cycle"]
	var g: float = float(c[0])
	var y: float = float(c[1])
	var r: float = float(c[2])
	var t: float = fposmod(clock + float(crossings[key]["offset"]), cycle_length())
	var half: float = g + y + r
	var mine: float = t if axis == 0 else fposmod(t - half, cycle_length())
	if mine < g:
		return AXIS_GREEN
	if mine < g + y:
		return AXIS_YELLOW
	return AXIS_RED


func _ready() -> void:
	var top: float = TownStreets.sidewalk_top()
	var corner: float = _rw * 0.5 + float(_cfg["light_inset"])
	var town: Dictionary = DataDB.data.models["town"]
	var batch: ModelBatch = ModelBatch.new()
	for col: Array in _cfg["lens_colors"]:
		var m: StandardMaterial3D = StandardMaterial3D.new()
		m.albedo_color = OfficeDressing.color_of(col)
		m.emission_enabled = true
		m.emission = m.albedo_color
		m.emission_energy_multiplier = float(_cfg["lens_energy"])
		_lens_mats.append(m)
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = float(_cfg["lens_radius"])
	sphere.height = sphere.radius * 2.0
	for key: Vector2i in crossings:
		var cr: Dictionary = crossings[key]
		var p: Vector2 = cr["p"]
		if p.distance_to(center) > radius + _band:
			continue
		var a: Vector2 = roads[int(cr["roads"][0])]["along"]
		var b: Vector2 = roads[int(cr["roads"][1])]["along"]
		for approach: Array in [[a, 0], [-a, 0], [b, 1], [-b, 1]]:
			var h: Vector2 = approach[0]
			var pos: Vector2 = p - h * corner + TownStreets.right_of(h) * corner
			var face: Vector2 = -h
			batch.add_def(town["traffic_light"], pos, rad_to_deg(atan2(face.x, face.y)), 1.0, top)
			var sign_pos: Vector2 = p - h * (_band * 0.5 + float(_cfg["sign_back"])) + TownStreets.right_of(h) * (_band * 0.5 - 0.4)
			batch.add_def(town["crossing_sign"], sign_pos, rad_to_deg(atan2(face.x, face.y)), 1.0, top)
			var lens: MeshInstance3D = MeshInstance3D.new()
			lens.mesh = sphere
			lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var front: Vector2 = pos + face * float(_cfg["lens_forward"])
			lens.position = Vector3(front.x, top, front.y)
			add_child(lens)
			_lights.append({"node": lens, "key": key, "axis": int(approach[1]), "state": -1, "base": top})
	batch.flush(self)
	for i: int in _car_count:
		_spawn_car(true)
	_update_lights()


func _update_lights() -> void:
	var lenses: Array = _cfg["lenses"]
	for l: Dictionary in _lights:
		var st: int = axis_state(l["key"], int(l["axis"]))
		if st == int(l["state"]):
			continue
		l["state"] = st
		var node: MeshInstance3D = l["node"]
		# Gözler yukarıdan: kırmızı, sarı, yeşil.
		node.position.y = float(l["base"]) + float(lenses[2 - st])
		node.material_override = _lens_mats[2 - st]


# --- arabalar ------------------------------------------------------------------

## Yeni araba: initial ise çemberin içinde rastgele bir yerde, değilse çemberin kenarından içeri doğru.
func _spawn_car(initial: bool, car: Dictionary = {}) -> void:
	for attempt: int in 20:
		var ri: int = _rng.randi_range(0, roads.size() - 1)
		var chord: Vector2 = _chord(roads[ri])
		if chord.y - chord.x < 10.0:
			continue
		var dir: float = 1.0 if _rng.randf() < 0.5 else -1.0
		var x: float = _rng.randf_range(chord.x, chord.y) if initial else (chord.x + 1.0 if dir > 0.0 else chord.y - 1.0)
		if not _free(ri, dir, x, 9.0) or not _clear_of_crossing(roads[ri], x):
			continue
		if car.is_empty():
			var ids: Array = DataDB.data.models["neighborhood"]["cars"]
			var def: Dictionary = DataDB.data.models["town"][str(ids[_rng.randi_range(0, ids.size() - 1)])]
			var node: Node3D = ModelLibrary.instance(str(def["model"]), OfficeDressing._v2(def["size"]), float(def["height"]), 0.0)
			if node == null:
				node = Node3D.new()
				OfficeDressing.box(node, Vector3(0, float(def["height"]) * 0.5, 0), Vector3(3.8, float(def["height"]), 1.6),
					OfficeDressing.color_of(def["color"]))
			add_child(node)
			car = {"node": node}
			_cars.append(car)
		car["road"] = ri
		car["dir"] = dir
		car["x"] = x
		car["v"] = float(_cfg["car_speed"]) * (0.0 if initial else 0.8)
		_place(car, true)
		return


## Yolun çemberin içinde kalan parçası (yol koordinatında x aralığı).
func _chord(road: Dictionary) -> Vector2:
	var along: Vector2 = road["along"]
	var rel: Vector2 = (road["mid"] as Vector2) - center
	var b: float = rel.dot(along)
	var c: float = rel.length_squared() - radius * radius
	var disc: float = b * b - c
	if disc <= 0.0:
		return Vector2.ZERO
	var s: float = sqrt(disc)
	var half: float = float(road["length"]) * 0.5
	return Vector2(maxf(-b - s, -half), minf(-b + s, half))


func _clear_of_crossing(road: Dictionary, x: float) -> bool:
	for cut: float in road["cuts"]:
		if absf(x - cut) < _band * 0.5 + 3.0:
			return false
	return true


func _free(ri: int, dir: float, x: float, gap: float) -> bool:
	for c: Dictionary in _cars:
		if c.has("road") and int(c["road"]) == ri and float(c["dir"]) == dir and absf(float(c["x"]) - x) < gap:
			return false
	return true


func car_count() -> int:
	return _cars.size()


func car_positions() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for c: Dictionary in _cars:
		out.append(_ground(c))
	return out


## Arabanın şeritteki yeri: yolun ortasından sağ şeride (gidiş yönüne göre).
func _ground(car: Dictionary) -> Vector2:
	var road: Dictionary = roads[int(car["road"])]
	var h: Vector2 = (road["along"] as Vector2) * float(car["dir"])
	return (road["mid"] as Vector2) + (road["along"] as Vector2) * float(car["x"]) + TownStreets.right_of(h) * _rw * 0.25


func _place(car: Dictionary, snap: bool, dt: float = 0.0) -> void:
	var node: Node3D = car["node"]
	var g: Vector2 = _ground(car)
	var road: Dictionary = roads[int(car["road"])]
	var h: Vector2 = (road["along"] as Vector2) * float(car["dir"])
	var yaw: float = atan2(-h.y, h.x)  # modelin önü yerel +X
	var target: Vector3 = Vector3(g.x, 0.01, g.y)
	if snap:
		node.position = target
		node.rotation.y = yaw
		return
	var w: float = clampf(dt * float(_cfg["car_smooth"]), 0.0, 1.0)
	node.position = node.position.lerp(target, w)
	node.rotation.y = lerp_angle(node.rotation.y, yaw, w)


## Oyunun hızına göre hayatın hızı: oyuncu duraklatınca 0; açık pencere saati tutarken ve gezintide 1x
## (sokak pencere arkasında donmasın); oyun akarken oyunun hızı (speed_cap'e kadar).
func life_speed() -> float:
	if _world == null:
		var n: Node = get_parent()
		while n != null and not (n is OfficeWorld):
			n = n.get_parent()
		_world = n as OfficeWorld
	if _world != null and _world.tour != null:
		return 1.0
	if not GameState.has_game() or Clock.paused:
		return 0.0
	if not Clock.is_running():
		return 1.0
	return minf(float(Clock.speeds()[Clock.speed_index]), float(_cfg["speed_cap"]))


func _process(delta: float) -> void:
	step(delta * life_speed())


## dt saniye ilerletir (testler doğrudan çağırır).
func step(dt: float) -> void:
	if dt <= 0.0:
		return
	clock += dt
	_update_lights()
	for car: Dictionary in _cars:
		_drive(car, dt)


func _drive(car: Dictionary, dt: float) -> void:
	var road: Dictionary = roads[int(car["road"])]
	var dir: float = car["dir"]
	var x: float = car["x"]
	var vmax: float = float(_cfg["car_speed"])
	var decel: float = float(_cfg["car_decel"])
	var half_len: float = float(_cfg["car_length"]) * 0.5
	var limit: float = vmax
	var next_cut: float = INF
	for cut: float in road["cuts"]:
		if (cut - x) * dir > 0.0 and absf(cut - x) < absf(next_cut - x):
			next_cut = cut
	if next_cut < INF:
		var p: Vector2 = (road["mid"] as Vector2) + (road["along"] as Vector2) * next_cut
		var st: int = axis_state(crossing_key(p), int(road["axis"]))
		var to_stop: float = absf(next_cut - x) - (_band * 0.5 + float(_cfg["stop_back"]) + half_len)
		# Sarıda ancak sert frenle durabilecek kadar yakınsa geçer (fren eğrisindeki araba hep durabilir); kırmızıda
		# çizgiyi geçmemişse durur.
		var v0: float = car["v"]
		var can_stop: bool = to_stop >= v0 * v0 / (2.0 * decel * float(_cfg["hard_brake"]))
		var must_stop: bool = st == AXIS_RED or (st == AXIS_YELLOW and can_stop)
		if must_stop and to_stop > -0.5:
			limit = minf(limit, sqrt(2.0 * decel * maxf(to_stop, 0.0)))
	for o: Dictionary in _cars:
		if o == car or int(o["road"]) != int(car["road"]) or float(o["dir"]) != dir:
			continue
		var ahead: float = (float(o["x"]) - x) * dir
		if ahead > 0.0:
			var gap: float = ahead - float(_cfg["car_length"]) - float(_cfg["car_gap"])
			limit = minf(limit, sqrt(2.0 * decel * maxf(gap, 0.0)))
	var v: float = car["v"]
	v = minf(limit, v + float(_cfg["car_accel"]) * dt) if v < limit else limit
	car["v"] = v
	var nx: float = x + dir * v * dt
	car["x"] = nx
	# Kavşağın ortasını geçince bazen döner.
	if next_cut < INF and (next_cut - x) * dir > 0.0 and (next_cut - nx) * dir <= 0.0 and _rng.randf() < float(_cfg["car_turn"]):
		_turn(car, (road["mid"] as Vector2) + (road["along"] as Vector2) * next_cut, absf(nx - next_cut))
	if _ground(car).distance_to(center) > radius + 2.0:
		_spawn_car(false, car)
		return
	_place(car, false, dt)


func _turn(car: Dictionary, p: Vector2, over: float) -> void:
	var cr: Dictionary = crossings.get(crossing_key(p), {})
	if cr.is_empty():
		return
	var road: Dictionary = roads[int(car["road"])]
	var h: Vector2 = (road["along"] as Vector2) * float(car["dir"])
	var new_h: Vector2 = TownStreets.right_of(h) * (1.0 if _rng.randf() < 0.5 else -1.0)
	var other: int = int(cr["roads"][1]) if int(cr["roads"][0]) == int(car["road"]) else int(cr["roads"][0])
	var o_road: Dictionary = roads[other]
	var o_along: Vector2 = o_road["along"]
	var o_dir: float = signf(new_h.dot(o_along))
	var ox: float = (p - (o_road["mid"] as Vector2)).dot(o_along) + o_dir * over
	if not _free(other, o_dir, ox, 7.0):
		return
	car["road"] = other
	car["dir"] = o_dir
	car["x"] = ox
