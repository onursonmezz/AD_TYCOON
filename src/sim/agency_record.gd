class_name AgencyRecord
extends RefCounted
## Ajansın tarihçesi ve 2035 karnesi (GDD 18 "Final raporu", K-153).
## state.year_history: her yıl sonu bir satır; state.alumni: ayrılan çalışanların adı ve rolü (karnede "efsane" olabilsinler).
## Saf hesap: arayüz yalnızca summary() sonucunu çizer.


## Yıl sonu (vergi ve sayaç sıfırlamadan önce): biten yılın özeti.
static func close_year(state: SimState, profit: float) -> void:
	var year: int = state.clock.year() - 1
	var campaigns: int = 0
	for h: Dictionary in state.history:
		if int(h.get("year", 0)) == year:
			campaigns += 1
	var awards: int = 0
	for a: Dictionary in state.award_history:
		if int(a.get("year", 0)) == year and not str(a.get("level", "")).is_empty():
			awards += 1
	state.year_history.append({"y": year, "income": state.year_income, "profit": profit, "cash": state.cash,
		"staff": state.staff.size(), "office": state.office_level, "rep": state.reputation, "campaigns": campaigns,
		"awards": awards})


## Çalışan ayrılmadan hemen önce: adı ve rolü saklanır (geçmişteki kampanya ekipleri yalnızca id tutar).
static func remember(state: SimState, emp: Dictionary) -> void:
	if emp.is_empty():
		return
	var rec: Dictionary = {"id": str(emp["id"]), "name": str(emp.get("name", "")), "role": str(emp.get("role", "")),
		"gender": str(emp.get("gender", "")), "hired_week": int(emp.get("hired_week", 0)), "left_week": state.clock.week_index}
	if emp.has("avatar"):
		rec["avatar"] = emp["avatar"]
	state.alumni[str(emp["id"])] = rec


## Karne bu yıl mı açılmalı (time.end_year başında, bir kez).
static func final_due(data: GameData, state: SimState) -> bool:
	return state.clock.year() >= data.bali("time.end_year") and not bool(state.final_report_shown)


## Karnenin bütün sayıları. best_n / legend_n: kaç kampanya ve kaç çalışan gösterilir.
static func summary(data: GameData, state: SimState, best_n: int, legend_n: int) -> Dictionary:
	var scored: Array = state.history.duplicate()
	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) > float(b["score"]))
	var total_score: float = 0.0
	for h: Dictionary in state.history:
		total_score += float(h["score"])
	var levels: Dictionary = {}
	var first_award: int = 0
	for a: Dictionary in state.award_history:
		var level: String = str(a.get("level", ""))
		if level.is_empty():
			continue
		levels[level] = int(levels.get(level, 0)) + 1
		if first_award == 0 or int(a["year"]) < first_award:
			first_award = int(a["year"])
	var income: Array[float] = []
	var years: Array[int] = []
	var best_year: Dictionary = {}
	var office_years: Dictionary = {}
	for row: Dictionary in state.year_history:
		years.append(int(row["y"]))
		income.append(float(row["income"]))
		if best_year.is_empty() or float(row["profit"]) > float(best_year["profit"]):
			best_year = row
		var lvl: int = int(row["office"])
		if not office_years.has(lvl):
			office_years[lvl] = int(row["y"])
	return {"founded": state.clock.start_year, "year": state.clock.year(), "agency": state.agency_name,
		"campaigns": state.history.size(), "avg_score": total_score / maxf(1.0, float(state.history.size())),
		"best": scored.slice(0, best_n), "awards": levels, "first_award": first_award,
		"legends": legends(state, legend_n), "income": income, "years": years, "best_year": best_year,
		"office_years": office_years, "office": state.office_level, "staff": state.staff.size(),
		"reputation": state.reputation, "cash": state.cash}


## En çok kampanyada çalışanlar (kurucu dahil), kampanya sayısı ve ortalama puanla. Ayrılanlar alumni'den.
static func legends(state: SimState, n: int) -> Array[Dictionary]:
	var count: Dictionary = {}
	var points: Dictionary = {}
	for h: Dictionary in state.history:
		for id: Variant in h.get("team", []):
			var key: String = str(id)
			count[key] = int(count.get(key, 0)) + 1
			points[key] = float(points.get(key, 0.0)) + float(h["score"])
	var ids: Array = count.keys()
	ids.sort_custom(func(a: String, b: String) -> bool:
		return int(count[a]) > int(count[b]) or (int(count[a]) == int(count[b]) and float(points[a]) > float(points[b])))
	var out: Array[Dictionary] = []
	for id: String in ids:
		var emp: Dictionary = state.staff.get(id, {})
		var info: Dictionary = emp if not emp.is_empty() else state.alumni.get(id, {})
		if info.is_empty():
			continue
		out.append({"id": id, "name": str(info.get("name", "")), "role": str(info.get("role", "")),
			"founder": bool(emp.get("is_founder", false)), "active": not emp.is_empty(), "campaigns": int(count[id]),
			"avg": float(points[id]) / float(count[id]), "info": info})
		if out.size() >= n:
			break
	return out

