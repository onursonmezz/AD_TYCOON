class_name BuildSystem
extends RefCounted
## İnşa modu (GDD 12.2–12.3): mobilya yerleştirme/satma, masa kalitesi, büyütülmüş ofisten itibaren oda çizme,
## oda kalitesi (ofis çarpanı) ve oda etkileri. Düzen SimState.build'de saf veri; OfficeLayout ile doğrulanır.
## Mobilyalar data/furniture.json, oda tipleri data/room_types.json, sayılar balance.json "build".

var data: GameData
var _cache: OfficeLayout
var _cache_key: String = ""


func _init(game_data: GameData) -> void:
	data = game_data


func _b(key: String) -> Variant:
	return data.bal("build." + key)


static func empty_build() -> Dictionary:
	return {"rooms": [], "furniture": [], "desk_tier": "basic", "version": 0, "watered_week": 0, "wall_ops": []}


func layout(state: SimState) -> OfficeLayout:
	var key: String = "%d:%d" % [state.office_level, int(state.build.get("version", 0))]
	if key != _cache_key:
		_cache = trial_layout(state, state.build)
		_cache_key = key
	return _cache


## Verilen inşa kaydıyla (deneme) bu ofisin düzeni; önbelleğe girmez.
func trial_layout(state: SimState, custom: Dictionary) -> OfficeLayout:
	return OfficeLayout.build(data.office_layouts["office_%d" % state.office_level], custom, data.furniture,
		data.models.get("props", {}))


## K-168: kalabalık ve konfor hesabında çalışma alanı sayılan oda türleri (room_types.json "work_area").
func work_area_types() -> Array:
	var out: Array = []
	for type: String in data.room_type_ids:
		if bool(data.room_types[type].get("work_area", false)):
			out.append(type)
	return out


func _changed(state: SimState) -> void:
	state.build["version"] = int(state.build.get("version", 0)) + 1
	refresh(state)


## Başka sistemlerin (duvarlar) yaptığı değişiklik: düzen yeniden kurulur, oda etkileri güncellenir.
func mark_changed(state: SimState) -> void:
	_changed(state)


# --- mobilya --------------------------------------------------------------------

func available_furniture(state: SimState) -> Array[String]:
	var out: Array[String] = []
	var year: int = state.clock.year()
	for id: String in data.furniture_ids:
		var f: Dictionary = data.furniture[id]
		if int(f["available_from"]) <= year and year <= int(f["available_until"]):
			out.append(id)
	return out


func furniture_cost(state: SimState, id: String) -> float:
	return float(data.furniture[id]["cost_1990"]) * Economy.inflation(data, state.clock.year())


func count_of(state: SimState, id: String) -> int:
	var n: int = 0
	for f: Dictionary in state.build["furniture"]:
		if f["id"] == id:
			n += 1
	return n


## "" = yerleştirilebilir; değilse hata anahtarı (para hariç tüm kurallar). full = false: yol kontrolü atlanır
## (inşa modunda fare gezinirken hızlı önizleme için; yerleştirirken her zaman tam kontrol yapılır).
## floor: eşyanın konduğu kat (K-172; çok katlı kampüste üst kata da eşya konur).
func place_error(state: SimState, id: String, pos: Vector2, rot: int, full: bool = true, floor: int = 0) -> String:
	if not available_furniture(state).has(id):
		return "ERR_FURNITURE"
	if count_of(state, id) >= int(data.furniture[id]["max_count"]):
		return "ERR_FURNITURE_LIMIT"
	if floor < 0 or floor >= layout(state).floors().size():
		return "ERR_PLACE_BLOCKED"
	if not layout(state).floor_layout(floor).furniture_free(OfficeLayout.furniture_rect(data.furniture[id], pos, rot), float(_b("wall_thickness")),
			bool(data.furniture[id].get("hanging", false))):
		return "ERR_PLACE_BLOCKED"
	if not full:
		return ""
	var trial: Dictionary = state.build.duplicate(true)
	(trial["furniture"] as Array).append(_entry(id, pos, rot, floor))
	if not trial_layout(state, trial).all_reachable():
		return "ERR_PLACE_PATH"
	return ""


static func _entry(id: String, pos: Vector2, rot: int, floor: int) -> Dictionary:
	var e: Dictionary = {"id": id, "pos": [pos.x, pos.y], "rot": rot}
	if floor != 0:
		e["floor"] = floor
	return e


func place(state: SimState, economy: Economy, id: String, pos: Vector2, rot: int, floor: int = 0) -> String:
	var err: String = place_error(state, id, pos, rot, true, floor)
	if err.is_empty() and state.cash < furniture_cost(state, id):
		err = "ERR_NO_CASH"
	if not err.is_empty():
		return err
	economy.pay(state, furniture_cost(state, id), "build")
	var entry: Dictionary = _entry(id, pos, rot, floor)
	entry["paid"] = furniture_cost(state, id)
	(state.build["furniture"] as Array).append(entry)
	_changed(state)
	return ""


## Satılırsa geri gelecek para (ödenen bedelin sell_refund oranı); geçersiz sırada 0.
func refund(state: SimState, index: int) -> float:
	var list: Array = state.build["furniture"]
	if index < 0 or index >= list.size():
		return 0.0
	return float(list[index].get("paid", 0.0)) * float(_b("sell_refund"))


## Satış: ödenen bedelin yarısı geri gelir.
func sell(state: SimState, index: int) -> bool:
	var list: Array = state.build["furniture"]
	if index < 0 or index >= list.size():
		return false
	var back: float = refund(state, index)
	state.cash += back
	state.log_cash(back, "refund")
	list.remove_at(index)
	_changed(state)
	return true


# --- masalar ---------------------------------------------------------------------

func desk_tier_cost(state: SimState, tier: String) -> float:
	return float(_b("desk_tiers")[tier]["cost_per_desk_1990"]) * Economy.inflation(data, state.clock.year()) \
		* layout(state).desks.size()


func set_desk_tier(state: SimState, economy: Economy, tier: String) -> String:
	var tiers: Dictionary = _b("desk_tiers")
	if not tiers.has(tier) or int(tiers[tier]["available_from"]) > state.clock.year() or tier == state.build["desk_tier"]:
		return "ERR_DESK_TIER"
	if state.cash < desk_tier_cost(state, tier):
		return "ERR_NO_CASH"
	economy.pay(state, desk_tier_cost(state, tier), "build")
	state.build["desk_tier"] = tier
	_changed(state)
	return ""


# --- odalar -----------------------------------------------------------------------

func can_build_rooms(state: SimState) -> bool:
	return state.office_level >= int(_b("from_level"))


func room_cost(state: SimState, type: String, rect: Rect2) -> float:
	return float(data.room_types[type]["cost_per_m2_1990"]) * rect.get_area() * Economy.inflation(data, state.clock.year())


## Oda yalnızca boş alana (hazır "empty" odalar; K-168: room_types "replaceable" olan süs odaları da) çizilir, en az 3×3 m, başka çizilmiş odayla çakışmaz,
## içinde mobilya olmaz ve kimsenin yolunu kesmez.
func room_error(state: SimState, type: String, rect: Rect2) -> String:
	if not can_build_rooms(state):
		return "ERR_ROOM_LEVEL"
	if not data.room_types.has(type) or not bool(data.room_types[type]["buildable"]):
		return "ERR_ROOM_TYPE"
	var need: String = room_requirement_error(state, type)
	if not need.is_empty():
		return need
	var min_size: float = float(_b("min_room_size"))
	if rect.size.x < min_size or rect.size.y < min_size:
		return "ERR_ROOM_SMALL"
	var l: OfficeLayout = layout(state)
	for room: Dictionary in l.rooms:
		if bool(room["custom"]) and (room["rect"] as Rect2).intersects(rect):
			return "ERR_ROOM_OVERLAP"
	if not _inside_replaceable(l, rect):
		return "ERR_ROOM_NOT_EMPTY"
	for prop: Dictionary in l.props:
		if prop["kind"] == "furniture" and (prop["rect"] as Rect2).intersects(rect):
			return "ERR_ROOM_OVERLAP"
	var trial: Dictionary = state.build.duplicate(true)
	(trial["rooms"] as Array).append({"type": type, "rect": [rect.position.x, rect.position.y, rect.size.x, rect.size.y]})
	if not trial_layout(state, trial).all_reachable():
		return "ERR_PLACE_PATH"
	return ""


## Oda koşulu (GDD 17): Ar-Ge lab bir Strateji Direktörü, prodüksiyon stüdyosu Ar-Ge lab ve bir Prodüktör ister.
func room_requirement_error(state: SimState, type: String) -> String:
	var req: Dictionary = data.room_types[type].get("requires", {})
	if req.has("position"):
		var found: bool = false
		for emp: Dictionary in state.staff.values():
			if emp["role"] == req["position"] and Employee.title_index(data, emp) >= int(req.get("title_index", 0)):
				found = true
		if not found:
			return "ERR_ROOM_NEEDS_" + str(req["position"]).to_upper()
	if req.has("room") and not layout(state).has_closed_room(str(req["room"])):
		return "ERR_ROOM_NEEDS_" + str(req["room"]).to_upper()
	return ""


func _inside_replaceable(l: OfficeLayout, rect: Rect2) -> bool:
	for room: Dictionary in l.rooms:
		if bool(data.room_types[room["type"]].get("replaceable", false)) and not bool(room["custom"]) 				and (room["rect"] as Rect2).encloses(rect):
			return true
	return false


## K-168 (LayoutMigration): çizilmiş oda, şu anki (henüz yalnız kabul edilmiş odaları taşıyan) düzende yerinde kalabilir mi.
func room_fits(state: SimState, rect: Rect2) -> bool:
	var l: OfficeLayout = trial_layout(state, state.build)
	for room: Dictionary in l.rooms:
		if bool(room["custom"]) and (room["rect"] as Rect2).intersects(rect):
			return false
	if not _inside_replaceable(l, rect):
		return false
	var trial: Dictionary = state.build.duplicate(true)
	(trial["rooms"] as Array).append({"type": "empty", "rect": [rect.position.x, rect.position.y, rect.size.x, rect.size.y]})
	return trial_layout(state, trial).all_reachable()


func build_room(state: SimState, economy: Economy, type: String, rect: Rect2) -> String:
	var err: String = room_error(state, type, rect)
	if err.is_empty() and state.cash < room_cost(state, type, rect):
		err = "ERR_NO_CASH"
	if not err.is_empty():
		return err
	economy.pay(state, room_cost(state, type, rect), "build")
	(state.build["rooms"] as Array).append({"type": type, "rect": [rect.position.x, rect.position.y, rect.size.x, rect.size.y]})
	_changed(state)
	return ""


## Odayı yıkar (bedel geri gelmez); içine yerleştirilmiş mobilya yerinde kalır.
func demolish_room(state: SimState, index: int) -> bool:
	var list: Array = state.build["rooms"]
	if index < 0 or index >= list.size():
		return false
	list.remove_at(index)
	_changed(state)
	return true


## Taşınırken mobilyalar, çizilen odalar ve duvarlar yeni binaya gelmez: mobilya ve çekilen duvar bedelinin yarısı iade
## (masa kalitesi kalır).
func on_move(state: SimState) -> float:
	var refund: float = 0.0
	for f: Dictionary in state.build["furniture"]:
		refund += float(f.get("paid", 0.0)) * float(_b("move_refund"))
	var owned: Dictionary = OfficeWalls.owned((state.build.get("wall_ops", []) as Array).filter(func(op: Dictionary) -> bool:
		return not bool(op.get("free", false))))
	refund += OfficeWalls.length(owned) * float(_b("wall_cost_per_m_1990")) * Economy.inflation(data, state.clock.year()) \
		* float(_b("move_refund"))
	state.cash += refund
	state.log_cash(refund, "refund")
	var tier: String = str(state.build.get("desk_tier", "basic"))
	state.build = empty_build()
	state.build["desk_tier"] = tier
	state.build["layout_rev"] = int(data.office_layouts["office_%d" % state.office_level].get("rev", 1))
	refresh(state)
	return refund


# --- kalite ve etkiler -------------------------------------------------------------

## GDD 12.3: oda_kalitesi = taban + konfor/alan + dekor çeşitliliği − kalabalık (0..100).
## Dönüş: { base, comfort, variety, crowding, total }.
func quality_parts(state: SimState) -> Dictionary:
	var l: OfficeLayout = layout(state)
	var area: float = maxf(1.0, l.work_area(work_area_types()))
	var comfort: float = float(_b("desk_tiers")[state.build["desk_tier"]]["comfort"]) * l.desks.size()
	var kinds: Dictionary = {}
	var all_props: Array[Dictionary] = []
	for lv: OfficeLayout in l.floors():  # K-172: üst kattaki eşyalar da konfor ve çeşitlilik verir
		all_props.append_array(lv.props)
	for prop: Dictionary in all_props:
		if prop["kind"] != "furniture":
			continue
		var def: Dictionary = data.furniture[prop["id"]]
		if def["decor"] == "plant" and plants_dry(state):
			continue
		var room: Dictionary = l.room_at((prop["rect"] as Rect2).get_center())
		var factor: float = 1.0 if not room.is_empty() and room["type"] == "work" else float(_b("outside_comfort_factor"))
		comfort += float(def["comfort"]) * factor
		kinds[def["decor"]] = true
	var base: float = float(data.office(state.office_level)["room_quality"])
	var comfort_part: float = comfort / area * float(_b("comfort_weight"))
	var variety: float = float(_b("variety_per_kind")) * mini(kinds.size(), int(_b("variety_cap")))
	var crowd: float = maxf(0.0, float(state.staff.size()) / area - float(_b("crowd_density"))) * float(_b("crowd_penalty"))
	return {"base": base, "comfort": comfort_part, "variety": variety, "crowding": -crowd,
		"total": clampf(base + comfort_part + variety - crowd, 0.0, 100.0)}


## Oda kalitesini ve oda etkilerini SimState'e yazar (üretim, enerji, memnuniyet bunları okur).
func refresh(state: SimState) -> void:
	state.room_quality = float(quality_parts(state)["total"])
	var effects: Dictionary = {}
	var l: OfficeLayout = layout(state)
	for type: String in data.room_type_ids:
		if l.has_closed_room(type):
			for k: String in data.room_types[type]["effects"]:
				var v: Variant = data.room_types[type]["effects"][k]
				if v is Dictionary:
					(effects.get_or_add(k, {}) as Dictionary).merge(v)
				else:
					effects[k] = v
	state.office_effects = effects


# --- bitkiler (12.3: "sulanmazsa kurur") -------------------------------------------

func plant_count(state: SimState) -> int:
	var n: int = 0
	for f: Dictionary in state.build["furniture"]:
		if data.furniture.has(f["id"]) and data.furniture[f["id"]]["decor"] == "plant":
			n += 1
	return n


func weeks_since_watered(state: SimState) -> int:
	return state.clock.week_index - int(state.build.get("watered_week", state.clock.week_index))


## Kuru bitki ne konfor ne dekor çeşitliliği verir.
func plants_dry(state: SimState) -> bool:
	return weeks_since_watered(state) >= data.bali("plants.dry_weeks")


func water(state: SimState) -> void:
	var was_dry: bool = plants_dry(state)
	state.build["watered_week"] = state.clock.week_index
	if was_dry:
		refresh(state)


## S11: bitki uyarı kartı için: 0 sulama gerekmez (bitki yok ya da ofis asistanı suluyor), 1 susadı, 2 kurudu.
func plants_need_water(state: SimState) -> int:
	if plant_count(state) == 0:
		return 0
	for emp: Dictionary in state.staff.values():
		if emp["role"] == data.bal("plants.auto_water_role"):
			return 0
	if plants_dry(state):
		return 2
	return 1 if weeks_since_watered(state) >= data.bali("plants.thirsty_weeks") else 0


## Hafta sonu: ofis asistanı varsa bitkileri o sular; yoksa susadığında ve kuruduğunda bildirim anahtarı döner.
func plants_weekly(state: SimState) -> String:
	if not state.build.has("watered_week"):
		state.build["watered_week"] = state.clock.week_index
	if plant_count(state) == 0:
		return ""
	for emp: Dictionary in state.staff.values():
		if emp["role"] == data.bal("plants.auto_water_role"):
			water(state)
			return ""
	var weeks: int = weeks_since_watered(state)
	if weeks == data.bali("plants.thirsty_weeks"):
		return "NOTE_PLANTS_THIRSTY"
	if weeks == data.bali("plants.dry_weeks"):
		refresh(state)
		return "NOTE_PLANTS_DRY"
	return ""
