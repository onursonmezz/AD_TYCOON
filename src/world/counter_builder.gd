class_name CounterBuilder
extends RefCounted
## Mutfak tezgâhı (K-166; K-168: dönebilir). OfficeDressing 400 satırı geçmesin diye ayrıldı; yalnızca çizer.

## Mutfak tezgâhı: tezgâh modüllere bölünür; ortadaki lavabolu dolap, diğerleri düz tezgâh.
## K-168: turn ile döner (ön yüz o yöne bakar); tezgâh dönmemiş hâlde, merkezde duran bir kök altında kurulur.
static func build(parent: Node3D, rect: Rect2, props: Dictionary, turn: float = 0.0) -> void:
	var pivot: Node3D = Node3D.new()
	pivot.position = Vector3(rect.get_center().x, 0.0, rect.get_center().y)
	pivot.rotation.y = deg_to_rad(turn)
	parent.add_child(pivot)
	parent = pivot
	var unrotated: Vector2 = rect.size if roundi(turn / 90.0) % 2 == 0 else Vector2(rect.size.y, rect.size.x)
	var pr: Rect2 = Rect2(-unrotated * 0.5, unrotated)
	var sink: Dictionary = props["kitchen_sink"]
	var unit: float = float(sink["size"][0])
	var n: int = maxi(1, roundi(pr.size.x / unit))
	var w: float = pr.size.x / n
	# Tek lavabo ortada; kalan modüller düz tezgâh (aynı renk ve yükseklikte kutu). Önceden her modül lavaboydu.
	var mid: int = n / 2
	# K-166: lavabo ve tezgâh karakterlere göre küçük kalıyordu; görüntüde grow kadar büyür (boy ve derinlik), arkası
	# duvarda kalır, odaya doğru taşar. Düzendeki engel kutusu değişmez.
	var grow: float = float(sink.get("grow", 1.0))
	var h: float = float(sink["height"]) * grow
	var depth: float = pr.size.y * grow
	var cy: float = pr.get_center().y + pr.size.y * (grow - 1.0) * 0.5
	# Lavabo modülü tam doldurur (orantılı sığdırınca yanındaki tezgâhtan alçak ve dar kalıyordu).
	# Modelin boyuna musluk da dahil: tezgâh yüzeyi top_ratio kadar yükseklikte, yan tezgâhlarla aynı hizaya gelsin.
	OfficeDressing.thing(parent, str(sink["model"]), Vector2(pr.position.x + w * (mid + 0.5), cy), Vector2(w, depth),
		h / float(sink["top_ratio"]), OfficeDressing.color_of(sink["color"]), 0.0, 0.0, true)
	var top: Color = OfficeDressing.color_of(sink["counter_color"])
	var body: Color = OfficeDressing.color_of(sink["cabinet_color"])
	var slab: float = float(sink["top_thickness"])
	for side: Vector2i in [Vector2i(0, mid), Vector2i(mid + 1, n)]:
		var span: float = w * (side.y - side.x)
		if span <= 0.0:
			continue
		var cx: float = pr.position.x + w * side.x + span * 0.5
		# Yan modüller: dolap gövdesi, kapak araları, kulplar ve taşkın tezgâh tablası (lavabo dolabıyla aynı dil).
		OfficeDressing.box(parent, Vector3(cx, (h - slab) * 0.5, cy - 0.02), Vector3(span - 0.02, h - slab, depth * 0.9), body)
		OfficeDressing.box(parent, Vector3(cx, h - slab * 0.5, cy), Vector3(span, slab, depth), top)
		OfficeDressing.box(parent, Vector3(cx, 0.05, cy + depth * 0.43), Vector3(span - 0.02, 0.1, 0.04), top)
		var doors: int = maxi(1, roundi(span / float(sink["door_width"])))
		for d: int in doors:
			var dx: float = cx - span * 0.5 + (d + 0.5) * span / doors
			OfficeDressing.box(parent, Vector3(dx - span / doors * 0.5, (h - slab) * 0.5, cy + depth * 0.43), Vector3(0.02, h - slab - 0.2, 0.02), top)
			OfficeDressing.box(parent, Vector3(dx + span / doors * 0.25, h - slab - 0.22, cy + depth * 0.44), Vector3(0.1, 0.025, 0.03), OfficeDressing.color_of(sink["handle_color"]))
