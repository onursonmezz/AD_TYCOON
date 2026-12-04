class_name TownStreets
extends RefCounted
## Mahallenin sokakları (K-162, OfficeTown'dan ayrıldı): asfalt, yoldan yüksek kaldırım ve önünde kenar taşı, kavşak
## köşelerinde köşe taşları, yaya geçidinin iki ucunda rampa, şerit çizgileri (yaya geçidinden önce biter), dur
## çizgileri, yaya geçitleri ve levhaları. Trafik ışıklarını ve hareketi TownTraffic kurar.
## Ölçüler data/models.json "street_layout" (sidewalk_top, curb_*, ramp_*) ve "neighborhood" (çizgiler).
##
## Bir kavşakta yaya geçidi kaldırım çizgisinin devamında: kaldırımdan köşe taşına, oradan karşı köşeye.

## Kaldırımın üst yüzü (m): sokak eşyaları (ağaç, lamba, bank) bu yükseklikte durur.
static func sidewalk_top() -> float:
	return float(DataDB.data.models["street_layout"]["sidewalk_top"])


## Yolun sağ şeridi tarafı (araçlar sağdan gider): h yönünde gidene göre sağ.
static func right_of(h: Vector2) -> Vector2:
	return Vector2(-h.y, h.x)


## Sokakları kurar. plan: OfficeTown.plan. Dönüş: yolların kapladığı alanlar (bahçe ağaçları girmesin).
static func build(parent: Node3D, plan: Dictionary) -> Array[Rect2]:
	var sl: Dictionary = DataDB.data.models["street_layout"]
	var c: Dictionary = DataDB.data.models["neighborhood"]
	var sw: float = float(sl["sidewalk_width"])
	var rw: float = float(sl["road_width"])
	var band: float = sw * 2.0 + rw
	var k: float = (rw + sw) * 0.5
	var top: float = sidewalk_top()
	var walk: StandardMaterial3D = _surface(sl, "sidewalk", OfficeDressing.color_of(sl["sidewalk_color"]))
	var road_color: Color = OfficeDressing.color_of(sl["road_color"])
	var curb_mat: StandardMaterial3D = StandardMaterial3D.new()
	curb_mat.albedo_color = OfficeDressing.color_of(sl["curb_color"])
	curb_mat.roughness = 0.9
	var road_mat: StandardMaterial3D = _surface(sl, "road", road_color)
	# Yüzlerce kaldırım/kenar taşı/rampa/asfalt parçası malzeme başına tek mesh (çizim ve düğüm sayısı için).
	var walks: Array[Transform3D] = []
	var curbs: Array[Transform3D] = []
	var asphalt: Array[Transform3D] = []
	var curb_w: float = float(sl["curb_width"])
	var blocked: Array[Rect2] = []
	var dashes: Array[Transform3D] = []
	var zebra: Array[Transform3D] = []
	var stops: Array[Transform3D] = []
	var dash: Vector2 = OfficeDressing._v2(c["lane_dash"])
	var z_step: float = float(c["zebra_step"])
	var ramp_len: float = float(sl["ramp_length"])
	for road: Dictionary in plan["roads"]:
		var mid: Vector2 = road["mid"]
		var along: Vector2 = road["along"]
		var across: Vector2 = Vector2(along.y, along.x)
		var length: float = float(road["length"])
		var cuts: Array = road["cuts"]
		var yaw: float = atan2(along.x, along.y)
		asphalt.append(_flat(mid, along, length, rw, -0.03, 0.01))
		# Kaldırım parçaları: kavşak bandının (köşe taşları dahil) dışında; yol tarafında kenar taşı.
		var x0: float = -length * 0.5
		for cut: float in _sorted(cuts) + [length * 0.5 + band]:
			var x1: float = minf(cut - band * 0.5, length * 0.5)
			if x1 > x0 + 0.05:
				for s: float in [-1.0, 1.0]:
					# Kaldırım dilimi kenar taşının arkasından başlar: iki kutunun yola bakan yüzü aynı düzlemde olursa
					# ekran kartı hangisini çizeceğini seçemez ve kenar titrer (K-165).
					var cpos: Vector2 = mid + along * (x0 + x1) * 0.5 + across * s * (k + curb_w * 0.5)
					walks.append(_flat(cpos, along, x1 - x0, sw - curb_w, -0.02, top))
					var kerb: Vector2 = mid + along * (x0 + x1) * 0.5 + across * s * (rw * 0.5 + curb_w * 0.5)
					curbs.append(_flat(kerb, along, x1 - x0, curb_w, -0.02, top + float(sl["curb_rise"])))
			x0 = cut + band * 0.5
		# Şerit çizgileri: kavşakta ve yaya geçidinde yok.
		var x: float = -length * 0.5
		while x < length * 0.5:
			if _far_from(cuts, x, band * 0.5 + float(c["dash_keep"])):
				var pos: Vector2 = mid + along * x
				dashes.append(Transform3D(Basis(Vector3.UP, yaw), Vector3(pos.x, 0.012, pos.y)))
			x += dash.x + dash.y
		for cut: float in cuts:
			for s: float in [-1.0, 1.0]:
				# Yaya geçidi: kaldırım çizgisinin devamında (kesişen yolun kaldırımı bu yolu burada geçer).
				var zc: Vector2 = mid + along * (cut + s * k)
				var q: float = -rw * 0.5 + ramp_len + z_step * 0.5
				while q < rw * 0.5 - ramp_len:
					var zp: Vector2 = zc + across * q
					zebra.append(Transform3D(Basis(Vector3.UP, yaw), Vector3(zp.x, 0.013, zp.y)))
					q += z_step
				# Dur çizgisi: geçidin önünde, gelen şeritte (yaklaşan araç −s yönünden gelir, şeridi sağında).
				var h: Vector2 = along * -s
				var stop: Vector2 = mid + along * (cut + s * (band * 0.5 + float(c["stop_gap"]))) + right_of(h) * rw * 0.25
				stops.append(Transform3D(Basis(Vector3.UP, yaw), Vector3(stop.x, 0.013, stop.y)))
				# Rampalar: geçidin iki ucunda kaldırım yola iner.
				for side: float in [-1.0, 1.0]:
					var edge: Vector2 = zc + across * side * rw * 0.5
					walks.append(_ramp(edge, -across * side, along, sw * 0.9, top, ramp_len))
		blocked.append(OfficeTown._rect(mid - along * length * 0.5 - across * band * 0.5, mid + along * length * 0.5 + across * band * 0.5))
	# Köşe taşları: her kavşağın dört köşesinde kaldırım karesi.
	for ix: Dictionary in plan["intersections"]:
		var p: Vector2 = ix["p"]
		for sa: float in [-1.0, 1.0]:
			for sb: float in [-1.0, 1.0]:
				walks.append(_flat(p + (ix["a"] as Vector2) * sa * k + (ix["b"] as Vector2) * sb * k, ix["a"], sw, sw, -0.02, top))
	_merged(parent, asphalt, road_mat)
	_merged(parent, walks, walk)
	_merged(parent, curbs, curb_mat)
	var lane: Color = OfficeDressing.color_of(c["lane_color"])
	OfficeTown._multi_box(parent, dashes, Vector3(0.14, 0.01, dash.x), lane)
	OfficeTown._multi_box(parent, zebra, Vector3(float(c["zebra_width"]), 0.01, float(c["zebra_length"])), lane)
	OfficeTown._multi_box(parent, stops, Vector3(rw * 0.5 - 0.2, 0.01, float(c["stop_width"])), lane)
	return blocked


## Eksene paralel kutu (birim küpün dönüşümü): along boyunca length, karşısında width; tabanı bottom, üstü top.
static func _flat(center: Vector2, along: Vector2, length: float, width: float, bottom: float, top: float) -> Transform3D:
	var size: Vector3 = Vector3(length, top - bottom, width) if absf(along.x) > 0.5 else Vector3(width, top - bottom, length)
	return Transform3D(Basis.from_scale(size), Vector3(center.x, (top + bottom) * 0.5, center.y))


## Rampa: kaldırım kenarından (edge, yükseklik top) yola doğru (down yönünde) length boyunca inen eğik levha.
## width: kenar boyunca genişlik (side doğrultusunda).
static func _ramp(edge: Vector2, down: Vector2, side: Vector2, width: float, top: float, length: float) -> Transform3D:
	var thick: float = 0.05
	var slope: Vector3 = Vector3(down.x * length, -top, down.y * length)
	var z: Vector3 = slope.normalized()
	var x: Vector3 = Vector3(side.x, 0.0, side.y)
	var y: Vector3 = z.cross(x)
	if y.y < 0.0:
		x = -x
		y = -y
	var mid: Vector3 = Vector3(edge.x, top, edge.y) + slope * 0.5 - y * thick * 0.5
	return Transform3D(Basis(x * width, y * thick, z * slope.length()), mid)


## Birim küplerin dönüşümlerinden tek mesh (dünya koordinatında; dokular triplanar olduğu için UV gerekmez).
static func _merged(parent: Node3D, boxes: Array[Transform3D], mat: Material) -> void:
	if boxes.is_empty():
		return
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces: Array = [
		[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)], [Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)],
		[Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)], [Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)],
		[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)]]
	for xf: Transform3D in boxes:
		var nb: Basis = xf.basis.inverse().transposed()
		for f: Array in faces:
			var n: Vector3 = f[0]
			var u: Vector3 = f[1]
			var v: Vector3 = f[2]
			var c: Vector3 = n * 0.5
			var q: Array[Vector3] = [c - u * 0.5 - v * 0.5, c + u * 0.5 - v * 0.5, c + u * 0.5 + v * 0.5, c - u * 0.5 + v * 0.5]
			var wn: Vector3 = (nb * n).normalized()
			for idx: int in [0, 2, 1, 0, 3, 2]:
				st.set_normal(wn)
				st.add_vertex(xf * q[idx])
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	parent.add_child(mi)


static func _surface(sl: Dictionary, name: String, color: Color) -> StandardMaterial3D:
	var entry: Dictionary = WorldLook.cfg().get("street", {}).get(name, {})
	if WorldLook.has_surface(entry):
		return WorldLook.surface_material(entry)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	return mat


static func _sorted(a: Array) -> Array:
	var b: Array = a.duplicate()
	b.sort()
	return b


static func _far_from(cuts: Array, x: float, dist: float) -> bool:
	for cut: float in cuts:
		if absf(x - cut) < dist:
			return false
	return true
