class_name SimState
extends RefCounted
## Simülasyonun tüm durumu (tek doğruluk kaynağı). Sözlük/dizi tutulur ki kayıt sistemi kolayca JSON'a çevirsin.
## GameState autoload'u bu nesneyi (Simulation üzerinden) sarar.

var rng: SimRng
var clock: SimClock
## Oyuncunun verdiği ajans adı (M9, kayıt slotlarında görünür); boşsa arayüz varsayılan adı gösterir.
var agency_name: String = ""

var cash: float = 0.0
var reputation: float = 0.0
var office_level: int = 1
var bankrupt: bool = false
var red_weeks: int = 0
## Faz başında oyuncunun slider girmesi bekleniyor (oyun durur).
var waiting_for_input: bool = false

## id → çalışan sözlüğü (GDD 11.2; kurucu da bir çalışandır, is_founder = true). Alanlar: Employee sınıfına bakın.
var staff: Dictionary = {}
## Son işe alım aramasının adayları.
var candidates: Array[Dictionary] = []
## Rakip transfer teklifleri: { "id", "employee_id", "offer_salary", "expires_week" }
var offers: Array[Dictionary] = []
## Fazla mesai (crunch) açık mı (GDD 11.4).
var overtime: bool = false

## Tedarikçiler (GDD 10.3): ilişki puanları, gelen teklifler, aktif anlaşmalar, yıllık baskı hacmi, açık pazarlık.
var supplier_rel: Dictionary = {}
var supplier_offers: Array[Dictionary] = []
var supplier_deals: Array[Dictionary] = []
var print_volume_year: Dictionary = {}
var negotiation: Dictionary = {}
## Bu yıl satın alınan medya (hacim indirimi, GDD 10.4).
var year_media: float = 0.0

## Influencer havuzu (GDD 9.6), havuzun kurulduğu hafta, birlikte çalışma sayıları, karar bekleyen skandallar.
var influencers: Array[Dictionary] = []
var influencer_pool_week: int = -1
var influencer_history: Dictionary = {}
var scandals: Array[Dictionary] = []

## id → müşteri sözlüğü (GDD 24.4 şeması).
var clients: Dictionary = {}
## Gelen kutusundaki brief'ler.
var inbox: Array[Dictionary] = []
## Üretimdeki kampanyalar (S3D: aynı anda birden çok; bir kişi tek kampanyada).
var campaigns: Array[Dictionary] = []
## Faz başında mini oyun bekleyen kampanyanın kimliği (waiting_for_input iken).
var waiting_campaign: String = ""
## Öne çıkan kampanya (eski tek kampanyalı kod için, salt okunur): mini oyun bekleyen, yoksa ilki; yoksa {}.
var active_campaign: Dictionary:
	get:
		for c: Dictionary in campaigns:
			if str(c["id"]) == waiting_campaign:
				return c
		return campaigns[0] if not campaigns.is_empty() else {}
	# Eski kod ve testler için: tek kampanyaya ayarlar ({} = hiç).
	set(value):
		campaigns.clear()
		if not value.is_empty():
			campaigns.append(value)
## Teslim edilmiş, yayında olan kampanyalar.
var airing: Array[Dictionary] = []
## Biten kampanyaların özetleri (tekrar cezası için), en yenisi sonda.
var history: Array[Dictionary] = []
## Raporu ekranda gösterilebilecek son biten kampanyalar (tam kayıt).
var finished: Array[Dictionary] = []
## Tahsil edilecek faturalar: { "client_id", "amount", "income", "due_week" }
var receivables: Array[Dictionary] = []
## Tedarikçiye ödenecek tutarlar (medya): { "amount", "due_week" }
var payables: Array[Dictionary] = []
## Büyüklük → en iyi ham puan (GDD 7.9 rekor).
var best_raw: Dictionary = {}

## Rakip ajanslar (GDD 14.3): id → { reputation, staff, alive, award_points, closed_year }.
var rivals: Dictionary = {}
## Ödüller (GDD 15): bekleyen başvurular, geçmiş sonuçlar, bu yılın ödül puanı, yeni müşteri çekimi.
var award_entries: Array[Dictionary] = []
var award_history: Array[Dictionary] = []
var award_points_year: float = 0.0
var award_buzz: float = 0.0
## Son yıl sonu sıralaması ve yıllara göre oyuncunun sırası.
var rankings: Dictionary = {}
var ranking_history: Array[Dictionary] = []
var last_year_income: float = 0.0
## Pitch (GDD 14.2): bekleyen davetler, yürüyen pitch, kısa listede kaldığımız "sıcak" markalar, sonuçlar.
var pitch_invites: Array[Dictionary] = []
var pitch: Dictionary = {}
var warm_clients: Dictionary = {}
var pitch_history: Array[Dictionary] = []
## Ofis düzeni (M6-B): çizilen odalar, mobilyalar, masa kalitesi. room_quality ve office_effects ondan hesaplanır, kaydedilmez.
var build: Dictionary = BuildSystem.empty_build()
var room_quality: float = 50.0
var office_effects: Dictionary = {}
## Araçlar (M7): id → { version, sub }, bilgisayar kuşağı; tool_mults ve ai_penalty onlardan hesaplanır, kaydedilmez.
var tools: Dictionary = {}
## Sahip olunan prodüksiyon ekipmanı kimlikleri (K-119).
var equipment: Array = []
var hardware: String = "pc386"
var tool_mults: Dictionary = {}
var ai_penalty: float = 0.0
## Ar-Ge (M7-B): { points, done: [id], active: { id, weeks_left } } ve Bilgi Defteri (tablo → { "satır|sütun": true }).
var research: Dictionary = ResearchSystem.empty_research()
var knowledge: Dictionary = {}
## Olaylar (M7-C): karar bekleyen kuyruk, son görülme haftaları, aktif piyasa koşulları, günlük.
var events: Dictionary = EventSystem.empty_events()

## Yıllık gelir/gider (vergi için).
## Banka kredisi (M10): { principal, balance, monthly, months_left, taken_week } ya da {}.
var loan: Dictionary = {}
var year_income: float = 0.0
var year_expense: float = 0.0
## Ay ay gelir-gider özeti (UI-2d finans sekmeleri ve grafik): [{"m": yıl*12+ay-1, "in": gelir, "out": gider}].
## Yalnızca kayıt; hesaplar year_income/year_expense'e göre. Economy.yearly son cashflow.history_months ayı tutar.
var finance_months: Array[Dictionary] = []
## Kasa hareketleri (K-152, finans ekranı "Son hareketler"): [{"w": hafta, "k": tür, "a": tutar (+giriş, −çıkış),
## "x": ayrıntı (müşteri adı, olay başlığı… ya da ""), "n": aynı haftada birleşen adet}]. Kasayı değiştiren her yer log_cash çağırır;
## Economy.weekly son cashflow.ledger_weeks haftayı tutar.
var ledger: Array[Dictionary] = []
## Ajans tarihçesi (K-153, AgencyRecord): her yıl sonu bir satır; ayrılan çalışanlar (id → ad, rol); 2035 karnesi gösterildi mi.
var year_history: Array[Dictionary] = []
var alumni: Dictionary = {}
var final_report_shown: bool = false
## Holding (K-155, HoldingSystem): sahip olunan yan şirketler, id → { "week" }.
var holding: Dictionary = {}
## Özel işler (K-156, SpecialJobs): { "last_week": son özel işin geldiği hafta }.
var special: Dictionary = {}

var _next_id: Dictionary = {}

## Kayda giren alanlar (rng ve clock ayrıca yazılır).
const SAVED_FIELDS: Array[String] = ["agency_name", "cash", "reputation", "office_level", "bankrupt", "red_weeks", "waiting_for_input",
	"staff", "candidates", "offers", "overtime", "supplier_rel", "supplier_offers", "supplier_deals", "print_volume_year",
	"negotiation", "year_media", "influencers", "influencer_pool_week", "influencer_history", "scandals", "clients", "inbox", "campaigns", "waiting_campaign", "airing", "history", "finished",
	"receivables", "payables", "best_raw", "year_income", "year_expense", "finance_months", "ledger", "year_history", "alumni", "final_report_shown", "holding", "special", "_next_id",
	"rivals", "award_entries", "award_history", "award_points_year", "award_buzz", "rankings", "ranking_history", "last_year_income",
	"pitch_invites", "pitch", "warm_clients", "pitch_history", "build", "tools", "equipment", "hardware", "research", "knowledge", "events", "loan"]


func _init(data: GameData, seed_value: int) -> void:
	rng = SimRng.new(seed_value)
	clock = SimClock.new(data)
	cash = data.balf("start.cash")
	reputation = data.balf("start.reputation")
	office_level = data.bali("start.office_level")


func founder() -> Dictionary:
	for emp: Dictionary in staff.values():
		if bool(emp.get("is_founder", false)):
			return emp
	return {}


func next_id(prefix: String) -> String:
	var n: int = int(_next_id.get(prefix, 0)) + 1
	_next_id[prefix] = n
	return "%s_%04d" % [prefix, n]


func is_idle() -> bool:
	return campaigns.is_empty()


func find_campaign(campaign_id: String) -> Dictionary:
	for c: Dictionary in campaigns:
		if str(c["id"]) == campaign_id:
			return c
	return {}


## Kampanyalarda çalışan herkes (S3D).
func busy_staff() -> Array:
	var out: Array = []
	for c: Dictionary in campaigns:
		for id: Variant in c["setup"].get("team", []):
			if not out.has(str(id)):
				out.append(str(id))
	return out


## Kişinin çalıştığı kampanya ({} ise boşta).
func campaign_of(emp_id: String) -> Dictionary:
	for c: Dictionary in campaigns:
		if (c["setup"].get("team", []) as Array).has(emp_id):
			return c
	return {}


## Yeni kampanya başlatılabilir mi: kampanyada olmayan, müsait en az bir kişi var.
func has_free_staff() -> bool:
	var busy: Array = busy_staff()
	for emp: Dictionary in staff.values():
		if not busy.has(str(emp["id"])) and Employee.is_available(emp, clock.week_index):
			return true
	return false


func find_brief(brief_id: String) -> Dictionary:
	for b: Dictionary in inbox:
		if b["id"] == brief_id:
			return b
	return {}


## Gelir ve gideri yıl toplamına ve bu ayın kaydına yazar (bütün gelir-gider buradan geçer).
## taxable false: yalnızca aylık finans kaydına girer, vergi matrahına girmez (vergi ödemesinin kendisi, K-149).
func book(income: float, expense: float, taxable: bool = true) -> void:
	if taxable:
		year_income += income
		year_expense += expense
	var key: int = clock.year() * 12 + clock.month() - 1
	if finance_months.is_empty() or int(finance_months[-1]["m"]) != key:
		finance_months.append({"m": key, "in": 0.0, "out": 0.0})
	finance_months[-1]["in"] = float(finance_months[-1]["in"]) + income
	finance_months[-1]["out"] = float(finance_months[-1]["out"]) + expense


## Kasa hareketini deftere yazar (kasayı kendisi değiştirmez). Aynı hafta, tür, ayrıntı ve yöndeki hareketler tek satırda birleşir
## (12 kişinin maaşı ya da aynı gün alınan 5 eşya tek satır).
func log_cash(amount: float, kind: String, detail: String = "") -> void:
	if is_zero_approx(amount):
		return
	var w: int = clock.week_index
	for i: int in range(ledger.size() - 1, -1, -1):
		var e: Dictionary = ledger[i]
		if int(e["w"]) != w:
			break
		if e["k"] == kind and e["x"] == detail and (float(e["a"]) > 0.0) == (amount > 0.0):
			e["a"] = float(e["a"]) + amount
			e["n"] = int(e["n"]) + 1
			return
	ledger.append({"w": w, "k": kind, "a": amount, "x": detail, "n": 1})


func to_dict() -> Dictionary:
	var out: Dictionary = {"rng": rng.to_dict(), "clock": clock.to_dict()}
	for field: String in SAVED_FIELDS:
		var value: Variant = get(field)
		out[field] = value.duplicate(true) if (value is Dictionary or value is Array) else value
	return out


static func from_dict(data: GameData, saved: Dictionary) -> SimState:
	var s: SimState = SimState.new(data, 0)
	s.rng = SimRng.from_dict(saved.get("rng", {}))
	s.clock.load_dict(saved.get("clock", {}))
	s.agency_name = str(saved.get("agency_name", ""))
	s.cash = float(saved.get("cash", s.cash))
	s.reputation = float(saved.get("reputation", s.reputation))
	s.office_level = int(saved.get("office_level", s.office_level))
	s.bankrupt = bool(saved.get("bankrupt", false))
	s.red_weeks = int(saved.get("red_weeks", 0))
	s.waiting_for_input = bool(saved.get("waiting_for_input", false))
	s.staff = saved.get("staff", {})
	s.candidates.assign(saved.get("candidates", []))
	s.offers.assign(saved.get("offers", []))
	s.overtime = bool(saved.get("overtime", false))
	s.supplier_rel = saved.get("supplier_rel", {})
	s.supplier_offers.assign(saved.get("supplier_offers", []))
	s.supplier_deals.assign(saved.get("supplier_deals", []))
	s.print_volume_year = saved.get("print_volume_year", {})
	s.negotiation = saved.get("negotiation", {})
	s.year_media = float(saved.get("year_media", 0.0))
	s.influencers.assign(saved.get("influencers", []))
	s.influencer_pool_week = int(saved.get("influencer_pool_week", -1))
	s.influencer_history = saved.get("influencer_history", {})
	s.scandals.assign(saved.get("scandals", []))
	s.clients = saved.get("clients", {})
	s.inbox.assign(saved.get("inbox", []))
	s.campaigns.assign(saved.get("campaigns", []))
	var legacy: Dictionary = saved.get("active_campaign", {})  # S3D öncesi kayıt: tek kampanya
	if not legacy.is_empty():
		s.campaigns.append(legacy)
	s.waiting_campaign = str(saved.get("waiting_campaign", ""))
	s.airing.assign(saved.get("airing", []))
	s.history.assign(saved.get("history", []))
	s.finished.assign(saved.get("finished", []))
	s.receivables.assign(saved.get("receivables", []))
	s.payables.assign(saved.get("payables", []))
	s.best_raw = saved.get("best_raw", {})
	s.year_income = float(saved.get("year_income", 0.0))
	s.year_expense = float(saved.get("year_expense", 0.0))
	s.finance_months.assign(saved.get("finance_months", []))
	s.ledger.assign(saved.get("ledger", []))
	s.year_history.assign(saved.get("year_history", []))
	s.alumni = saved.get("alumni", {})
	s.final_report_shown = bool(saved.get("final_report_shown", false))
	s.holding = saved.get("holding", {})
	s.special = saved.get("special", {})
	s._next_id = saved.get("_next_id", {})
	s.rivals = saved.get("rivals", {})
	s.award_entries.assign(saved.get("award_entries", []))
	s.award_history.assign(saved.get("award_history", []))
	s.award_points_year = float(saved.get("award_points_year", 0.0))
	s.award_buzz = float(saved.get("award_buzz", 0.0))
	s.rankings = saved.get("rankings", {})
	s.ranking_history.assign(saved.get("ranking_history", []))
	s.last_year_income = float(saved.get("last_year_income", 0.0))
	s.pitch_invites.assign(saved.get("pitch_invites", []))
	s.pitch = saved.get("pitch", {})
	s.warm_clients = saved.get("warm_clients", {})
	s.pitch_history.assign(saved.get("pitch_history", []))
	s.build = saved.get("build", BuildSystem.empty_build())
	s.tools = saved.get("tools", {})
	s.equipment = saved.get("equipment", [])
	s.hardware = str(saved.get("hardware", "pc386"))
	s.research = saved.get("research", ResearchSystem.empty_research())
	s.knowledge = saved.get("knowledge", {})
	s.events = saved.get("events", EventSystem.empty_events())
	s.loan = saved.get("loan", {})
	return s
