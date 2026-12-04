class_name TownWalkers
extends Node3D
## Sokaktaki insanlar (K-162): kaldırımda yürür, köşede ya düz devam eder (kendi yönündeki ışık yeşilken yaya
## geçidinden karşıya geçer), ya köşeyi döner, ya da öbür yolu geçip döner; bazıları parkta bankta oturur.
## Karakterler ofisteki çalışanlarla aynı modüler karakterler (yılın modasına göre rastgele kıyafet), tıklanmaz.
## Yalnızca görüntü: oyunun zarına ve kayda dokunmaz. Hız TownTraffic.life_speed ile aynı (duraklatınca durur).
## Ayarlar data/models.json "neighborhood" → "life".

var _traffic: TownTraffic
var _cfg: Dictionary = {}
var _plan: Dictionary = {}
var _walkers: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _count: int = 0
var _k: float = 3.0  # kaldırım çizgisinin yol ortasına uzaklığı
var _rw: float = 4.0
var _top: float = 0.12


func setup(plan: Dictionary, level: int, traffic: TownTraffic) -> void:
	name = "TownWalkers"
	_plan = plan
	_traffic = traffic
	_cfg = DataDB.data.models["neighborhood"]["life"]
	var sl: Dictionary = DataDB.data.models["street_layout"]
	_rw = float(sl["road_width"])
	_k = (_rw + float(sl["sidewalk_width"])) * 0.5
	_top = TownStreets.sidewalk_top()
	_rng.seed = int(_cfg["seed"]) + 1
	var counts: Array = _cfg["walkers"]
	_count = int(counts[clampi(level - 1, 0, counts.size() - 1)])


func _ready() -> void:
	var year: int = GameState.sim.state.clock.year() if GameState.has_game() else 2000
	for i: int in _count:
		var w: Dictionary = {"node": _person(i, year), "sit": false}
		_walkers.append(w)
		_respawn(w, true)
	# Parkta oturanlar: çembere en yakın banklar.
	var benches: Array = (_plan["benches"] as Array).duplicate()
	benches.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return (a["center"] as Vector2).distance_to(_traffic.center) < (b["center"] as Vector2).distance_to(_traffic.center))
	for i: int in mini(int(_cfg["sitters"]), benches.size()):
		var bench: Dictionary = benches[i]
		if (bench["center"] as Vector2).distance_to(_traffic.center) > _traffic.radius:
			break
		var node: OfficeCharacter = _person(_count + i, year)
		var yaw: float = deg_to_rad(float(bench["yaw"]))
		var front: Vector2 = Vector2(sin(yaw), cos(yaw))
		var seat: Vector2 = (bench["center"] as Vector2) + front * float(_cfg["bench_forward"])
		node.teleport(seat)
		node.set_activity("sit")
		node.walk(PackedVector2Array([seat]), front, true)
		_walkers.append({"node": node, "sit": true})


func _person(i: int, year: int) -> OfficeCharacter:
	var node: OfficeCharacter = OfficeCharacter.new()
	var gender: String = ["female", "male", "neutral"][i % 3] if i % 7 != 6 else "female"
	node.setup("", CharacterLook.make(DataDB.data, {"id": "walker_%d" % i, "gender": gender}, year, year), false)
	for child: Node in node.get_children():
		if child is Area3D:
			child.queue_free()  # sokaktakiler tıklanmaz
	add_child(node)
	return node


func walker_count() -> int:
	return _walkers.size()


## Kaldırım çizgisindeki nokta: yolun ortasından side yönünde _k uzakta.
func _line(ri: int, side: float, x: float) -> Vector2:
	var road: Dictionary = _traffic.roads[ri]
	var along: Vector2 = road["along"]
	return (road["mid"] as Vector2) + along * x + Vector2(along.y, along.x) * side * _k


func _respawn(w: Dictionary, initial: bool) -> void:
	for attempt: int in 30:
		var ri: int = _rng.randi_range(0, _traffic.roads.size() - 1)
		var chord: Vector2 = _traffic._chord(_traffic.roads[ri])
		if chord.y - chord.x < 12.0:
			continue
		var x: float = _rng.randf_range(chord.x + 2.0, chord.y - 2.0) if initial else \
			(chord.x + 1.0 if _rng.randf() < 0.5 else chord.y - 1.0)
		if not _traffic._clear_of_crossing(_traffic.roads[ri], x):
			continue
		w["road"] = ri
		w["side"] = 1.0 if _rng.randf() < 0.5 else -1.0
		w["dir"] = (1.0 if _rng.randf() < 0.5 else -1.0) if initial else (1.0 if x < (chord.x + chord.y) * 0.5 else -1.0)
		w["x"] = x
		w["wait"] = {}
		var node: OfficeCharacter = w["node"]
		node.ground_y = _top
		node.teleport(_line(ri, w["side"], x))
		_next(w)
		return


## Bir sonraki köşeye kadar yürür (köşe = kavşaktaki kaldırım karesinin ortası).
func _next(w: Dictionary) -> void:
	var road: Dictionary = _traffic.roads[int(w["road"])]
	var dir: float = w["dir"]
	var x: float = w["x"]
	var target_x: float = x + dir * 1000.0
	for cut: float in road["cuts"]:
		var corner: float = cut - dir * _k
		if (corner - x) * dir > 0.3 and absf(corner - x) < absf(target_x - x):
			target_x = corner
	w["to_x"] = target_x
	w["corner"] = absf(target_x - x) < 999.0
	var node: OfficeCharacter = w["node"]
	var dest: Vector2 = _line(int(w["road"]), w["side"], target_x)
	if not bool(w["corner"]):
		dest = node.ground_pos() + (dest - node.ground_pos()).normalized() * _traffic.radius * 2.0
	node.walk(PackedVector2Array([dest]), (dest - node.ground_pos()).normalized(), false)


func _process(delta: float) -> void:
	var speed: float = _traffic.life_speed() if _traffic != null else 0.0
	for w: Dictionary in _walkers:
		var node: OfficeCharacter = w["node"]
		# Duraklatınca donar; ama ilk karelerde bir kez işlensin (yoksa duruşu hiç kurulmaz).
		w["frames"] = int(w.get("frames", 0)) + 1
		var live: bool = speed > 0.0 or int(w["frames"]) < 4
		node.process_mode = Node.PROCESS_MODE_INHERIT if live else Node.PROCESS_MODE_DISABLED
		node.speed_mult = speed * float(_cfg["walk_speed"])
		if bool(w["sit"]) or speed <= 0.0:
			continue
		var g: Vector2 = node.ground_pos()
		if g.distance_to(_traffic.center) > _traffic.radius + 2.0:
			_respawn(w, false)
			continue
		# Yaya geçidinde yola iner, köşede kaldırıma çıkar (rampalar arada).
		var on_road: bool = not (w["wait"] as Dictionary).is_empty() and bool(w["wait"].get("crossing", false))
		node.ground_y = lerpf(node.ground_y, 0.01 if on_road else _top, clampf(delta * 6.0, 0.0, 1.0))
		if node.is_moving():
			continue
		_at_corner(w)


## Köşeye vardı (ya da karşıya geçti): sonraki adımı seçer.
func _at_corner(w: Dictionary) -> void:
	var wait: Dictionary = w["wait"]
	var node: OfficeCharacter = w["node"]
	if not wait.is_empty():
		if bool(wait.get("crossing", false)):
			# Karşıya geçti: yeni yolda yürümeye devam.
			w["road"] = wait["road"]
			w["side"] = wait["side"]
			w["dir"] = wait["dir"]
			w["x"] = wait["x"]
			w["wait"] = {}
			_next(w)
			return
		# Işık bekliyor: geçeceği yolun trafiği kırmızıysa geçer.
		if _traffic.axis_state(wait["key"], int(wait["cross_axis"])) != TownTraffic.AXIS_RED:
			node.set_activity("idle")
			return
		wait["crossing"] = true
		node.walk(PackedVector2Array([wait["to"]]), ((wait["to"] as Vector2) - node.ground_pos()).normalized(), false)
		return
	if not bool(w.get("corner", false)):
		_respawn(w, false)
		return
	var road_i: int = w["road"]
	var road: Dictionary = _traffic.roads[road_i]
	var dir: float = w["dir"]
	var side: float = w["side"]
	var x: float = w["to_x"]
	var cut: float = x + dir * _k
	var p: Vector2 = (road["mid"] as Vector2) + (road["along"] as Vector2) * cut
	var key: Vector2i = _traffic.crossing_key(p)
	var cr: Dictionary = _traffic.crossings.get(key, {})
	w["x"] = x
	if cr.is_empty():
		w["dir"] = -dir
		_next(w)
		return
	var other: int = int(cr["roads"][1]) if int(cr["roads"][0]) == road_i else int(cr["roads"][0])
	var o_road: Dictionary = _traffic.roads[other]
	var o_along: Vector2 = o_road["along"]
	var o_across: Vector2 = Vector2(o_along.y, o_along.x)
	var here: Vector2 = node.ground_pos()
	var o_side: float = signf((here - (o_road["mid"] as Vector2)).dot(o_across))
	var o_x: float = (here - (o_road["mid"] as Vector2)).dot(o_along)
	var away: float = signf((here - p).dot(o_along))  # öbür yolda kavşaktan uzaklaşan yön
	var roll: float = _rng.randf()
	if roll < float(_cfg["walk_turn"]):
		# Köşeyi dön: öbür yolun kaldırımında kavşaktan uzaklaş.
		w["road"] = other
		w["side"] = o_side
		w["dir"] = away
		w["x"] = o_x
		_next(w)
	elif roll < float(_cfg["walk_turn"]) + float(_cfg["walk_cross_other"]):
		# Kendi yolunu geç (öbür eksenin ışığı yeşilken = kendi yolun kırmızı), sonra öbür yolda uzaklaş.
		var to: Vector2 = here - Vector2((road["along"] as Vector2).y, (road["along"] as Vector2).x) * side * _k * 2.0
		w["wait"] = {"key": key, "cross_axis": int(road["axis"]), "to": to, "road": other, "side": o_side, "dir": away,
			"x": (to - (o_road["mid"] as Vector2)).dot(o_along)}
	else:
		# Düz devam: öbür yolu geçer (öbür yolun trafiği kırmızıyken).
		var to2: Vector2 = _line(road_i, side, cut + dir * _k)
		w["wait"] = {"key": key, "cross_axis": int(o_road["axis"]), "to": to2, "road": road_i, "side": side, "dir": dir,
			"x": cut + dir * _k}
