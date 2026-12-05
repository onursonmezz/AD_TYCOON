class_name DevCycleOfficeCommand
extends RefCounted
## Geliştirici kısayolu (F9, yalnız geliştirme sürümünde; K-170): ofisleri oynamadan görmek için bir sonraki ofis
## seviyesine geçer, sonuncudan sonra garaja döner. Koşul ve para istemez, para iadesi de yapmaz; oyuncunun çizdiği
## odalar, duvarlar ve eşyalar taşınmadaki gibi bırakılır (masa kalitesi kalır). Kapasiteyi aşan çalışanlar kalır.


func execute(sim: Simulation) -> String:
	var s: SimState = sim.state
	s.office_level = s.office_level % sim.data.max_office_level() + 1
	var tier: String = str(s.build.get("desk_tier", "basic"))
	s.build = BuildSystem.empty_build()
	s.build["desk_tier"] = tier
	s.build["layout_rev"] = int(sim.data.office_layouts["office_%d" % s.office_level].get("rev", 1))
	sim.build.refresh(s)
	return ""
