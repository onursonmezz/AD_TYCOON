class_name PlaceFurnitureCommand
extends RefCounted
## Oyuncu eylemi: inşa modunda mobilya satın alıp yerleştirir (GDD 12.3).

var furniture_id: String
var pos: Vector2
var rot: int
## K-172: hangi kat (çok katlı kampüste üst kat da olur).
var floor: int


func _init(id_in: String, pos_in: Vector2, rot_in: int, floor_in: int = 0) -> void:
	furniture_id = id_in
	pos = pos_in
	rot = rot_in
	floor = floor_in


## Dönüş: "" veya hata anahtarı.
func execute(sim: Simulation) -> String:
	return sim.build.place(sim.state, sim.economy, furniture_id, pos, rot, floor)
