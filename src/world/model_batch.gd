class_name ModelBatch
extends RefCounted
## Aynı modelin çok kopyası (mahalledeki ağaç, çalı, çit, tarh, lamba…) tek çizimle (K-161): her model için bir kez
## sığdırılmış örnek kurulur, içindeki her mesh bir MultiMesh olur. Yüzlerce ağaç ayrı ayrı çizilince çizim çağrısı
## patlıyordu. Model dosyası yoksa her kopya için gri kutu (OfficeDressing.thing gibi).

## Büyük modeller (bina, araba) bölgelere (chunk metrelik kareler) ayrılır: her bölge ayrı MultiMesh olur, ekran dışındaki
## ve uzaktaki bölgeler ayrı ayrı elenir ve model LOD'u bölgeye göre seçilir (K-164). Ayar: models.json
## neighborhood.batch_chunk / batch_chunk_min.

## anahtar → { rel, footprint, height, color, items: [{ center, yaw, scale }] }
var _groups: Dictionary = {}


## base_y: oturduğu yükseklik (kaldırımdaki eşya kaldırımın üstünde).
func add(rel: String, center: Vector2, footprint: Vector2, height: float, color: Color, yaw_deg: float,
		scale: float = 1.0, base_y: float = 0.0) -> void:
	var key: String = "%s|%s|%s" % [rel, footprint, height]
	var cfg: Dictionary = DataDB.data.models.get("neighborhood", {})
	if maxf(footprint.x, footprint.y) >= float(cfg.get("batch_chunk_min", INF)):
		var size: float = float(cfg["batch_chunk"])
		key += "|%d,%d" % [floori(center.x / size), floori(center.y / size)]
	if not _groups.has(key):
		_groups[key] = {"rel": rel, "footprint": footprint, "height": height, "color": color, "items": []}
	(_groups[key]["items"] as Array).append({"center": center, "yaw": yaw_deg, "scale": scale, "y": base_y})


## models.json grubundaki bir tanımı ekler (model, size, height, color).
func add_def(def: Dictionary, center: Vector2, yaw_deg: float, scale: float = 1.0, base_y: float = 0.0) -> void:
	add(str(def["model"]), center, OfficeDressing._v2(def["size"]), float(def["height"]), OfficeDressing.color_of(def["color"]),
		yaw_deg, scale, base_y)


func count() -> int:
	var n: int = 0
	for g: Dictionary in _groups.values():
		n += (g["items"] as Array).size()
	return n


## Hepsini sahneye kurar.
func flush(parent: Node3D) -> void:
	for g: Dictionary in _groups.values():
		var items: Array = g["items"]
		var proto: Node3D = ModelLibrary.instance(str(g["rel"]), g["footprint"], float(g["height"]), 0.0)
		if proto == null:
			for it: Dictionary in items:
				var fp: Vector2 = (g["footprint"] as Vector2) * float(it["scale"])
				OfficeDressing.thing(parent, "", it["center"], fp, float(g["height"]) * float(it["scale"]), g["color"],
					float(it["yaw"]), float(it["y"]))
			continue
		var parts: Array[Dictionary] = []
		_collect(proto, Transform3D.IDENTITY, parts)
		for part: Dictionary in parts:
			var mi: MeshInstance3D = part["node"]
			var mm: MultiMesh = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mi.mesh
			mm.instance_count = items.size()
			for i: int in items.size():
				var it: Dictionary = items[i]
				var c: Vector2 = it["center"]
				var basis: Basis = Basis(Vector3.UP, deg_to_rad(float(it["yaw"]))).scaled(Vector3.ONE * float(it["scale"]))
				mm.set_instance_transform(i, Transform3D(basis, Vector3(c.x, float(it["y"]), c.y)) * (part["xform"] as Transform3D))
			var inst: MultiMeshInstance3D = MultiMeshInstance3D.new()
			inst.multimesh = mm
			inst.material_override = mi.material_override
			# Küçük eşyalar (çöp kutusu, saksı, musluk…) gölge düşürmez: ayrıntılı modellerde gölge haritası pahalı (K-164).
			var fp: Vector2 = g["footprint"]
			if maxf(fp.x, fp.y) < float(DataDB.data.models.get("neighborhood", {}).get("shadow_min", 0.0)):
				inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			parent.add_child(inst)
		proto.free()
	_groups.clear()


## Kökten itibaren her MeshInstance3D ve kökün koordinatındaki dönüşümü.
static func _collect(node: Node, xform: Transform3D, out: Array[Dictionary]) -> void:
	for child: Node in node.get_children():
		var t: Transform3D = xform * (child as Node3D).transform if child is Node3D else xform
		if child is MeshInstance3D and (child as MeshInstance3D).mesh != null:
			out.append({"node": child, "xform": t})
		_collect(child, t, out)
