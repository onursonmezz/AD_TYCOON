class_name OfficeActivity
extends RefCounted
## Çalışanların görünüşü ve ne yaptığı (M8-B); OfficeWorld 400 satırı geçmesin diye ayrıldı (K-169).

## Görünüş (dönem değişince kıyafet) ve etkinlik: masada ekip yazar ya da telefonla konuşur, mutfakta kahve,
## toplantıda sunum; çok yorgun uyuklar, tükenmiş stres yapar (M8-B).
static func update(s: SimState, chars: Dictionary, place_of: Dictionary, last_day: int) -> void:
	var cfg: Dictionary = DataDB.data.characters["activity"]
	var team: Array = s.busy_staff()  # S3D: bütün kampanyaların ekipleri
	var year: int = s.clock.year()
	for id: String in chars:
		var emp: Dictionary = s.staff[id]
		var c: OfficeCharacter = chars[id]
		c.apply_look(CharacterLook.make(DataDB.data, emp, year, CharacterLook.hire_year(s.clock, emp)))
		var place: String = str(place_of.get(id, "desk")).get_slice(":", 0)
		var act: String = "sit"
		match place:
			"kitchen": act = "coffee"
			"meeting": act = "present"
			"lounge": act = "sit"
			_:
				if float(emp["energy"]) < float(cfg["sleep_energy"]):
					act = "sleep"
				elif float(emp["burnout"]) >= float(cfg["stress_burnout"]):
					act = "stress"
				elif team.has(id):
					var dept: String = str(DataDB.data.positions[emp["role"]]["department"])
					var phone: bool = (cfg["phone_departments"] as Array).has(dept) \
						and absi((id + str(last_day)).hash()) % 100 < int(100.0 * float(cfg["phone_chance"]))
					act = "phone" if phone else "type"
		c.set_activity(act)
