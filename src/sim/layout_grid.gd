class_name LayoutGrid
extends RefCounted
## OfficeLayout'un temeli (K-168'de ayrıldı): yerleşimin ortak verisi, yürüme ızgarası (AStarGrid2D, K-060), yol bulma,
## ulaşılabilirlik ve eşyanın boş yere sığması. Saf veri; Node kullanmaz.

const CELL: float = 0.5
const WALL_CLEARANCE: float = 0.3

var size: Vector2 = Vector2.ZERO
## { "type", "rect": Rect2, "open", "door", "custom": bool }
var rooms: Array[Dictionary] = []
## { "a": Vector2, "b": Vector2, "outer": bool, "side": "n"|"s"|"e"|"w" }
var walls: Array[Dictionary] = []
## { "pos": Vector2, "seat": Vector2, "face": Vector2 (oturanın baktığı yön), "flip": bool (masa 180° dönük) }
var desks: Array[Dictionary] = []
## Engel kutuları: { "kind": "desk"|"counter"|"table"|"sofa"|"furniture", "rect": Rect2, "id" (mobilya), "index", "flat" }
## flat (halı): yürüme ızgarasına engel olarak işlenmez.
var props: Array[Dictionary] = []
## oda tipi → yürünebilir bekleme noktaları
var spots: Dictionary = {}
## Giriş kapısının ağzı (bina kenarına çok yakın): yol kontrolü buradan başlar; girişi kapatan duvar çekilemesin.
var doorway: Vector2 = Vector2.ZERO
## K-169: hangi kat (0 = zemin). Masalarda "floor" alanı bundan farklıysa o masa başka katın (zemindeki toplu listede).
var floor: int = 0
## Döşemesiz alanlar (iki kat yüksekliğindeki saha, merdiven boşluğu): yürünmez, zemin çizilmez, kenarında korkuluk.
var voids: Array[Rect2] = []
var _grid: AStarGrid2D = AStarGrid2D.new()

# --- yürüme ---------------------------------------------------------------------

## Duvarlar ve kutular hücre hücre işaretlenir (her hücrede tüm engelleri dolaşmak yerine; inşa modunda hızlı olsun).
func _build_grid() -> void:
	_grid.region = Rect2i(0, 0, int(ceilf(size.x / CELL)), int(ceilf(size.y / CELL)))
	_grid.cell_size = Vector2(CELL, CELL)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	for w: Dictionary in walls:
		var a: Vector2 = w["a"]
		var b: Vector2 = w["b"]
		var box: Rect2 = Rect2(a, Vector2.ZERO).expand(b).grow(WALL_CLEARANCE)
		_mark(box, func(c: Vector2) -> bool:
			return Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c) < WALL_CLEARANCE)
	for prop: Dictionary in props:
		if bool(prop.get("flat", false)):  # halı gibi yere serilen eşyanın üstünden yürünür
			continue
		_mark(prop["rect"], func(c: Vector2) -> bool: return (prop["rect"] as Rect2).has_point(c))
	for v: Rect2 in voids:
		_mark(v, func(c: Vector2) -> bool: return v.has_point(c))


func _mark(box: Rect2, test: Callable) -> void:
	var c0: Vector2i = cell_of(box.position)
	var c1: Vector2i = cell_of(box.end)
	for cx: int in range(c0.x, c1.x + 1):
		for cz: int in range(c0.y, c1.y + 1):
			if test.call(Vector2((cx + 0.5) * CELL, (cz + 0.5) * CELL)):
				_grid.set_point_solid(Vector2i(cx, cz))


func cell_of(p: Vector2) -> Vector2i:
	return Vector2i(clampi(int(p.x / CELL), 0, _grid.region.size.x - 1), clampi(int(p.y / CELL), 0, _grid.region.size.y - 1))


func is_walkable(p: Vector2) -> bool:
	return not _grid.is_point_solid(cell_of(p))


## Noktadaki oyuncu eşyası (yoksa {}). Halının üstünde başka eşya varsa önce o seçilir (silme önce üsttekini alır).
func furniture_at(p: Vector2) -> Dictionary:
	var under: Dictionary = {}
	for prop: Dictionary in props:
		if prop["kind"] != "furniture" or not (prop["rect"] as Rect2).has_point(p):
			continue
		if not bool(prop.get("flat", false)):
			return prop
		under = prop
	return under


## Alanın tamamı boş mu (duvar ve kutu yok, bina içinde)?
## Eşya yerleştirme (S6): ızgaradan bağımsız; eşya binanın içinde, duvarın gövdesine (kalınlık) ve başka eşyaya değmiyor.
## Eskiden yürüme ızgarası kullanılıyordu: duvarın 30 cm yakınındaki hücreler dolu sayıldığı için eşya duvara
## yaslanamıyor, arada yarım metre kalıyordu. Yolun kapanmaması ayrıca (all_reachable) denetlenir.
## hanging (S6): asılı eşya (saksı) yerdeki eşyaların üstünde durur; yalnız başka asılı eşyaya çarpar.
func furniture_free(r: Rect2, wall_thickness: float, hanging: bool = false) -> bool:
	if not Rect2(Vector2.ZERO, size).encloses(r):
		return false
	var inner: Rect2 = r.grow(-0.01)
	for v: Rect2 in voids:  # K-172: döşemesiz alana (saha boşluğu, merdiven boşluğu) eşya konmaz
		if inner.intersects(v):
			return false
	for w: Dictionary in walls:
		var body: Rect2 = Rect2(w["a"], Vector2.ZERO).expand(w["b"]).grow(wall_thickness * 0.5)
		if inner.intersects(body):
			return false
	for prop: Dictionary in props:
		if bool(prop.get("flat", false)):  # halı gibi yere serilen eşyanın üstüne eşya konur
			continue
		if bool(prop.get("hanging", false)) != hanging:  # asılı saksı ile yerdeki eşya farklı yükseklikte
			continue
		if inner.intersects(prop["rect"]):
			return false
	return true


## Eşyayı yakınındaki duvara yaslar (S6): kenarı duvar yüzüne snap mesafesinden yakınsa yüzüne kaydırır.
func snap_to_walls(r: Rect2, wall_thickness: float, snap: float) -> Rect2:
	var out: Rect2 = r
	var half: float = wall_thickness * 0.5
	for w: Dictionary in walls:
		var a: Vector2 = w["a"]
		var b: Vector2 = w["b"]
		if is_equal_approx(a.x, b.x):  # dikey duvar (x sabit)
			if out.end.y <= minf(a.y, b.y) or out.position.y >= maxf(a.y, b.y):
				continue
			if absf(out.position.x - (a.x + half)) < snap:
				out.position.x = a.x + half
			elif absf(out.end.x - (a.x - half)) < snap:
				out.position.x = a.x - half - out.size.x
		elif is_equal_approx(a.y, b.y):  # yatay duvar (z sabit)
			if out.end.x <= minf(a.x, b.x) or out.position.x >= maxf(a.x, b.x):
				continue
			if absf(out.position.y - (a.y + half)) < snap:
				out.position.y = a.y + half
			elif absf(out.end.y - (a.y - half)) < snap:
				out.position.y = a.y - half - out.size.y
	return out


func is_free(r: Rect2) -> bool:
	if not Rect2(Vector2.ZERO, size).encloses(r):
		return false
	var c0: Vector2i = cell_of(r.position + Vector2(0.01, 0.01))
	var c1: Vector2i = cell_of(r.end - Vector2(0.01, 0.01))
	for cx: int in range(c0.x, c1.x + 1):
		for cz: int in range(c0.y, c1.y + 1):
			if _grid.is_point_solid(Vector2i(cx, cz)):
				return false
	return true


## Girişten ulaşılabilen hücreler (taşkın doldurma). Tüm masa koltukları ve noktalar ulaşılabilir olmalı.
func all_reachable() -> bool:
	var seen: Dictionary = {}
	var queue: Array[Vector2i] = [cell_of(doorway)]
	if _grid.is_point_solid(queue[0]):
		return false
	seen[queue[0]] = true
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if _grid.is_in_boundsv(n) and not seen.has(n) and not _grid.is_point_solid(n):
				seen[n] = true
				queue.append(n)
	for d: Dictionary in desks:
		if int(d.get("floor", floor)) == floor and not seen.has(cell_of(d["seat"])):
			return false
	for list: Variant in spots.values():
		for p: Variant in list:
			if not seen.has(cell_of(p)):
				return false
	return true


## İki nokta arası yol (metre). Ulaşılamazsa boş.
func path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var cells: Array[Vector2i] = _grid.get_id_path(cell_of(from), cell_of(to), true)
	var out: PackedVector2Array = PackedVector2Array()
	for c: Vector2i in cells:
		out.append(Vector2((c.x + 0.5) * CELL, (c.y + 0.5) * CELL))
	if not out.is_empty():
		out[out.size() - 1] = to
	return out
