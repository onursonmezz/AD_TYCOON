class_name BuySubsidiaryCommand
extends RefCounted
## Oyuncu eylemi: holdinge bir yan şirket katar (K-155).

var _id: String


func _init(subsidiary_id: String) -> void:
	_id = subsidiary_id


func execute(sim: Simulation) -> String:
	return sim.holding.buy(sim.state, sim.economy, _id)
