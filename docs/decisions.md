# Kararlar (decisions.md)

GDD'deki çelişki ve belirsizlikler için verilen kararlar. Biçim: **K-xxx** · tarih · durum · kim karar verdi.
"Orgo onayı" = geliştiriciye soruldu ve onaylandı. "Uygulama kararı" = dokümanla çelişmeyen, teknik/biçimsel bir seçim.

---

## K-001 · 2026-10-31 · Kabul · Orgo onayı
**Konu:** GDD markdown dosya adları.
**Durum:** Örnek promptta `docs/gdd/01-vizyon.md` var, ama vizyon Bölüm 2; aynı promptta `07-puanlama.md` Bölüm 7 ile eşleşiyor.
**Karar:** Dosyalar bölüm numarasıyla adlandırılır: `01-kullanim.md`, `02-vizyon.md` … `07-puanlama.md` … `29-ekler.md`; içindekiler + "bir cümlede oyun" `00-icindekiler.md`.

## K-002 · 2026-10-31 · Kabul · Orgo onayı
**Konu:** Satış/Dönüşüm hedefinin ideal S/K oranı.
**Durum:** Tablo 8.2 ve 8.2'nin açıklaması **1.7**; Bölüm 7.7'deki yorum satırı "Satış 1.6".
**Karar:** **1.7** geçerli (tablo veri kaynağıdır). `data/objectives.json → sales.ideal_sk = 1.7`. 7.7'deki 1.6 yazım hatası sayılır.

## K-003 · 2026-10-31 · Kabul · Orgo onayı
**Konu:** Ton tablosunda (8.3) gruba yazılmamış sektörler.
**Durum:** 8.3 ton uyumu 11 sektör grubu için tanımlı; 10 sektör hiçbir grubun adında geçmiyor.
**Karar:** `data/sectors.json → tone_group` eşlemesi:

| Sektör | Ton grubu |
|---|---|
| Kahve & Kafe Zinciri | Fast Food / Gıda / İçecek |
| Evcil Hayvan Ürünleri | Fast Food / Gıda / İçecek |
| Turizm & Otel | Moda / Kozmetik / Lüks |
| Havayolu | Otomotiv |
| Emlak & İnşaat | Otomotiv |
| Eğitim & Dershane/Okul | Sağlık / İlaç / Hastane |
| Bebek & Çocuk Ürünleri | Sağlık / İlaç / Hastane |
| Beyaz Eşya & Ev Aletleri | Perakende / E-ticaret |
| Mobilya & Dekorasyon | Perakende / E-ticaret |
| Medya & Yayıncılık | Oyun / Festival / Spor |

Adı grupta geçen diğer 25 sektör doğrudan o gruba bağlandı (ör. Gıda & Ambalajlı Ürün, Alkolsüz İçecek → Fast Food / Gıda / İçecek; Mobil Uygulama & Startup, Kripto & Fintech → Teknoloji / Startup / Fintech; E-ticaret → Perakende / E-ticaret; Özel Hastane → Sağlık; STK ve Kamu → STK / Kamu; Oyun, Spor, Festival → Oyun / Festival / Spor; B2B Yazılım, Lojistik, Enerji → B2B / Lojistik / Enerji).

## K-004 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Bölüm 7'deki kaymış tablo numaraları.
**Durum:** 7.2'de `uyum_SK # Tablo 8.2` (sektör × kitle aslında 8.1'in sağ yarısı); 7.4 ve 7.7'de "Tablo 8.3" (odak önemi ve ideal S/K aslında 8.2'de; 8.3 ton tablosu).
**Karar:** Atıflar yazım hatası sayılır; içerik değişmez. `docs/gdd/07-puanlama.md` içine açıklayıcı not eklendi.

## K-005 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** PDF'in konumu.
**Durum:** PDF proje kökünde `Ajans_Tycoon_GDD_ve_Yol_Haritasi_1.pdf` adıyla duruyordu; GDD `docs/GDD.pdf` bekliyor. Dosya başka bir programda açık olduğu için taşınamadı.
**Karar:** `docs/GDD.pdf` olarak kopyalandı (bayt bayt aynı). Kökteki orijinal `.gitignore`'a eklendi; istersen silebilirsin.

## K-006 · 2026-10-31 · Kabul · Orgo onayı
**Konu:** Godot ve test eklentisi sürümü.
**Karar:** Godot **4.7.2-stable** (2026-08-18, en güncel kararlı 4.x; resmi GitHub sürümü) `C:/Users/osonm/Tools/Godot/` altına kuruldu (proje dışında). GUT **9.7.1** (Godot 4.7 uyumlu) `addons/gut/` altına kuruldu. Sürüm `CLAUDE.md`'ye yazıldı; yükseltme ayrı bir görev olarak yapılır (GDD 23).

## K-007 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Veri kimlikleri (id) ve dosya biçimi.
**Karar:**
- id'ler İngilizce `snake_case` (GDD 24.4 örnekleri gibi: `fast_food`, `billboard`, `sales`, `young/adult/mature/b2b`). Parodi platform adları korunur (`instafoto`, `tiktak`, `youtup_video`…).
- Görünen adlar `name_key` ile `localization/strings.csv`'de (TR + EN). Önek: `SEC_`, `OBJ_`, `AUD_`, `TONE_`, `TG_`, `FOCUS_`, `CH_`.
- Liste dosyaları (`sectors.json`, `channels.json`…) kayıt dizisidir. Uyum dosyaları şu yapıdadır:
  `{ "row_type": "sector", "tables": { "objective": { "column_type": "objective", "rule": "six_col", "values": { "<satır id>": { "<sütun id>": -3..3 } } } } }`
  `channel_fit.json` iki tablo içerir (`objective`, `audience`). `rule`, `balance.json → fit_row_rules` anahtarıdır.
- Kanal min. bütçesi tablodaki "₺k" × 1000 olarak ₺ cinsinden yazılır (24.4 örneğinde billboard `5000`). Viral ★ sayısı `viral` 0–3.
- Kanal türleri: Baskı→`print`, OOH→`ooh`, Gerilla→`guerrilla`, Yayın→`broadcast`, Dijital→`digital`, Sosyal→`social`, Influencer→`influencer`, Etkinlik→`event`, Sponsorluk→`sponsorship`, PR→`pr`.
- Odak alanları: `research, insight, positioning` (strateji) · `concept, copy, visual` (kreatif) · `production, media_planning, measurement` (prodüksiyon).

## K-008 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** M0'da kanallarda olmayan alanlar.
**Durum:** 24.4 şemasındaki `base_cpm`, `base_er`, `base_cvr`, `audience_size`, `options` yalnızca billboard örneğinde değerle verilmiş; diğer kanallar için GDD'de sayı yok.
**Karar:** M0'da yalnızca GDD'de değeri olan alanlar yazıldı: tüm kanallar için tür/yıl/min. bütçe/viral; `interest_curve` sadece gazete, InstaFoto, billboard (5.3); `needs_outputs` sadece billboard, ulusal/yerel TV, arama reklamı (7.6); billboard'un 24.4 örnek değerleri. Diğer değerler M4'te (KPI) eklenecek; uydurma sayı girilmedi. `requires_research` şimdilik hepsinde `null` (kanal→Ar-Ge eşlemesi M7'de; ör. dijital kanallar → "Dijital Departman").

## K-009 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Bölüm 5.2 ile 8.4 arasındaki kanal yılları farkı.
**Durum:** YouTüp 2005/2007, FaceBuk 2007/2008, Cıvıl 2008/2009, TikTak 2018/2019; DOOH 5.2'de Yapay Zekâ Çağı listesinde ama 8.4'te 2012 (9.2'de de "2012+"); 2.2'de "2000'de Gooble Kelime Reklamları" ama 5.2 ve 8.4'te 2002.
**Karar:** Kanalın kullanılabildiği yıl için 8.4 tablosu esas (veri tablosu, "birebir" kuralı). 5.2'deki yıllar platformun ortaya çıkışı / dönemin öne çıkanı olarak okunur (InstaFoto "2011, reklam 2015" örneğindeki gibi); 2.2'deki 2000 yaklaşık örnek sayılır. İleride dönem olaylarında (ör. "yeni platform çıktı") 5.2 yılları kullanılabilir.

## K-010 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** `.gitignore` içeriği.
**Karar:** CLAUDE.md kuralına uyularak hem `.godot/` hem `*.import` dosyaları depoya girmez. Ayrıca `strings.csv`'den üretilen `*.translation` dosyaları da dışarıda (editör/`--import` yeniden üretir). Not: Godot'nun resmi önerisi `.import` dosyalarını depoya koymaktır; M6/M8'de özel içe aktarma ayarı gereken modeller gelirse bu karar yeniden ele alınmalı.

## K-011 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** `balance.json` içeriği.
**Karar:** 29.1 taslağı birebir alındı; 7.6'da "balance.json → deep_mode: false" geçtiği için `"deep_mode": false` eklendi.

## K-012 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** 24.2 listesinde olmayan ek veri dosyaları ve araçlar.
**Karar:**
- `data/tone_groups.json` — 8.3'teki 11 sektör grubu (ton tablosunun satırları).
- `data/focus_areas.json` — 7.4'teki 9 odak alanı (8.2 sütunları).
- `data/combo_rules.json` — 8.2'de adı geçen dosya; şimdilik tek kural: Satış + SSR → ×0.90 ("samimiyetsiz").
- 8.2 odak önemleri ve ideal S/K `data/objectives.json` içinde (`focus_importance`, `ideal_sk`).
- `tools/data_validator.gd` (`DataValidator` sınıfı) — doğrulama mantığı; `tools/validate_data.gd` komut satırı girişi ve GUT testleri bunu kullanır. M1'de DataDB de bunu kullanabilir.
- `src/ui/screens/boot_screen.tscn` — M0 açılış ekranı (proje "Çalıştır" ile hatasız açılsın diye); M2'de gerçek ana menüyle değişecek.

## K-013 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Doğrulama kuralının kapsamı.
**Durum:** M0 promptu "her satırda tek +++, en az bir −−/−−−" diyor; 8.0 ve 29.1 daha ayrıntılı tam dağılımı tanımlıyor.
**Karar:** Doğrulayıcı tam kuralı (`balance.json → fit_row_rules` metninden okuyarak) uygular; M0 promptundaki iki koşul bunun alt kümesidir. Mevcut 91 satırın (35 sektör × 2 tablo, 11 ton grubu, 45 kanal × 2 tablo) hepsi tam kurala uyuyor.

## K-014 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Bölüm 16 olay JSON örneği.
**Karar:** Örnekteki `+4` gibi artı işaretli sayılar standart JSON'da geçersiz; veri dosyalarında `4` yazılacak. `title`/`text`/`label` alanları CLAUDE.md'nin "koda/veriye Türkçe metin gömme" ilkesine uygun olarak M7'de yerelleştirme anahtarına dönüşecek (ör. `title_key`).

## K-015 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Proje kök klasörü.
**Karar:** 24.2'deki `ajans-tycoon/` kökünün karşılığı mevcut `AD_TYCOON/` klasörüdür; klasör yeniden adlandırılmadı.

---

## K-016 · 2026-10-31 · Kabul · Orgo onayı (A-001)
**Konu:** 7.2 `uyum_KN` içinde `(kanal_hedef + kanal_kitle) / 2` buçuklu değer verebilir (ör. +0.5); `f(x)` yalnızca tam sayılarda tanımlı.
**Karar:** `f` buçuklu değerlerde komşu iki tam sayının çarpanları arasında doğrusal ara değer alır (ör. f(+0.5) = (1.00 + 1.06) / 2 = 1.03).

## K-017 · 2026-10-31 · Kabul · Orgo onayı (A-002)
**Konu:** 7.2'de `uyum_ton = f(…)^0.5`, M formülünde ayrıca `uyum_ton^0.10`.
**Karar:** İkisi birlikte uygulanır (dokümandaki gibi; toplam etki üssü 0.05). Playtest'te ton etkisi fazla zayıf kalırsa yeniden ele alınır.

## K-018 · 2026-10-31 · Kabul · Orgo onayı (A-003)
**Konu:** 7.9 `hata_ağırlığı(yıl)`, 7.10 `talep()`, `hatırlanma()`, `kitle_büyüklüğü`, `pazar_nüfusu`, `ortalama_sepet(sektör)` için GDD'de sayı yok.
**Karar:** Claude M1 planında başlangıç değerlerini önerir; Orgo onayından sonra `data/balance.json`'a yazılır ve burada listelenir.

## K-019 · 2026-10-31 · Kabul · Orgo onayı (A-004)
**Konu:** 6.4 `12*(kalite_puanı − marka.beklenti)/2`.
**Karar:** Dokümandaki gibi bırakılır (etkin katsayı 6); `balance.json`'da tek katsayı olarak tutulur.

---

## K-020 · 2026-10-31 · Kabul · Orgo onayı (M1 planı)
**Konu:** M1 başlangıç değerleri (K-018 kapsamı). Hepsi `data/balance.json`'da.
**Karar:**
- `hata_ağırlığı(yıl, büyüklük) = 0.03 × dönem_tabanı(yıl, büyüklük)` (`scoring.error_weight_ratio`).
- `talep(ilgi) = 0.6 + 0.8 × ilgi`; eğrisi olmayan kanalda ilgi = 1.0 (`kpi.demand_*`).
- `hatırlanma(puan) = 0.2 + 0.06 × puan_10` (`kpi.recall_*`).
- Pazar nüfusu 1990'da 56 milyon, yılda +%1. Kitle payları Genç 0.30 · Yetişkin 0.40 · Olgun 0.20 · B2B 0.10.
- Müşteri ölçeğine göre erişim tavanı: Mahalle 0.02 · Yerel 0.1 · Ulusal 0.6 · Çok uluslu 1.0.
- Kanal CPM/ER/CVR: kanal türü varsayılanları (`kpi.category_defaults`); kanalda `base_*` varsa o kullanılır (billboard, GDD 24.4).
- Hedefe göre dönüşüm çarpanı (7.10'da yalnız Satış 1.5, Bilinirlik 0.4 verilmiş): Lansman 0.8, Yenileme 0.5, Etkileşim 0.9, SSR 0.3.
- `ortalama_sepet(sektör)`: `data/sectors.json → avg_basket` (1990 ₺).
- Ev ofisi aylık gideri ₺1.500 (enflasyonla artar).
- Brief ücretleri (1990 ₺): fee küçük 6–15k / orta 25–60k; medya küçük 15–60k / orta 120–400k.

## K-021 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** 7.5 "her üretim bir hata olasılığı taşır".
**Karar:** Hata zarı çalışan başına günde bir kez atılır: `p = 0.06 × (1 − dikkat/100) × (acele ? 1.4 : 1)`. Teslim süresi 4 haftanın altındaysa "acele" sayılır (`production.rush_below_weeks`). Alan başına zar atılsaydı günde 3 kat hata çıkardı.

## K-022 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** M1 mimarisi.
**Karar:** Simülasyon `src/sim` altında, Node'dan bağımsız: `GameData` (veri), `SimRng` (sistem başına tohumlu akış), `SimState` (tüm durum, sözlük/dizi), `SimClock`, `Scoring`, `Kpi`, `Economy`, `ClientSystem`, `BriefGenerator`, `CampaignProduction`, `Simulation` (bağlayıcı). Oyuncu eylemleri `src/commands` (`StartCampaignCommand`, `DeclineBriefCommand`). M2'de `GameState`/`Clock`/`DataDB` autoload'ları bunları saracak (24.2'deki `clock.gd` autoload olarak kalır, saf hesap `sim_clock.gd`'de).

## K-023 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** M1 sadeleştirmeleri (ilgili taşta gerçek sistemle değişecek).
**Karar:** Tek üretici oyuncu karakteri; araç çarpanı 1.0 (M7), uzmanlık 1.0 (M3), ev odası kalitesi 50 → ofis çarpanı 1.05 (M6), moral 70 ve enerji 100 sabit (M3). Revizyon turu, gecikme, bütçe aşımı, account bonusu 0. Trend = 1, AI yorgunluğu yok (M7). Tedarikçi verimi 1, CPM'de mevsim 1, prodüksiyon marjı yok (M4). Çift hedef ve `combo_rules` uygulanmıyor (Ar-Ge, M7). Ar-Ge kilitleri yok: ton/kitle/çoklu kanal baştan açık (M7). Aynı anda tek kampanya üretimde (yayındakiler paralel). Memnuniyet < 20 olan müşteri ihaleye çıkmadan ayrılır (M5'te pitch). Yeni marka teklifleri doğrudan iştir (M5'te pitch daveti). Güven (trust) değişmiyor (M3 account ekibi).

## K-024 · 2026-10-31 · Kabul · Uygulama kararı (geçici)
**Konu:** M1'de büyüme mekaniği yok; dönem tabanı her yıl %8.5 artıyor.
**Durum:** Hiç büyümeyen tek kişilik ajansta puanlar yıl yıl düşüyor (ilk ölçüm: bilgili bot Y1 5.2 → Y10 2.1).
**Karar:** GDD 11.2/11.5'teki XP/seviye mekaniğinin sade hâli oyuncuya uygulandı: puan × 10 XP, 100 XP'de seviye, seviye başına +3 stat (o kampanyanın S/K/T payına göre) ve +1 hız, tavan 100 (`player_growth`). M3'te çalışan modeliyle değiştirilecek. Başlangıç statları: Strateji 75, Kreatif 75, Teknik 60, Hız 70, Dikkat 50.

## K-025 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Kampanya para akışı (GDD 7.11, 13.3).
**Karar:** Teslimde müşteriye tek fatura kesilir: fee + medya + %15 komisyon. Vade ödeme disiplinine göre 4/8/12 hafta (30/60/90 gün); geç ödeme olasılığı `(100 − ödeme)/100 × 0.1`, gecikme +4..8 hafta. Medya, tedarikçiye teslimden 6 hafta sonra ödenir (`cashflow.media_payment_weeks`; GDD "peşin veya 30 gün", ayarla 45 güne çekildi). Medya geçiş kalemidir, vergiye girmez. KPI aşılırsa yayın sonunda ayrı prim faturası: fee × min(%50, KPI oranı − 1). Yıl sonunda kârın %25'i kurumlar vergisi.

## K-026 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Brief ve müşteri detayları.
**Karar:** Oyun 2 başlangıç müşterisiyle açılır (Lezzetçi Köfte, Çınar Mobilya; mahalle ölçeği). Brief büyüklüğü müşteri ölçeğine göre (mahalle: küçük; yerel: küçük/orta; ulusal ve üstü: orta). Ev odasında büyük/mega yok (12.1). Teslim süreleri küçük 4–7, orta 8–12 hafta. Brief'lerin %40'ında hedef serbest. Brief 2 hafta sonra düşer. Haftalık brief olasılığı ölçeğe göre %5–8 × mevsim çarpanı (×1.5). KPI türü hedefe göre (Bilinirlik/Lansman/SSR → erişim, Satış → dönüşüm, Yenileme → bilinirlik artışı, Etkileşim → etkileşim). Hedef değer: ortalama kanal + ortalama kitle + puan 6 ile hesaplanan referans × 0.8–1.2.

## K-027 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Formüllerdeki küçük yorumlar.
**Karar:**
- 6.4 `detaycılık` 0–100 tutulduğu için revizyon cezasında /100 ile kullanılır (yoksa tek revizyon −150 eder).
- 7.3 `önerilen_kanal` formülündeki ₺10.000 enflasyonla ölçeklenir (8.4'teki min. bütçeler gibi 1990 bazlı).
- 7.8 "öncü" bonusu yalnızca 1990'dan sonra çıkan kanallara verilir (oyun başında zaten var olanlar "yeni çıkmış" sayılmaz).
- 7.10 viral mekaniği 2005'ten itibaren (formüldeki "2005+"; 5.2'de "2008 Viral mekaniği açılır" yazıyor, Bölüm 7 esas alındı). Viral zarı kanal başına atılır; olasılık × kanalın yıldız sayısı × ton bonusu (Esprili/Cesur ×1.5).
- 14.1 itibar aralıkları büyüklüğe dağıtıldı: puan ≥ 8 → küçük +0.5, orta +1, büyük +1.5, mega +2; puan ≤ 4 → −1/−1.5/−2/−3; müşteri kaybı −2.

## K-028 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Arayüzün yapısı (M2).
**Karar:** Ekranlar kodla kurulur: `src/ui/screens/*.gd`, her biri bir `class_name`. Sahne dosyası yalnızca iki kök için var (`main_menu.tscn`, `main.tscn`). Böylece bütün arayüz düz metin olarak okunup düzeltilebilir. Ortak yardımcılar `src/ui/widgets/ui_util.gd`, tema `src/ui/theme/main_theme.tres`. M0'daki `boot_screen` kaldırıldı; ana sahne artık ana menü.

## K-029 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Faz slider'larının ne zaman girileceği.
**Karar:** GDT'deki gibi her fazın başında oyun durur ve oyuncu o fazın üç slider'ını girer (`Simulation.pause_on_phase`). Botlar ve testler kurulumdaki slider'larla duraksamadan devam eder. Sihirbaz slider sormaz; varsayılan her alan için 1/3'tür.

## K-030 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Rapor ne zaman açılır, ne içerir.
**Karar:** GDD 4.2'deki sıraya uygun olarak rapor yayın bittiğinde otomatik açılır; puan teslimde hesaplanmış olur, teslimde sadece bildirim gelir. Raporun içeriği:
- 4 yorumcu (Reklam Dünyası, Pazarlama Gazetesi, Kreatif Blog, Müşteri): her biri puan ±0.6 verir, puan aralığına göre 5 bant × 2 cümleden biri seçilir.
- Açıklama cümleleri: 7.12'deki 5 örneğe ek olarak kitle, kanal, ton, odak (F), denge (B iki yönlü), öncü bonusu ve sinerji için eşikler. Hepsi `data/report_lines.json`'da.
- Açılıp kapanan "Puan dökümü": M2 ayarı için (A-005).

## K-031 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Kayıt sistemi (M2: tek slot).
**Karar:** `user://save_slot_1.sav`, gzip'li JSON, `save_version: 1`, sürüm göçü yeri `SaveCodec.migrate()`. RNG akışlarının seed/state'i 64 bit olduğu için metin olarak yazılır; yüklenen oyun birebir aynı devam eder (test var). Sadece elle kayıt; otomatik kayıt ve 3 slot M9'da.

## K-032 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** M2'de saat, dil ve büyüklük.
**Karar:**
- Hızlar `time.speeds` = 1x/2x/4x; kısayollar Boşluk (duraklat), 1/2/3. Modal pencere açıkken saat durur.
- Dil ana menüdeki düğmeyle seçilir, varsayılan Türkçe. Ayarlar ekranı M9'da.
- M2 promptu sihirbazda "büyüklük" sayıyor, GDD 6.2'de ise büyüklük brief'in bir alanı. Bu yüzden sihirbazda brief'ten gelen büyüklük salt-okunur gösterilir.

## K-033 · 2026-10-31 · Kabul · Orgo playtest'i
**Konu:** Faz slider'larının davranışı (GDD 7.4).
**Durum:** M2'de bir slider oynatılınca diğer ikisi toplamı %100'de tutmak için kayıyordu; playtest'te hedef yüzdeyi tutturmak zor bulundu.
**Karar:** GDT'deki gibi her slider 0–100 arası bağımsız bir öncelik. İş payı = öncelik / öncelikler toplamı; hepsi 0 ise eşit. Ekranda her slider'ın yanında gerçek pay görünür. Simülasyona yine toplamı %100 olan paylar gider; 7.4'teki %60 azalan getiri kuralı bu paylara uygulanır, formül değişmedi. Varsayılan öncelik 50 (`focus.slider_default_priority`).

## K-034 · 2026-10-31 · Kabul · Orgo playtest'i (A-005, A-010 kapandı)
**Karar:** M2 playtest'inde puanlama ve müşteri tepkileri "adil", oyun hızı (1x'te haftada 3 sn, 5.1) "iyi" bulundu. Bölüm 7 formülleri ve `time.seconds_per_week_1x` olduğu gibi kalıyor. Bot puan farkı (1.5) M10'daki denge çalışmasında 27.2 hedefleriyle (≥ 2.5) yeniden ele alınacak. 4.1 ve 27.2'deki "yıl 10–15 dk" ifadesi, oyuncunun duraklattığı süreyle birlikte kaba bir tahmin olarak okunuyor.

## K-035 · 2026-10-31 · Kabul · Orgo onayı (M3 planı; sayılar uygulama kararı)
**Konu:** Çalışan modeli ve GDD'de sayısı olmayan değerler (M3). Hepsi `data/balance.json → staff_rules` ve ilgili veri dosyalarında.
**Karar:**
- **Kurucu bir çalışandır** (`role: founder`): 4 geçmişten biriyle başlar (`data/backgrounds.json`, 11.5), maaş almaz, genelcidir, account etkisi taşır. M1'in geçici oyuncu büyümesi (K-024) kaldırıldı.
- **Pozisyonlar** (`data/positions.json`): 11.1'deki bütün roller, kıdem unvanları, uzman alanlar, ana statlar, çıkış yılları. 1990 taban maaşları ₺1.600–5.000/ay; GDD örneği art director ₺3.500. Kıdem unvanı her 3 seviyede bir ilerler. Piyasa değeri = taban × enflasyon × (1 + 0.35 × kıdem) × (ana stat ort. / 50).
- **İşe alım** (`data/hiring_channels.json`): İlan ₺500, 3 aday, ana stat ~42, potansiyel 45–75 · Staj ₺200, stat ~30, potansiyel 70–95, maaş ×0.5 · Kariyer sitesi (2000+) ₺1.500, 4 aday, stat ~48 · Headhunter ₺8.000, stat ~62, seviye 3–6, maaş ×1.15. Ana olmayan statlar ortalamanın 12 altında. Hız ~55. Adaylar 1–2 özellik taşır (11.2'deki 10 özellik, `data/traits.json`).
- **Enerji:** Kampanyada çalışırken günde −1.5 (fazla mesaide ×2), boştayken +4, hafta sonu +12.
- **Moral (11.4):** Her hafta hedefe doğru %15 yaklaşır. Hedef = 60 + ofis konforu × 0.5 + diğerlerinin ego etkisi (−5 kişi başı). Buna eklenenler: (maaş/piyasa − 1) × 20, fazla mesai −4/hafta, kampanya sonunda (puan − 6) × 2. Hedefe yaklaşma kuralı GDD'de yok; olmazsa moral sürekli 0 ya da 100'e kayıyor.
- **Tükenmişlik:** Fazla mesai haftası +6 (gece kuşu ×0.5), normal hafta −3. 80'e ulaşınca %30 olasılıkla 2 hafta hastalık izni (−30), yoksa sadakate bağlı istifa olasılığı.
- **XP:** Kampanya puanı × 10; 100 XP'de seviye. Seviye başına +3 ana stat (kurucuda kampanyanın S/K/T payına göre) ve +1 hız; tavan gizli potansiyel. Mentor varsa junior'lar (seviye ≤ 3) ×1.25 XP.
- **Gizli statlar** 24 hafta sonra ya da ajansta İK uzmanı varken görünür.
- **Eğitim:** ₺2.000 (1990), 2 hafta, −25 enerji, +3..6 stat. **Uzmanlaşma:** seviye 5+, ₺5.000, 4 hafta, seçilen sektörde ×1.15.
- **Kovma:** kıdem yılı başına bir aylık maaş (en az bir ay); diğerlerinin morali −5.
- **Rakip teklif:** Maaşı piyasa değerinin %90'ının altındaysa ayda %10 olasılıkla teklif gelir (piyasa +%20). Oyuncu 2 hafta içinde "piyasa +%10 zam" ya da "bırak" seçer; cevapsız kalırsa çalışan gider. Genel olay sistemi M7'de.
- **Departman etkileri:** Account bonusu = 6 × iletişim/100 (+3 müşteri dostu), ekipteki en iyi account'tan gelir. Trafik/Prova okuyucu teslimden önce her hatayı dikkat/100 × 0.6 olasılıkla temizler. Her Creative Director (kreatif departmanda 5. unvan) 6 kreatif yönetir; CD yoksa ilk 6'ya izin var.
- **Maaşlar** aylık, %20.5 SGK ile (29.1 `payroll_tax`).

## K-036 · 2026-10-31 · Kabul · Orgo onayı
**Konu:** 7.5 "uzmanlık bonusu (pozisyon alanla eşleşirse 1.3; uyumsuzsa 0.6)".
**Karar:** Uzman alanı ×1.3; ana statına giden ama uzman olmadığı alan ×1.0; tamamen başka iş ×0.6. Kurucu her alanda ×1.0.

## K-037 · 2026-10-31 · Kabul · Orgo onayı (A) + uygulama kararı
**Konu:** Ofis seviyeleri M3'te (`data/offices.json`, 12.1).
**Karar:** Kapasite 2 / 6 / 12 / 30 / 120. Koşullar 12.1 ve 17'deki gibi (büyütülmüş ofis Y8 A6). 12.1'deki nakit tutarı **taşınma bedeli** olarak ödenir (GDT'deki gibi; enflasyonla ölçekleme K-048 ile kaldırıldı). GDD'de olmayan değerler: aylık kira (1990 ₺) 0 / 3.000 / 12.000 / 50.000 / 250.000; oda kalitesi 50 / 60 / 70 / 80 / 90 (ofis çarpanı 7.5); konfor 0 / 2 / 4 / 6 / 8 (moral). Büyük işler büyütülmüş ofisle (seviye 3) açılır (17 "Büyük Kampanya: Ofis 3"); büyük brief ücret/medya aralıkları eklendi.

## K-038 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** M3'te ertelenenler.
**Karar:** Aynı anda tek kampanya (A-013). Rakipten transfer kanalı (rakipler M5'te). Yazılım sertifikası ve festival gezisi eğitimleri (M7/M5). Medya, PR, New Business, Muhasebe ve Satın alma etkileri (M4/M5). Ödül avcısı ve sunum canavarı özellikleri veride var, etkileri ödüller ve pitch'le gelecek. Ajans kültürü (geç oyun). İş yükü aşımı ve müşteri kabalığı moral terimleri 0 (olay sistemi M7).

## K-039 · 2026-10-31 · Kabul · Uygulama kararı (denge)
**Konu:** Ekiple birlikte ekonomi ayarı.
**Karar:** Brief ücretleri M1 önerisinin ~2.4 katına çıktı: küçük ₺15–36k, orta ₺60–150k, büyük ₺200–500k. Gerekçe: GDD Y2'de ₺500k'lık ofis bekliyor; eski ücretlerle yılda ~₺85k kâr çıkıyordu. Enerji dengesi düzeltildi (K-035): eski değerlerle sürekli çalışan ekibin enerjisi birkaç ayda 20'nin altına inip üretim yarıya düşüyordu. Kayıt sürümü 2: M2 kayıtları otomatik olarak kurucu çalışana göç eder (`SaveCodec.migrate_v1_to_v2`).

## K-040 · 2026-10-31 · Kabul · Orgo onayı (M4 planı A) + uygulama kararı
**Konu:** GDD'de olmayan kanal verisi.
**Karar:** 45 kanalın hepsine ilgi eğrisi ve CPM/ER/CVR yazıldı (`data/channels.json`; gazete, InstaFoto ve billboard eğrileri 5.3'ten, billboard KPI'ı 24.4'ten). Eğriler 5.2'deki dönemlere göre kuruldu:
- gazete/dergi/el ilanı/SMS/banner zamanla düşer, OOH dayanıklıdır;
- ulusal TV özel TV patlamasıyla (1992+) zirve yapar, 2016'dan sonra düşer;
- dijital ve sosyal kanallar çıkış yılında 0.3 civarı başlar ve yükselir;
- reklam engelleyici (2014+) display'i, çerezsiz dünya (2024) programatiği düşürür;
- Büyük Kapanma (2020) etkinlik ve sinemayı bir yıl çökertir.

Kanal etkinliği (gösterim) ilgiyle çarpılır (5.3 "kanalın etkinliği bu eğriyle çarpılır"), CPM de talep üzerinden ilgiyle artar. CPM'e mevsim etkisi eklendi (`calendar.json → cpm_season`: Kasım ×1.1, Aralık ×1.2, Ramazan Bayramı ×1.1, Kurban Bayramı ×1.05).

## K-041 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Basılı işler (9.1, 10.2).
**Karar:**
- Basılı iş yapan kanallar: el ilanı/broşür, katalog, POP. Gazete ve dergi ilanı medya alımı sayılır.
- Bu kanalların bütçe payı medya değil prodüksiyondur: müşteriye fatura edilir, matbaaya baskı + dağıtım ödenir, aradaki fark prodüksiyon marjıdır (7.11); bu pay için komisyon alınmaz.
- Ürünler, dağıtım yolları ve 1990 fiyatları `data/print_options.json`'da (ör. A5 el ilanı ₺0.15/adet @1.000, kurulum ₺300). Dağıtımın çöpe giden oranı: kapı kapı %35, gazete arası %45, mağaza %25, fuar %15. Görülme = adet × parça başı görülme × (1 − çöp oranı).
- Kalite algıyı etkiler: ekonomik ×0.95, premium ×1.05; lüks grubunda ×0.85 / ×1.10.
- Teslim = adet / haftalık kapasite + sıra + (prova 1 hafta). Baskı son fazdan (teslim süresi / 3) uzun sürerse gecikme olur (6.4, haftada −6 memnuniyet). Baskı hatasında yeniden basılır: ek maliyet + 1 hafta. Marj eksiye düşerse "bütçe aşımı" sayılır (−8).
- **Otomatik baskı:** ilk ürün, standart kalite (lüks sektörde premium), Renkli Baskı, prova açık. Adet, bütçenin %20 marj bırakacak kısmı kadar ve son faza yetişecek kadarla sınırlı.
- Matbaalar 10.2'deki 4 örnek; değerler `data/suppliers.json`'da. Hızlı Dijital'de ölçek ekonomisi neredeyse yok (üs −0.02).

## K-042 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Tedarikçi teklifleri ve pazarlık (10.3).
**Karar:**
- Haftada %4 olasılıkla teklif gelir; 2 hafta içinde kabul edilmezse düşer.
- Teklif türleri: hacim indirimi (10k–30k adet üzeri işlerde %10–20, 12 hafta) ya da yıllık taahhüt (50k–150k adet karşılığı %15–25 yıl sonuna kadar). Taahhüt tutmazsa ceza = eksik adet × ortalama birim fiyat × 0.1.
- İlişki puanı 50 ile başlar; her iş +2. Puan 50'nin üstündeyse en fazla %5 indirim; 80 ve üstünde sırada öne geçilir (−1 hafta).
- Pazarlık: gizli taban liste fiyatının %5–25 altında (iyi ilişki tabanı düşürür). 3 tur var; her ret %25 olasılıkla ilişkiyi −5 zedeler. Anlaşma olmazsa liste fiyatı geçerli. Satın alma uzmanı tabanı ±(liste × 0.2 × (1 − iletişim/100)) aralığıyla gösterir.

## K-043 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Kanal karışımı ve medya satın alma (7.1, 10.4).
**Karar:**
- Çoklu kanal Y3'te açılır (17). Kanal sınırı ofise göre 2/3/4/6/8; ekipte medya planlamacı varsa +1. Bütçe payları faz slider'ları gibi bağımsız önceliklerle verilir (K-033).
- 10.4 tedarikçi verimi = 1 + yetenek/400 + hacim indirimi. Yetenek, ekipteki en iyi medya planlamacının (strateji + iletişim)/2'si. Hacim indirimi, yıllık medya hacminin her ₺1M'u (1990) için %2, en fazla %15. Verim etkin harcamayı (gösterimi) artırır.
- Eşzamanlı kampanya kararı (A-013) M4'ten sonraya kaldı (Orgo, C kararı).

## K-044 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Kanal kategorisi seçenekleri (9.2–9.5, 9.7).
**Karar:** Hepsi `data/channel_options.json`'da; arayüz seçenekleri bu dosyadan otomatik çizer, varsayılan "Otomatik"tir.
- **Açık hava:** Lokasyon A (maliyet ×2, gösterim ×2.5; 9.2) / B / C (×0.6 / ×0.5). Süre 1/2/4 hafta: hatırlanma ×0.9 / 1 / 1.1. Megalight için belediye izni gecikmesi %20 (gösterim ×0.5, memnuniyet −3). DOOH'ta ölçümleme slider payı etkileşimi en fazla %20 artırır.
- **Yayın:** Kuşak: sabah ve gündüz Olgun'a, gece Genç'e uygun (9.4); prime pahalı ama geniş. Spot 15–60 sn: maliyet ×0.6–1.8, hatırlanma ×0.8–1.2. TV/sinema/CTV bütçesinin %20'si çekim prodüksiyonudur, ajans bunun %20'sini marj alır. Cesur tonda %10 olasılıkla Yayın Kurulu durdurması (gösterim ×0.3, memnuniyet −5).
- **Dijital ve sosyal:** Teklif modeli CPM/CPC/CPA, hedefe göre etkili ("Bilinirlik + CPA = kötü", 9.5). Hedefleme geniş/dengeli/dar; dar hedeflemenin etkisi 2024'ten sonra zayıflar (çerezsiz dünya).
- **Gerilla:** 9.3'teki 5 fikir kartı; her birinin etkisi ve riski farklı (ceza = bütçenin %10–25'i, memnuniyet −2..−6). Basına çıkma olasılığı = 0.25 + 0.05 × (puan − 6), ekipte PR varsa ×1.33; basına çıkarsa gösterim ×2.
- **Etkinlik:** Bütçenin tamamı prodüksiyon, marj %20 (9.7 "%15–25"). Mekân, catering ve davetli seçenekleri; basın + influencer davetlisi 2012'den itibaren. Riskler: açık havada hava %20, her etkinlikte genel aksilik %12. PR & Etkinlik çalışanı riskleri yarıya indirir.
- Telafi edilmeyen ertelemeler (B kararı): dijital canlı panel, A/B testi, reklam yorgunluğu, sponsorluk sezonu olayları, aylık sosyal medya retainer işi.

## K-045 · 2026-10-31 · Kabul · Uygulama kararı
**Konu:** Influencer pazarlaması (9.6).
**Karar:**
- Havuzda 12 kişi var, her oyun yılı yenilenir. Kademeler (9.6): nano/mikro "mikro" kanalında, makro/mega "makro" kanalında. Takipçi, etkileşim oranı ve ücret aralıkları `channel_options.json → influencers`'ta.
- Gizli "gerçeklik oranı" %40–100 arası. PR & Etkinlik departmanından biri varsa görünür (11.1 "influencer sahte takipçi tespiti"; Ar-Ge'deki "Influencer Analitiği" M7'de).
- Görülme = paylaşım (bütçe/ücret, en fazla 4) × takipçi × 0.35 × gerçeklik oranı. Etkileşim = influencer'ın oranı × kitle uyumu × niş uyumu (sektörle eşleşen niş ×1.3) × tekrar bonusu.
- Aynı kişiyle tekrar çalışınca iş başına %10 indirim (en fazla %20) ve +%10 etkileşim.
- Skandal olasılığı kişi başına %2–12; teslimde zarlanır. Oyuncu 1 hafta içinde karar verir, cevap vermezse sessiz kalmış sayılır:
  - Feshet: gösterim ×0.3, memnuniyet −2.
  - Sessiz kal: memnuniyet −8, itibar −2.
  - Açıklama yap: ekipteki en iyi iletişim statıyla zar atılır; başarıda −2, başarısızlıkta −10.

## K-046 · 2026-11-03 · Kabul · Orgo playtest'i
**Konu:** Rapor "neden bu puan?" sorusunu tam cevaplamıyordu (GDD Sütun 1).
**Durum:** Oyuncu bütün uyumları doğru yaptı, rapor sadece yeşil satırlar gösterdi ama puan 5.4 geldi. Sebep iş miktarıydı: ekibin ürettiği emek (66 puan) dönem beklentisinin (130) %51'iydi. Baskı gecikmesi puanı değil memnuniyeti etkilemişti, rapor bunu da ayırmıyordu.
**Karar:**
- "Neden bu puan?" bölümüne iş miktarı satırı eklendi: emek / dönem beklentisi ≤ 0.6 ise olumsuz, ≥ 0.85 ise olumlu satır (`report_lines.json`, metrik `volume`).
- Memnuniyet değişimi 6.4 formülünün kalemleriyle gösteriliyor: kalite (puan ve beklenti), KPI, zamanlama, bütçe, revizyon, account, cesur eşleşme, kanal riskleri, skandal.
- Formüller değişmedi; yalnızca açıklama eklendi.

## K-047 · 2026-11-03 · Kabul · Orgo onayı (denge adımı)
**Konu:** 7.9 hata cezası ve rekor çıtası uzun vadede puanı çökertiyordu (A-014).
**Durum:** Hata başına ceza dönem tabanının %3'üydü. Taban yılda %8.5 büyürken ekibin emeği büyümüyor, 23. yılda hatalar işin tamamını siliyordu (446 puanlık işten 45 kalıyordu). Rekor (en_iyi_ham) hiç düşmüyordu: 7. yıldaki tek bir şanslı iş, ekip büyüyemediği için yıllarca aşılamayan bir çıta bırakıyordu.
**Karar (GDD formülünden sapma):**
- `Ham = (S+K+T) × M × F × B × N × sinerji × (1 − hata_payı)`; hata_payı = hata sayısı × %3, en fazla %40 (`scoring.error_penalty_per_error`, `error_penalty_max`). GDD'nin "hata ağırlığı kampanya büyüdükçe artar" ilkesi korunuyor: ceza işin kendi emeğiyle ölçekleniyor.
- Rekor her yıl sonunda %10 erir (`score.best_yearly_decay`). Hedef yine `max(rekor × 1.05, dönem tabanı)`.

## K-048 · 2026-11-03 · Kabul · Orgo onayı (denge adımı) · K-037'yi değiştirir
**Konu:** Ofis taşınma bedeli.
**Karar:** 12.1'deki tutarlar açılma yılının parası olarak okunur, enflasyonla büyümez (₺500k, ₺3M, ₺15M, ₺80M). Gerekçe: enflasyonla büyüyen ₺3M (Y15'te ₺8.8M) gerçek kârla hiç birikmiyordu. Kira hâlâ enflasyonla büyür.

## K-049 · 2026-11-03 · Kabul · Orgo onayı (denge adımı)
**Konu:** Yeni müşterilerin ölçeği (6.1, 6.3).
**Karar:** Dışarıdan gelen markanın ölçek olasılığı ofis seviyesine bağlı (`clients.scale_weights_by_office`). Ev odasına çoğunlukla mahalle esnafı gelir, plaza katına ulusal ve çok uluslu markalar. Eski sabit dağılım (%50/35/13/2) ev odası ile küçük ofis arasında bir yerdeydi; büyük ofiste büyük iş hiç gelmiyordu.

## K-050 · 2026-11-03 · Kabul · Orgo kararı (seçenek: büyük markalar avans verir)
**Konu:** Medya bütçesinin nakit yükü (13.3).
**Durum:** Ajans müşterinin medya bütçesini teslimden 6 hafta sonra ödüyor, müşteri ise bunu 4–12 hafta sonra geri ödüyordu. Büyük bir işte (Y15'te ₺2–6M) bu açık hiçbir ajansın taşıyamayacağı kadar büyüktü. Bilgili bot 3. ofiste bile büyük iş alamıyor, ekip 6 kişide kalıyordu.
**Karar:** Müşteri, medya bütçesinin bir kısmını kampanya başında avans olarak öder: mahalle esnafı %0, yerel %50, ulusal ve çok uluslu %100 (`cashflow.media_advance_by_scale`). Faturada avans düşülür. Ev odası dönemindeki nakit gerilimi korunur. Avans sihirbazda gösterilir.

## K-051 · 2026-11-03 · Kabul · Orgo onayı (M5 planı) + uygulama kararı
**Konu:** Rakip ajanslar (14.3).
**Karar:** `data/rivals.json`'da 12 ajans var; GDD 8–15 diyor. 1990'da 4 ajans açık, sonrakiler açılış yıllarında gelir (1993, 1995, 2000, 2001, 2006, 2009, 2012, 2016). Dijital start-up'lar dijital çağı temsil ediyor. Kişilikler balance.json `rivals.personalities`'te:

| Kişilik | Aylık büyüme | İtibar hedefi | Kreatiflik | En fazla çalışan |
|---|---|---|---|---|
| Dev network | %1.2 | 55 | 0.9 | 140 |
| Kreatif butik | %0.6 | 62 | 1.3 | 30 |
| Agresif fiyatçı | %0.8 | 25 | 0.7 | 45 |
| Dijital start-up | %2 (2010'dan sonra ×2) | 35 | 1.0 | 70 |

- Aylık gürültü var. İtibar her ay hedefe %3 yaklaşır.
- 2 kişinin altına düşen ajans her ay %5 olasılıkla kapanır.
- Güç skoru = çalışan^0.6 × (0.5 + itibar/100).
- Tam simülasyon yok: GDD 14.3'teki "basitleştirme" uygulandı.
- Birleşme, satın alma teklifi, fiyat savaşı ve konsorsiyum M11'de.

## K-052 · 2026-11-03 · Kabul · Uygulama kararı
**Konu:** Rakip etkileşimleri (14.3, 11.3).
**Karar:**
- **Müşteri çalma:** Memnuniyeti risk eşiğinin (40) altında olan ve o an üretimde ya da yayında işi olmayan müşteriyi, her ay %8 olasılıkla güce göre seçilen bir rakip alır. Etkisi müşteri kaybıyla aynı: itibar −2 (14.1).
- **Transfer teklifi:** M3'teki teklif olayına teklifi yapan rakibin adı eklendi.
- **Rakipten transfer** (yeni işe alım kanalı, 11.3 "çok pahalı, rakibi zayıflatır"):
  - ₺20.000 (1990), 2 aday, seviye 4–7, ana stat ortalaması 66, maaş ×1.3;
  - işe alınan kişinin geldiği rakip 1 çalışan ve 0.5 itibar kaybeder.

## K-053 · 2026-11-03 · Kabul · Uygulama kararı
**Konu:** Ödül takvimi ve jüri (15).
**Karar:** `data/awards.json`'da 5 ödül var. Başvuru dönemi törenden önceki ay.

| Ödül | Tören | Başvuru ücreti (1990) | Zorluk | Koşul |
|---|---|---|---|---|
| Altın Elma | Kasım | ₺3.000 | 0 | — |
| Etkin Ödülleri (2008+) | Ekim | ₺4.000 | −0.6 | KPI aşımı ×3 |
| Kıyı Aslanları | Haziran | ₺15.000 | −1.0 | — |
| Dijital Yıldızlar (2005+) | Nisan | ₺2.500 | 0 | Yalnızca dijital, sosyal, influencer |
| İyilik İçin | Mart | ₺1.500 | +0.3 | Sosyal sorumluluk hedefi veya STK/belediye |

- Jüri skoru 15'teki formül: puan × 0.5 + N × 2 + viral 1 + kategori uyumu 0.55 + jüri ±1 + zorluk. Kategori uyumu GDD'de sayısız; 0.8 ile bilgili bot ilk ödülü Y3'te alıyordu, 0.55 ile koşuların %63'ünde Y4 (hedef Y5–Y8; puanlar Y5'ten sonra düştüğü için ödüller erken yıllarda toplanıyor, A-014).
- Kategori, ana kanalın türüdür; 3+ kanallı işler "entegre" sayılır.
- Eşikler bütün ödüllerde Altın Elma örneğindeki gibi (7.5 / 8.3 / 8.9 / 9.4 / 9.7).
- **Grand Prix:** O törendeki en yüksek skor (oyuncu ve rakipler) ve ≥ 9.7. GDD "yılın en yüksek skoru" diyor; her ödülün yılda tek töreni olduğu için aynı şey.
- Rakipler her törene 0–3 iş gönderir. Ortalama skor = 4.6 + 2.2 × kreatiflik + 0.025 × itibar, sapma 1.
- Yılın Ajansı: ayrı bir başvuru değil, yıl sonunda hesaplanır (K-055).

## K-054 · 2026-11-03 · Kabul · Uygulama kararı
**Konu:** Ödüllerin etkisi (15, 6.3).
**Karar:**
- **İtibar:** GDD'deki gibi: kısa liste +1, bronz +2, gümüş +3, altın +5, Grand Prix +10.
- **Ekip:** Kampanya ekibinin morali +3 / +5 / +7 / +10 / +15. Ödül puanı her kişiye yazılır, çalışanın piyasa değeri puan başına %2 artar (en fazla %40). Bu, rakip transfer teklifini doğal olarak tetikler.
- **Yeni müşteri:** 6.3'teki "ödül_bonus" ödül puanı başına +0.002 haftalık olasılık, her yıl yarıya iner.
- **Sıralama puanı:** Ödül puanları itibar değerleriyle aynı (1/2/3/5/10).

## K-055 · 2026-11-03 · Kabul · Uygulama kararı
**Konu:** Yıllık sıralamalar ve Yılın Ajansı (14.3, 15).
**Karar:**
- **"En Kreatif":** Yılın ödül puanına göre sıralanır.
- **"En Büyük":** Gelire göre sıralanır. Oyuncunun geliri gerçek ajans geliri; rakibinki çalışan × ₺70.000 (1990) × enflasyon ± %15.
- **Yılın Ajansı:** Ödül puanı + 10 × büyüme oranı en yüksek olan ajans; en az bir ödül şart. Rakibin büyümesi kişiliğindeki büyüme oranından alınır. Oyuncu kazanırsa itibar +5 (GDD'de sayı yok).
- Sıralamalar yıl sonunda Sektör ekranında ve bildirimde yayınlanır.

## K-056 · 2026-11-03 · Kabul · Uygulama kararı
**Konu:** Bildirimlerde yerelleştirilmiş ad.
**Karar:** Simülasyon rakip ve ödül adlarını yerelleştirme anahtarı olarak gönderir; `UiUtil.tr_fmt` metin argümanlarını da çevirir. Anahtar olmayan metinler (müşteri adı gibi) aynen kalır. Böylece simülasyon çeviri bilmeden çalışmaya devam ediyor.

## K-057 · 2026-11-03 · Kabul · Orgo onayı (M5 planı: pitch hazırlığı kampanyayla paralel)
**Konu:** Pitch akışı (14.2).
**Karar:**
- **Davet:** Küçük ofisten itibaren gelir. Haftalık olasılık 0.015 + itibar/2000; aynı anda tek davet ya da tek pitch olabilir.
  - Davet eden marka ulusal (%75) ya da çok uluslu (%25).
  - 2–4 rakip güce göre davet edilir. Hazırlık süresi 2–4 hafta.
  - Davetlerin %30'u katılım ücreti öder: ₺5.000 (1990), ajansa kabulde ödenir.
  - Davetin süresi 2 hafta.
- **Hazırlık:** Seçilen ekip hazırlık bitene kadar kampanyada çalışmaz (`pitch_until`). Aktif kampanyadaki biri seçilirse o kampanyaya katkısı durur; arayüz bunu uyarır.
  - Her çalışan günde 0.5 × kişi çarpanı × Strateji/50 S ve aynı biçimde Kreatif/50 K biriktirir.
- **Sunum:** Hazırlık bitince oyunda zaman durur ve sunum penceresi açılır. Bot ve test modunda unutulan sunum bir hafta sonra her turun ilk kartıyla kendiliğinden yapılır.
- **Ödül:**
  - Kazanırsak marka portföye girer (memnuniyet +10) ve hemen ilk brief'i gelir; brief'in ücreti teklif oranıyla çarpılır. İtibar +2 (GDD'de sayı yok).
  - 2. olursak GDD'deki gibi itibar +0.5 alırız ve marka "sıcak" olur: her hafta %3 olasılıkla doğrudan brief gönderir, sonraki ihalesinde ilişki bonusu +%10.

## K-058 · 2026-11-03 · Kabul · Uygulama kararı
**Konu:** Pitch skoru ve kartlar (14.2).
**Karar:**
- **Gizli tercihler** (−1..+1):
  - risk = (risk kişiliği − 50) / 50;
  - fiyat hassasiyeti rastgele;
  - dijital yakınlık = (yıl − 2005) / 12, dijital sektörlerde +0.4;
  - mizah = sektörün "Esprili" ton uyumu / 3.
- **İpuçları:** Varsayılan olarak 2 tercih görünür; hazırlıkta S ≥ 25 birikmişse 3.
- **Kartlar:** 9 kart `data/pitch_cards.json`'da. Kart uyumu = kartın tercih ağırlıkları · müşterinin tercihleri.
  - Kartın çarpanı = 1 + 0.18 × uyum × (0.5 + İletişim/100) + 0.1 × (kartın statındaki hazırlık payı − 0.5).
  - Uyum ≥ 0.25 ise müşteri gülümser, ≤ −0.25 ise kaşlarını çatar.
- **Oyuncu skoru:** 14.2 formülü: (S × 0.4 + K × 0.6) × üç kartın çarpımı × (1 + itibar/200) × (1 + ilişki) × fiyat. Fiyat = teklif^(−0.8 × (1 + 0.5 × fiyat hassasiyeti)); teklif seçenekleri %85 / %100 / %115.
- **Rakip skoru:** güç × 1.0 × hazırlık haftası × rastgele kart (her tur 0.9–1.12) × (1 + itibar/200) × sektör uzmanlığı 1.15 × fiyat.
  - Rakiplerin teklif oranı: fiyatçı %85, start-up %95, butik %105, network %110.
  - Rakip katsayısı 1.5 iken bilgili bot ihalelerin %16'sını kazanıyordu, 1.0 ile %32'sini (2–4 rakiple adil pay).
- **Kazanan:** softmax(skor / en yüksek skor / 0.12).

## K-059 · 2026-11-03 · Kabul · Orgo kararı (M6 planı: ofis ortada, oda inşası büyütülmüş ofisten)
**Konu:** 3D ofis ve ana ekran (12.1, 20, 21.1).
**Karar:**
- **Ana ekran:** Ortada her zaman 3D ofis görünür. Sol menü ekranları ofisin üstünde ✕ ile kapanan pencere olarak açılır; aynı menü düğmesine tekrar basmak pencereyi kapatır. Oyun pencere açık değilken başlar.
- **Oda inşası** (M6-B) büyütülmüş ofisten (seviye 3) itibaren açılacak. GDD plaza katı (seviye 4) diyor; plaza A-014 yüzünden şu an açılmıyor.
- **Hazır yerleşimler:** Her ofis seviyesinin hazır yerleşimi `data/office_layouts.json`'da: çalışma alanı, toplantı, mutfak, dinlenme, boş alan.
  - Masalar çalışma alanında 2 × 2.5 m aralıkla otomatik dizilir. Her seviyede masa sayısı kapasiteyi karşılar (test).
- **Karakterler:** Kapsül karakterler, departmana göre renkli; kurucunun başında sarı bir halka var.
  - Yerleri simülasyondan okunur: izin/eğitim → görünmez; pitch hazırlığı → toplantı odası; enerji eşiğin altında → mutfak; yoksa masası.
  - Baloncuklar yalnızca görsel: masadaki kampanya ekibinden günde ~%45'i fazın harfini çıkarır (S/K/T), yeni hata "!", seviye atlama "★".

## K-060 · 2026-11-03 · Kabul · Uygulama kararı
**Konu:** Yürüme için NavigationAgent3D yerine AStarGrid2D.
**Karar:** GDD 26'daki M6 metni NavigationAgent3D diyor. Yerleşim 0.5 m'lik ızgarada `AStarGrid2D` ile yürünüyor: duvarlar ve mobilyalar engel, kapılar boşluk. Gerekçe:
- sahnesiz test edilebilir (yerleşim saf veri, `OfficeLayout`);
- çalışma anında navmesh pişirmeye gerek yok;
- M6-B'deki ızgaralı oda ve mobilya yerleştirme aynı ızgarayı kullanacak.

## K-061 · 2026-11-03 · Kabul · Uygulama kararı
**Konu:** Oda kalitesi formülü (12.3).
**Karar:** `oda_kalitesi = taban + 30 × Σkonfor / çalışma_alanı + 1.5 × dekor_türü (en fazla 6) − 200 × max(0, kişi/alan − 0.125)`, sonuç 0..100.
- **Taban:** Eski sabit değer (50/60/70/80/90). Mobilyasız ofiste kalite ve üretim değişmez, mevcut denge korunur (test).
- **Konfor:**
  - Masa kalitesi masa başına: basit 0, ergonomik 1, ayarlanabilir 2 (2005+).
  - Mobilya kendi konfor değerini verir; çalışma alanındaysa tam, başka odadaysa yarısını (12.3 "yakınlık etkisi" sadeleştirildi).
- **Kalabalık:** Kişi başı 8 m²'den az çalışma alanı düşürür.
- **Çarpan:** `ofis_çarpanı = 0.85 + 0.40 × kalite/100` (GDD). Oda kalitesi `SimState.room_quality`'de tutulur, düzenden her hafta ve her inşa işleminde yeniden hesaplanır, kaydedilmez.
- **Katsayılar:** İlk denemede konfor katsayısı 40, çeşitlilik 2 idi; tam döşenmiş büyütülmüş ofis kaliteyi 70'ten 93'e çıkarıyordu. Biraz yumuşatıldı (~+17).
- **Ertelendi:** Bitkilerin sulanması (12.3 "sulanmazsa kurur") M7 ya da M9'a kaldı.

## K-062 · 2026-11-03 · Kabul · Uygulama kararı
**Konu:** Oda etkileri, mobilya ve oda çizme kuralları (12.2, 12.3).
**Karar:**
- **Oda etkileri** (`data/room_types.json`; GDD'de yalnızca beyin fırtınası için sayı var):

  | Oda | Etki |
  |---|---|
  | Toplantı odası | müşteri memnuniyeti +2 (raporda "Toplantı odası" kalemi) |
  | Beyin fırtınası odası | Konsept odağı +%10 (GDD) |
  | Mutfak | enerji %25 daha hızlı dolar |
  | Dinlenme odası | tükenmişlik %50 daha hızlı geçer |
  | Ödül lobisi | pitch skoru +%5 |

  - Etkiler yalnızca kapılı (kapalı) odalardan gelir. Ev odasındaki çaycı ve minder köşeleri süs, etkisi yok. Küçük ofisin hazır toplantı odası ve mutfağı etki veriyor; bu küçük bir denge değişikliği.
  - Aynı tipte ikinci oda etkiyi artırmaz.
  - Stüdyolar (fotoğraf, kurgu, film) ve Ar-Ge lab M7'de.
- **Mobilya:** 13 parça `data/furniture.json`'da.
  - Fiyatlar 1990 parası, enflasyonla artar. Kahve makinesi döneme göre değişir: semaver 1990–2004, filtre kahve 2005–2014, espresso 2015+.
  - 0.5 m'lik ızgaraya oturur, 90° döner.
  - Duvar, masa ya da başka bir eşyanın üstüne konmaz; bir masanın, odanın ya da girişin yolunu kapatamaz.
  - Satışta yarı fiyatı geri gelir. Taşınınca mobilyalar ve çizilen odalar yeni binaya gelmez, mobilya bedelinin yarısı iade edilir; masa kalitesi taşınır.
- **Oda çizme** (büyütülmüş ofisten, K-059):
  - Yalnızca hazır "boş alan"a (gri zemin) çizilir; en az 3 × 3 m, 1 m'lik ızgara.
  - Başka çizilmiş oda ya da eşyayla çakışmaz, yolu kesmez.
  - Bedeli m² başına (₺400–900, 1990). Kapı otomatik olarak boş alana bakan ilk kenara açılır. Yıkınca bedel geri gelmez.
- **Yerleşim düzeltmesi:** Masalar kapalı odaların kapı önüne dizilmiyor (bina seviyesi 5'te mutfak kapısı kapanıyordu). Duvara çok yakın düşen bekleme noktaları atılıyor. Testler artık her seviyede bütün masa ve noktaların girişten ulaşılabildiğini doğruluyor.
- **Kayıt:** Ofis düzeni `SimState.build` olarak kaydediliyor. Eski kayıtlar boş düzenle açılır, sürüm değişmedi (planda kayıt sürümü 3 diyordum; varsayılan değer yetti).
- **Denge (200×10):** Botlar mobilya almıyor; yalnızca küçük ofisin oda etkileri değişti. Bilgili bot ort. puan 6.95 → 6.90, iflas %1 / %6.5, büyütülmüş ofis %58 → %66 (Y10), rastgele bot ilk 3 yılda %35 iflas (değişmedi).

## K-063 · 2026-11-03 · Kabul · Orgo kararı (M7 planı: alan başına araç seti; araştırma GDT gibi)
**Konu:** Araçlar, yazılım ve donanım (5.4, 12.4, 12.5).
**Karar:**
- **Alanlar:** Strateji, Metin, Görsel, Prodüksiyon, Ölçümleme. Her odak alanının bir araç alanı var (`tools.focus_area`): araştırma/medya planlama/ölçümleme → Ölçümleme; içgörü/konumlandırma/konsept → Strateji; metin → Metin; görsel → Görsel; prodüksiyon → Prodüksiyon. Üretimde her odak kendi alanının çarpanıyla çarpılır. Pitch hazırlığında S Strateji, K Görsel çarpanıyla çarpılır.
- **Formül:** GDD'deki gibi `0.6 + Σ katkı × güncellik`, en fazla 1.6. Katkı sahip olunan sürümün değeri. Güncellik 1.0 / 0.85 / 0.7 / 0.5 (0, 1, 2, 3+ sürüm geride).
- **Başlangıç araçları:** Her alanın ücretsiz bir başlangıç aracı var (defter, daktilo, çizim masası, fotokopi, anket formu), katkısı 0.4. Böylece başlangıçta her alan ×1.0, M6'ya kadarki denge korunuyor (test). Eski `founder.tool_mult` 1.0 olarak kaldı.
- **Araç listesi:** 18 parodi araç `data/tools.json`'da (GDD 12.5'teki adlarla). Strateji için GDD'de araç yoktu; TabloPro ve SlaytUstası eklendi.
- **Lisans ve abonelik:**
  - Lisans tek seferlik ve ajans başına (koltuk başı değil, sadeleştirme). Sürüm yükseltme lisansın %60'ı.
  - Abonelik dönemi başlayınca (büyük yazılımlarda 2013) lisans donar: güncellenmez, giderek eskir. Aboneliğe geçen araç hep son sürümde kalır, her ay çalışan başına ücret alınır.
  - Abonelik iptal edilirse araç bırakılır.
- **AI araçları** (Hayalci, Yazgan, Video AI): Her biri yenilik (N) çarpanından %4 düşer. 2026'dan sonra ek ×0.95 ("AI'dan bıktık", 5.2). AI Atölyesi araştırması bu bedeli yarıya indirecek (M7-B).
- **Donanım:** 4 bilgisayar kuşağı (PC-386, Elmacık G4, iMak, M-çip Pro). Her kuşak belli bir yıla kadar çıkan sürümleri çalıştırır. Yeni kuşak çalışan başına ücretle alınır. Kuşağın doğrudan hız etkisi yok (sadeleştirme): eski donanım güncellemeyi engelleyerek dolaylı yoldan yavaşlatır.
- **Kanvaz'ın kalite tavanı** (−%15) uygulanmadı; katkısı düşük, ucuz bir araç.
- **Bilgili bot:** Ayda bir, güvenli nakdin %20'siyle araç alır ve günceller, aboneliğe geçer, bilgisayarları yeniler. AI araçlarını almaz; yenilik bedeli oyuncunun kararı.

## K-064 · 2026-11-03 · Kabul · Uygulama kararı (A-014) · GDD 7.9 sayısından sapma
**Konu:** Dönem tabanı büyümesi ve hızlı başlangıç.
**Karar:**
- **Dönem büyümesi** `score.era_growth` 1.085 → 1.075. Gerekçe: araçlar kişi başı üretkenliği en fazla ×1.6 artırıyor, ekip plaza katında 25–30 kişide kalıyor; 30 yılda ×10.6 büyüyen dönem tabanına yetişilemiyordu. 1.075 ile taban 30 yılda ×8.2 büyüyor.
  - 20 koşu × 30 yıl, bilgili bot (1.085 → 1.075): ortalama puan 6.24 → 6.60; Y22'de 5.87 → 6.40; Y30'da 3.15 → 3.50; plaza katı %75 → %90 (Y16).
- **Hızlı başlangıç** (5.1): 2000 ya da 2010'da başlayan oyunda dönem tabanı oyunun başladığı yıldan büyümeye başlar (`Scoring.era_offset`). Yoksa ev odasındaki tek kişilik ajans 2010'da 1990'ın 2 katı beklentiyle karşılaşırdı.
  - Başlangıç nakdi enflasyonla ölçeklenir. Rakipler, kanallar ve bilgisayar kuşağı o yılın durumundadır.
  - Başlangıç yılı kayda girer; eski kayıtlar 1990 sayılır.
- **M7-A denge (200×10):** bilgili bot ort. puan 7.51 (hedef 7.0–8.5 ✓), iflas ilk 3 yıl %2; rastgele %30 ✓; ilk ödül %82 Y4. 50×30: bilgili ort. 6.63, plaza %90 Y16 ✓, ilk ödül Y5 ✓, puan Y22 6.30 → Y30 3.37.
- **Hâlâ açık:** 25. yıldan sonra puan yine düşüyor (bilgili bot Y30 ~3.5). Bina seviyesi 5 (₺80M, itibar 70) 30 yılda açılmıyor. Ar-Ge (M7-B) ve geç oyun (M11) ele alacak.

## K-065 · 2026-11-04 · Kabul · Orgo kararı (M7 planı: araştırma GDT gibi kilit açar)
**Konu:** Ar-Ge (17).
**Karar:**
- **Araştırma puanı (AP):** Kampanya bitince puan × büyüklük (küçük 1, orta 2, büyük 3, mega 5) kadar gelir. Ar-Ge lab odası haftada +3 AP üretir.
- **Araştırma:** AP + para (1990 ₺, enflasyonla artar) + hafta ister. Aynı anda tek araştırma yürür. 12 araştırma `data/research.json`'da; AP, para ve süre sayıları GDD'de yok.
- **Kilitler:**
  - Ton Seçimi (Y2) ve Hedef Kitle Analizi (Y3) yapılana kadar ton ve kitle "otomatik": seçim kapalı, uyum nötr (0). KPI'da otomatik kitle yetişkin payı kadar geniş sayılır.
  - Medya Planlama (Y3) yapılana kadar tek kanal. Eski `mix.multi_from_game_year` kaldırıldı.
  - Dijital Departman (1998) yapılana kadar dijital ve sosyal kategorideki kanallar ve dijital departmandaki pozisyonlar kilitli.
  - CPA teklif modeli Performans Pazarlama (2010) ister.
- **Etkiler:**
  - Pazar Araştırması: Bilgi Defteri'nde ₺3.000 (1990) karşılığı bir sektörün bilinmeyen hedef ya da kitle hücresini açar.
  - Fokus Grup: sihirbazda kombinasyon uyumunu kaba olarak söyler (M ≥ 1.08 "çok beğendi", < 0.92 "ikna olmadı"). GDD "tahmini puan aralığı" diyor; puan emek ve faz dengesine de bağlı olduğundan yalnızca uyumu gösterdik.
  - Seri Kampanya (Y8): aynı müşteri ve aynı hedef cezası kalkar.
  - Sosyal Medya Yönetimi (2008): sosyal kanallarda etkileşim +%15. GDD'deki aylık retainer hizmeti M11'e kaldı.
  - Influencer Analitiği (2015): sahte takipçi oranı PR uzmanı olmadan görünür.
  - Kriz İletişimi (Y10): skandal açıklamasının başarı zarına +20. Olaylardaki ek seçenekler M7-C'de.
  - AI Atölyesi (2023): AI araçlarının yenilik bedeli yarıya iner.
- **Oyunda zaten başka yolla olanlar:** Büyük Kampanya ofis 3 ile açılıyor. Çift Hedef, Mega Kampanya, Kendi Prodüksiyon Evi, Kendi Medya Ajansı ve Global Ağ M11'e kaldı.
- **Yeni odalar:**
  - Ar-Ge lab: kurmak için ekipte Strateji Direktörü (planner, 3. unvan) gerekli.
  - Prodüksiyon stüdyosu: Ar-Ge lab ve bir Prodüktör gerekli; Prodüksiyon odağına +%10.
  - Aynı türden sözlük etkiler (ör. beyin fırtınası + stüdyo odak çarpanları) birleşir.

## K-066 · 2026-11-04 · Kabul · Uygulama kararı
**Konu:** Bilgi Defteri, hızlı başlangıç ve eski kayıtlarda araştırma.
**Karar:**
- **Bilgi Defteri:** Biten her kampanya kullandığı hücreleri deftere yazar: sektör × hedef, sektör × kitle, ton grubu × ton, kanal × hedef, kanal × kitle. Ekran şimdilik sektör × hedef ve sektör × kitle tablolarını gösteriyor. Rapor kaç yeni bilgi öğrenildiğini söylüyor.
- **Hızlı başlangıç:** Mutlak yıla bağlı araştırmalar (Dijital Departman 1998, Sosyal 2008, Performans 2010) başlangıç yılına kadar "dünyanın bildiği" sayılır, tamam başlar. Ajansın kendi gelişimi (ton, kitle, medya planlama…) yine araştırılır.
- **Eski kayıt** (araştırma alanı yok): o güne kadar koşulu tutan bütün araştırmalar tamam sayılır, eski oyun kilitlenmeden devam eder.
- **Denge (60×10):** bilgili bot 7.48 (önce 7.51), rastgele bot 6.30 (önce 6.23), rastgele bot ilk 3 yılda %30 iflas. Rastgele bot araştırma yapmadığı için tonu ve kitleyi yanlış seçemiyor (otomatik = nötr); iki bot arasındaki fark 1.18'e indi (M10 hedefi ≥ 2.5, A-005 notu).
- **Dosya bölme:** `simulation.gd` 400 satırın altına indi; kampanya kurulumu `CampaignStarter`'a taşındı.


## K-067 · 2026-11-04 · Kabul · Uygulama kararı (GDD 16 olay biçimi)
**Konu:** Olay sistemi (M7-C).
**Karar:**
- **Veri:** `data/events/<kategori>.json`; 7 kategori (müşteri, çalışan, prodüksiyon, kriz, fırsat, piyasa, ofis hayatı), toplam 83 olay. Biçim GDD 16'daki gibi: `conditions`, `chance`, `options` (`effects` ya da `check` + `success`/`fail`). Ek alanlar: `category`, `trigger`, `once`, `cooldown_weeks`, seçenekte `requires_research`.
- **Metinler** veriye yazılmaz, anahtardan türetilir: `EV_<ID>_T` (başlık), `EV_<ID>_X` (metin), `EV_<ID>_O<n>` (seçenek). Metinde `{client}`, `{employee}`, `{employee2}`, `{rival}`, `{campaign}` yer tutucuları kullanılır.
- **Tetikler ve sıklık:**
  - `weekly`, `production` (üretimdeki kampanya), `airing` (yayındaki kampanya): her hafta sonu genel bir kapıdan geçilirse (sırayla %10 / %6 / %8) uygun olaylardan biri gelir. `chance` olaylar arasında ağırlıktır.
  - İki olay arasında en az 3 hafta; aynı olay 3 yıl (144 hafta) tekrar gelmez.
  - `fixed`: ay başında, tarihi tutan olay kapısız gelir (dönem krizleri).
- **Karar beklerken oyun durur** (pitch sunumu gibi). Bot ve test modunda cevapsız olay bir hafta sonra ilk seçenekle kapanır; bu yüzden ilk seçenek her zaman "güvenli" seçenektir ve araştırma isteyemez.
- **Stat kontrolü:** Skandaldaki formülün aynısı: zar(0..100) + ajansın o stattaki en iyisi / 2 ≥ zorluk. Pencerede yaklaşık şans gösterilir (GDD'de yok; oyuncu riski görsün diye).
- **Kriz İletişimi:** Kriz olaylarında ek bir seçenek açar (★) ve stat kontrollerine +20 ekler.
- **Bağlam:** Kurucu "çalışan" olaylarına girmez, istifa edemez. Etkiler hedefini anahtar önekinden bulur (`client.`, `employee.`, `campaign.`…). Hedefi olmayan olay (ör. çalışan yokken zam talebi) gelmez.
- **Kampanyaya etkiler:** Üretimdekine teslim süresi, hata, kalite (tüm puanlar ×(1+x)). Yayındakine görülme çarpanı, memnuniyet (rapordaki memnuniyet dökümünde "Olaylar" kalemi) ve ek ödeme.
- **Para** 1990 ₺ cinsinden yazılır, enflasyonla ölçeklenir.

## K-068 · 2026-11-04 · Kabul · Uygulama kararı
**Konu:** Dönem krizleri, bitkiler ve yazılım sertifikası.
**Karar:**
- **Krizler:** 1994 Nisan (bütçe ×0.70, 12 ay), 2001 Şubat (×0.70, 12 ay), 2008 Ekim (×0.75, 12 ay), 2018 Ağustos kur şoku (×0.85, 9 ay). Bütçe çarpanı yeni brief'lerin ücretine ve medya bütçesine uygulanır.
- **Büyük Kapanma (Mart 2020, 9 ay):** bütçe ×0.85. Kategori başına görülme çarpanı: açık hava ×0.4, etkinlik ×0.15, sponsorluk ve gerilla ×0.5, dijital ×1.25, sosyal ×1.3.
- **Diğer piyasa olayları:**
  - Özel TV 1992 (yayın ×1.2, 2 yıl);
  - dot-com 2000 (dijital ×0.8);
  - Dünya Kupası 2002 (sponsorluk ×1.4);
  - sosyal ağ çılgınlığı 2008 (sosyal ×1.2);
  - kişisel veri kanunu 2016 (dijital ve sosyal maliyet ×1.1);
  - seçimler (açık hava maliyeti ×1.3, 2 ay);
  - 2000 paniği, para reformu 2005, yapay zekâ 2023.
  
  Çarpanlar GDD'de yok; kriz yılları ve "bütçeler düşer" (5, 13) GDD'den.
- **Bitkiler** (12.3):
  - Bütün bitkiler birlikte sulanır.
  - 3 hafta sulanmazsa "susadı", 5 haftada kurur. Kuru bitki ne konfor ne dekor çeşitliliği verir.
  - Ofis ekranında "Bitkileri sula" düğmesi var.
  - Ofis asistanı işe alınmışsa bitkileri o sular.
- **Yazılım sertifikası** (11.3): Çalışan başına, araç alanı başına bir kez. 1990 ₺3.000, 2 hafta, enerji −15.
  - Sertifikalı çalışanın o alandaki üretimi ×1.10.
  - Ajansın o alanda başlangıç aracı dışında bir aracı olmalı.
- **Denge (60×10, bilgili bot olaylara beklenen değerle karar verir):**
  - Bilgili bot ortalama 7.46 (önce 7.48). 10 yılda %3.3 iflas (önce %0); kriz yılı tek kişilik ajansı zorluyor.
  - Rastgele bot 6.29, ilk 3 yılda %30 iflas.
  - Plaza katı %63 Y10, ilk ödül %70 Y4.


## K-069 · 2026-11-04 · Kabul · Orgo kararı (M8 planı)
**Konu:** Sanat geçişi (GDD 21).
**Karar:**
- **Sistem + yedek:** Claude modelleri takan sistemi kurar; modelleri Orgo zamanla üretir. Model dosyası yoksa eşya gri kutu olarak çizilir, oyun hiçbir zaman bozulmaz. Bir modeli eklemek için doğru adlı `.glb`'yi doğru klasöre koymak yeterli (`art/pipeline.md`).
- **Modüler karakterler** (21.3): 3 temel gövde + saç + kıyafet + renk shader'ı (M8-B).
- M8 iki parça: **M8-A** model sistemi, sanat dosyaları, billboard ve posterler; **M8-B** karakterler ve animasyon.

## K-070 · 2026-11-04 · Kabul · Uygulama kararı
**Konu:** Model kaydı, sığdırma ve kampanya görselleri (M8-A).
**Karar:**
- **Yollar:** Satın alınan mobilyanın modeli `data/furniture.json` `model` alanında. Sabit eşyalar (masa, sandalye, tezgâh, toplantı masası, kanepe), bilgisayar kuşakları ve sokak eşyaları `data/models.json`'da. Hepsi `assets/models/` altına göre "klasör/ad.glb".
- **Sığdırma:** Model, eşyanın tabanına ve boyuna **orantılı** sığdırılır (en dar sınıra kadar), tabanı yere ve merkezi ortaya taşınır. Böylece santimetre ölçeğinde ya da kaymış bir model de doğru durur; ama ölçüye yakın üretmek oranları korur.
  - Yön kuralı: modelin önü +Z (Blender'da −Y).
- **Dönemsel bilgisayar:** Masadaki bilgisayar ajansın bilgisayar kuşağını gösterir (PC-386 → Elmacık G4 → iMak → M-çip Pro).
- **Kuru bitki:** Kahverengi kutu; modelse kahverengi yarı saydam katman.
- **Sokak:** Girişin önünde kaldırım ve yol; ağaç, lamba, bank; köşede billboard. Kamera artık binanın 6 m dışına kadar kaydırılabiliyor.
- **Kampanya görselleri** (21.4):
  - Görsel üç şablondan biri: marka rengi (marka adından), vurgu rengi, başlık, slogan (12 kalıp) ve marka. Aynı kampanya hep aynı görseli verir.
  - **Billboard:** yayındaki en yeni kampanya, yoksa en son biten; hiç iş yoksa "Bu alan kiralıktır".
  - **Posterler:** dış duvarların iç yüzünde en fazla 4. Önce ödüllü işler (altın çerçeve, ★), sonra en yüksek puanlılar. Kameraya bakan kesik duvarda gizlenir.
- **Araçlar:**
  - `tools/model_check.gd`: her yuvayı raporlar (yok / ✓ / ⚠ boy, taban, ortalama, üçgen; yanlış adlı dosyalar).
  - `tools/model_preview.tscn`: modeli oyundaki gibi sığdırıp 1 m'lik küpün yanında PNG'ye çizer.
  - `--samples`: Godot şekilleriyle kurulmuş deneme modelleri.
- **Ertelendi:**
  - Duvar ve zemin modelleri (şimdilik düz renk).
  - Pencere ve kapı parçaları.
  - Gece ışığı.


## K-071 · 2026-11-04 · Kabul · Uygulama kararı (GDD 21.3 modüler karakter)
**Konu:** Modüler karakterler ve animasyon (M8-B).
**Karar:**
- **Parçalar** (`data/characters.json`):
  - 3 gövde: kadın, erkek ve nötr. Kurucu ve cinsiyeti boş olanlar nötr gövdeyi alır.
  - 10 saç (biri "kel", modelsiz). 90'lara özel mullet, 2010+ için topuz.
  - 12 kıyafet; her birinin giyildiği yıllar var (90'lar vatkalı ceket, 2010'lar oduncu gömleği, 2020+ bol tişört…).
  - Validator her gövdeye her yıl (1990–2035) en az bir saç ve kıyafet düştüğünü denetler.
- **Görünüş çalışanın kimliğinden türetilir:** gövde, saç, kıyafet, ten, saç ve kıyafet rengi. Aynı çalışan hep aynı görünür. Dönem değişince kıyafeti de dönemin kıyafetlerinden birine geçer. Kurucu hardal renk giyer.
- **Renk:** Parçalar açık gri ya da beyaz üretilir. Oyun rengi yarı saydam bir renk katmanıyla verir (her kopyaya ayrı shader yerine, tek bir malzeme katmanı).
- **Bağlama:**
  - Deri taşıyan (skinned) parça gövdenin iskeletine taşınır, onunla bükülür.
  - Sert parça (saç) baş kemiğine (`mixamorig_Head`) bağlanır; kemiğin dinlenme konumu geri alınır ki tam gövdeye göre modellenen parça yerine otursun.
  - Godot kemik adındaki ":"yi kabul etmez; Mixamo'nun `mixamorig:Head` adı içe aktarılırken `mixamorig_Head` olur.
- **Animasyon:**
  - AnimationTree durum makinesi, 10 durum: idle, walk, sit, type, phone, coffee, present, cheer, stress, sleep. Her durumdan her duruma 0.25 sn geçiş. Gövdede olmayan klibin yerine en yakını oynar (type → sit → idle).
  - **Etkinlik seçimi:**
    - Yürürken walk.
    - Masada: kampanya ekibindeyse type; account, new business, PR ve medya departmanlarındaysa günlük %35 phone.
    - Enerjisi 15'in altındaysa sleep, tükenmişliği 60 ve üstündeyse stress.
    - Mutfakta coffee, toplantıda present, dinlenme köşesinde sit.
    - Seviye atlayınca 2.5 sn cheer.
- **Model yokken:** Kapsül yerine renkli gövde + ten rengi baş + saç kepi (kel değilse). Etkinlikler basit kod hareketleriyle oynar (sallanma, öne eğilme, zıplama…).
- **Ertelendi:** Yürüme hızının animasyonla eşlenmesi, yüz ifadeleri, aksesuarlar (gözlük, kulaklık).


## K-072 · 2026-11-04 · Kabul · Orgo kararı + uygulama (M9 planı; M9-A kayıt ve ayarlar)
**Konu:** Cila (GDD 20, 22, 24.5).
**Karar:**
- **M9 planı:**
  - Ses sistemi kodla üretilmiş basit yer tutucu seslerle başlar; Orgo'nun dosyaları onların yerine geçer (M9-B).
  - Tutorial, ilk 3 kampanya boyunca ipucu balonları olarak yapılır; atlanabilir ve ayarlardan yeniden açılabilir (M9-C).
- **Slotlar:** 3 elle kayıt + 1 otomatik kayıt.
  - Her slotun yanında küçük bir `.meta` dosyası var; yükleme ekranı ajans adını, tarihi, nakdi, çalışan sayısını ve kayıt zamanını dosyayı açmadan okur.
  - Kayıt önce geçici dosyaya yazılır, sonra eskisinin yerine konur.
  - M2'nin tek kaydı (`save_slot_1.sav`) olduğu gibi 1. slot.
- **Sürüm 3:** Kayda özet (`meta`) eklendi. `migrate_v2_to_v3` eski kayda özeti ekler. Bozuk dosya oyunu çökertmez: yükleme ekranı "okunamadı" gösterir, slotun yükle düğmesi kapanır.
- **Ajans adı:** Yeni oyunda verilir (boşsa "Ajansım"), kayıtta tutulur.
- **"Devam et"** en son kaydedilen slotu (otomatik dahil) açar.
- **Otomatik kayıt:**
  - Her ay başında yapılır, ayarlardan kapatılabilir.
  - Elle kayıt slotunu ve "kaydedilmedi" bilgisini değiştirmez. Otomatik kayıttan yüklenen oyun, elle kayıtta slot sordurur.
  - Yalnızca oyun saati çalışırken yapılır, böylece testler gerçek kaydın üstüne yazmaz.
- **Çıkış:** Son kayıttan beri oynanmışsa "Kaydet ve çık / Kaydetmeden çık / Vazgeç" sorulur (ana menüye dönerken ve pencere kapatılırken).
- **Ayarlar** (`user://settings.cfg`):
  - ses: genel, müzik, efekt ve ortam (ses kanalları M9-B'de);
  - dil (oyun içinde değişince ekran yeniden kurulur);
  - arayüz boyutu (%90–130, bütün arayüzü büyütür);
  - tam ekran ve pencere boyutu;
  - otomatik kayıt, ipuçları, "ipuçlarını baştan göster", günlük klasörü.
- **Kısayollar:** F5 hızlı kaydeder (slot yoksa sorar). Esc en üstteki kapatılabilir pencereyi, yoksa yan pencereyi kapatır. Olay ve pitch gibi karar pencereleri Esc ile kapanmaz.
- **Günlük:** Godot'nun dosya günlüğü açık: `user://logs/godot.log`, son 5 dosya.


## K-073 · 2026-11-04 · Kabul · Uygulama kararı (GDD 22 ses, 20 juice)
**Konu:** Ses, müzik ve arayüz geri bildirimi (M9-B).
**Karar:**
- **Kanallar:** Master'a bağlı Music, SFX ve Ambient kanalları oyun açılırken kodla kurulur. Ayarlardaki seviyeler bunlara uygulanır.
- **Efektler** (`data/sounds.json`):
  - Her efektin adı ve bir yer tutucu tarifi var (dalga, frekans, süre, ses, zarf); oyun bundan 16 bit mono WAV üretir.
  - `assets/audio/sfx/<ad>.(ogg|wav|mp3)` varsa dosya kullanılır.
  - Dalgalar: sine, square, triangle, noise; alkış için crackle, klavye için typing.
- **Dönemsel sesler:**
  - Bildirim: 1990 çağrı cihazı, 1998 SMS, 2008 "ding", 2020 yumuşak.
  - Yeni brief: 1990 faks, 2000 e-posta.
- **Ne zaman çalar:**
  - Her düğme tık sesi çıkarır.
  - Bildirimler türüne (iyi, bilgi, kötü) ya da anahtarına göre çalar. Yeni brief, kayıt, araştırma bitti ve seviye atlama için özel sesler var.
  - Kampanya raporunda 8 ve üzeri puana "cheer", altına "report" çalar.
  - Ödül töreninde alkış, olay penceresinde "event" çalar.
- **Müzik:** Dönemin klasöründeki parçalar karışık sırayla çalar. Parça bitince 4 sn ara, sonra yeni parça 2.5 sn'lik geçişle başlar. Dönem değişince müzik yeni döneme geçer. Klasör boşsa kökteki parçalar, o da boşsa sessizlik.
- **Ofis ortamı:** Klavye uğultusu döngüsü; seviyesi çalışan sayısı / 20 (en fazla 1). Oyun durunca %30'a iner, oyun yokken susar.
- **Juice:**
  - Nakit değişimi 1990 ₺1.000'i (enflasyonla) geçerse üst çubukta "+₺…/−₺…" uçar; artışta ka-ching.
  - Bildirimler belirerek ve kayarak gelir.
  - Raporda puan zaten sayarak yükseliyordu; 8 ve üzerinde konfeti eklendi.
  - Düğmeler üzerine gelince %4 büyür.
- **Araç:** `tools/export_sounds.gd` yer tutucu sesleri dinlemek için `.wav` olarak dışa aktarır.
- **Ertelendi:** "Ofis radyosu" objesiyle müzik değiştirme (GDD 22), sesin ofisteki konumdan gelmesi (3D ses).


## K-074 · 2026-11-04 · Kabul · Uygulama kararı (M9-C: tutorial, İngilizce, performans)
**Konu:** İpucu balonları, çeviri bütünlüğü, performans ölçümü.
**Karar:**
- **İpuçları** (`data/tutorial.json`, 11 balon):
  - Hoş geldin, ilk brief, sihirbaz, faz kaydırıcıları, teslim, rapor, işe alım, kayıt, Ar-Ge, ofis, olay.
  - Doğru anda çıkarlar (oyun başı, yeni brief, faz başı, teslim, bir pencere açılınca ya da durum koşulu tutunca). İlgili düğmeyi hardal çerçeveyle gösterirler.
  - Oyunu durdurmazlar. Aynı anda tek balon görünür, diğerleri sıraya girer. Görülen balon bir daha çıkmaz.
  - "İpuçlarını kapat" hepsini kapatır; Ayarlar'dan yeniden açılır ya da baştan gösterilir.
  - Erken ipuçları ilk 3 kampanyayla sınırlı; Ar-Ge, ofis ve olay ipuçları her zaman geçerli.
- **Üst çubuk:** Kaydet, Yükle, Ayarlar ve Ana Menü tek bir "Menü ▾" düğmesinde. İngilizce metinlerle çubuk taşıyor, bildirim sütununu ekran dışına itiyordu.
- **Yüzde biçimi** dile göre: Türkçe "%55", İngilizce "55%" (`UiUtil.percent`). Koda sabitlenmiş Türkçe biçimler bununla değişti.
- **Çeviri denetimi** (test):
  - Her satırda iki dil dolu.
  - Biçim işaretleri (`%s`, `%d`…) iki dilde aynı sayıda.
  - Koddaki her `tr("ANAHTAR")` CSV'de var.
  - Aynı kalan satırlar özel ad ya da sektör terimi (Billboard, Copywriter, parodi marka adları).
- **Ekran turu** `--lang=en` ile İngilizce çalışıyor (taşan metin kontrolü).
- **Performans** (`tools/perf_check.tscn`, en büyük ofis, 4x hız, bu makine RTX 3060 Ti):

  | Durum | Ortalama | %95 | %99 | En kötü |
  |---|---|---|---|---|
  | 60 çalışan, gri kutu | 545 FPS (1.83 ms) | 2.08 ms | 2.78 ms | 5.5 ms |
  | 60 çalışan, deneme modelleri | 511 FPS | 2.38 ms | 3.03 ms | 79 ms (tek seferlik) |
  | 120 çalışan, deneme modelleri | 285 FPS | 4.17 ms | 5.10 ms | 9.3 ms |

  - Hedef (60 çalışanla 60 FPS) rahat tutuyor; optimizasyon gerekmedi.
  - Tek seferlik büyük kareler, malzemelerin ilk çizimdeki derlenmesi ya da ilk otomatik kaydın diske yazılmasıyla ilişkili görünüyor. Otomatik kayıt yalnızca ~2 ms sürüyor.
  - Çizim çağrısı 850–1500: her eşya ayrı kutu ya da model.
- **M10'a not:** Zayıf bir makinede (entegre grafik) tekrar ölçülecek. Gerekirse aynı eşyalar MultiMesh ile toplanır, uzaktaki karakterler sadeleşir.


## K-075 · 2026-11-04 · Kabul · Orgo kararı + uygulama (M10 planı; banka kredisi)
**Konu:** M10 planı ve banka kredisi (GDD 13.5).
**Karar:**
- **M10 planı:**
  - Basit banka kredisi eklenir.
  - Demo 1998 sonunda özet ve istek listesi ekranıyla biter (M10-B).
  - Denge değişiklikleri önce öneri olarak sunulur, Orgo onaylayınca uygulanır.
- **Kredi** (`loans`):
  - Üst sınır = ofis tabanı (1990 ₺ 20 bin / 60 bin / 200 bin / 600 bin / 1.5 milyon) × enflasyon × (0.5 + itibar/100).
  - Yıllık %24 faiz, eşit aylık taksit (anüite). Vade 6, 12 ya da 24 ay.
  - Aynı anda tek kredi; erken kapatma bedeli %2.
  - Faiz gider sayılır (vergiden düşer), anapara sayılmaz.
  - Nakit eksiye düştüğü ilk hafta, kredi yoksa "kredi çekebilirsin" bildirimi gelir.
  - Teminat (GDD 13.5) yok, sadeleştirme.
- **Bilgili bot** kırmızıya düşünce sınırın yarısı kadar, 12 aylık kredi çeker. 40 koşuluk karşılaştırmada iflas ve puan farkı yok (%5, 7.45 ve 7.46).

## K-076 · 2026-11-04 · Kabul · Uygulama kararı (GDD 27 denge altyapısı)
**Konu:** Dört bot, denge raporu ve öneri kolları.
**Karar:**
- **Botlar:**
  - Tekrarcı: bilgili gibi oynar, ilk bulduğu kitle, ton ve kanalı hep tekrarlar.
  - Açgözlü: nakde bakmadan işe alır ve taşınır, her işi alır, nakit azalınca en büyük krediyi çeker.
- `balance_sim` `--bots`, `--json` ve `--set=data:…` (ofis, ödül gibi diğer veriler) alıyor. `balance_report` JSON'ları birleştirip `docs/balance-report.md` yazıyor, GDD 27.2 hedefleriyle ✓/✗ karşılaştırıyor.
- **Etkisiz başlayan iki yeni ayar** (değerleri Orgo onaylarsa M10-B'de):
  - `novelty.same_channel_streak` (1.0): aynı ana kanal son iki kampanyada kullanıldıysa N çarpanı. GDD 7.8'e ek bir kural.
  - `awards.min_reputation` (0): ödüle başvurmak için en az itibar.
- **Değişiklik öncesi sonuç** (1000 koşu × 10 yıl, 200 koşu × 30 yıl):
  - Hedefi tutanlar: rastgele bot ilk 3 yılda %25.6 iflas, küçük ofis Y3, plaza katı Y16, bilgili bot ortalama 7.48, uyum çarpanı ortalaması 0.956 (%22.7'si 0.85'in altında).
  - Tutmayanlar: tekrarcı farkı 0.42, rastgele farkı 1.20, ilk ödül Y4, yıl süresi 2.4 dk (K-034 ile bilinçli).
  - Açgözlü bot ilk 3 yılda %44, 10 yılda %73 iflas.
  - 30 yılda puan 21. yıldan sonra düşüyor (Y30 3.38).
- Öneriler ve deneme sonuçları: `docs/balance-report.md` → "Öneriler".


## K-077 · 2026-11-05 · Kabul · Orgo kararı + uygulama (görsel yenileme planı; G1 ışık ve atmosfer)
**Konu:** Leafy Corner referanslı görsel yenileme (`docs/art-direction.md`).
**Karar:**
- **Sıra:** G1 ışık ve atmosfer → G2 UI kiti → G3 Blender ile basit objeler. M10 denge önerileri (Ö1–Ö5) bu sırada bekliyor.
- **Görünüş ayarları veri dosyasında:** `data/look.json` (ortam, güneş, dolgu ışığı, kamera, vinyet, duvarlar, zeminler, oda duvar renkleri, çimen). Kod `src/world/world_look.gd`.
- **Işık:**
  - ACES ton eşleme (pozlama 0.92), SSAO (yoğunluk 3.2), SSIL, glow (soft light).
  - Sıcak güneş (enerji 1.7, −44°) ve gölgesiz soğuk dolgu ışığı.
  - Gölge atlası 8192, yumuşak filtre en yüksek kalite. Basamaklı gölge kenarları bununla gitti.
- **Kamera:** −50° bakış, 30° görüş açısı. Uzak alan derinliği kamera mesafesine göre güncellenir (tilt-shift). 3D görüntünün üstünde hafif vinyet.
- **Duvarlar:**
  - Kesik duvar 0.65 m (önce 0.35 m).
  - Her duvar parçasının üstünde yuvarlak uçlu ahşap pervaz var; kesilince duvarla birlikte iner.
  - Bina köşeleri 0.5 m yarıçaplı, 6 parçalı çeyrek yaylarla döner.
  - Dış duvarın iç rengi yanındaki odanın türünden gelir (çalışma alanı adaçayı, lounge terrakota, toplantı krem…).
- **Zeminler:** Kodla üretilen desen dokuları, dünya koordinatına göre: tahta (parke), karo, halı, beton. Çimen dikişsiz gürültü dokusu (FastNoiseLite).
- **Araç:** `tools/screenshot.tscn`. Sabit tohumlu örnek ajans (2005, ofis 2, 7 çalışan); 3 dünya açısı ve 2 arayüz görüntüsü `docs/screenshots/` altına. Depoda yalnızca "önce" (00) ve son (01_g1) görüntüleri tutulur.
- **Referansla kalan farklar (sonraki adımlar):**
  - Eşyalar hâlâ renkli kutu (G3 ve modeller).
  - Çevrede bina cephesi, çit, çiçek yok.
  - Duvar kâğıdı deseni yok.
  - Ana ekranda 3D, iki yan panelin arasına sıkışık; referanstaki gibi tam ekran ofis ve üstünde yüzen arayüz G2'de.

## K-078 · 2026-11-05 · Kabul · Orgo kararı + uygulama (G2 UI kiti)
**Konu:** Arayüzün şekil dili, fontlar, ikonlar ve ana ekran yerleşimi (`docs/art-direction.md` 8–10).
**Karar:**
- **Tema kodla üretilir:** `src/ui/theme/ui_theme.gd` (`UiTheme`) renkleri ve stilleri tanımlar. `tools/build_theme.gd` bunu proje teması `src/ui/theme/main_theme.tres` olarak kaydeder. Renk ya da ölçü değişince bu araç yeniden çalıştırılır; `.tres` elle düzenlenmez.
- **Palet:** adaçayı-krem paneller (#CDE8C7 / #E4F3DF), koyu yeşil çerçeve (#3F6B52), hap düğmeler: kabul yeşil, bekle gri, reddet kırmızı. Para rozeti altın, itibar rozeti yeşil.
- **Şekil:** büyük yarıçaplı (22), kalın çerçeveli, gölgeli paneller. İç içe kalın çerçeve olmasın diye liste kartları çerçevesiz açık zemin (`CardLight`); çerçeveli panel yalnız dış pencerede (`UiUtil.panel()`).
- **Fontlar:** başlıklar Fredoka, gövde Nunito (ikisi de OFL, `assets/fonts/`). Değişken fontlar `FontVariation` ile kalınlaştırılır.
- **İkonlar:** Tabler Icons (MIT), `assets/icons/ui/*.svg`. Çalışırken `Image.load_svg_from_string` ile istenen boyutta çizilir ve önbelleğe alınır; bu yüzden **Windows dışa aktarımında `*.svg` dosyaları "dahil edilecek dosyalar" filtresine eklenmeli** (M10-C).
- **Ana ekran:** 3D ofis tam ekran. Sol: dikey ikon çubuğu (kırmızı noktalı sayaçlar). Sol alt: kaydet, yükle, ayarlar, ana menü. Sağ üst: para ve itibar rozetleri, altında solan bildirim kartları (en fazla 4, 7 sn). Sağ alt: tarih hapı ve hız grubu. Ekranlar sol tarafta yüzen pencerede açılır, sağ üst köşesinde kırmızı kapatma düğmesi var. İnşa çubuğu alt HUD'un üstünde, tam genişlikte.
- **Animasyon:** pencereler 0.25 sn'de ölçek 0.86→1 ve saydamlıkla açılır (`UiUtil.pop_in`); para ve itibar eski değerden yenisine sayar, daire bir kez nabız atar (`CountBadge`); para değişimi rozetin solunda beyaz yazı + renkli konturla yukarı süzülür.
- **Vitrin:** `tools/ui_kit_demo.tscn` bütün bileşenleri tek ekranda gösterir.

## K-079 · 2026-11-05 · Kabul · Orgo kararı + uygulama (G3 Blender betikleri)
**Konu:** Basit eşyaları Blender Python betikleriyle üretmek (`docs/art-direction.md` 7).
**Karar:**
- **Araç:** Orgo'nun Steam'deki Blender 5.2.3 kurulumu (`C:/Program Files (x86)/Steam/steamapps/common/Blender`). Betikler `tools/blender/`; yalnızca `bpy` ve `bmesh` kullanır, Blender 4.x'te de çalışır.
- **Tek malzeme, palet atlası:** `assets/textures/palette.png` (256×256, 16×16 kare). Her parçanın UV'si kendi renk karesinin ortasına eşlenir; doku "en yakın piksel" okunur. Renk sırası sabittir (yeni renk sona).
- **Şekil:** her kutu ve silindirin keskin kenarları 1–2.5 cm, 1–3 segmentli bevel ile yuvarlanır; yaprak kümeleri düzensiz ikosferler. Yumuşak gölgelendirme, 50°'den keskin kenarlar korunur.
- **Üretilen modeller:**
  - `props/desk`: sağda çekmeceli dolap, çekmeceler oturana bakar.
  - `furniture/bookshelf`: tohumlu rastgele kitaplar, saksı ve vazo.
  - `furniture/plant_small` ve `plant_big`, ayrıca `decor/plant_medium`.
  - `decor/hex_shelf`: altıgen petek raf.
  - `decor/wall_panel`: çıtalı akustik panel.
- **Duvar süsleri (yeni, `data/models.json` `decor` ve `wall_decor`):**
  - En uzun dış duvarlarda (≥ 4 m), posterin bulunduğu duvar ortasından uzunluğun %30'u kadar yana, sırayla altıgen raf ve panel asılır (en fazla 4).
  - Önünde 1 m'den uzun bir eşya varsa o duvar atlanır.
  - Kameraya bakan kesik duvarda posterler gibi gizlenir.
- **Orta boy saksı** (`decor/plant_medium`) şimdilik oyunda kullanılmıyor. Satın alınabilir yeni bir mobilya olması fiyat ve konfor dengesi gerektirdiği için Orgo'nun kararını bekliyor.
- **Model denetimi düzeltmesi:** `tools/model_check.gd`, gerçek bir model bulunca `ModelLibrary`'nin autoload bağımlılığı yüzünden betik hatası verip yine de "sorunsuz" yazıyordu. Ölçüm fonksiyonları bağımlılıksız `MeshBounds` sınıfına taşındı.
- **Ön yüz kuralı:** Blender'da −Y, Godot'da +Z. Duvar süslerinin arkası +Y (duvara).

## K-080 · 2026-11-05 · Kabul · Orgo kararı ("Daha çok model") + uygulama
**Konu:** Karakterler dışındaki bütün model yuvalarını Blender betikleriyle doldurmak.
**Karar:**
- **22 yeni model; karakterler dışındaki 29 yuvanın hepsi dolu:**
  - Sabit eşyalar (`tools/blender/models_props.py`): sandalye, mutfak tezgâhı, toplantı masası, kanepe.
  - Dönemsel bilgisayarlar (aynı dosya): pc386, g4, imak, mchip.
  - Satın alınan mobilya (`tools/blender/models_furniture.py`): semaver, filtre kahve, espresso, su sebili, beyaz tahta, ilham panosu, pikap, ödül dolabı, neon tabela, ofis kedisi.
  - Sokak (aynı dosya): ağaç, lamba, bank, billboard.
- **Palet:** 12 renk sona eklendi (neon pembe, çelik, bej PC, camgöbeği, kırık beyaz, ekran, ekran ışığı, kedi turuncusu, mantar, su mavisi, kırmızı, lamba yeşili). Eski renklerin yeri değişmedi.
- **Tezgâh boyu 0.95 → 1.2 m** (`data/models.json`): Model, tezgâh üstündeki musluk ve kettle ile 1.2 m. Boy 0.95 kalsaydı oyun modeli orantılı küçültürdü. Bu boy yalnızca görünüş için; simülasyonu etkilemez.
- **Billboard:** Panel 3.6 × 2.0 m, alt kenarı 1.4 m (`street_layout`). Panel yüzü, oyunun kampanya görselini koyduğu düzlemin (merkezden 5 cm önde) gerisinde kalır.
- **Yazı ve logo yok** (style_bible 5): Beyaz tahtadaki karalamalar ve neon tabela yalnızca şekil.
- **Ödül dolabı öne açık vitrin.** Tek malzeme saydamlık desteklemiyor; cam yok.
- **Performans:** 60 çalışanlı ofiste kare ortalaması 1.76 ms (567 FPS), hedef 16.7 ms.
- **Test:** Karakterler dışındaki her yuvada model bulunmalı ve denetimden geçmeli (`test_models`).

## K-081 · 2026-11-05 · Kabul · Orgo kararı ("Onayla, C1'le başla") + uygulama
**Konu:** Karakterleri Mixamo/AI yerine Blender betikleriyle üretmek; ilk adım (C1) iskelet, 3 gövde ve temel hareketler.
**Karar:**
- **Kendi iskeletimiz** (`tools/blender/characters.py`): 17 kemik (`hips`, `spine`, `chest`, `neck`, `head`, kollar `upper_arm_l/forearm_l/hand_l`, bacaklar `thigh_l/shin_l/foot_l`, sağ taraf `_r`). `data/characters.json` `head_bone` `mixamorig_Head` → `head`.
- **Üç gövde aynı iskeleti ve aynı kol/bacak ölçülerini kullanır;** yalnızca omuz, bel, kalça ve göğüs derinliği değişir. Her saç ve kıyafet üç gövdeye de oturur, tek animasyon seti hepsinde çalışır.
- **Bağlama:** Gövde (kasıktan boyna) tek parça halkalarla örülür ve kalça → bel → göğüs kemiklerine yüksekliğe göre yumuşak dağılır. Kol ve bacak parçaları tek kemiğe sert bağlıdır; dirsek, diz ve omuzdaki toplar bükülmede boşluğu kapatır.
- **Renk:** Modelde `skin`, `outfit`, `hair` adlı beyaz malzemeler var; `CharacterRig._paint` bunların rengini çalışana göre değiştirir. Aynı renk ve malzeme bir kez üretilip paylaşılır. Eski yarı saydam katman yalnızca adlı malzemesi olmayan modellerde (ör. deneme modelleri) kalır; katman ışığı düzleştirdiği için gerçek modelde soluk görünürdü.
- **Gövdede temel giyim:** tişört (kıyafet rengi), kot pantolon ve ayakkabı (palete `denim` eklendi). C3'teki kıyafetler bunun üstüne giyilecek.
- **Hareketler (C1):** `idle` (2 sn), `walk` (0.67 sn; 1.6 m/sn yürüyüşe göre iki adım), `sit` (kalça 0.56 m'ye iner). Her klip bütün kemikleri anahtarlar ki klipler birbirine sızmasın. Kalan 8 hareket C2'de; o zamana kadar `CharacterRig.clip_for` en yakınını oynatır (`type` → `sit` gibi).
- **Saç:** C1'de yalnızca `hair_short`; diğer saçların modeli olmadığı için o çalışanlar şimdilik kel görünür (C3).
- **Kurucunun tacı** yalnızca kapsülde kaldı; modelde kurucuyu hardal kıyafet rengi ayırt eder.
- **Hata düzeltmesi (M8'den):** `CharacterLook` saç, kıyafet ve renkleri `hash / 7`, `/13`, `/17`, `/19` ile seçiyordu. Ardışık kimlikler (em_0001, em_0002…) ardışık özet verdiği için herkes aynı rengi ve teni alıyordu. Artık her seçim için sayı karıştırılıyor (`_mix`). Kayıtlı oyunlardaki çalışanların görünüşü bir kez değişir; oyuna etkisi yok.
- **Performans:** 60 çalışanla kare ortalaması 1.94 ms (516 FPS). Karakter başına ~2.500 üçgen (sınır 15.000).
- **Test:** Gerçek gövde modeli çalışanın ten ve kıyafet rengini alıyor; ardışık kimlikler farklı görünüyor (`test_characters`). Kapsül testi artık var olmayan bir gövde yolu kullanıyor.

## K-082 · 2026-11-05 · Kabul · Orgo kararı ("Uygun, C2'ye geç") + uygulama
**Konu:** Kalan karakter hareketleri (C2).
**Karar:**
- **7 yeni klip** (`tools/blender/characters_anim.py`; mesh betiği `characters.py` 400 satırı geçmesin diye ayrıldı):
  - `type` (0.5 sn): öne eğik, eller klavyede sırayla iner kalkar.
  - `phone` (3 sn): sağ el kulakta, sol el konuşurken sallanır.
  - `coffee` (4 sn, ayakta): kupa göğüs hizasında, ara ara yudum.
  - `present` (3 sn, oturarak): eller açık anlatır, baş toplantıdakilere döner.
  - `cheer` / `cheer_stand` (2.5 sn, döngüsüz): kollar havada yumruk sallar.
  - `stress` (1.5 sn): eller başın iki yanında, baş sallanır.
  - `sleep` (4 sn): baş göğse düşer, yavaş nefes.
- **Oturan / ayakta:** Ofiste sunum toplantı masasında oturarak yapılıyor (`OfficeWorld._go`: yalnız mutfakta ayakta). Bu yüzden `present` oturarak, `coffee` ayakta.
- **Yeni klip `cheer_stand`:** Sevinç her yerde tetiklenebiliyor (seviye atlama). Oturan sevinci ayaktaki karaktere oynatılırsa çömelmiş görünürdü. `OfficeCharacter` oturuyorsa `cheer`, ayaktaysa `cheer_stand` ister. Klip yoksa `CharacterRig.clip_for` `cheer`'e düşer. `data/characters.json` `animations` listesine eklendi.
- **Eldeki eşyalar:** Telefon ve kupa, sağ ele bağlı `prop_phone` ve `prop_cup` kemiklerine bağlı gövde parçaları. Kendi klibi dışındaki her klipte kemik ölçeği 0.001 olduğu için görünmezler. Ayrı model ya da kod gerekmedi.
- **Eli hedefe götürmek:** Eller elle açı yazılarak değil, iki kemikli bir uzanma hesabıyla (`_reach`) klavyeye, kulağa, ağza ya da başa götürülür. Gövde eğilse de el hedefte kalır.
- **Oturuş düzeltmesi:** Kalça 0.11 m öne alındı (`SIT_HIPS` y +0.03 → −0.08). Sandalye oturma noktasından 0.1 m masaya yakın durduğu için karakter minderin arka kenarındaydı; şimdi ortada, elleri masaya yetişiyor.
- **Araç:** `tools/pose_sheet.tscn` her klibi masa ve sandalyeyle önden ve yandan çeker; iki özet sayfa yazar.
- **Performans:** 60 çalışanla kare ortalaması 2.33 ms (429 FPS). Karakter ~2.770 üçgen.
- **Test:** Gerçek gövdede `animations` listesindeki her hareketin kendi klibi var (`test_characters`).

## K-083 · 2026-11-05 · Kabul · Orgo kararı ("Evet, C3'e geç") + uygulama
**Konu:** Saçlar ve dönemsel kıyafetler (C3).
**Karar:**
- **9 saç** (`tools/blender/characters_wear.py`): short, buzz, side_part, bob, long, bun, curly, mullet, man_bun. Başa oturan sert parçalar; hepsi `hair` malzemesinde, rengini oyun verir. Topuz lastiği paletten sabit (terrakota).
- **12 kıyafet, tişörtün üstüne giyilen kabuk:** Kabuk gövdenin aynı halkalarından biraz şişirilerek örülür ve gövdeyle aynı ağırlıklarla bükülür; tişörtü tamamen örter.
  - Kumaş `outfit` malzemesinde, çalışanın kıyafet rengini alır.
  - Ayrıntılar paletten sabit: iç gömlek şeridi, yaka, düğme, kravat, cep.
  - Yeleklerin (sweater_vest, tech_vest) altındaki gömlek de sabit renkte, beyaz ya da açık mavi. Kumaş rengi yalnızca yeleğe gelir; böylece katmanlar ayırt edilir.
- **Her gövdeye ayrı kabuk, tek dosyada:** Nesne adları `outfit_<ad>_<gövde>`. `CharacterRig._for_body` adında başka bir gövdenin eki olan parçaları atlar. Ek olmayan parçalar herkese giydirilir; bu, elle yapılmış modellerle de uyumlu. Hangi gövdelere kabuk yapılacağı `data/characters.json` `outfits[].bodies` alanından okunur. Tek kabukla dar gövdeli kadın modeli bol görünürdü.
- **Elbise:** Etek bel hizasından dize iner; alt kısmı uyluk kemiklerine geçer, oturunca bacaklarla birlikte öne katlanır. Kotu örtmek için bacaklara ten renkli (`skin`) kılıf giydirildi.
- **Takım elbise:** Ceketle aynı renkte pantolon kılıfı kotu örter.
- **Ekose (hipster_flannel):** Boyanan kumaşa desen çizilemediği için koyu yatay şeritler ve kol bantlarıyla ima edilir.
- **Araç:** `tools/wardrobe.tscn` her kıyafeti farklı saç ve gövdeyle giydirip tek karede çeker (`--act=type` gibi).
- **Performans:** 60 çalışanla kare ortalaması 2.96 ms (338 FPS). Çizim çağrısı 470'ten 622'ye çıktı; giyinik karakter başına ~3.000–4.500 üçgen (sınır 15.000).
- **Test:** Bütün model yuvaları (karakterler dahil, 53) depoda ve denetimden geçiyor. Kıyafet dosyasından yalnızca çalışanın gövdesinin kabuğu giydiriliyor, kabuk gövdeyle bükülüyor ve saç başa bağlı.

---

## M5 denge sonucu (M5-A + M5-B)

| Bot | İflas ilk 3 yıl | İflas 10 yıl | Ort. puan (10 yıl) | Büyütülmüş ofis | İlk ödül | Pitch/koşu, kazanma |
|---|---|---|---|---|---|---|
| Rastgele (200×10) | %35.0 ✓ | %65.5 | 5.74 | %1 | %2 | 0.7, %43 |
| Bilgili (200×10) | %1.0 | %6.0 | 6.95 (hedef 7.0–8.5, sınırda) | %58, Y9 | %70, Y4 | 3.9, %52 |
| Bilgili (50×30) | %0 | %6 (30 yıl) | 5.05 (30 yıl) | %96, Y10 | %96, Y5 ✓ | 15.0, %30 |

İtibar (bilgili, 30 yıl): Y5 19.9 → Y10 24.4 → Y13 23.3 → Y16 15.6 → Y20 5.5 → Y25 0.3. Ödüller ve pitch ilk 13 yılda itibarı taşıyor. 15. yıldan sonra kişi başı üretkenlik dönem tabanına yetişemiyor; puanlar düşüyor, kötü puanlar ve müşteri kayıpları itibarı eritiyor. Plaza katı (itibar 40) bu yüzden açılmıyor. Kök neden M5 değil, A-014.

---

## M5-A denge sonucu (200 koşu × 10 yıl)

| Bot | İflas ilk 3 yıl | İflas 10 yıl | Ort. puan | Küçük ofis | İlk ödül (bronz+) | Ödül/koşu | İtibar Y5 / Y10 |
|---|---|---|---|---|---|---|---|
| Rastgele | %35.5 ✓ | %73.5 | 5.89 | %72, Y5 | %2 | 0.0 | 3.3 / 1.5 |
| Bilgili | %1.0 | %5.0 | 7.11 ✓ | %99, Y3 ✓ | %67, Y4 (hedef Y5–Y8) | 1.2 | 20.0 / 22.9 |

Bilgili botun itibarı 30 yıllık koşuda 13. yılda ~28'e çıkıyor, sonra düşen puanlarla geriliyor. Plaza katı (40) hâlâ açılmıyor. M5-B'de pitch kazanmak itibar ekleyecek; sonra yeniden ölçülecek (A-014).

---

## Denge adımı sonucu (K-047..K-050)

| Bot | İflas ilk 3 yıl | İflas 10 yıl | Ort. puan (10 yıl) | Küçük ofis | Büyütülmüş ofis |
|---|---|---|---|---|---|
| Rastgele (200×10) | %22.0 ✓ | %48.0 | 5.92 | %82, Y4 | %4 |
| Bilgili (200×10) | %2.0 | %6.0 | **7.11 ✓** | %99, **Y3 ✓** | %38 (10 yılda) |
| Bilgili (50×30) | %2.0 | %6 (30 yıl) | 5.25 (30 yıl) | Y3 | %94, Y11 |

Bilgili bot, 30 yıllık koşu: puan Y4 7.7 → Y13 6.6 → Y22 3.95 → Y28 2.4 (önce: Y13 4.2, Y22 1.7, Y28 1.0). Ekip Y13'te 11, sonra 12'de kalıyor. Çöküş ertelendi ama bitmedi: plaza katı (seviye 4) hiç açılmıyor, çünkü itibar en fazla ~15'e çıkıyor. İtibarı 40'a taşıyacak ödül, pitch ve basın M5'te gelecek. İtibar engeli kaldırılarak yapılan denemede bile plaza katı Y25'te açılıyor, %55 iflas oluyor (kira yükü). Bkz. A-014.

---

## M4-B denge sonucu (200 koşu × 10 yıl)

| Bot | İflas ilk 3 yıl | İflas 10 yıl | Ort. puan | Kampanya/koşu | Küçük ofis |
|---|---|---|---|---|---|
| Rastgele | %38.0 ✓ | %70.0 | 5.51 | 21.8 | %60 koşu, medyan Y4 |
| Bilgili | %1.5 | %7.0 | 6.46 | 55.3 | %99 koşu, medyan Y4 |

**30 yıllık koşu (50 koşu):** Y20'den sonra iki botun ortalama puanı da 1–2'ye çöküyor. Bilgili bot büyütülmüş ofise (₺3M × enflasyon) hiç çıkamıyor, ekip 6 kişide kalıyor. Dönem beklentisi ise 30 yılda ×11 büyüyor (7.9). Bkz. A-014.

---

## M4-A denge sonucu (200 koşu × 10 yıl)

| Bot | İflas ilk 3 yıl | İflas 10 yıl | Ort. puan | Kampanya/koşu | Küçük ofis |
|---|---|---|---|---|---|
| Rastgele | %38.5 ✓ | %71.5 | 5.51 | 21.7 | %59 koşu, medyan Y5 |
| Bilgili | %1.5 | %6.5 | 6.45 | 56.1 | %99 koşu, medyan Y4 |

Rastgele botun iflası ilk kez GDD hedefinde (%20–40; A-012 ilerledi). Küçük ofis Y4 (hedef Y2–Y3) ve uzun vadede düşen puanlar (A-011) açık.

---

## M3 denge sonucu (200 koşu × 10 yıl)

| Bot | İflas ilk 3 yıl | İflas 10 yıl | Ort. puan | Kampanya/koşu | Küçük ofis |
|---|---|---|---|---|---|
| Rastgele | %45.5 | %77.0 | 5.52 | 19.8 | %52 koşu, medyan Y5 |
| Bilgili | %1.0 | %10.0 | 6.51 | 54.6 | %98 koşu, medyan Y5 |

Bilgili bot: puan Y2 7.79 → Y5 6.96 → Y10 5.04; ekip Y5'te 3.6, Y10'da 5.8 kişi. Açık konular: A-011, A-012, A-013.

---

## M1 denge sonucu (200 koşu × 10 yıl, `tools/balance_sim.gd`)

| Bot | İflas ilk 3 yıl | İflas 10 yıl | Ort. puan | Kampanya/koşu |
|---|---|---|---|---|
| Rastgele | %41.0 | %58.5 | 5.09 | 23.1 |
| Bilgili | %0.0 | %0.0 | 6.60 | 54.2 |

Bilgili bot yıllık ortalama puan: Y1 7.89 → Y5 6.64 → Y10 5.88. Rastgele: Y1 5.62 → Y10 4.23.
**M1 kabulü:** puan farkı **1.51** (hedef ≥ 2) ✗ · rastgele bot iflası **%41** (hedef %20–40, sınırda) ✗. Ayrıntı ve seçenekler: A-005, A-007.

---

## Açık sorular (ilgili kilometre taşında sorulacak)

- **A-005:** Kapandı, bkz. K-034 (M10'da 27.2 hedefleriyle tekrar bakılacak).
- **A-006:** Kapandı: büyütülmüş ofis koşulu 17'deki gibi Y8 A6 (`data/offices.json`).
- **A-007 (M2/M3):** S/K oranı tek kişilik ajansta yapısal olarak ≥ ~1 çıkıyor, çünkü Strateji fazının bütün üretimi S'ye gidiyor. İdeal oranı 1'in altında olan hedefler (Bilinirlik 0.6, Yenileme 0.5, SSR 0.8, Etkileşim 0.9) her zaman B cezası alıyor. Ekip kurulunca (M3) kreatif ağırlıklı ekip bunu çözer; ya da faz sürelerinin oyuncuya bırakılması düşünülebilir. M3 notu: artık kreatif ağırlıklı ekip (copywriter/art director) K'yi artırıp oranı düşürebiliyor.
- **A-008 (M4):** 7.3 "Display + Retargeting" sinerjisi: kanal tablosunda "retargeting" kanalı yok (5.2'de özellik olarak geçiyor). Çift veride duruyor ama `b` tarafı boş, yani etkisiz.
- **A-009:** Kapandı: M3'te kurucu gerçek bir çalışan oldu (K-035); M1'deki geçici oyuncu büyümesi kaldırıldı.
- **A-010:** Kapandı, bkz. K-034.
- **A-011 (M10, ilerledi):** Küçük ofis Y3 ✓, bilgili botun 10 yıllık ortalama puanı 7.11 ✓ (denge adımı). Büyütülmüş ofis Y11, plaza katı açılmıyor (A-014).
- **A-012:** Kapandı. Rastgele bot ilk 3 yılda %22 iflas ediyor (200×10, hedef %20–40).
- **A-014 (açık, ilerledi):** M5 sonrası: ödül ve pitch ilk 13 yılda itibarı ~24'e taşıyor, ama 15. yıldan sonra puanlar düştüğü için itibar sıfıra iniyor ve plaza katı açılmıyor (M5 denge sonucu). Denge adımı (K-047..K-050) ilk 13 yılı düzeltti, ama 15. yıldan sonra puan yine düşüyor. Kalan iki engel: (1) plaza katı açılmıyor, itibar 40 gerekiyor ve itibar kaynakları (ödül, pitch, basın) M5'te; (2) kişi başı üretkenlik 30 yıl boyunca sabit, dönem tabanı ise ×10.6 büyüyor. Yetişmenin tek yolu ekibi 2'den ~22 kişiye çıkarmak; plaza katının kirası da bunu zorlaştırıyor. Ayar kolları: dönem büyüme oranı (1.085), dönemsel araç ve yazılım çarpanı (12.3, M7), çalışan gelişimi, plaza katı kirası.
- **A-013 (M4/M5):** GDD 11.1 Trafik "eşzamanlı kampanya sayısını ↑" diyor; şu an aynı anda tek kampanya üretimde. Eşzamanlı kampanyalar ekibin daha fazla iş, yani daha fazla gelir üretmesini sağlar (A-011'e de yardım eder), ama faz slider ekranının birden çok kampanyayı yönetmesi gerekir.

## K-084 · 2026-11-05 · Kabul · Orgo kararı (Tripo ile ilk deneme: masa) + uygulama
**Konu:** Yapay zekâ (görsel AI + Tripo) modellerini oyuna alma hattı (`art/ai_rehberi.md`).
**Karar:**
- **İçe alma betiği:** `tools/blender/import_ai.py`. Hangi dosyanın nereye, hangi ölçüyle gideceği `tools/blender/ai_imports.json`'da yazar. Ham Tripo dosyaları `art/incoming/` klasöründe durur (git dışı). Betik sırasıyla:
  - parçaları birleştirir, döndürür;
  - oyunun kutusuna ölçekler;
  - tabanı yere oturtur ve ortalar;
  - üçgen sayısını sınıra indirir;
  - dokuyu küçültür (JPEG, ≤1024 px);
  - yüzeyi mat yapar.
  `build_all.py` bu listedeki adları atlar; Blender betiği AI modelinin üstüne yazmaz.
- **"stretch" sığdırma:** Boyu işlev taşıyan eşyalar (masa 0.75 m: klavye ve el hizası) eksen eksen ölçeklenir. Tripo masası 1.0 × 0.53 × 0.45 m geldi; oranlı sığdırma masayı 0.59 m'ye indirirdi. Eksenler arası oran 1.35'i geçerse betik uyarır.
- **Renk dengeleme:** Görsel AI dokuları ofisin sıcak ışığında fazla doygun durdu. Masanın doygunluğu 0.61, palet ahşabı 0.49; parlaklık 0.84'e karşı 0.79 idi. Bütün AI dokularına varsayılan olarak doygunluk ×0.8 ve parlaklık ×0.94 uygulanıyor; eşyaya özel `grade` ile değiştirilebilir. Masa sonrası: doygunluk 0.48, parlaklık 0.79.
- **İlk model:** masa (`props/desk.glb`). 5.437 → 2.939 üçgen, doku 1024 px. Çekmeceler oturana bakıyor; ek döndürme gerekmedi.

## K-085 · 2026-11-07 · Kabul · Orgo kararı ("Cozy Refined" UI kiti) + uygulama
**Konu:** Orgo'nun hazırladığı "Cozy Refined" tasarım sistemi (krem paneller, orman yeşili, turuncu birincil eylem, ince çerçeve, hafif gölge). İlk adım (UI-1): ortak tema, ana menü ve finans ekranı.
**Karar:**
- **Kitin betiği (`CozyRefinedTheme.gd`) olduğu gibi alınmadı.** Godot 4.7'de çalışıyordu ama:
  - boşlukla girintiliydi, gereksiz `@tool` vardı;
  - açılır seçim, ipucu, kaydırma çubuğu, onay kutusu ve sekme stilleri yoktu;
  - ekranların kullandığı eski adlar (`AcceptButton`, `CardLight`, `CloseButton`…) tanımlı değildi. Eksik türler proje temasına düşer, iki görünüm karışırdı.
  Yerine `src/ui/theme/cozy_theme.gd` (`CozyTheme`) yazıldı. Kitin renk ve ölçü tokenları aynen alındı. Eksik kontrol türleri aynı dille eklendi; eski adlar yeni dile eşlendi. Onay kutusu, açılır ok ve kaydırıcı tutamağı ikonları kodla çiziliyor; Godot'nun varsayılan beyaz ikonları krem zeminde görünmüyordu.
- **Kademeli geçiş:** Proje teması (`UiTheme` → `main_theme.tres`) şimdilik değişmedi. Yeni tema yalnızca:
  - ana menüde: kökte `theme`;
  - finans penceresinde: `main.gd` yalnız finans açıkken pencereye ve kapatma düğmesine `CozyTheme` verir.
  Diğer ekranlar onaydan sonra; o zaman proje teması `CozyTheme` olur.
- **Düğme fontu Nunito (kalın):** Fredoka bu boyda "ş" çengelini harften ayrık çiziyor ("Çıkış¸"). Kit de Türkçe destekli gövde fontu istiyor. Başlıklar Fredoka'da kaldı. Eski temada aynı sorun bütün düğmelerde var; geçişte düzelecek.
- **Ana menü:** orman yeşili zemin üstünde krem modal. Tek turuncu birincil eylem: kayıt varsa "Devam et", yoksa "Yeni oyun". Çıkış çerçevesiz sessiz düğme. İşlevler ve sinyaller aynı.
- **Finans:** Üstte üç büyük sayı kartı: nakit, bekleyen tahsilat (notunda sıradaki tahsilat), hepsi ödenince nakit. Altında "Bu yıl", "Nakit akışı", kredi ve matbaa kartları. Eksi değerler kırmızımsı, kâr yeşil. "Kredi çek" birincil eylem. Hesaplar, komutlar ve veriler aynı. 2 yeni metin: `UI_FIN_SECTION_YEAR`, `UI_FIN_SECTION_FLOW`.
- **Referans görsel ZIP'te yoktu;** tasarım README'deki tokenlara ve kurallara göre uygulandı.
- **Ekran turu düzeltmesi:** Tur, rapor ve olay pencerelerini modal katmanında bulup kapatıyor; önceden finans görüntüsü rapor penceresinin altında kalıyordu.

## K-086 · 2026-11-07 · Kabul · Orgo kararı ("tüm ekranları yap" + Fraunces, AI illüstrasyonu, finans sekmeleri, 13 ikon) + uygulama
**Konu:** Cozy Refined'ın bütün oyuna yayılması (UI-2), Orgo'nun referans görseline göre.
**Karar:**
- **Proje teması artık `CozyTheme`** (`tools/build_theme.gd` → `main_theme.tres`). `UiUtil`'deki eski renk adları (`SAGE_DARK`, `WOOD`, `TERRACOTTA`…) yeni palete bağlandı; ekranlar kod değişmeden yeni renklere geçti. `UiTheme` yalnızca font yardımcıları için kaldı.
- **Pencere başlığı:** `UiUtil.window_frame` + `adopt_heading`. Ana pencerelerde ve bütün diyaloglarda üstte koyu yeşil bant var: ikon, serif başlık (Fraunces, OFL, `assets/fonts/Fraunces.ttf`) ve kapat düğmesi. Ekranın ilk `UiUtil.heading()` etiketi banda taşınır. Başlığı renkli düz yazı olan 6 diyalog (olay, skandal, tören, çağ, iflas, rakip teklifi) da `heading()`'e geçti. Bütün diyalog başlıkları ikonlu.
- **"Window" adı kullanılamadı:** Godot'da hazır bir sınıfın adı olduğu için tür varyasyonu olamıyor; adı `WindowPanel` oldu.
- **HUD:**
  - Sol ikon rayı koyu yeşil, seçili ikon turuncu.
  - Para, itibar ve tarih krem haplarda (`CountBadge` yeniden yazıldı).
  - Hız ve oyun düğmeleri koyu yeşil haplarda.
  - Çalışan kartı sağ alta taşındı; sol üstte açık pencerenin başlığını örtüyordu.
- **Ana menü:**
  - Arkada illüstrasyon (`assets/ui/menu_background.png|jpg|webp`); yoksa koyu yeşil zemin ve ortalı menü. Prompt: `art/ai_rehberi.md` 10.
  - Sağda serif logo, kâğıt etiket, ikonlu düğmeler.
- **Ayarlar:** Solda ikonlu sekmeler (Ses, Oyun, Ekran, Dil). Aç/kapa ayarlar onay kutusu yerine anahtar (`CheckButton`). Anahtar, onay ve ok ikonları kodla çiziliyor (`CozyIcons`); dosya 400 satırı geçmesin diye `cozy_theme.gd`'den ayrıldı.
- **"Sen kimsin?":** Yan yana portre kartları, seçilenin açıklaması, stat rozetleri, "Bu geçmişi seç". Portre yoksa kişi ikonu; `assets/ui/portraits/<id>.png` eklenince o kullanılır.
- **Finans:**
  - Sekmeler: bu ay / son 3 ay / bu yıl.
  - Nakit, gelir ve gider şeridi; ikonlu satırlar; son 6 ay gelir grafiği (`FinanceChart`).
  - Dönem değerleri yeni `SimState.finance_months` kaydından okunuyor. Gelir ve gideri yazan 5 yer (`Economy.pay`, tahsilat, iki olay etkisi, iki kredi gideri) artık `SimState.book()`'tan geçiyor. Yıl toplamları ve hesaplar aynı. Kayıt yıl sonunda `cashflow.history_months` (24) aya kırpılıyor ve kayda giriyor; eski kayıtlarda boş başlar.
- **Sektör:** Sekmeler (ödül takvimi + kazandıklarımız, sıralamalar, rakipler); ödüller ikonlu satır kartları. Ortak sekme şeridi: `UiUtil.segmented`.
- **İndirilenler:**
  - Fraunces (OFL, 360 KB).
  - 13 Tabler ikonu (MIT): volume, device-desktop, device-gamepad-2, world, user, wallet, arrow-up, arrow-down, building-bank, receipt, chevron-left, chevron-right, heart. Projedeki diğer ikonlar gibi beyaz çizgiye getirildi.
- **Mekanik değişmedi:** Sinyaller, komutlar ve oyun hesapları aynı. 9 yeni metin (tr, en).
- **Performans:** 60 çalışanla kare ortalaması 3.48 ms (288 FPS); hedef 16.7 ms.
- **Test:** `test_economy`: aylık kayıt yıl toplamıyla tutarlı; kayıt kaydedilip yükleniyor; yıl sonunda kırpılıyor.

## K-087 · 2026-11-07 · Kabul · Orgo'nun görsel AI dokuları + uygulama (T1)
**Konu:** `art/ai_rehberi.md` 6'daki 11 doku; inceleme ve oyuna bağlama.
**Karar:**
- **İnceleme:**
  - 11 dokunun hepsi 1254 × 1254 px, stile ve palete uygun.
  - Kenar birleşimi ölçüldü (kenarlar arası fark, iç komşu farkıyla) ve 2×2 döşemeyle tam çözünürlükte bakıldı.
  - `wall_dots`: sağ-sol birleşimde noktalar çiftleniyordu. `floor_planks`: alt-üst birleşimde damar kopuyordu. İkisi de desenin tekrar aralığında kırpılarak düzeldi.
  - `floor_tiles`: ölçüm yüksekti ama derzler tek çizgi olarak doğru birleşiyor; dokunulmadı.
  - `floor_planks_dark` (balıksırtı): birleşim yerinde açıkça kırılıyor ve kırpmayla düzelmez. Şimdilik oyuna alınmadı (henüz kullanan oda yok); düz sıralı koyu ceviz prompt'u verildi.
- **Hazırlama:** `tools/prepare_textures.gd` + `tools/texture_prep.json`, `art/incoming/textures/` → `assets/textures/surfaces/`.
  - `crop_x` / `crop_y`: başlangıç şeridine en çok benzeyen konumu bulup orada keser.
  - Sonra 1024 px'e ölçekler ve renk dengeler: varsayılan doygunluk ×0.88, parlaklık ×0.97. Tahta ×0.62 / ×0.86, çünkü masalarla aynı turuncuya karışıyordu.
- **Bağlama (`data/look.json`):**
  - Zeminlerde `texture`, `tile` (bir tekrarın metre boyu) ve isteğe bağlı `tint`. Aynı doku farklı odalarda tonla ayrışır: dinlenme koyu tahta, stüdyo koyu beton.
  - `wallpapers`: dış duvarın iç yüzü; çalışma yapraklı, mutfak noktalı, toplantı çizgili.
  - `street`: kaldırım parke taşı, yol asfalt. `ground`: çimen.
  - Dosyası olmayan doku düz renge ya da eski koddan çizilen desene düşer.
  - `WorldLook.surface_material`: dünya koordinatında üç düzlemli döşeme, anizotropik süzme.
- **Beyin fırtınası odası (mavi halı) bilerek eski desende kaldı:** Halı dokusu yeşil.
- **Boyut ve performans:** Dokular toplam 13 MB. 60 çalışanla kare ortalaması 3.03 ms (330 FPS).
- **Test:** `test_surfaces`: look.json'daki her dokunun dosyası var; malzeme dünya koordinatında döşeniyor.

## K-088 · 2026-11-07 · Kabul · Orgo kararı ("Evet, ekle": Tripo eşyaları) + uygulama
**Konu:** Orgo'nun ürettiği 6 Tripo modelinden 4 eşyanın oyuna alınması.
**Karar:**
- **Oyuna giren 4 model** (`tools/blender/import_ai.py`, `ai_imports.json`; üçgen sınırına indirildi, doku 1024 px, renk dengesi):
  - Koltuk (`props/chair`): stretch; oturak yüksekliği oturma pozuna uysun diye.
  - Kanepe (`props/sofa`): orantılı.
  - 90'lar bilgisayarı (`equipment/pc386`): orantılı; ekran ve klavye oturana bakıyor, ek döndürme gerekmedi.
  - Sokak ağacı (`street/tree`): orantılı.
- **Veri ölçüleri (yalnızca görünüş; simülasyon değişmedi):**
  - **Kanepe:** `data/models.json` boyu 0.55 → 0.9, taban 3.0 × 0.8 → 1.9 × 0.8. Model sırtı yüksek, kısa bir üçlü kanepe. Eski ölçüde oyun onu 1.2 m'ye küçültürdü. Dinlenme odasındaki 3 m'lik alanda (`OfficeLayout`) artık ~1.9 m'lik kanepe duruyor.
  - **Sokak ağacı:** taban 1.2 × 1.2 → 2.3 × 1.8. Tepe gövdeye göre geniş; eski tabanda ağaç 3.2 m yerine 1.7 m kalırdı. Ağaçlar 4 m arayla dizildiği için yer sorunu yok.
- **2 karakter beklemede** (`art/incoming/char_try_male.glb`, `char_try_female.glb`): Temiz ve A-pozunda, ama iskeletleri yok. Rehber 5.4'teki iskelet testi (Tripo rig, FBX) bekleniyor.
- **Performans:** 60 çalışanla kare ortalaması 3.35 ms (299 FPS). 53/53 model denetimden geçti.

## K-089 · 2026-11-07 · Deneme · Tripo iskeletli karakter testi (rehber 5.4)
**Konu:** Tripo'nun otomatik iskeleti bizim 11 hareketimizle çalışıyor mu?
**Sonuç: çalışıyor.**
- **Tripo'nun çıktısı:** Mixamo adlı iskelet (`mixamorig:*`, 65 kemik, parmaklar dahil), A-pozu. GLB'de iskelet, deri ağırlıkları ve doku birlikte geliyor; FBX gerekmiyor. Dosyada iskelete bağlı olmayan 2 m'lik bir yardımcı küre var; atılıyor.
- **Aktarma:** `tools/blender/retarget_tripo.py`.
  - Hareketler kendi iskeletimizde (`characters_anim.py`) oynatılır; her karede 17 eşlenen kemiğin dünya dönüşü Tripo kemiğine verilir.
  - Dinlenme duruşu farkı (bizde kollar aşağıda, Tripo'da A-pozu) her kemiğe sabit bir hizalamayla kapatılır.
  - Eşlenmeyen kemikler (Spine1, omuzlar, parmaklar, ayak ucu) ebeveynleriyle birlikte döner. Kalça kayması boy oranıyla ölçeklenir.
  - 11 hareket ~6 sn'de aktarılıyor.
- **Saç düzeltmesi:** Tripo'nun ağırlıkları uzun saçı kol kemiklerine de bağlıyor; kollar kalkınca sivri çıkıntı oluşuyordu. Gövde genişliği (omuz eklemi) içindeki noktaların kol ağırlığı göğse aktarılıyor; çıkıntılar büyük ölçüde gitti. Omzun hemen dışındaki birkaç tutamda küçük iz kalıyor.
- **Oyun tarafı:** `CharacterRig` dokulu gövdeye ten katmanı koymuyor (`_textured`). `tools/pose_sheet.gd --body=` ile herhangi bir gövde denenebiliyor.
- **Henüz oyuna bağlı değil:** Bütün karakter (saçı ve kıyafeti gövdesinde) modeline geçiş ayrı bir iş. Gerekenler: çalışan → karakter seçimi (cinsiyet, dönem), telefon ve kupa için ele bağlama, kıyafet ve saç parçalarını devre dışı bırakma. Plan Orgo'nun onayına sunulacak. Deneme dosyası: `assets/models/characters/try_female.glb`.

## K-090 · 2026-11-07 · Kabul · Orgo kararı (kadro planı: "işe alındığı dönemde kalsın", denemeler 2020'ler) + uygulama (K1)
**Konu:** Tripo karakterlerini (saçı ve kıyafeti gövdesinde, tek parça) oyundaki çalışanlara bağlamak.
**Karar:**
- **Kadro listesi:** `data/characters.json` `cast`: id, model, cinsiyet, dönem (`from`/`to`), ham dosya (`src`).
- **Seçim (`CharacterLook.make(..., hire_year)`):**
  - Çalışan, cinsiyetine ve **işe alındığı yıla** uyan kadro karakterlerinden birini alır; seçim kimliğine bağlıdır.
  - Kariyeri boyunca aynı kişi kalır; dönem havasını yeni işe alınanlar getirir. Orgo'nun kararı: dönem değişince başka bir kişiye dönüşmesin.
  - Nötr ve cinsiyetsiz (kurucu) çalışan için nötr karakter yoksa o dönemin herhangi biri.
  - Uygun karakter yoksa bugünkü parçalı karakter; karakterler tek tek eklenebilir.
  - İşe alım yılı `hired_week`'ten hesaplanır; kayıt biçimi değişmedi.
- **`CharacterRig`:** Kadro gövdesine saç ve kıyafet parçası takılmaz, ten katmanı konmaz (dokulu).
  - Telefon ve kupa (`characters/props/hand_*.glb`, Blender betiği) sağ el kemiğine (`cast_rig.hand_bone`) bağlıdır; yalnızca kendi etkinliğinde (telefon, kahve) görünür.
  - Eldeki konum ve açı pozdan hesaplanıp `hand_props` içine yazıldı: kupa kahve pozunda dik, telefon telefon pozunda kulakta.
- **`retarget_tripo.py`:** Karakteri gerçek boya (1.7 m) ölçekler; model denetimi ve el eşyaları gerçek ölçüyle çalışır.
- **Kadroya ilk giren:** `char_2020_f01` (deneme kadın karakter, 2020+). Erkek deneme karakteri iskeleti gelince eklenecek.
- **Araçlar:** `pose_sheet --body=characters/cast/x.glb`; `screenshot --year=2020`; `perf_check --year=2020`. Model denetimi kadroyu ve el eşyalarını da kontrol ediyor.
- **Performans:** 60 çalışan, 2020 başlangıcı (kadın ve nötrler kadro karakteri): kare ortalaması 3.47 ms (288 FPS). Üçgen azaltmaya gerek görülmedi.
- **Test:** Kadro seçimi (cinsiyet, dönem, nötr yedeği, işe alım yılı yoksa kadro yok); kadro gövdesinde hareketler; saç takılmıyor; el eşyaları etkinliğe göre görünüyor (`test_characters`).

## K-091 · 2026-11-07 · Kabul · Orgo kararı ("Evet, devam": K2 + K3) + uygulama
**Konu:** Kadro karakterlerinin toplu hazırlanması ve rehberin yeni akışa göre güncellenmesi.
**Karar:**
- **Ad kuralı:** `art/incoming/cast/char_<dönem>_<f|m|n><sıra>.glb`. Dönem 1990/2000/2010/2020 (2020 = 2020+); harf f kadın, m erkek, n nötr. Cinsiyet ve dönem addan okunur; Orgo'nun ayrıca veri yazmasına gerek yok.
- **`tools/blender/build_cast.py`:**
  - Klasördeki dosyaları bulur; listede olanları ve yenileri `retarget_tripo` ile hazırlar.
  - Yalnızca başarıyla hazırlanan yenileri `data/characters.json` `cast` listesine metin olarak ekler (dosyanın elle düzeni bozulmaz; eklenen metin JSON olarak doğrulanır).
  - İskeletsiz ya da Mixamo adlı olmayan dosyayı atlar, uyarır ve listeye almaz. Listedeki her karakterin modelinin var olmasını isteyen test bu sayede bozulmaz.
  - Kurala uymayan adlar için uyarı verir.
- **Rehber 5 yeniden yazıldı:**
  - Kadro yaklaşımı ve kaç karakter gerektiği (dönem × cinsiyet, en az 1, önerilen 2).
  - Adlandırma kuralı; 24 kişilik liste yeni adlarla. 2020'de f01 (ve m01) deneme karakterlerine ayrıldı.
  - Tripo Rig → GLB teslimi; tek komut.
  - Prompt şablonuna "no hat"; açık uzun saç yerine toplu saç önerisi (kol kalkınca esneme).
- **Prompt kartları:** Yeni bağlantıda yayınlandı (eski sayfa eski adlarla kaldı). PDF yenilendi.

## K-092 — Kadro aracı Mixamo FBX'i de okur
Tripo'nun Rig özelliği her hesapta yok. Ücretsiz Mixamo otomatik iskeleti aynı kemik adlarını (mixamorig:*) kullanır.
`build_cast.py` artık `char_<dönem>_<f|m|n><sıra>.fbx` dosyalarını da kabul eder, `retarget_tripo.py` FBX'i içe alır.
Tripo FBX'iyle denendi: 11 hareket, dokular yerinde. Mixamo indirme ayarları rehberde (art/ai_rehberi.md 5.4).

## K-093 — Mixamo karakterleri ve ilk kadro turu
Orgo 6 karakteri Mixamo'dan FBX olarak getirdi. Bu dosyalar Blender'a yatık giriyor (iskelet ve gövde 90° dönük, ölçek 0.01).
`retarget_tripo.py` karakteri kalça→baş ve sol kol yönüne bakarak en yakın dik açıyla dik konuma çevirir. Boyu dünya
ekseninde ölçer; `mesh.dimensions` yerel eksende ölçtüğü için iskelet 4 kat büyük çıkıyordu. Dokunun saydamlık bağı
kesilir, böylece doku JPEG olarak dışa aktarılır (1,3 MB). Dönemler: askılı pantolonlu adam `char_1990_m01`, bulutlu
ceketli adam `char_2020_m01`, dört kadın Y2K giyimiyle `char_2000_f01`–`f04`.

## K-094 — Tripo eşyaları, ikinci tur
14 model geldi. Bunlardan 7'si mevcut eşyaların yerine geçti: kitaplık, bitki rafı (`plant_big`), ofis kedisi, g4 ve
mchip bilgisayarları, bank, fener. Üç yeni satın alınabilir eşya eklendi: asılı saksı (`mount_y` 1.3 ile havada),
çiçek kasası, örgü halı. Halıda `flat: true` var; yürüme ızgarasına engel olarak girmez, üstüne eşya konur. Mutfak
tezgâhı lavabolu dolap modüllerinin yan yana dizilmesiyle kurulur. Bina önünde kapının iki yanında çit çalısı ve top
çalı, köşelerin ötesinde tahta çit var. Ölçü değişiklikleri: mchip 0.7×0.6, bank 1.5×0.85 (boy 1.0), fener 0.7×0.65
(boy 2.8), bitki rafı 1.0×0.5. Halı dik geldiği için `import_ai.py`'ye `rot_x` seçeneği eklendi. glTF nesneleri
quaternion kullandığı için euler açısından önce `rotation_mode = XYZ` yapılır. Çit çapraz geldi, `rot -41.7` verildi.

## K-095 — İnşa modunda gerçek önizleme, 4 yön, görünür silme
Orgo yerleştirmede yalnızca kutu gördüğünü, döndürme ve silme olmadığını bildirdi. Döndürme (yalnızca R, 2 yön) ve
"Kaldır / sat" (kayan listenin sonunda) aslında vardı ama gözden kaçıyordu.
- `BuildGhost`: kutunun içinde eşyanın kendisi yarı saydam ve renk katmanlı görünür (renkler `look.json build_ghost`).
- Döndürme 4 yöne çıktı (0–3; eski kayıtlardaki 0/1 aynı anlamda kalır). Araç çubuğunda ↺ ↻ düğmeleri var, R ve
  Shift+R tuşları da çalışır. Eşya imlecin ortasında durur, döndürünce yerinde döner.
- "Sil / sat" düğmesi paletin solunda sabit durur. Sil aracında imlecin altındaki eşya kırmızı yanar ve geri gelecek
  para yazar (`BuildSystem.refund`). Delete tuşu imlecin altındaki eşyayı satar; oda yıkmaz. Halının üstündeki eşya
  önce seçilir (`OfficeLayout.furniture_at`).
- İkonlar (çöp, döndürme okları) Tabler çizgi stiline uygun olarak elle çizildi; indirme yapılmadı.

## K-096 — Tempo ölçümü (hız değişmeden)
Denge raporunda 1x'te bir oyun yılı 2,4 dk (GDD 27.2 hedefi 10–15 dk). K-034'te Orgo "haftada 3 sn iyi" demişti.
Hız değiştirilmedi. Oyun her yıl için iki gerçek süre kaydediyor: toplam (oyun açık; duraklamalar dahil; 90 sn dokunulmayan
duraklatılmış anlar ve odak dışı pencere hariç) ve akan süre (hız payıyla). Kampanya sayısı da tutuluyor. Kayıt
`user://playtime.json`'da, yalnızca oyuncunun bilgisayarında (GDD 27.3); testler ve araçlar yazmaz. Ayarlar → Tempo
sekmesinde son 8 yıl görünür. Hız kararı bu ölçümlerle verilecek. Sayılar: `balance.json telemetry`.

## K-097 — M10-B denge: Ö1–Ö4 uygulandı, puan eğrisi açıldı
Orgo onayıyla Ö1–Ö4 uygulandı. Ö1 tek başına rastgele farkını 2.13'e çıkarıyordu (hedef ≥ 2.5). 13 varyant denendi
(100–200 koşu). Seçilen ek ayarlar GDD 7.9 formülündeki sabitler: `puan_10 = 10·r^1.0 − 1.2` (önce `r^0.8 − 1.5`),
`tone_exponent` 0.5→0.75, `era_base` 120→135. Üs 1.0 olunca iyi ile kötü iş arasındaki fark açılıyor; ofset −1.2
ortalamayı 7.0'ın üstünde tutuyor. Tam rapor (1000×10, 200×30) `docs/balance-report.md`'de. Sonuç: hedeflerden
yalnızca plaza katı (Y17, hedef Y12–16) ve yıl süresi (K-096 ile ölçülecek) tutmuyor. Plaza için ₺15M nakit şartını
düşürmek Orgo'ya soruldu.
Not: `balance_report` aynı botu içeren birden çok JSON'u birleştirmez (ilkini alır); her bot tek dosyada koşulmalı.

## K-098 — B1 görüntü: kenar yumuşatma, doku mipmap'i, yumuşak gölge, grafik kalitesi
Orgo "görüntü kesik kesik" dedi. Sebepler: 3D pencere MSAA 2x'te kalıyordu, zemin/duvar dokularının mipmap'i yoktu
(`.import` dosyaları depoda tutulmadığı için içe aktarma ayarına güvenilemiyor), gölgeler çok koyu ve kontrast yüksekti.
Çözüm: dokuların mipmap'i yüklenirken kodla üretiliyor (`WorldQuality.mipmapped`); kenar yumuşatma MSAA 4x + SMAA;
ışık `look.json`'da yumuşatıldı (ortam 0.38→0.6, güneş 1.7→1.45, gölge opaklığı 0.8, bulanıklık 3.5, kontrast 1.12→1.03,
SSAO 3.2→2.0, dolgu 0.25→0.35, vinyet 0.28→0.2). Ayarlar → Ekran'a "Grafik kalitesi" (düşük/orta/yüksek) eklendi;
kademeler `look.json quality` altında, varsayılan yüksek. Düşük kademe ölçülmedi (perf_check ile bakılacak).

## K-099 — A1 açılış: illüstrasyonlu menü, tam sayfa yeni oyun, kurucu adı ve avatarı
Orgo'nun referans görsellerine göre ana menü oda illüstrasyonunun (`assets/ui/menu_background.webp`) üstüne kuruldu.
Yeni oyun küçük pencere yerine iki tam sayfa: "Sen kimsin?" (ajans adı, yıl, geçmiş) ve "Karakterini oluştur"
(avatar + ad). Kurucunun adı ve avatarı çalışan kaydına yazılır (`name`, `avatar`); avatarın cinsiyeti kurucunun
`gender` alanını, dolayısıyla ofisteki 3D karakterini belirler. Ad girilirse arayüz "Sen" yerine o adı gösterir.
Avatar listesi `data/avatars.json`, resimler `assets/ui/avatars`; geçmiş portreleri `assets/ui/portraits/<geçmiş>.png`
(Orgo'nun toplu sayfasından kesildi). Logo şimdilik Fraunces yazı tipi + megafon ikonu; hazır logo PNG'si gelirse değişir.
Statlar bu sayfada tam adıyla yazılır, üzerine gelince açıklaması çıkar (`STAT_*_DESC`); oyun içi paneller C aşamasında.
Alt başlık "Reklam Dünyasında Kendi Ajansını Kur" oldu (referanstaki metin).

## K-100 — C1 oyun içi düzen: alt çubuk, boş kenarlar, küçük pencere
Orgo ekranın sağını solunu doldurmak istemedi, menüleri büyük buldu ve altta dizili bir düzen istedi. Sol dikey ikon
çubuğu kalktı; altta tek sıra çubuk var: solda oyun düğmeleri, ortada 10 menü ikonu, sağda mesai/duraklat/hız.
Tarih sağ üste, para ve itibarın yanına taşındı. Menü penceresi artık ekranın yarısı değil: sol altta, çubuğun
üstünde, 640 px genişlikte, ekranın üst %14'ünü boş bırakır; içerik sığmazsa pencere büyümez, içerik kayar.
İnşa çubuğu ve çalışan kartı alt çubuğun üstünde durur; ipucu balonu alt çubuktaki düğmenin üstünde açılır.
Panellerin içi (yoğunluk, kartlar, stat adları) henüz değişmedi; panel panel ele alınacak.

## K-101 — C2 kart dili: ortak parçalar, portreler, tam stat adları
Panel kartları için ortak parçalar `src/ui/widgets/cards.gd` (`Cards`): portre/ikon + başlık satırı, hap etiket,
tam adlı stat rozeti (açıklamalı), renkli ince ölçer. Ekip, çalışan kartı, Müşteriler ve Gelen Kutusu bunlarla
yeniden kuruldu. Çalışan portresi yalnızca görünüş: kurucuda seçtiği avatar, diğerlerinde cinsiyetine uyan
avatarlardan kimliğine göre sabit biri (simülasyona yazılmaz; avatar az olduğu için aynı yüz tekrar edebilir).
Kalan paneller (Kampanya, Ofis, Araçlar, Ar-Ge, Finans, Sektör, Raporlar) ve pencereler sırada.

## K-102 — C3 düzen: tek dok, pencereler dokun üstünde ortada (K-100'ün yerine)
Orgo sol altta açılan pencereyi mantıksız buldu ve referans olarak altta tam genişlik çubuğu olan, pencerelerin
çubuğun hemen üstünde açıldığı bir düzen gösterdi. K-100'deki "sol altta pencere" kararı kalktı. Yeni düzen:
altta tek dok (üst satır menü ikonları; alt satır zaman + tarih, ajansın adı, para + itibar); sağ üstte yalnızca
küçük oyun düğmeleri ve bildirimler. Menü penceresi dokun hemen üstünde, ortada; 720 px genişlik; yüksekliği içerik
kadar, en çok ekranın yarısı (gerisi kayar). Panellerin kendi dikey kaydırmaları kapatılır, tek kaydırma pencerede.
İnşa çubuğu aynı yerde açılır. Dokun yüksekliği ölçülüp üstündeki parçalar ona göre dizilir (`main.gd _layout`).
Tema: `DockButton` (sıkı zaman düğmeleri), pencere başlık bandı inceltildi (başlık 26→21). Yalnızca yerleşim örnek
alındı; görünüş bizim krem/yeşil/turuncu dilimiz.

## K-103 — UI-3: Orgo'nun taslaklarına göre kabuk ve tema (K-102'nin yerine)
Orgo 17 ekran taslağı gönderdi (`docs/reference/ui_mockups/`); bundan sonra oyun içi ekranların hedefi bunlar.
K-102'deki tek dok kalktı. Kabuk: sol üstte ajans kartı + küçük oyun düğmeleri, üst ortada zaman hapı (tarih, mesai,
duraklat, hızlar), sağ üstte para + itibar hapı ve bildirimler, alt ortada krem dok (kiremit ikonlar, aralarında
çizgi; açık olan yeşil). Menü penceresi ekranın ortasında, içeriği kadar; 780 px.
Tema: başlık yeşili koyulaştı (#1F5B37), oyun içi ana düğme turuncudan yeşile döndü (açılış sayfalarında turuncu
`OrangeButton` kaldı), gövde yazısı Nunito'dan serif Fraunces'e geçti (ağırlık 400, kalın 620), ikon rengi kiremit
(`TERRA`). Bu taslağa göre kurulanlar: Ekip (aranabilir, süzülebilir tablo; satıra tıklayınca ayrıntı ve eylemler),
Müşteriler (arama + sektör süzgeci, iki çubuk, sağda bütçe), Gelen Kutusu (sekmeler, üç bilgi sütunu).
Taslaktan sapmalar: sektöre özel çizim ikonlar yok (hazır ikon seti kiremit renkte); Ekip'te sayfalama yerine
kaydırma; oyun düğmeleri taslaktaki iki yerine dört (yükle ve çıkış da gerekli).
Sıradakiler: Kampanya, yeni kampanya sihirbazı, kanal seçici, rapor, yankılar, olay, Sektör, Araçlar, Finans,
Ar-Ge, Ofis, Ayarlar.

## K-104 — UI-3 (2. adım): pencere boyutları taslaklardan; Ar-Ge, Araçlar, Ofis, Sektör, olay penceresi
Orgo iki taslak daha gönderdi (inşa modu, ödül töreni; `docs/reference/ui_mockups/20`, `21`) ve pencerelerin
taslaklardaki kadar küçük olmasını istedi. Menü penceresi 720 px genişlik, en çok ekranın %66'sı yükseklik
(taslaklardaki ölçüler). Açılır pencereler (`UiUtil.modal_frame`) artık sabit yükseklikte değil: içerik kadar yer
kaplar, verilen yükseklik üst sınırdır. Taslağa göre kurulanlar: Ar-Ge (ikonlu kartlar, koşul etiketleri, sağda
maliyet satırları), Araçlar (alan şeritleri, satır tablosu), Ofis (mevcut / sonraki iki sütun, taşınma koşulları),
Sektör (ödül satırları, rakip tablosu güç çubuğuyla), olay penceresi (tür etiketi, oklu seçenek satırları).
Sıradakiler: Kampanya, yeni kampanya sihirbazı + kanal seçici, kampanya raporu, yankılar, ödül töreni, inşa modu,
Finans, Raporlar, işe alım. Ödül töreni ve inşa modundaki çizimler (perde, kupa, eşya resimleri) görsel dosya ister.

## K-105 — UI-3 (3. adım): Kampanya, sihirbaz, rapor; ikon paketi geldi
Taslağa göre kurulanlar: Kampanya paneli (03), yeni kampanya sihirbazı (05; kanal satırı iki satırlı kart), kampanya raporu
(02; dört sekme, yorumlar dört kartta). Rapor penceresi kodu yazıldı ve derleniyor ama ekranda henüz görülmedi.
Orgo ana ekran ikon paketini gönderdi (25 PNG, `assets/ui/icons/`); dosyalar kopyalandı, arayüze henüz bağlanmadı.
Sıradakiler: ikon paketini dok ve üst haplara bağlamak, kanal seçici, yankılar, ödül töreni, inşa modu, Finans, işe alım.

## K-106 — UI-3 (4. adım): ikon paketi bağlandı; rapor, inşa çubuğu, ödül töreni
Orgonun ikon paketi (`assets/ui/icons/`, 25 PNG) `IconPack` ile bağlandı: tek renkli ikonlar beyaza çevrilip tema
rengiyle boyanıyor (dokta kiremit, açık olan yeşil); logo, para ve yıldız renkli çiziliyor. Koddaki ikon adları pakete
eşleniyor, karşılığı olmayanlar eski SVG setinde kalıyor (müşteriler, sil, döndür, uyarı, onay gibi).
Kampanya raporu ekranda doğrulandı; alt satır kaydırmanın dışına alındı. İnşa çubuğu iki kutu (taslak 20): solda
araçlar ve durum, sağda kategori sekmeleri ve eşya kartları (eşya resmi yok, ikon var; kategori `decor` alanından:
bitkiler / diğer). Ödül töreni sahne kartlı (taslak 21); perde ve elma çizimi yerine kupa ikonu.
Sıradakiler: kanal seçici (taslak 04), yankılar penceresi (01), Finans ince ayarı, işe alım, eşya ve ofis çizimleri.

## K-107 — UI-3 (5. adım): taslak ölçüleri birebir; görsel paketi
Orgo: panel boyutları taslaklarla aynı değildi; kabuk "Ayarlar" taslağındaki gibi olmalı (ikon boşlukları, köşeler,
yazı boyutları); diğer taslaklardan yalnızca ortadaki pencere esas alınacak. Yapılanlar:
- Ölçüler taslaklardan piksel olarak ölçüldü (1672×941 → 1280×720, ×0,7655). Pencere boyutları `data/ui_layout.json`
  içinde, her panel ve açılır pencere için ayrı ve SABİT (içerik sığmazsa içinde kayar). K-104teki "içerik kadar
  yükseklik" kuralı taslağı olan pencereler için kalktı; taslağı olmayan açılır pencerelerde sürüyor.
- Kabuk ölçüleri `MainHud` sabitlerinde: ajans kartı 223×56, küçük düğmeler 36×27, zaman kutusu 427×38, para kutusu
  260×38, bildirim 176×38 (ilk kart y=108), dok 58 yüksek ve alttan 26.
- Zaman kutusu: duraklat ayrı yuvarlak düğme; seçili hız kiremit kutuda ve önünde oynat işareti ("▶ 1×").
- Üstte yalnızca kaydet ve ayarlar düğmesi (taslaktaki gibi); yükle ve ana menüye dönüş Ayarlar → Oyun sekmesinde.
  Mesai anahtarı üst çubuktan Kampanya penceresine taşındı (taslaktaki zaman kutusunda yok).
- İnşa modu: dok gizlenir; çubuk 173 + 539 genişlik, 151 yükseklik, alttan 45; oda çizme "Odalar" sekmesinde.
- Görsel paketi (129 PNG) `assets/ui/icons/` altında; simgeler `IconPack` eşlemesiyle, eşya resimleri
  `ui_layout.json furniture_art` ile bağlı. Henüz bağlanmayanlar: marka / rakip / ödül logoları, kanal ikonları,
  ofis ve masa resimleri, portreler, tören çizimleri.
- Yazı tipi hâlâ Fraunces; taslaktaki yazı tipinin dosyası pakette yok.

## K-108 — UI-3 (6. adım): görsellerin bağlanması, Ekip araç çubuğu
Görsel eşlemeleri `data/ui_layout.json` içinde (`*_art` tabloları: kimlik ya da ad → dosya); `Cards.art` görsel varsa
renkli çizer, yoksa ikon karesine düşer. Bağlananlar: marka (müşteri adıyla; yalnızca üç hazır marka), tedarikçi, rakip
logoları, ödül amblemleri, araştırma, yorumcu ve kanal görselleri (kanal → kategori → ikon), ofis ve masa resimleri,
bilgisayar, tören perdeleri ve altın / gümüş kupa. Sekiz portre çalışan havuzuna eklendi (`avatars.json`,
`staff_only`; oyuncu seçemez). Ekip ve Müşteriler araç çubukları taslaktaki gibi küçük (`Cards.compact`); Ekip
başlığı iki etiket, stat değerleri hap içinde, altta "gösteriliyor" satırı.
Eksik görseller: yazı tipi; 3.–5. seviye ofisler; dokuz eşya; sektör ikonları; bronz kupa; dijital ödül amblemi;
iki geç dönem rakibi (hashtag_lab, viral_fabrika); dijital / sosyal / influencer kanal kategorileri.

## K-109 — UI-3 (7. adım): panel çekim aracı; Finans, Sektör, Müşteriler, Ar-Ge, Araçlar ayrıntıları
`tools/panel_shots.tscn` on menü penceresini olay penceresi olmadan çeker (taslakla karşılaştırma için).
Taslak ayrıntıları: Finans kısa başlık + bilgi işareti (uzun açıklama ipucunda), küçük satır yazıları; Sektör ödül
listesinde sütun başlıkları; Müşteriler kartında sağ ok ve altta "gösteriliyor" satırı; Ar-Ge kısa açıklama, koşul
etiketleri "2. yıl" biçiminde; Araçlar iki satırlı bilgisayar başlığı, sık satırlar, küçük düğmeler.

## K-110 — UI-3 (8. adım): yankılar, kanal seçici, işe alım
Kampanya bitince artık önce "Kampanyanın yankıları" (`EchoDialog`, taslak 01; 728×492) açılır: dört yayının puanı ve
yorumu, altında genel değerlendirme; "Raporu incele" ayrıntılı raporu açar. Sihirbazda kanal açılır listesi yerine
kanal seçici (`ChannelPickerDialog`, taslak 04; 475×504): kategori etiketleri, arama, kategori kategori iki sütun.
Eski `OptionButton` gizli durumda seçimi tutmaya devam ediyor (karışım mantığı değişmedi). İşe alım penceresi
kart diline geçti (taslağı yok): portreli aday kartları, tam adlı stat rozetleri (ana statlar yeşil), yeşil "İşe al".

## K-111 — Yazı tipleri: Lora Bold ve Source Sans 3
Orgo seçti: başlıklarda Lora Bold, menü ve açıklamalarda Source Sans 3 (ikisi de Türkçe karakterli, OFL). Değişken
dosyalar `assets/fonts/` altında (Lora, Lora-Italic, SourceSans3, SourceSans3-Italic). `CozyTheme.title_font` artık
Lora (varsayılan 700; daha yüksek istekler 700e iner), `body_font` Source Sans 3 Regular, `strong_font` SemiBold.
İtalik yazılar (alt yazı, yorum alıntıları, logo) artık gerçek italik kesimden (`CozyTheme.italic_of`); eğme yalnızca
yedek. Eski Fraunces / Nunito / Fredoka dosyaları depoda duruyor ama kodda kullanılmıyor.

## K-112 — 3D sahne: "sıcak minyatür" görünümü
Orgo 3D için "sıcak minyatür" yönünü seçti (arayüz taslakları 3D için referans değil). Yapılanlar, hepsi veriyle:
- Işık (`look.json` environment/sun/fill): alçak akşamüstü güneşi (1.0/0.82/0.6, 2.0, −36°), ılık ortam, soğuk dolgu;
  AgX ton eşleme; `grade` ile her kanal için ton eğrisi (gölge hafif soğuk, parlak sıcak); doygunluk 0.95; derinlik sisi
  (`fog`); kenar kararması sıcak kahve (`vignette.color`).
- Kamera: açılış yakınlığı `camera.frame_factor` (1.18), eğim 48°, maket bulanıklığı yakın ve uzak (mesafeye oranlı).
- Malzeme: zemin koyu ceviz tonu (masalar zeminden ayrılsın), mutfak karosu kırık beyaz, duvar kapağı ince ve koyu,
  duvar kâğıdı sade ton; çim deseni daha seyrek, zemin 90 m pay ile ekranı doldurur.
- Dekor (`models.json room_decor`, `garden`): oda köşelerine saksı, bina çevresine çalı ve ağaç. Yalnızca görünüş;
  simülasyona ve yürüme ızgarasına girmez. Konumlar noktanın özetinden (hash) gelir, rastgele sayı üreteci kullanmaz.
Kare hızı: 60 çalışan, 5. seviye ofis, 3.27 ms ortalama (306 FPS).
Kapsam dışı: karakter modelleri, gün/gece döngüsü, masa lambası gibi iç mekân ışık kaynakları.

## K-113 — Oda içi ışıklar
Her masaya kodla çizilen küçük bir masa lambası (taban, kol, yeşil şapka, parlayan ampul) ve gölgesiz sıcak nokta ışığı;
listelenen odaların ortasına yumuşak tavan ışığı (`look.json interior_lights`, `src/world/office_lights.gd`). Yalnızca
görünüş. Düşük grafik kalitesinde kapanır (`quality.levels.low.interior_lights`). Masa lambası modeli yok; Tripo ile
bir model gelirse kodla çizilen lamba yerine o kullanılabilir.

## K-114 — Müşteri kartı ve taslağı olmayan pencereler
Müşteriler panelindeki ok artık işe yarıyor: kartın tamamı (ok dahil) "Müşteri kartı" penceresini açar
(`client_dialog.gd`): yıllık bütçe, beklediği puan (`ClientSystem.expectation`), ortalama puan, memnuniyet, güven ve
kampanya geçmişi (her satır raporunu açar). Müşteri kişiliği GDD 6.1'de "gizli, keşfedilebilir" olduğu için gösterilmez;
keşif mekaniği gelince buraya eklenir. Taslağı olmayan pencereler (skandal, ödül başvurusu, dönem, rakip teklifi,
matbaa pazarlığı, ihale daveti, oyun sonu, onay) taslakların ortak dilini kullanır: çizimli başlık kartı, bilgi şeridi
(`Cards.facts`), bölüm şeridi, seçenek kartları (`Cards.choice`), kaydırmanın dışında ayrı alt satır ve sağda yeşil
birincil düğme. Pencere boyları `ui_layout.json dialogs`. Sunum mini oyunu, kayıt yuvaları ve Bilgi Defteri zaten bu
dile yakın olduğu için dokunulmadı.

## K-115 — Ödül töreni taslak 21'e göre
Tören sahnesi taslaktaki gibi pencere kenarına kadar uzanır: köşelerde perdeler, başlık yanında defne dalları, kupa iki
yanında büyük defne dalları, konfeti ve ışıltılar, kırmızı halı üstünde kupa, derece kurdelesi, altında dal-yıldız süsü.
Ölçüler taslaktan (× 0.7655) `ui_layout.json ceremony_stage` içinde. Tek defne çelenginden sol / sağ yarısı ayrı dal
olarak kullanılır. Bronz ve kısa liste için ayrı kupa çizimi olmadığından gümüş kupa ve kurdele o derecenin rengiyle
boyanır (`tint`). Kurdele görseli taslaktakinden kısa olduğu için yatayda gerilir. Rakip ajanslar hücresinde taslaktaki
tuğla bina yerine paketteki küçük ofis çizimi (`kucuk-ofis`) var.

## K-116 — İnşa modunda duvar çekme, yıkma ve kapı
Orgo'nun kararı: binanın dış duvarları hariç tüm iç duvarlar (hazır oda duvarları dahil) eklenip silinebilir; duvar
metre başı ücretli; kapı ayrı araç; her ofiste açık.
- Veri: `state.build["wall_ops"]` sıralı işlem listesi ({op: add | remove | door, a, b}). `OfficeLayout` hazır iç
  duvarları üretir, sonra bu işlemleri sırayla uygular (`office_walls.gd`: her iç duvar düz bir çizgide aralık).
  Sıralı liste sayesinde "yık, sonra yeniden çek" ya da "kapıyı kapat" kendiliğinden doğru çalışır.
- Oda kapalılığı artık duvarlardan hesaplanır: bina kenarında olmayan her kenar en az biraz duvarla ve en fazla 2 m
  (`CLOSED_MAX_GAP`, bir kapı + pay) boşlukla çevriliyse oda kapalı. Hazır ofislerde sonuç eskisiyle aynı (testler).
  Kapalı oda isteyen etkiler, duvarı yıkılan odadan gelmez; duvar geri çekilince geri gelir.
- Kurallar: duvar düz (yatay/dikey), en az 1 m, 0,5 m ızgaraya oturur, binanın içinde, eşya/masa içinden geçmez,
  kimseyi kapatmaz. Yol kontrolü artık giriş kapısının ağzından başlar (önceden 0,6 m içeriden başlıyordu; girişin
  hemen önüne çekilen duvar yakalanmıyordu). Kapı 1,6 m; iki yanı eşyayla tıkalıysa açılmaz; yanında 0,4 m'den kısa
  parça kalacaksa boşluk duvarın ucuna uzar (direk gibi parça kalmasın).
- Para (`balance.json build`): duvar `wall_cost_per_m_1990` (150), kapı `door_cost_1990` (400), enflasyonla. Kendi
  çektiğin duvarı yıkınca güncel metre fiyatının yarısı geri gelir (ödenen tutar değil; basitlik için); hazır duvarı
  yıkmak bedava, iade yok; kapıyı kapatmak bedava. Taşınınca çekilen duvarların yarısı iade, duvar işlemleri sıfırlanır.
- Arayüz: inşa modunda "Duvarlar" sekmesi (Duvar, Kapı kartları; ikonlar elle çizilmiş SVG `wall.svg`, `door.svg`);
  silme aracı ve Del tuşu eşyadan sonra kapıyı, sonra iç duvarı kaldırır.
- Kapsam dışı: çapraz duvar, duvar rengi/kâğıdı seçimi, duvarı tutup taşıma.

## K-117 — Odak alanı önemini öğrenme (kampanya geliştirme, 1. aşama)
Orgo, Game Dev Tycoon'daki "++ ?" ipuçlarına benzer bir öğrenme istedi; tasarım GDT'yi kopyalamamalı. Hedef × odak alanı
önemi (`objectives.json focus_importance`) artık Bilgi Defteri'nde ayrı bir tablo (`objective_focus`). Kampanya bitince
oyuncunun belirgin biçimde öne çıkardığı ya da kıstığı alanlar öğrenilir: kaydırıcı payı faz ortalamasından en az 12 puan
sapan alanlar, en çok sapandan başlayarak en fazla 2 tane. Dengeli dağıtılmışsa %50 ihtimalle rastgele bir bilinmeyen alan
öğrenilir. Öğrenilenler raporda cümleyle, faz ekranında kaydırıcının yanında işaretle (+++ … −−−; bilinmeyen "?")
görünür. Sayılar `balance.json research.focus_learn_*`. Puanlamaya etkisi yok; yalnızca bilgi.

## K-118 — Görev panosu: çalışan başına alan payları ve iş yükü (kampanya geliştirme, 2. aşama)
Orgo, çalışanların odak alanlarına atanmasını ve %100'ü aşan yükte verimin düşmesini istedi; tasarım Game Dev
Tycoon'a benzememeli. GDT'deki "her alana tek kişi" modeli seçilmedi: plaza katında 30 kişilik ekipte çoğu kişi boşta
kalırdı ve dengenin temeli (ekip büyüdükçe artan puan) bozulurdu.
- Faz başında kaydırıcılar yerine görev panosu var: satırlarda ekip, sütunlarda fazın üç alanı. Hücreye sol tık
  kişinin zamanının %25'ini o alana verir, sağ tık geri alır. Kişinin yükü payların toplamı, en çok %200.
- Üretim: kişi alan başına `payı × yük^(−0.6)` ile üretir. %100'e kadar aynı; %200 yükte toplam üretim ×1.32,
  kişi başı verim ×0.66. Enerji kaybı `yük^1.5` (%200'de ×2.83), hata riski `yük × (1 + 0.8·(yük−1))`.
  Görevsiz ekip üyesi o fazda dinlenir.
- Odak payı (GDD 7.4 F puanı ve K-117 öğrenmesi) ekibin alana verdiği toplam emektir; ayrı kaydırıcı yok.
- Herkes %100 verip paylar kaydırıcılarla aynıysa üretim birebir eskisiyle aynı (test). Botlar ve eski kayıtlar plan
  olmadan eski yoldan çalışır, denge raporu bu yüzden değişmez.
- Otomatik dağıtım: ekip 3'ten azsa herkes eşit/kaydırıcı paylarıyla; büyük ekipte herkes en güçlü alanına %100, boş
  alan kalmaz. Sayılar `balance.json workload`.

## K-119 — Prodüksiyon ekipmanı ve kiralama (kampanya geliştirme, 3. aşama)
Orgo kamera, drone, ışık, stüdyo kiralama gibi kampanya araçları istedi. `data/equipment.json`'da 14 satın alınabilir
ve 4 kiralık kalem var: kamera kuşakları (VHS 1990 → 4K 2016), fotoğraf, ışık, ses, yeşil perde, drone (2014); stüdyo
günü, film ekibi, drone ekibi (2012), helikopter çekimi (2013'e kadar).
- Etki yalnızca prodüksiyon odak alanında: `1 + Σ (grubun en iyisinin bonusu × kanal uygunluğu)`, üst sınır +%50.
  Kanal uygunluğu, kampanyanın medya karışımında ekipmanın işine yarayan kanalların payı (`balance.json
  equipment.needs`: video, photo, audio, visual). Her gruptan yalnızca en iyisi sayılır; eski kuşak "Daha iyisi var".
- Satın alınanların aylık bakımı var (aylık giderlere eklendi); satış bugünkü fiyatın %30'u.
- Kiralıklar prodüksiyon fazının panosunda seçilir, bedeli faz başlarken ödenir, yalnızca o kampanyaya sayılır.
- Botlar ekipman almıyor; denge raporu değişmedi. Ekipmanın gücü (+%5…25, prodüksiyon alanında) playtest'te izlenecek.
- `simulation.gd` 400 satırı geçtiği için faz girişleri `PhaseInput`'a taşındı.

## K-097 eki — plaza nakit şartı denendi, geri alındı
Orgo plaza katının nakit şartını ₺15M→₺12M indirmeyi onayladı. 200×30 koşuda plaza yine Y17'de kaldı, yani darboğaz
şart değil; bot taşınmayı taşınma bedeli ve plaza kirasını güvenle karşılayacak nakde ulaşınca yapıyor. Değişiklik
etkisiz olduğu için şart GDD 12.1'deki ₺15M'ye geri alındı. Plazayı öne çekmek için taşınma bedeli ya da kira
konuşulmalı.

## K-120 — Fazlar arası mini oyunlar ve ekibin 3 taslağı
Orgo oyunu karmaşıklaştırmadan eğlendirmek istedi: fazlar arasındaki beklemelerde 3–5 saniyelik, kanala özgü küçük oyunlar.
Oyuncu bunlarla puan kasmak zorunda kalmamalı.
- Puana etkisi en çok %5: `ham puan × (1 + 0,05 × kanal oyunlarının ortalama başarısı)`. Kampanya başına 2 kanal oyunu
  (1. ve 2. fazın başında); atlamak ya da kaçırmak yalnızca bonusu kaybettirir, ceza yok. Botlar oynamaz; denge raporu
  değişmez.
- Hangi oyun: 1. fazda ana kanalın oyunu (`by_channel`, yoksa `by_category`, yoksa havuzdan), 2. fazda havuzdaki
  sonraki oyun. İlk havuz: radyo dalgası (üç parçayı sırayla tıkla), billboard (araba ilanın önündeyken tıkla), gazete
  (ilanı boş kutuya sürükle). Yeni oyunlar havuza eklenecek.
- 3. fazın başında (kreatif bitti) ekibin 3 taslağı: `DraftArt` arka plan + ürün + efekt + slogan + marka çizer;
  görseller `assets/minigame/` (`art/mini_oyun_gorselleri.md`). Seçilen taslak `setup.draft`'a yazılır, ofis
  duvarındaki poster ve sokaktaki billboard (KeyVisual) onu birebir çizer. Puana etkisi yok; "Ekibe bırak" ilkini seçer.
- Oyun zamanı faz başında zaten durduğu için mini oyun da zaman durmuşken oynanır; süre çubuğu 5 sn, "Atla" var,
  Ayarlar → Oyun'dan tamamen kapatılabilir. Sayılar `balance.json minigames`.
- Önizleme: `godot --path . res://tools/minigame_preview.tscn --resolution 760x470 -- --out=<klasör>`.

## K-121 — Mini oyunlar kendi penceresinde; 6 yeni prova, tam görsel seti
Orgo ChatGPT'den örnek ekranlar getirdi ("fikir alabilirsin"): her mini oyun ayrı bir "… provası" penceresi.
- Pencere (`MinigameDialog`, ui_layout `dialogs.minigame` 700×560): başlıkta oyunun adı ve ikonu, altında
  "Müşteri | Kanal", tek cümlelik görev, oyun alanı (620×320), altta saat, "Kalan süre 04,3 sn", süre çubuğu, Atla.
  Faz başında ana ekran kendiliğinden açar; olay penceresi varsa önce o kapanır. Kampanya panelindeki gömülü oyun
  kaldırıldı (kaydırma sorunu kökten çözüldü).
- Sıra: 1. fazda strateji provası (hedef kitle; açık hava, etkinlik ve sponsorlukta konum), 2. fazda kanalın provası,
  3. fazda taslak seçimi. İki prova aynı olmaz.
- Yeni provalar: kurgu (TV/sinema/video: üç sahneyi Giriş-Ürün-Çağrı sırasına koy), akış (sosyal/dijital/influencer:
  kayan akışta kendi gönderini yakala), sponsorluk (rozeti formanın göğüs alanına sürükle), açılış (etkinlik: işaret
  yeşil bölgedeyken "Kes"), hedef kitle (brief'in kitlesine uyan kişileri seç), konum (gerilla/PR ve strateji: en
  kalabalık iğneyi seç). Billboard'a yolda yeşil "doğru an" bölgesi ve "Göster" düğmesi eklendi. Radyo, Orgo'nun
  isteğiyle üç parçayı sıraya koyma olarak kaldı.
- Tam görsel seti (67 dosya): 35 sektörün ürünü, 8 arka plan, 8 efekt, 14 parça. Taslaklarda arka plan ve efekt
  sektörün ton grubuna göre seçilir (`minigames.art_by_tone`); koyu zeminde slogan açık renk; efektler türüne göre
  yerleşir (rozet köşede, ışın ve sıçrama ürünün arkasında, buhar üstünde).

## K-122 — Menü pencereleri kaydırılmaz, içerik küçülerek sığar (2026-11-14)
- **İstek (Orgo):** "Ar-Ge ekranı ortalı değil, sağa doğru genişliyor. Panelleri kaydırmak zorunda olmadan boyutları küçülterek sığdıralım."
- **Neden sağa taşıyordu:** Ar-Ge'deki odak tablosu (K-117) 9 sütunluydu ve pencereden geniş kaldı. Pencere de yalnızca sağa büyüyebiliyordu.
- **Karar:**
  - Pencere boyutları taslaktaki gibi sabit kalır (içeriğe göre boy değiştirme daha önce reddedilmişti).
  - İçerik taşarsa `FitScaler` onu orantılı küçültür. En küçük ölçek `ui_layout.json fit_min_scale` = 0,72; yazı bunun altında okunmaz hale geliyor.
  - İçerik bu ölçekte de sığmazsa kaydırma son çare olarak kalır.
  - Pencere iki yana da büyür, yani her durumda ortada durur.
- **Ölçekle sığmayacak kadar uzun paneller bölündü:**
  - **Ar-Ge:** üç sekme (Araştırmalar / Sektör uyumu / Odak önemi). Araştırma listesi sayfalı, sayfa başına `research_per_page` = 3 kart; açılışta ilk bitmemiş araştırmanın sayfası gelir. Odak tablosu çevrildi: satırlar odak alanları, sütunlar hedefler.
  - **Finans:** görünüm sekmeleri (Özet / Banka kredisi / Matbaalar). Dönem sekmeleri yalnızca Özet'te görünür. Kısa açıklama bilgi işaretinin ipucuna taşındı.
  - **Araçlar:** alanlar iki sütunda, satırlar tek satır (uzun ad ve durum, üzerine gelince ipucu olarak çıkar). Sekmeler bilgisayar satırının sağında.
  - **Kampanya (emek dağılımı):** önem işareti adın yanına alındı, satır araları sıkılaştı.
- **Taslaktan sapma:** Ar-Ge ve Finans taslakları (17, 16) tek uzun sayfaydı ve kaydırılıyordu; sekmeler taslakta yok, kaydırmayı kaldırmak için eklendi.
- **Ek (2026-11-15, genel tarama):**
  - Küçülterek sığdırma açılır pencerelere de uygulandı (`modal_frame`). Altbilgi düğmeleri için `UiUtil.modal_outer`.
  - İngilizce Kampanya ve Ofis pencerelerinde oyun çöküyordu. Ölçek iki değer arasında gidip geliyordu: küçülünce metin daha az satıra kırılıyor, içerik kısalıyor, büyüyünce yine taşıyordu. Kaydırma çubuğu da belirip kayboluyordu. Çözüm:
    - Hemen geri alınan büyütme hatırlanır ve tekrar denenmez.
    - Kaydırma çubuğu ancak 24 piksel boşluk açılınca kalkar.
    - Ölçek ardışık karelerde 8 kez değişirse artık yalnızca küçülür.

## K-123 — Genel tarama düzeltmeleri (2026-11-15)
- **Çeviri:** `UI_PITCH_PREP` iki kez tanımlıydı ve kısa "Hazırlık" etiketi, gelen kutusundaki dört değişkenli satırı eziyordu. Kısa olan `UI_PITCH_PREP_SHORT` oldu. Mükerrer `UI_WEEKS` silindi.
- **3D masa ataması:** `OfficeWorld.allocate_desks` her çalışana ayrı masa verir. Masası olmayan kişi dinlenme alanında, o da yoksa kapının yanında bekler. Eskiden masa sayısı aşılınca ya da masa silinince herkes 0 numaralı masaya gidiyordu.
- **Mutfak tezgâhı:** Ortada tek lavabolu dolap, yanları düz tezgâh (`models.json kitchen_sink.counter_color`). Eskiden her modül lavaboydu.
- **Gri beton alan:** Hata değil. Henüz türü seçilmemiş "boş oda" (inşa modunda çevrilir).
- **Puan dökümü:** Mini oyun çarpanı artık dökümde de görünüyor.
- **Bilinçli olarak dokunulmadı (Orgo'nun kararı):**
  - Bilgili botun ortalama puanı Y3'te 7,9, Y10'da 6,8. Hedef puan "en iyi işinin %5 üstü" olduğu için oyun yıllar içinde zorlaşıyor; bu, Game Dev Tycoon tarzı bilinçli bir tasarım. Çözüm M11'e bırakılmıştı.
  - Botun ekibi yavaş büyüyor (Y10'da 8 kişi). Bu botun işe alma kuralı, oyunun sınırı değil.

## K-124 — Geç oyun puan düşüşü yumuşatıldı (2026-11-15)
- **İstek (Orgo):** "Şimdi yumuşat."
- **Mekanizma:** Hedef puan, iki şeyin büyüğü: dönemin taban beklentisi (`era_base × era_growth^yıl`) ya da "en iyi işin × 1,05". En iyi iş her yıl yalnızca %10 unutuluyordu; ajans büyüdükçe çıta işin kendisinden hızlı yükseliyordu.
- **Değişiklik (`balance.json score`):**
  - `best_yearly_decay`: 0,10 → 0,25. Eski rekor daha çabuk unutulur; rastgele oynayanı kayırmaz.
  - `era_growth`: 1,06 → 1,05.
- **Denenen diğer seçenekler (60 koşu):**
  - `beat_best_factor` 1,0: düşüş azalmadı.
  - Yalnızca `era_growth` 1,04: rastgele oyuncuyu da kayırdı, puan farkı 2,5'e indi.
  - `best_update_lerp` düşürmek: puanlar genel olarak şişti, düşüş sürdü.
- **Sonuç (200 koşu, önce → sonra):**

  | Ölçü | Önce | Sonra |
  |---|---|---|
  | Bilgili bot Y3 → Y10 | 7,91 → 6,78 (−1,13) | 8,18 → 7,37 (−0,81) |
  | Ortalama puan | 7,10 | 7,59 |
  | Puan farkı (M1) | 2,60 | 2,88 ✓ |
  | Rastgele botun ilk 3 yılda iflası | %24 | %24,5 ✓ |
  | İlk ödül (bilgili bot) | %53, Y6 | %75, Y6 (hedef Y5–Y8) |
  | Bilgili botun 10 yılda iflası | %7,0 | %7,5 |
- Düşüş tamamen kalkmadı; oyun hâlâ yıllar içinde zorlaşıyor (tasarım bunu istiyor). Kalan kısım M11'de (bina katı, eşzamanlı kampanyalar).

## K-125 — Arayüz gözden geçirmesi (UI-4, 2026-11-15)
- **İstek (Orgo):** "UI'ı tekrar gözden geçir, hataları ve kötü duranları kontrol et" → "Hepsini yap".
- **Hatalar:**
  - İkon paketindeki 55 görselin üst/sağ kenarında komşu ikondan kalan parçalar vardı (logoların üstündeki çizgiler). Temizleyen araç: `tools/clean_icons.gd`. Alt kenar bilerek taranmıyor; ampulün dibi, satranç atının kaidesi gibi ikona ait ayrık parçalar orada. `bilgi.png` (altı kesik daire) yeniden çizildi; "i" saydam oyuk, böylece renge boyansa da görünüyor.
  - İlk ipucu balonu anlattığı hız düğmelerini örtüyordu; hedef üst çubuktaysa balon çubuğun altında çıkar.
  - Ofis penceresi küçülmeye rağmen sığmıyordu. Kalite dökümü çubuğun ipucuna taşındı; "Oda etkileri" satırı yalnızca etki varsa çıkıyor.
  - Araçlar'da iki sütun dengesizdi; alanlar satır sayısına göre kısa sütuna ekleniyor.
  - Türkçede ondalık virgül: `UiUtil.num`, `UiUtil.score_text`. Puan, çarpan, süre ve kalite metinleri artık "7,4" biçiminde. Hata ayıklama dökümü (BD_LINE1–4) noktalı kaldı.
  - Yankılar kartlarında puanlar hizalı (başlık yüksekliği sabit).
  - Finans grafiğine ay adları ve boşken "Henüz gelir yok" eklendi.
  - İnşa paletinde çizimi olmayan 8 eşya, 3D modelinden üretilen küçük resimle görünüyor (`tools/furniture_thumbs.gd` → `assets/ui/thumbs/`). Uzun adlar iki satıra iniyor.
- **Görünüş:**
  - Boş durumlar (`Cards.empty_state`): Raporlar, Gelen Kutusu, küçük ekip. Rapor listesi kartlara çevrildi.
  - Pitch penceresi kart dilinde: bilgi şeridi, ipucu etiketleri, seçim kartları; sonuçta bizim çubuğumuz kiremit, kazananınki yeşil.
  - Ekipman sekmesi: gruplar (Kamera, Fotoğraf…) görselli, iki sütunda. Her grupta sahip olunanlar ve alınabilecek en iyi bir tane gösteriliyor. Kiralıklar etiket olarak.
  - Olaylarda araştırmayla açılan seçenek köşeli parantez yerine etiketle gösteriliyor.
  - Karakter ekranı: önizleme kartı ızgarayla aynı boyda. Geçmiş kartlarında iki satırlık ad resmi küçültmüyor. Stat etiketleri düğmelere yapışmıyor.
  - Bildirimlerde en fazla 3 kart. Para değişim yazısı para kutusunun altında.
  - Konum provasında harita ortada. Sponsorluk rozeti büyüdü, marka adı dairenin içinde kalıyor.
  - Müşteri logoları hep aynı açık zeminli kutuda.
- **Taslaktan sapma:**
  - Bildirim genişliği taslaktaki gibi kaldı (176 px); yalnızca sayısı azaldı.
  - Pitch penceresinin taslağı yok; diğer pencerelerin dili uygulandı.
- `ui_util.gd` 400 satırı aşınca modal iskeleti `ModalFrame`'e taşındı.

## K-126 — Steam tanıtım videosu (fragman) (2026-11-17)
- **İstek (Orgo):** "Steam için tanıtım videosu, oyun içi gerçek görsellerle." Seçimleri: yazılar yalnızca Türkçe; müziği kendisi bulacak; MP4'e dönüştürme Premiere ile.
- **Yöntem:** Ekran kaydı yok. `tools/trailer/trailer.gd` sabit tohumlu (11) bir oyunu sahne sahne oynatıyor, kamerayı yönetiyor, pencereleri açıyor; Godot Movie Maker kare kare kaydediyor (1920×1080, 30 fps, ~68,6 sn). Yazı kartları ve geçişler `TrailerOverlay`'de, oyunun kendi kâğıt etiket diliyle (MenuArt.tape). Metinler `strings.csv TRAILER_*`.
- **Sahneler:** açılış logosu → garaj → brief ve sihirbaz → strateji provası → kanal provaları (billboard, TV kurgusu, sosyal akış) ve taslak seçimi → yankılar → 2011 dönem geçişi, büyük ofis, inşa modu → Altın Elma töreni → sokaktaki billboard'da seçilen taslak → kapanış (istek listesi).
- **Fragman için yapılan sahnelemeler (oyuna etkisi yok, yalnızca bu çalışmada):**
  - Yankı puanı 8,6'ya yazılıyor.
  - Ajans 2011'e ve 3. ofise ileri sarılıyor, ekip ve eşyalar ekleniyor.
  - Tören sahte bir sonuçla açılıyor.
  - Bildirimler ve para uçuşu gizli, ses kapalı.
- **Kayıt:** `tools/trailer/record.bat`. Kayıt modu pencere boyutunu kullanıyor. Windows %120 ölçeklemede pencere 1600×900'e düşüp görüntü büyütülüyordu; kayıt süresince `override.cfg` ile pencere 1920×1080, kenarlıksız ve yüksek DPI'a duyarlı yapılıp sonra siliniyor.
- **Dönüştürme:** Premiere'de ayrı proje (`marketing/trailer/raw/ajans_tycoon_trailer.prproj`), Media Encoder "H.264 – 01 Match Source High bitrate" (gerçek MP4, mp42).
  - "H264 Match Source" adlı öbür hazır ayar QuickTime kabı üretiyordu, kullanılmadı.
  - Media Encoder'a doğrudan gönderme (encode_file) hata verdi.
- **Depoya girmeyenler:** MP4 (121 MB, GitHub'ın 100 MB sınırı), ham AVI ve anahtar kareler; hepsi yeniden üretilebilir. Steam için seçilen 7 ekran görüntüsü `marketing/steam/` altında depoda.
- **Müzik:** yok; Orgo ticari lisanslı bir parça verecek. Gelince kurgu vuruşa göre hizalanacak ve lisans `art/audio_log.csv`'ye yazılacak.

## K-127 — Görsel elden geçirme: mini oyunlar, kampanya penceresi, okunurluk, ofis (2026-11-17)
- **İstek (Orgo):** "Sırayla başla, yaptıktan sonra eleştirel gözle kontrol et, sonra tekrar düzelt."
- **Mini oyunlar (MG-2):**
  - Her oyun kendi sahnesinde. `MinigameGame.stage(bg)`: zemin resmi oyun alanını kaplar, köşeleri yuvarlak; ince çerçeve var.
    - Hedef kitle: sokak
    - Harita ve gazete: masa üstü
    - Billboard: gökyüzü
    - Kurgu ve taslak: stüdyo
    - Sponsorluk: çimen saha
    - Açılış: dükkân önü
  - Ses provası koyu bir ses düzenleme masası olarak çiziliyor: zaman çizelgesi, renkli klipler, "YAYINDA" ışığı.
  - Bitişte büyük sonuç mührü: "Harika!", "Fena değil" ya da "Kaçtı!", başarıda ışın patlamasıyla. Doğru hamlede yeşil parlama, yanlışta sarsılma.
  - Oyun alanı 620×320'den 640×360'a çıktı; pencerenin altındaki boşluk kullanılıyor.
  - Kurgu sahneleri anlamlı: giriş "… sunar", ürün masada, çağrı "Hemen dene" düğmesiyle.
  - Billboard: yol şeridi büyütüldü, ilan okunuyor. Geniş alanda taslak yan yana düzende çiziliyor, marka etiketi gizleniyor.
  - Taslak kartlarında sloganın arkasında yarı saydam zemin var. Marka etiketi adın uzunluğuna göre genişliyor.
- **Kampanya penceresi (CP-2):**
  - `PhaseTracker`: üç basamak, biten basamak işaretli, şimdiki basamak ilerleme ve kalan gün gösteriyor.
  - `CampaignLive`: büyük sayaçlar yukarı sayıyor, "+n" yükseliyor, hata kırmızı.
  - Kampanya yokken boş durum gösteriliyor. "Yayında" bölümü yalnızca doluyken görünüyor. Emek panosunun açıklaması ipucuna taşındı.
- **Okunurluk (RD-1):**
  - Araçlar: alan başına sahip olunanlar ve alınabilecek en yeni bir araç; kalanlar "+N seçenek daha" ile açılıyor. Yazı 1 punto büyük, sütunlar en uzun alandan başlayarak dengeleniyor.
  - Ofis: oda etkileri tek etikette, ayrıntısı ipucunda.
  - **Kalan:** Geç oyunda çok sayıda araca sahip olunca Araçlar hâlâ küçülüp kayabiliyor. Asıl çözüm araçları sekmelere bölmek; ayrı bir iş.
- **Ofis (OF-2):**
  - `DeskLayout`: karşılıklı masa adaları; eskiden tek yöne bakan sıralar sınıf gibiydi.
  - Masa adedi eski dizilişle aynı, çünkü oda konforu ve masa kademesi maliyeti masa sayısına bağlı.
  - Çiftler birlikte doluyor. Adalar odada ortalanıyor; ters masada sandalye, ekran ve lamba aynalı.
  - Boş oda sıcak ahşap zeminli (eskiden soğuk beton). Açılış kamerası biraz daha yakın (`frame_factor` 1,02).
  - Not: Eski kayıtlarda yerleştirilmiş eşyalar yeni masa konumlarıyla çakışabilir.

## K-128 — Tören kurdelesi ve perdeler (2026-11-18)
- **İstek (Orgo):** Kurdeledeki derece yazısı ("Altın Ödül") ortada değildi, kavisli değildi ve yeşildi. Perdeler köşede değil yanlardaydı, üstlerinde beyaz boşluk vardı.
- **Kurdele yazısı:** Yeni `ArcText` (src/ui/widgets/arc_text.gd), harfleri kurdelenin kavsine uyan bir yaya tek tek dizer.
  - Yazı beyaz; çevresinde kurdele renginin koyusu ince bir kontur ve yumuşak bir gölge var.
  - Taslakta yazı yeşildi; Orgo'nun isteğiyle beyaz yapıldı.
  - Ölçüler `ui_layout.json ceremony_stage`: `ribbon_text_y`, `ribbon_text_h`, `ribbon_text_size`, `ribbon_text_radius`.
- **Perdeler:** Çizimin boş kenarı atılıyor ve perde sahnenin üst köşelerine yapıştırılıyor. Çizimin düz kesik alt ucu aşağı doğru saydamlaşıyor (`curtain_fade`).

## K-129 — Uydurma adlar yenilendi (2026-11-18)
- **İstek (Orgo):** Parodi adlar, gerçek adlara daha yakın ve daha esprili olanlarla değiştirildi.
- **Ad değişiklikleri:**
  - **Bilgisayarlar:**
    - Elmacık Macintosh → Pear Techintosh
    - Elmacık G4 → Pear G4
    - iMak → PMac
    - M-çip Pro → P-Chip Pro
  - **Yazılımlar:**
    - TabloPro → Nitrosoft Newcel
    - SlaytUstası → Nitrosoft StrongPoint
    - KelimeUstası → Nitrosoft World
    - Yazgan AI → ChatTNT
    - PixelShop → Abode Photostore
    - Vektörel → Abode Vectorator
    - Kanvaz → Kamva
    - Figmo → Digma
    - Hayalci AI → TopJourney
    - SayfaUstası / InDizayn → Abode OutDesign
    - Kurgu Pro → Abode Premium Pro
    - EfektSonrası → Abode Before Effects
    - Kübik 3D → Theatre 4D
    - Video AI → Tricksfield
    - AnketPro → SurveyCappybara
    - Gooble Analitik → Gooble Analytics
    - SosyalPanel → Tootsuite
    - Slak aynen kaldı.
  - **Platformlar:**
    - Gooble Kelime → Gooble Abs
    - YouTüp → YourTube
    - FaceBuk → FaceNook
    - Cıvıl → tweakker
    - InstaFoto → Instagraph
    - TikTak → TickTock
    - LinkedOut aynen kaldı.
  - **Ödüller:**
    - Etkin Ödülleri → Elfie
    - Kıyı Aslanları Festivali → Cammes Cats
    - Altın Elma aynen kaldı.
  - **Matbaalar:**
    - Ucuzcu Ofset → Köşebaşı Ofset
    - Renkli Baskı → Baskılı Renkler A.Ş.
  - **Müşteri:** Lezzetçi Köfte → HayalEt Köfte.
- **Dil:** Marka adları iki dilde de aynı.
- **Değişmeyenler:**
  - Kimlikler (id) değişmedi, eski kayıtlar açılır. Eski kayıtta müşteri adı zaten yazılı olduğundan orada "Lezzetçi Köfte" kalabilir.
  - GDD tablolarındaki eski adlar tarihçe olarak bırakıldı; geçerli adlar `localization/strings.csv`'de.
- **Araçlar penceresi:** Uzun adlar artık kesilmiyor; yer daralırsa durum yazısı kısalıyor.

## K-130 — Parodi logolar (2026-11-18)
- **İstek (Orgo):** Uygulama ve platform logoları gerçek logoları akla getirsin, ama onlar olmadığı belli olsun.
- **Nasıl üretiliyor:** Logolar kodla çiziliyor; elle çizilmiş resim yok.
  - Çizim kodu `tools/logos/`: `LogoCanvas` → `LogoTools` → `LogoSocial`.
  - `logo_maker.tscn` bunları `assets/ui/icons/logo-*.png` olarak kaydediyor (256 piksel).
  - Gerekçe: renk ya da şekil tek satırla değişiyor ve hepsi aynı tarzda kalıyor.
- **Kural:** Gerçek logonun rengi ve genel düzeni korunuyor; adın şakası çizime giriyor. Örnekler:
  - Abode'da harflerin üstünde ev çatısı.
  - Nitrosoft'ta dört renkli pencere yerine dört renkli alev.
  - YourTube'da macun tüpü, Pear'da armut.
  - tweakker'da İngiliz anahtarı, TickTock'ta çalar saat, LinkedOut'ta "in" yerine "out".
  - Survey Cappybara'da kapibara, Gooble Abs'te dambıl.
- **Marka hakkı riski:** Gerçek logo çizimi hiçbir yerde birebir kopyalanmadı.
- **Nerede görünüyor:**
  - Araçlar penceresinde her yazılımın satırında (`ui_layout.json tool_art`). Sahip olunmayan logo soluk.
  - Kampanya kanal seçiminde platform kanallarında (`channel_art`).
  - Logosu olmayan araçlarda (defter, daktilo vb.) genel alet ikonu kalıyor.
  - Araçlar penceresinin bilgisayar başlığında Pear logosu, monitörün ekranında açılış logosu gibi duruyor (`hardware_art.badge`).

## K-131 — İnceleme 1. aşama: ilk açılış ve ilk dakikalar (2026-11-19)
- **İlk brief garantisi:** İlk brief artık 1. haftanın sonunda geliyor ve 8 hafta geçerli (diğerleri 2 hafta).
  - Eskiden brief'in gelmesi tamamen şansa bağlıydı. 200 denemede ortanca 5 hafta, en kötü durumlarda 15–30 hafta sürüyordu; 1× hızda bu 45–90 saniye boş oda demek.
  - 2 hafta, 1× hızda yalnızca 6 saniye; ipucunu okuyan yeni oyuncu ilk işini kaçırabiliyordu.
  - Ayarlar `balance.json`: `briefs.first_brief_week` ve `first_brief_expiry_weeks`. Garanti, başlangıç müşterilerinin ilkinden geliyor.
- **Denge etkisi (100 koşu):** Rastgele botun ilk 3 yılda iflas oranı %22'den %15'e düştü; M1 hedefi %20–40.
  - Yeni oyuncuyu ilk dakikada boşlukta bırakmamak daha önemli görüldü. Hedefe dönmek istenirse ilk brief'in ücreti düşürülebilir.
  - Bu karar Orgo'nun onayına sunuldu.
- **Açılış kamerası:** Bakılan nokta binanın uzak tarafına biraz kayıyor (`look.json camera.far_shift` 0,06). Arka duvardaki masalar artık üst çubuğun altında kalmıyor.
- **Ajans kurma ekranı:**
  - Ajans adı ve kurucu adı kutularının yanında rastgele ad öneren bir düğme var. Öneri listeleri `names_tr.json` / `names_en.json` içinde (`agency_prefixes`, `agency_words`); kurucu adı seçilen görünüşün cinsiyetine uygun.
  - Bu öneri oyun başlamadan yapılan bir kozmetik seçim; simülasyonun tohumlu rastgeleliğini kullanmıyor.
  - Geçmiş açıklamaları oyundaki etkiyi söylüyor; seçili geçmişin en yüksek iki stat'ı yeşil gösteriliyor.

## K-132 — İnceleme 2. aşama: kampanya kurma (2026-11-19)
- **Görselli seçim paneli:** Kampanya penceresindeki seçenek açılır menüleri kaldırıldı.
  - Kapsanan seçenekler: baskı ürünü, kalite, dağıtım, matbaa, billboard lokasyonu ve süresi, TV kuşağı ve spot süresi, dijital teklif ve hedefleme, gerilla fikri, etkinlik mekânı, catering, davetliler, influencer.
  - Her biri bir düğme: küçük çizim, "Başlık: seçili" yazısı ve ok. Basınca `OptionPickerDialog` açılıyor; seçenekler çizimli kartlar, seçince kapanıyor.
  - Çizimler kodla (`OptionArt`, `OptionArtMedia`; tasarım alanı 120×84). Hepsini görmek için `tools/option_art_sheet.tscn`.
  - Adet (sayı kutusu) ve prova (onay kutusu) açılır menü olmadığı için aynı kaldı.
- **Bütçe payı çubuğu:** Birden çok kanal varken bütçeyi kanallar arasında böldüğü için kaldı, ipucuyla açıklandı. Tek kanalda anlamı olmadığı için gizli.
- **Prova eklenince kayma:** Uzayan maliyet yazısı artık satıra sarılıyor; pencere genişlemiyor.
- **Pazarlık sahnesi (`NegotiationStage`):**
  - Solda kurucu, sağda matbaanın temsilcisi (`ui_layout negotiation_stage.reps`), arada pazarlık masası.
  - Teklifte kurucu öne eğilip konuşuyor.
  - Retle temsilci başını sallıyor; ilişki zedelenince kızarıyor.
  - Bozulunca sinirlenip elini çekiyor, ortada çarpı çıkıyor.
  - Anlaşınca eller ortada buluşup sallanıyor, ikisi de zıplıyor ve ışıltı çıkıyor.
  - Replikler `UI_NEGO_SAY_*` (her durum için birkaç çeşit).
- **Brief süresi:** 2 haftadan 4 haftaya çıkarmak denendi (100 koşu); kaldı.
  - Bilgili botun 10. yıl kasası %50 arttı ve büyük ofise taşınma 10. yıldan 9. yıla indi (hedef 12–16). Ekonomi fazla hızlanıyordu.
  - Süre 2 hafta kaldı; yeni oyuncu için ilk brief 8 hafta (K-131).

## K-133 — 3A: Görev planı (Game Dev Tycoon tarzı ağırlık ve atama) (2026-11-19)
- **İstek (Orgo):** Görev çubukları geri gelsin. Görev ağırlığı seçilsin, her göreve tek kişi atansın, kişinin yükü atandığı görevlerin ağırlıkları toplamı olsun (üç fazda %40 → %120, fazla çalışma). Küçük işte ve tek başınayken atama/yük olmasın.
- **Plan kampanyanın başında bir kez yapılıyor (`TaskPlanDialog`):** Sihirbazdaki "Kampanyayı başlat" bu pencereyi açıyor.
  - Üç faz yan yana; her görevin ağırlık çubuğu var, fazın üç görevi oranlanıyor.
  - Atamalı işte her görevde bir kişi düğmesi var; basınca ekip portreleri, göreve uygunluk ve yükle açılıyor.
  - Altta herkesin kampanya yükü yazıyor. Prodüksiyon fazının kiralıkları da burada seçiliyor.
  - Faz sürerken pencere açılmıyor; faz başında yalnızca mini oyun bekleniyor. Mini oyunlar Ayarlar'dan kapalıysa beklenmiyor.
- **Sim (`TaskPlan`, `setup.assign`):**
  - Kişi yalnızca atandığı görevlerde üretir; görevin payı ağırlığın 3 katı. Üç kişi birer %33'lük görevle tam gün çalışır.
  - Fazla çalışma (verim ve hata) kampanya yükünden hesaplanıyor; enerji fazdaki yoğunluğa göre azalıyor.
- **Atama ne zaman açılıyor:** Orta/büyük işte ve en az 3 kişilik ekipte (`workload.assign_sizes`, `assign_min_team`).
  - Gerekçe: dokuz görevin toplam yükü her zaman %300. İki kişilik ekip ne yaparsa yapsın kişi başı %150 yüklü olurdu.
  - Küçük işte ve 1–2 kişide eski yol: herkes her görevde ağırlık payıyla çalışıyor, yük sayılmıyor.
- **Otomatik dağıtım:**
  - Görevler ağırdan hafife sıralanıyor. Her görev, o fazda görevi olmayan ve yükü %100'ü aşmayacak kişilerin en uygununa veriliyor.
  - Eşit ağırlıkta üç kişi tam %100'er yük alıyor.
- **Eski yol korundu:** Botlar, denge aracı ve eski kayıtlar için faz başı kaydırıcı/pano (K-118). Denge sayıları bu yüzden değişmedi.

## K-134 — 3B: Faz sürerken canlı izleme (2026-11-19)
- **Kampanya şeridi (`CampaignStrip`):** Saat kutusunun hemen altında ince bir şerit.
  - Gösterdikleri: müşteri, faz ve fazın kalan günü, dört sayaç (Strateji, Kreatif, Teknik, Hata), kampanyanın ilerleme çizgisi.
  - Basınca kampanya penceresi açılıyor. Pencere açıkken (aynı bilgi orada) gizleniyor. Ölçüler `ui_layout campaign_strip`.
- **Puan baloncukları (`PointBubbles`):** Her gün, o fazda çalışan kişilerin başından günün katkısı "+n" olarak çıkıyor; önce yükseliyor, sonra şeritteki sayaca uçuyor ve sayaç zıplıyor.
  - Artış, çalışanlara fazdaki yoğunluklarına göre bölünüyor (atamasız işte eşit). Hata olunca kırmızı "!" hata sayacına uçuyor.
  - Aynı anda en çok 14 baloncuk oluyor. Karakter ekranda değilse yalnızca sayaç kıpırdıyor.
- **3B ofisteki eski baloncuklar kalktı:** Rastgele "S/K/T" harfleri ve "!" yerine artık bu baloncuklar var. Seviye atlama yıldızı duruyor.
- Oturan karakterin başı daha alçakta hesaplanıyor (`OfficeCharacter.head_height`).

## K-135 — 3C: Üretim, rötuş ve teslim düğmesi (2026-11-19)
- **İstek (Orgo):** Kampanya bitince "Kampanyayı bitir" düğmesi çıksın; basılmazsa ekip hataları gidersin. Süre yetiyorsa hatalar giderilince, yetmiyorsa hatalarla yayınlansın.
- **Süre ikiye ayrılıyor:** Planla başlayan kampanyada süre üretim (%75) ve rötuş (%25) (`production.polish_share`).
  - Fazlar üretim süresine yayılıyor.
  - Üretim aynı toplam işi kısa sürede çıkarıyor: günlük puan ve hata zarı süre oranıyla hızlanıyor. Toplam puan ve hata eskisiyle aynı, denge değişmiyor (test ediliyor).
- **Rötuş:** Yeni puan gelmiyor. Her gün her müsait ekip üyesi, dikkatine göre bir hatayı giderebiliyor (`polish_fix_chance` × dikkat/100). Şeritte yeşil "−n" hata sayacına uçuyor.
- **Teslim:**
  - Rötuşa geçince bildirim çıkıyor. Kampanya penceresinde durum yazısı ("n hata kaldı, teslime n gün var") ve "Kampanyayı teslim et" düğmesi var (`DeliverNowCommand` → `Simulation.deliver_now`).
  - Basılmazsa son gün kendiliğinden teslim.
  - Şerit "Rötuş · n gün" yazıyor; adım çizgisinde üç adım da tamamlanmış görünüyor.
- **Eski yol:** Botlar ve eski kayıtlar `production_share` 1 ile eskisi gibi; rötuş yok.

## K-136 — 3D: Aynı anda birden çok kampanya (2026-11-19)
- **İstek (Orgo):** Boşta çalışan varsa başka kampanya da kabul edilebilsin; aynı anda birden çok kampanya yürüsün. Bir kişi aynı anda tek kampanyada çalışır (karar).
- **Sim:**
  - `SimState.campaigns` listesi ve `waiting_campaign` (mini oyun bekleyen kampanya) eklendi.
  - Eski `active_campaign` artık "öne çıkan" kampanyayı veriyor: önce bekleyen, yoksa ilki. Yazınca liste o tek kampanyaya ayarlanıyor. Böylece eski kod ve testler değişmeden çalışıyor.
  - Her gün bütün kampanyalar üretiyor. Biri faz başında mini oyun bekliyorsa o gün hiçbiri ilerlemiyor (oyun duruyor).
  - Teslim her kampanya için ayrı (`_deliver(camp)`, `deliver_now(id)`).
- **Kurallar:**
  - Yeni kampanya için kampanyada olmayan, müsait en az bir kişi gerekiyor (`has_free_staff`).
  - Başka kampanyadaki kişi ekibe alınamıyor (`ERR_BUSY_EMPLOYEE`).
  - Enerji, moral ve pitch'te "meşgul" listesi bütün kampanyaların ekipleri (`busy_staff`, `campaign_of`).
  - Müşteri başına bekleyen brief ve rakip çalma kontrolü bütün kampanyalara bakıyor.
- **Kayıt:** `campaigns` ve `waiting_campaign` yazılıyor. Eski kayıttaki `active_campaign` yüklenince listeye giriyor (test var).
- **Arayüz:**
  - Gelen kutusunda "Kabul et", boşta kişi varken açık; sihirbazda başka kampanyadaki kişiler seçilemiyor.
  - Kampanya penceresinin üstünde, birden çok kampanya varken "Müşteri · Faz" sekmeleri var; mini oyun bekleyen kampanya kendiliğinden gösteriliyor.
  - Her kampanyanın kendi şeridi ve baloncukları var, en çok 3 alt alta (`LiveStrips`).
- **Botlar:** Denge aracındaki botlar yine yalnızca boşta olunca kampanya alıyor; denge sayıları değişmedi.

## K-137 — 3E: Mini oyun düzeltmeleri ve ekipman ekranı (2026-11-19)
- **Hedef kitle oyunu:** Kişi görsellerinin saydam kenarları kırpılıyor (belirgin piksellerin kutusu) ve hepsi aynı boya getiriliyor; geniş görsel (aile) daha geniş yer alıyor. Hepsi sığmazsa boy birlikte küçülüyor. Eskiden aile ve çocuk çok küçük görünüyordu.
- **Konfeti:** Başarılı bitişte ("Harika!" ve "Fena değil") tepeden kâğıt konfeti yağıyor; parçalar renkli, dönerek ve sallanarak düşüyor, "Harika"da daha bol. Eski sabit konfeti resmi kalktı.
- **Gazete oyunu:** Masada üç gazete var; ilan yerleri dikey, fazla enine ve ilana uyan boyda (sıra her oyunda karışık).
  - Ortadaki bant kâğıt rengiyle örtülüp yeni ilan yeri ve yazı satırları kodla çiziliyor.
  - İlan doğru gazeteye sürüklenince yerine oturuyor; yanlışa bırakılan geri dönüyor.
  - Her yanlış puanı düşürüyor (`minigames.newspaper_mistake_cost`); eski `newspaper_tolerance` kalktı.
- **Ekipman ekranı:** Taşma eski prodüksiyon fazı panosundaydı; o pano yeni akışta yok, kiralıklar görev planında. "Kiralıklar" başlığı ve ipucu güncellendi; uzun ekipman adları kesilmiyor.

## K-138 — İnceleme 4. aşama: sonuç ve puanlama (2026-11-19)
- **"Neden bu puan?" (`ScoreFactors`):** Rapordaki düz cümle listesi ve formül dilindeki "Puan dökümü" sekmesi kalktı; yerine kendi sekmesinde 8 etken kartı geldi.
  - Etkenler: iş miktarı, uyum, odak, strateji–kreatif dengesi, yenilik, kanal uyumu, hatalar, provalar.
  - Her kartta derece (Güçlü/İyi/Nötr/Zayıf, renkli), dört dilimli ölçek ve bir cümle var. Cümle, o etkene ait rapor cümlesi (RL_*) varsa o, yoksa derecenin genel cümlesi (RF_*).
  - Üstte en büyük güç ve en büyük zaaf yazıyor. Ham çarpanlar başlığın ve kartların ipucunda (ayar için).
  - Eşikler `report_lines.json factors`.
- **Sekmeler:** Özet, Neden bu puan?, Yorumlar, Gelir. İçerik alanı sabit yükseklikte (`ui_layout report_body_height`).
  - Eskiden uzun sekme sığmayınca bütün pencere küçülüyor, sekme çubuğu ve başlık sekmeden sekmeye zıplıyordu.
- **Kanal performansı:** Tablo tüm genişliğe yayılıyor. Kanal adı geniş sütunda, sayılar sağa yaslı, her satır açık zeminli.
- **Yankılar:**
  - Her yayının kendi sesi ve puan aralığı başına 5 cümlelik havuzu var: sektör dergisi, iş gazetesi, kreatif blog, müşteri. Toplam 100 cümle.
  - Kampanyanın özelliğine bağlı 20 cümle var (hata, yenilik, öncü kanal, uyum, iş miktarı, KPI aşıldı/kaçtı, viral). Raporda en fazla birini, %40 olasılıkla bir yayın söylüyor.
  - Aynı raporda bir cümle iki kez çıkmıyor (test var). Cümlelerde müşteri ve kanal adı geçiyor; kanal adına Türkçe ek gerekmeyecek biçimde yazıldı.
- **Türkçe ondalık:** Yüzde ve işaretli sayılar virgüllü ("+%0,3", "-8,6").
- **Puanlama adilliği (60 koşu):** Bilinçli oynayan bot ilk yıl ortalama 6,2, rastgele bot 4,4. Ayrım yerinde; formüle dokunulmadı.

## K-139 — İnceleme 5. aşama: ekip (2026-11-19)
- **Aynı karakter tekrar gelmesin:**
  - Neden: 1990'lar için hazırlanmış 3B modellerden yalnızca bir erkek var, kadın yok. O yıllarda işe alınan her erkek aynı modelle geliyordu.
  - 3B model artık işe alınırken seçilip kayda yazılıyor (`emp.cast`, `StaffSystem.unused_cast`). Ofiste kullanılmayan, cinsiyete ve döneme uyan bir model seçiliyor; hiçbiri boşta değilse parçalı karakter geliyor (saç, kıyafet ve renk kişiye göre).
  - Kurucu da yeni oyunda bir model alıyor. Eski kayıtlarda alan yok, eski davranış sürüyor.
  - 2B portreler aday oluşturulurken o cinsiyetten, ofiste ve diğer adaylarda kullanılmayanlardan seçiliyor (`emp.avatar`). Eskiden addan türetiliyordu ve çakışabiliyordu.
- **Kurucunun ayrı masası:** `DeskLayout` listesinin ilk masası kurucunun.
  - İlk adanın en sondaki sütununda, ekibe dönük duruyor (90° dönmüş); o sütunun karşı masası boş kalıyor.
  - Toplam masa sayısı (kapasite) eskisiyle aynı.
  - Masa, sandalye, ekran ve lamba artık herhangi bir açıya dönebiliyor (`OfficeLights.turned`, prop "turn").
  - 0 numaralı masa yalnızca kurucunun (`allocate_desks`).
- **İşe alma:** Pozisyon ve kanal açılır menü yerine çizimli seçim panelinde.
  - Pozisyonlar departman ikonu ve departman adıyla, çok seçenek olduğu için 5 sütunlu küçük kartlarda; kanallar fiyatıyla.
  - `OptionArt` artık ikon paketinden ikon da çiziyor (tür "icon").
- **Ekip tablosu:** Rol ve ad sütunları genişledi; kesilen metin "…" ile bitiyor ve tamamı ipucunda.

## K-140 — İnceleme 6. aşama: ofis ve inşa (2026-11-19)
- **Duvara yaslanma:** Eşya yerleştirme artık yürüme ızgarasına bakmıyor (`OfficeLayout.furniture_free`).
  - Eşya binanın içinde olmalı; duvarın gövdesine (`build.wall_thickness` 0,18 m) ve başka eşyaya değmemeli.
  - Eskiden duvarın 30 cm yakınındaki hücreler dolu sayılıyordu. Bu yüzden eşya duvara yaslanamıyor, arada boşluk kalıyordu.
  - Yolun kapanmaması eskisi gibi ayrıca denetleniyor.
- **Yapışma ve Ctrl:**
  - Normalde eşya ızgaraya oturuyor ve 0,4 m yakınındaki duvarın yüzüne yaslanıyor (`snap_to_walls`, `build.wall_snap_distance`).
  - Ctrl basılıyken ızgara da duvar da yok; 5 cm adımla serbest konuyor (`build.free_step`).
- **Önizleme = sonuç:** Hayalet model artık saydam değil (`look.json build_ghost.model_transparency` 0).
  - Saydam modelde arkadaki yüz öne çıkıyor, pano tersine dönmüş gibi görünüyordu.
  - Kutu ve yeşil/kırmızı renk yine ince bir katman olarak var.
- **Kapı:** `door_width` 1,6 → 1,2 m; `door_min_piece` 0,4 → 0,3 m. Kısa duvarda kapı artık neredeyse tüm duvarı silmiyor.
- **Asılı eşya:** `furniture.json` alanı `"hanging": true` (asılı saksı).
  - Asılı eşya yalnız başka asılı eşyaya çarpıyor; masanın, rafın üstüne ve duvar yüzüne asılabiliyor.
  - Altı yürüme yolu sayılmıyor (karakterin başı saksıdan geçmesin diye).
- **Kuru bitki:** Kuruyan bitkinin üstüne yarı saydam, gölgesiz kahverengi katman giydiriliyordu. Bu katman rafı ve saksıyı soluk, renksiz bir hayalete çeviriyordu.
  - Artık renk çarpılıyor (`ModelLibrary.multiply`, `models.json dry_plant_multiply`): yapraklar sararıyor, ahşap ve saksı kendi rengini koruyor.

## K-141 — İnceleme 7. aşama: Araçlar, Ar-Ge, ekipman (2026-11-19)
- **Araçlarda satın al düğmesi:** Düğmesiz kalan satırlar bulundu.
  - (a) Lisansı alınmış ve en yeni sürümdeki araç (ya da ücretsiz araç): satırda hiçbir şey yoktu.
  - (b) Bilgisayar yeni sürümü çalıştıramıyorsa düğme vardı ama basınca hata veriyordu.
  - (c) Aboneliği bitirilen araç listeden düşüp soluk "N seçenek daha" yazısının altına saklanıyordu.
- **Çözüm:** `ToolSystem.row_action` her satır için tek bir sonuç veriyor: al / güncelle / aboneliğe geç / aboneliği bitir / Güncel / Yeni bilgisayar gerekir / Kullanılıyor.
  - Arayüz her satırda ya düğme ya etiket gösteriyor.
  - Ücretsiz lisansın fiyatı "ücretsiz" yazıyor.
  - "+ N araç daha" artık görünür bir düğme.
- **Ar-Ge kartları:**
  - Biten araştırmada "✓ Tamamlandı" etiketi; yürüyen araştırmanın kartında kalan hafta.
  - Kapalı "Araştır" düğmesinin nedeni ipucunda: aynı anda tek araştırma ya da eksik koşul.
- **Sektör uyumu:** Açılır menü kalktı.
  - Solda 35 sektörün listesi, her birinde bilinen hücre sayısı (ör. 3/10). Hangi sektörü ne kadar tanıdığın tek bakışta görünüyor.
  - Sağda hedef ve kitle uyumları renkli kutularda: iyi yeşil, kötü kiremit, bilinmeyen soluk "?".
  - Pazar araştırması düğmesi sektör adının yanında; sektör tamamen biliniyorsa kapalı.
  - Liste yüksekliği `ui_layout.json research_fit_list_height`.

## K-142 — İnceleme 8. aşama: para ve uzun dönem (2026-11-19)
- **Aylık gider:** Finans ekranındaki "Aylık sabit gider" yalnız taban gideri gösteriyordu (2015'te ₺10 bin yazıp gerçekte ayda ₺300 bin gidiyordu).
  - Artık bütün kalemler `MonthlyCosts` (src/sim/monthly_costs.gd) içinde hesaplanıyor: maaş, kira, yazılım aboneliği, ekipman bakımı, kredi taksiti, elektrik/kırtasiye.
  - Ay sonunda simülasyon da aynı hesabı ödüyor, yani ekran ile ödenen tutar hep aynı (testle bağlı).
  - Satırdaki tutara basınca döküm açılıyor (her kalemin payı bir çubukla gösteriliyor). Kart sabit yükseklikte (`ui_layout.json finance_rows_height`), pencere zıplamıyor.
- **Nakit kaç ay yeter:** (nakit + bekleyen tahsilat − ödenecek medya) / aylık gider.
  - 2 aydan azsa kırmızı (`cashflow.runway_warn_months`). Kırmızı bakiyeye düşmeden önce erken uyarı veriyor.
- **Grafik:** Son 6 ayın geliri yeşil, gideri kiremit renkli, yan yana sütunlar. Hangi ay kâr, hangi ay zarar tek bakışta görülüyor.
- **Kredi:** Tutar ve vade açılır menü değil, yan yana düğmeler. Aylık taksit büyük yazıyla, "Kredi çek" düğmesinin yanında.
- **Denge ölçümü** (200 koşu × 10 yıl): bilgili bot iflası %5, Y10 medyan nakit ₺2,6 M, Y6'da ilk ödül. Rastgele bot ilk 3 yılda %14,5 iflas ediyor (hedef %20–40). İlk brief güvencesi bilerek tutuldu (Orgo kararı); bu yüzden değiştirilmedi.

## K-143 — İnceleme 9. aşama: olaylar ve bildirimler (2026-11-19)
- **Boş kampanya adı:** Oyuncu kampanyaya ad vermezse olay metni "'' taslakları…" diye çıkıyordu.
  - Artık adsız kampanyanın yerine müşterinin adı yazılıyor ("'Ali Usta' taslakları…").
  - "X kampanyası" denemesi bazı cümlelerde "kampanyası kampanyasını" diye bozulduğu için seçilmedi.
  - Müşteri, rakip, marka ve çalışan da hiçbir zaman boş ya da "{…}" kalmıyor (`EventDialog.with_fallbacks`).
  - 83 olayın tüm metinleri testte dolduruluyor; açık yer ya da boş tırnak kalırsa test kırılıyor.
- **Çoklu kampanya:** Üretim olayı birden çok kampanya varken rastgele birine düşüyor (eskiden hep öne çıkan kampanyaya).
- **Olay sonucu:** Eskiden yalnızca "• Nakit: −₺13.697" gibi madde listesiydi.
  - Artık önce olay türüne (müşteri, ekip, üretim, kriz, fırsat, piyasa, mizah) ve sonucun iyi/kötü/karışık oluşuna göre bir cümle var (42 cümle, `EVR_*`, `events.aftermath_variants`).
  - Etkiler renkli etiketlerde: iyi yeşil, kötü kiremit.
  - Artınca kötü olan etkiler (tükenmişlik, gecikme, hata, rakibin itibarı) `events.bad_when_up`'ta; evet/hayır etkilerin yönü `bool_tone`'da.
- Bildirim kartları dar ama sağ kenarı boş bırakma tercihi (Orgo) nedeniyle genişletilmedi.

## K-144 — İnceleme 10. aşama: genel cila (2026-11-19)
- **Ofis paneli:** Büyük ofiste (2015) sol sütun uzayınca "İnşa moduna geç" düğmesi alttan kesiliyordu.
  - Bitki durumu, "Bitkileri sula" ve "İnşa moduna geç" artık tek satırda; "Bitkileri sula" küçük düğme.
  - Bitki yoksa inşa düğmesi satırın tamamını kaplıyor.
- **Kampanya kurulumu:** Hedef, hedef kitle ve ton açılır menü değil, 2. aşamadaki gibi çizimli seçim kartları.
  - `OptionArtBrief`: 6 hedef, 4 kitle ve 6 ton kodla çizildi.
  - Brief hedefi belirlediyse hedef sabit yazıyor.
  - Kitle ya da ton araştırılmadıysa seçici yerine soluk "otomatik" notu var; simülasyon zaten nötr sayıyordu.
  - Seçim paneli artık `OptionArtBrief` kullanıyor; baskı ve medya çizimleri üst sınıflardan geliyor.
- **Odak önemi tablosu:** Düz "?" yazıları yerine Sektör uyumu sekmesiyle aynı renkli kutular.
- **Ekran turu:** Hedef ve ton seçim panelleri `11g_pick_*` adıyla turda.
- **Kalan açılır menüler** yalnızca filtre ve ayar menüleri (ekip/müşteri filtreleri, dil); bunlar seçim değil süzme için olduğundan bırakıldı.

## K-145 — S11: Orgo'nun arayüz ve akış düzeltmeleri (2026-11-20)
- **Fazlar sırayla (Orgo):** 3. aşamadaki "plan başta bir kez" kararı geri alındı.
  - Kampanya başlarken yalnızca 1. fazın planı yapılıyor.
  - 2. ve 3. faz başladığında oyun duruyor ve o fazın görev planı açılıyor (`TaskPlanDialog.for_phase`, `PlanTaskPhaseCommand`, `PhaseInput.apply_task_phase`).
  - Kiralıklar 3. fazın planında seçiliyor. Kişi yükü, planlanan fazlardan birikiyor (`TaskPlan.auto_assign_phases`).
- **Faz sürerken ofis görünüyor (Orgo):**
  - Planlı kampanyada faz başında kampanya penceresi açılmıyor, mini oyundan sonra kapanıyor.
  - Kampanya başlayınca da pencere kapanıyor. İlerleme üstteki şeritte.
  - Şerit ve puan baloncukları artık pencerelerin altında; eskiden pencerenin üstüne çıkıyordu.
- **Pencere boyu ve yazı boyu sabit:** "Büyüyüp küçülme"nin kaynağı K-122'deki küçülterek sığdırmaydı (`FitScaler`): içerik değişince bütün yazı ölçeği değişiyordu. `fit_min_scale` 1 oldu.
  - Ana pencerelerin hepsi 820×540 (paneller arasında geçince de boy değişmiyor).
  - Taşan pencereler genişletildi ya da sıkılaştırıldı: yeni kampanya, seçim kartları, olay, rapor, sunum daveti, ofis, ekipman, sektör uyumu.
  - Uzun listeler (gelen kutusu, adaylar, ekip, sektör listesi, sektör takvimi, araçlar) kendi kutusunda kayıyor.
- **Üstüne gelince kayma:**
  - Düğmelerin "üstüne gelince büyüme" efekti kaldırıldı; büyüyen düğmenin yazısı kayıyor, kenarı pencereden taşıyordu.
  - Temada bütün düğme türlerinin bütün hâlleri aynı iç boşlukta (`ThemeStates.unify`). Özel kutu veren düğmelerde "kapalı" hâli de eklendi.
- **Denetim aracı (`tools/ui_audit.gd`, `UiAudit`):** Ekran turu, pencere çekimleri ve panel çekimleri her karede şunları denetliyor:
  - kesik tek satır yazı
  - ekrandan taşma
  - pencereden geniş ya da uzun içerik
  - hâller arasında iç boşluğu farklı düğme
  - küçültülmüş içerik
  - aynı pencerenin karelerde boy değiştirmesi
  - Rapor: `<out>/audit.txt`.
- **Tarih:** "Kasım 1993 · Hafta 2 (Y4)" (ay adı önde). Kayıt yuvalarında "Kasım 1993".
- **Bitkiler:** Susayınca sağdaki bildirim sütununun en üstünde kalıcı bir "Sula" kartı duruyor (`PlantAlert`); sulayınca kalkıyor. Susadı/kurudu bildirim kartları ayrıca çıkmıyor.
- **Küçükler:**
  - Tek kanalda "%100 · tutar" satırı gizli; yalnızca bütçe kanala yetmiyorsa uyarı olarak görünüyor.
  - Araç satırında sürüm ve abonelik adın altında.
  - İnşa durum yazısı geniş alt satırda; kısayollar bilgi simgesinin ipucunda.
  - Sektör uyumunda başlıklar ve kutular ayrı satırlarda.
  - Sunum davetinde ekip iki sütunda.

## K-146 — S12: Faz ekranı taslağa göre, pencere ana ekranda (2026-11-20)
- **Görev planı penceresi (Orgo'nun taslağı):**
  - Üstte müşteri adı ve "iş boyu · fazın gün sayısı" var. Altında ok biçimli faz adımları (`PhaseSteps`): geçen faz ✓ açık yeşil, şimdiki faz koyu yeşil, sonraki faz krem.
  - Fazın kısa yönergesi geliyor ("Ekibin zamanını kreatif görevler arasında paylaştır.").
  - Her görev bir satır: kâğıt üstü çizim (`FocusArt`, dokuz odak alanı kodla çizildi), büyük ad ve alt ad (parantez ya da "/" sonrası), çentikli ağırlık çubuğu, büyük yüzde. Atamalı işte en sağda kişi düğmesi var.
  - Altta bilgi notu ("Küçük işlerde görev ataması gerekmez.") ve "Fazı başlat". Pencere 740×580.
- **Pencere ana ekranda:** `Settings._apply_window` pencereyi masaüstünün (0,0) noktasına göre ortalıyordu. Orgo'nun iki ekranlı düzeninde orası yan ekrandı.
  - Artık Windows'un ana ekranına (`DisplayServer.get_primary_screen()`) taşınıp orada ortalanıyor.
  - Hem oyun hem test araçları için geçerli. `--screen` komut satırı bayrağı bu düzende işe yaramadı.
- **Görev planı çubukları (S12): GERİ ALINDI.** Çubukları birbirine bağlamıştım (biri yükselince diğerleri alçalıyordu); bu K-033'ü bozuyordu.
  - Orgo hatırlattı. Çubuklar yine bağımsız öncelik; pay = öncelik / toplam.
  - Çentikler önceliğin %25, %50 ve %75 noktası.
  - Test: `tests/test_plan_sliders.gd` (biri oynayınca diğerleri değişmez).
- **İkon kesilmesi (S12, Orgo):** `IconPack` ikonları yüklerken resmin kenarındaki %6'lık şeridi "komşu ikon kırıntısı" sayıp atlıyordu. Kenara yakın çizilmiş ikonların bir parçası da gidiyordu (giriş sayfasındaki yenile ikonu; toplam 91 ikon bu şeride dayanıyordu).
  - Artık kırpma kutusu, çizim şeride kadar uzanıyorsa o yönde çizim bitene kadar büyüyor.
  - Çizimden ayrık kırıntılar yine dışarıda kalıyor.
- **Portreler (S12, Orgo):** Karakter ekranında yalnızca 11 portre vardı. Orgo'nun `Downloads/KARAKTER_AVATAR` klasöründeki 7 ızgara (her biri 12 portre) ve 9 tek portre eklenmemişti.
  - Izgaralar hücrelere bölündü. Aynı beş karakterin neredeyse aynı tekrarları ve zaten oyunda olan ızgara ayıklandı.
  - 56 yeni portre eklendi (`assets/ui/avatars/portre_001…056.png`). Seçilebilir portre sayısı 67 oldu: 15 kadın, 20 erkek, 32 diğer.
  - Kadın/erkek/diğer etiketi görünüşe göre verildi; `data/avatars.json` içinde "gender" (female/male/neutral) değiştirilerek düzeltilebilir.
  - Karakter ekranında Tümü/Kadın/Erkek/Diğer filtresi ve kaydırmalı 5 sütunlu ızgara var (`ui_layout.json avatar_grid_height`).
  - Yeni portreler işe alınan çalışanlara da veriliyor (aynı cinsiyet etiketinden, kullanılmayanlar önce).
- **Seçenek görselleri (S12, Orgo):** Orgo'nun ChatGPT'ye çizdirdiği 77 görsel geldi (600×400).
  - Oyuna 360×240'a küçültülüp `assets/ui/option_art/` içine alındı; asılları `art/incoming/option_art/` içinde (git dışı).
  - `OptionArt.picture_for` önce görseli arıyor (`opt_<tür>_<id>`, `focus_<id>`, `opt_influencer`); görsel yoksa eski kod çizimi çalışıyor.
  - Görseller seçim kartlarında, seçici düğmelerin küçük resminde ve görev planında kullanılıyor.

## K-147 — S13: Dönem kilidi ayarı ve 10 yeni kadro karakteri (2026-11-25)
- **Sorun:** Orgo'nun gönderdiği karakterler oyunda görünmüyordu. Kadro karakterleri dönemlere bağlı (`data/characters.json` "cast" `from`/`to`). 1990'da yalnız bir erkek vardı; 2010'larda hiç karakter yoktu. Yeni 10 Tripo modelinde iskelet de yoktu.
- **Dönem kilidi (Ayarlar → Oyun):** Varsayılan açık. Açıkken çalışan, işe girdiği yılın döneminden bir karakter alır; o dönemde boş karakter yoksa kodla çizilen karakter gelir. Kapalıyken her dönemin karakterleri gelebilir.
  - Oyuncu tercihi olduğu için kayda girmez: `StaffSystem.era_lock` (static), `GameState` Ayarlar'dan kurar. Var olan çalışanların görünüşü değişmez; yalnız yeni adaylar etkilenir.
  - Test: `tests/test_staff_looks.gd` `test_era_lock_limits_cast_to_the_year`.
- **İskelet aktarma (`tools/blender/transfer_rig.py`, Orgo'nun önerisi: "iskeletlerini diğerlerinden kopyala"):**
  - Örnek iskeletli karakter (erkek `char_1990_m01.fbx`, kadın `char_2000_f01.fbx`) yeni gövdenin kutusuna uydurulur.
  - Ağırlıklar en yakın yüzeyden aktarılır. Gövde 15 000 üçgeni aşıyorsa önce %95'ine sadeleştirilir.
  - Çıktı `art/incoming/cast/char_<dönem>_<g><nn>.glb`; sonra her zamanki `build_cast.py`.
- **Yakalanan hatalar:**
  - Örnek FBX'ten kalan poz ağırlıkları kaydırıyordu: kollar hareket etmiyordu.
  - Tripo FBX'leri dokuyu yalnız adıyla anıyor ("Color.png"). Blender başka karakterin klasöründen alabiliyordu; artık kaynağın kendi `.fbm` klasörü kullanılıyor ve yalnız renk dokusu kalıyor.
  - Blender JPEG'e ICC renk profili ekliyor; Godot bu dokuyu açamayıp karakteri beyaz çiziyordu. `retarget_tripo._strip_icc` bu bloğu aynı boyda yorum bloğuna çeviriyor.
- **Dönem dağılımı (benim önerim; Orgo değiştirebilir):**
  - 1990: takım elbiseli yaşlı adam (m02), siyah takımlı kadın (f01), yeşil polo (m03).
  - 2000: beyaz elbiseli kadın (f05), çizgili gömlek ve kargo (m01).
  - 2010: gözlüklü ekose pantolonlu kadın (f01), pembe hırkalı sarışın (f02), kot ceketli adam (m01).
  - 2020: hardal kapüşonlu genç (m02), kıvırcık kızıl saçlı kadın (f02).

## K-148 — Gezinti modu: ofiste birinci şahıs yürüyüş (2026-11-25)
- **İstek (Orgo):** Ofiste birinci şahıs gezilebilen bir mod. İçindeyken hiçbir etkileşim yok; yalnızca çevreyi görmek için. Çalışanlar zaman akıyormuş gibi hareket etsin ama zaman akmasın.
- **Giriş ve çıkış:** Doktaki son düğme (yürüyen insan) ya da F tuşu; Esc ile çıkılır. İnşa modunda ve bir karar penceresi (modal) açıkken açılmaz. Menü penceresi açıksa yalnızca gizlenir, çıkınca geri gelir.
- **Hiç etkileşim yok:** `TourMode` bütün girdiyi yutar (tıklama, kısayol, hız tuşları). Bütün arayüz gizlenir; yalnızca ortada küçük bir nokta ve sol altta sönük bir tuş ipucu kalır. Fare imleci kilitlenir.
- **Zaman durur:** Girişte `Clock.hold()`, çıkışta `Clock.release()`. Oyuncunun hızı korunur: önceden 2x'teyse çıkınca 2x'e döner. Oyun günü ilerlemediği için olay, teklif ve kampanya pencereleri de gelmez.
- **Çalışanlar yalnızca görüntüde yaşar (`TourLife`):**
  - Birkaç saniyede bir masasındaki biri kalkar, boş bir mutfak ya da dinlenme yerine gider, biraz durur ve döner. Aynı anda en çok 3 kişi kalkar.
  - Masada yazanlar ile telefondakiler arada yer değiştirir. Uyuyan ve stres yapan olduğu gibi kalır.
  - Simülasyona ve kayda hiçbir şey yazılmaz. Oyunun tohumlu zarı (`state.rng`) kullanılmaz, görüntünün kendi zarı var. Bu yüzden gezinti oyunun gidişatını değiştirmez.
  - Çıkınca herkes simülasyondaki gerçek yerine yürür ve işi yeniden simülasyondan okunur.
- **Yürüyüş (`TourCamera` + `TourCollision`):**
  - WASD ya da oklarla yürünür, fareyle bakılır, Shift ile daha hızlı gidilir.
  - Duvarlara (kapılar boşluk) ve eşyalara çarpılır, duvar boyunca kayılır. Halı gibi yere serilenler ve asılı eşyalar engel değildir; çalışanların içinden geçilir.
  - Binanın 5 m dışına, sokağa kadar gidilebilir. Göz yüksekliği 1,62 m.
- **Görünüş:**
  - Kuşbakışında kesilen dış duvarlar gezintide tam boy olur.
  - Binanın üstüne tavan gelir; tavan gölge düşürmez, güneş içeriyi aydınlatmaya devam eder.
  - Gezinti kamerasının kendi gökyüzü var (kuşbakışında gök hiç görünmediği için ortamın arka planı düz koyu renk).
  - Tilt-shift bulanıklığı gezintide yok.
- **Sayılar `data/balance.json`'da değil, `data/look.json` "tour"da:** Planda balance.json demiştim. Ama bunlar oyun dengesi değil, kamera ve görüntü ayarı (diğer kamera ayarları da look.json'da). Hız, göz yüksekliği, fare hassasiyeti, gökyüzü ve tavan rengi, canlılık sıklıkları burada.
- **Sınırlar:**
  - Binanın dış yüzünde iç duvar kâğıdı görünüyor (eskiden beri böyle; kuşbakışında fark edilmiyordu).
  - Kapı boşluklarının üstünde lento yok; tavan kenarı görünüyor.
- **Testler (`tests/test_tour.gd`):**
  - Her ofiste 8 yöne uzun yürüyüşte hiçbir duvar kesilmiyor ve hiçbir eşyanın içine girilmiyor.
  - Zaman duruyor. Kayıt ve zar değişmiyor. Zaman dururken biri masasından kalkıyor. Çıkınca hız, arayüz, kamera ve fare eski hâline dönüyor.
  - İnşa modunda ya da pencere açıkken mod açılmıyor.
  - Gezintide kesik duvar yok.

## K-149 — Denetim düzeltmeleri: müşteri parası, vergi, görev devri (2026-11-25)
Orgo'nun istediği denetimde (`docs/denetim_raporu_2026-11-25.md`) bulunan ilk üç hata düzeltildi.
- **İşi süren müşteri gitmez:** Rakip çalmadaki "üretimde ya da yayında işi olan müşteri çalınmaz" kuralı artık her ayrılmada geçerli (`ClientSystem.is_busy`).
  - Eskiden memnuniyetsizlikle (`remove_unhappy`) ya da olayla (`client.leave`) giden müşterinin süren kampanyası faturasız teslim ediliyordu. Medya bedeli ajanstan çıkıyor, ücret gelmiyordu.
  - Memnuniyeti ayrılma sınırının altındaki müşteri yeni brief göndermez (`ClientSystem.is_leaving`). Yoksa iş bitmeden yeni iş verip hiç gitmeyebilirdi.
  - Son kampanyası yayından düşerken o kampanya sayılmaz (`except_campaign`); müşteri o anda ayrılır.
  - İşi süren müşteriye olayda "ayrılıyor" çıkarsa memnuniyeti 0 olur ve "işi bitince ayrılacak" bildirimi gelir (`NOTE_CLIENT_LEAVES_LATER`).
- **Yıl sonu vergisi duyurulur:** `NOTE_YEAR_TAX` (vergi, geçen yılın kârı). Vergi yeni yılın ilk ayının finans kaydına gider olarak yazılır, ama gelecek yılın vergi matrahına girmez (`SimState.book(..., taxable = false)`). Oran (%25) değişmedi.
- **Ayrılanın görevi devredilir:** `StaffLife.remove_employee` artık planlanmış fazlardaki görevlerini `TaskPlan.reassign_departed` ile kalan ekibe dağıtıyor.
  - Seçim otomatik atamanın kuralıyla yapılır (`TaskPlan._best_for`, otomatik dağıtımdan ayrıldı): önce fazda görevi olmayan ve yükü %100'ü aşmayan, sonra yalnızca yük sınırı, sonra yükü en az artan.
  - Bildirim: `NOTE_TASK_REASSIGNED`. Rakip teklifinde "bırak" seçilince de çıkar (`ResolveOfferCommand`).
- **Testler:** `tests/test_review_fixes.gd` (6 test).
- **Denge (200×10):** Bilgili bot aynı (ort. puan 7,63, Y10 medyan nakit ₺2,65 M, iflas %0,5 / %6,5). Rastgele bot 10 yılda %56,5 → %52,5 iflas; ilk 3 yılda %15,5 (değişmedi).

## K-150 — Denetim düzeltmeleri: otomatik kayıt, yüklemede faz planı, kayıt yedeği (2026-11-25)
- **Otomatik kayıt atlanmıyor:** Ay başında bir pencere (olay, tören, teklif, faz planı) zamanı durdurunca o ayın kaydı tamamen atlanıyordu. Artık kayıt "bekliyor" olarak kalıyor ve zaman yeniden akınca ilk günde yapılıyor (`GameState._autosave_due`).
- **Yüklemede faz planı:** Denetimde "plan açılmıyor" demiştim. Daha doğrusu şuydu:
  - Mini oyunlar açıksa yüklemede önce mini oyun geliyor, plan ondan sonra açılıyordu (oyundaki sıranın tersi).
  - Mini oyunlar kapalıysa hiçbir pencere açılmıyor, oyun duruyordu.
  - Artık açılışta bekleyen faz varsa önce plan penceresi açılıyor (`main.gd _ready`), mini oyun plandan sonra geliyor.
- **Kayıt yedeği:** Üstüne kaydederken eski kayıt silinmiyor, `save_<slot>.sav.bak` olarak bir kuşak saklanıyor.
  - Yeni dosya yerine konamazsa eskisi geri alınıyor.
  - Asıl kayıt bozuk çıkarsa yükleme yedekten yapılıyor (uyarı günlüğe yazılıyor, oyuncuya hata gösterilmiyor).
- **Testler:** `test_saves.gd` (otomatik kayıt bekler; yedekten yükleme) ve `test_review_fixes.gd` (yüklemede plan penceresi).

## K-151 — Plaza tuzağı: bot işsiz oturmaz, taşınma ekranı kalan nakdi söyler (2026-11-25)
Denetimin 7. maddesi: 30 yıllık 200 koşuda bilgili bot %15,5 iflas ediyordu; geç batışların 17/18'i plaza katında, taşındıktan 1–4 yıl sonra.
- **Neden:** ₺15 M taşınmadan sonra kasada ~₺2,4 M kalıyor, aylık gider ₺160 binden ₺270 bine çıkıyor. Botun "tahsilata kadar kasa 1 aylık giderin altına inecekse işi alma" kuralı her brief'i reddettiriyordu; bot ~40 hafta boş oturup moral ve kadro kaybederek batıyordu.
- **Bot (`SmartBot._affordable`):** Temkinli kural (`_fits`) tutmazsa bakılır: işsiz oturmak da kasayı yedeğin altına indirecek mi? İndirecekse kasayı hiçbir hafta eksiye düşürmeyen iş alınır. İşsiz güvendeyse eski kural geçerli.
- **Oyuncu (ofis ekranı):** Taşınma koşullarının altında "taşınınca kasada X kalır; yeni aylık gider Y, ≈ N ay yeter" satırı (`MonthlyCosts.after_move`). N, `cashflow.move_runway_warn_months` (6) aydan azsa satır kırmızı ve batma uyarısı ekli. Kasa taşınmaya yetmiyorsa satır çıkmaz (koşul satırı zaten kırmızı).
  - 6 ay: en uzun ödeme vadesi 12 hafta + iş süresi; bir işin parası ancak 3–5 ayda geliyor. Finans ekranının 2 aylık uyarısı taşınma kararı için fazla geç.
- Oyun kuralı değişmedi (taşınma bedeli, kira aynı); yalnız bilgi eklendi.
- **Denge (200 koşu):** 10 yıl: bilgili iflas %6,5 → %5,5, puan 7,63 (aynı); rastgele aynı. 30 yıl: bilgili iflas %15,5 → %7,0, plazaya ulaşma %94 (medyan Y17), 30. yıl medyan nakit ₺74,7 M.
- **Testler:** `tests/test_move_runway.gd` (4 test). `panel_shots` aracına `--cash=` eklendi (uyarıyı görüntüde görmek için).

## K-152 — Son hareketler ve "müşteri gitmek üzere" uyarısı (2026-11-27)
Orgo'yla konuşulan geliştirme sırasının 1. adımı: oyuncu "para nereye gitti?" ve "müşteri neden gitti?" sorularını oyun içinde cevaplayabilsin.
- **Kasa defteri (`SimState.ledger`):** Kasayı değiştiren her yer `SimState.log_cash(tutar, tür, ayrıntı)` çağırıyor; `Economy.pay` artık tür alıyor, girişler için `Economy.receive` var.
  - Aynı hafta, tür, ayrıntı ve yöndeki hareketler tek satırda birleşir (adet `n`). Örnek: aynı hafta alınan 5 eşya tek "İnşa ve dekor (×5)" satırı olur.
  - Ay sonu giderleri artık tek toplam değil, `MonthlyCosts.breakdown` kalemleriyle ödeniyor (`Economy.monthly_parts`): maaş, kira, abonelik, bakım, taban gider. Toplam aynı.
  - Defter son `cashflow.ledger_weeks` (4) haftayı tutar, kayda girer; eski kayıtta boş başlar.
  - Fatura kaydına müşteri adı da yazılıyor; müşteri tahsilattan önce ayrılsa bile satırda adı görünür.
  - `tests/test_ledger.gd`: 3 yıllık bot oyununda defterin toplamı kasadaki değişime eşit. Yeni bir para hareketi deftere yazılmadan eklenirse bu test kırılır.
- **Finans → "Son hareketler" sekmesi (`FinanceLedger`):** Solda türe göre toplam (giren/çıkan ve pay çubuğu, en büyük 7 tür), sağda en yeni 11 hareket (`ui_layout.json` `finance_ledger_kinds` / `finance_ledger_rows`). Kalanı "… ve N eski hareket daha" satırında sayılır. Kaydırma yok (K-122).
- **Müşteri uyarısı (`ClientSystem.risk_notes`):**
  - Memnuniyet `clients.risk_threshold` (40) altına inince bir kez `NOTE_CLIENT_AT_RISK` bildirimi çıkar. Aynı sınırı müşteriler ekranındaki "risk" etiketi ve rakiplerin müşteri çalma kuralı da kullanıyor; yeni sayı eklenmedi.
  - Ayrılma sınırının (20) da altına inip işi sürdüğü için henüz gitmeyen müşteri için ayrıca `NOTE_CLIENT_LEAVING_SOON` çıkar (K-149'da bu durum sessizdi).
  - Memnuniyet 40'ın üstüne çıkınca uyarı yeniden kurulur. Kontrol her hafta sonu ve her kampanya raporundan hemen sonra.
- Araçlar: `panel_shots` `--weeks=N` (çekimden önce oyunu ilerletir) ve Finans'ın "ledger" alt görünümü.
- **Denge (200×10):** K-151 ile birebir aynı (bilgili iflas %5,5, puan 7,63; rastgele %52,5). Defter ve uyarı oyunu değiştirmiyor.

## K-153 — 2035 ajans karnesi (2026-11-28)
Orgo'yla konuşulan 2. adımın B parçası (GDD 18 "Final raporu"). Oyunun bir varış noktası olsun, ama oyuncu zorla bitirilmesin.
- **Ne zaman:** `time.end_year` (2035) yılının ilk günü, bir kez (`state.final_report_shown`). Daha önce bu tarih kodda hiç kullanılmıyordu.
- **Pencere (`AgencyReportDialog`):** yıl ve ajans adı, "45 yıl · N kampanya · ortalama puan"; ofis, ekip, itibar, kasa; en iyi 3 kampanya; "efsaneler" (en çok kampanyada çalışan 3 kişi, ayrılanlar dahil); ödül sayıları ve ilk ödül yılı; yıllık gelir grafiği. Ölçüler `ui_layout.json` (`dialogs.agency_report`, `agency_report`).
- **Düğmeler:** "Devam et" (oyun sürer) ve "Karneyi kaydet" (pencerenin resmini başlıkla birlikte, düğmeler olmadan `Resimler/Ajans Tycoon/ajans_karnesi_<yıl>.png` olarak yazar).
- **Yeni kayıtlar (`AgencyRecord`):**
  - `state.year_history`: her yıl sonu bir satır (gelir, kâr, kasa, ekip, ofis, itibar, kampanya ve ödül sayısı). Kampanyalar `history`de zaten vardı; yıllık gelir ise yalnızca son 24 ay tutuluyordu.
  - `state.alumni`: ayrılan ya da kovulan çalışanın adı ve rolü. Kampanya geçmişi yalnızca çalışan id'si tuttuğu için, ayrılanlar karnede adsız kalacaktı.
  - Eski kayıtlarda bu listeler boş başlar; karne yüklemeden sonraki yılları gösterir.
- `FinanceChart` yeni `gap_ratio` alır (45 sütun için) ve sütundan geniş yazıları kesmeden ortalar.
- **Testler:** `tests/test_agency_record.gd` (karne bitiş yılında bir kez açılır, yıl satırları, ayrılan efsane, kayıt). `dialog_shots` karneyi sahte 45 yıllık tarihçeyle çeker.

## K-154 — 5. ofis (ajans binası) ulaşılabilir oldu (2026-11-29)
2. adımın A parçası. 200×30 ölçümde 5. ofise koşuların yalnız %1'i, 29. yılda ulaşıyordu. Şartlar ₺80 M nakit, 22. yıl, 70 itibar; itibar 22. yılda ~96, yani engel nakitti. Asıl tuzak ise kiraydı.
- **Ölçümler (60 koşu × 30 yıl, bilgili bot; iflas / 5. ofise ulaşan / ortanca yıl / Y30 puanı):**

  | Nakit şartı | Kira (1990) | İflas | 5. ofis | Yıl | Y30 puan |
  |---|---|---|---|---|---|
  | ₺80 M (eski) | ₺250 bin | %8,3 | %1 | Y29 | 5,30 |
  | ₺40 M | ₺250 bin | %68,3 | %68 | Y28 | 5,42 |
  | ₺40 M | ₺120 bin | %16,7 | %80 | Y27 | 6,17 |
  | ₺30 M | ₺100 bin | %13,3 | %88 | Y26 | 6,64 |
  | ₺30 M | ₺70 bin | %8,3 | %88 | Y26 | 6,96 |
  | **₺25 M** | **₺60 bin** | **%6,7** | **%91** | **Y24** | **7,40** |
  | ₺20 M | ₺60 bin | %6,7 | %93 | Y23 | 7,28 |

- **Seçilen:** nakit ₺25 M, kira ₺60 bin (1990 parasıyla; 24. yılda ayda ~₺820 bin). GDD 12.1'den sapma: eski kira (24. yılda ayda ~₺3,4 M) taşınan ajansların üçte ikisini batırıyordu.
- **Beklenmedik kazanç:** Geç dönem puan düşüşü (A-014) büyük ölçüde duruyor; Y30 ortalama puanı 5,3 → 7,4. Geniş ofis (120 kişi) ve oda kalitesi 90, ekibin dönem beklentisine yetişmesini sağlıyor.
- Taşınma ekranındaki K-151 uyarısı 5. ofis için de çalışıyor.

## K-155 — Holding: yan şirketler (2026-11-29)
2. adımın C parçası (GDD 18 "Holding"). Geç oyunda biriken paranın gidecek yeri olsun ve her satın alma oyunu biraz değiştirsin.
- **Ne zaman:** plaza katından (4. ofis) sonra açılır (`balance.json` `holding.min_office`). Önce de görünür ama kilitlidir, hedef olsun diye. Ofis penceresinin sağ altında "Holding (n / 6)" düğmesi.
- **Altı yan şirket (`data/subsidiaries.json`):** fiyat ve aylık kâr 1990 parasıyla, enflasyonla büyür.
  - Prodüksiyon evi: prodüksiyon marjı ×1,5 (en çok %60, mevcut marjı hiç düşürmez).
  - Halkla ilişkiler ajansı: olaylardaki itibar kaybı yarıya iner.
  - Medya ajansı (1995): komisyon +2 puan.
  - Etkinlik şirketi (1995): etkinlik ve sponsorluk kanal etkisi ×1,2.
  - Dijital ajans (2000): dijital ve sosyal medya ×1,15.
  - Influencer yönetimi (2012): influencer ücreti ×0,8, etkisi ×1,15.
- Satın alma ve aylık kâr kasa defterine yazılır ("Yan şirket", "Holding kârı").
- **Bot (denge ölçümü için):** önce sıradaki ofisin taşınma parası ve 6 aylık gider kenara konur, sonra yan şirket alınır. İlk sürümde bot yan şirketlere harcıyordu; 5. ofise ulaşma %92'den %69'a, Y30 puanı 7,37'den 6,78'e düştü. Gerçek oyuncu da bu seçimle karşılaşır; kuralı değiştirmedim, yalnız botu düzelttim.
- **Ölçüm (30 yıl, bilgili bot):**

  | | İflas | 5. ofis | Yan şirket | Y30 kasa (ortanca) | Y30 puan |
  |---|---|---|---|---|---|
  | Holding yok (200 koşu) | %6,5 | %92, Y25 | — | ₺50,9 M | 7,37 |
  | Holding, ilk bot (200) | %6,5 | %69, Y28 | 5,2 (Y19) | ₺46,2 M | 6,78 |
  | **Holding, düzeltilmiş bot (100)** | **%7,0** | **%92, Y24** | **2,6 (Y26)** | **₺31,7 M** | **7,36** |

  İflas farkı koşu sayısı gürültüsü içinde. Kasa birikimi üçte bir azaldı; fiyatlar şimdilik yerinde.
- **Testler:** `tests/test_holding.gd` (kilit, satın alma, kâr, etkilerin birleşmesi, komisyon ve kanal etkisi, halkla ilişkiler, kayıt).

## K-156 — Özel işler çerçevesi ve kriz iletişimi (2026-12-02)
3. adımın ilk parçası (GDD 9.9 "Kriz iletişimi hizmeti"). Kampanya döngüsü 20. işten sonra tekrara dönüyordu; arada bir, tek bir ek kuralı olan iş gelsin.
- **Çerçeve (`SpecialJobs`, `data/special_jobs.json`):** yılda bir kadar özel iş gelir (`balance.json` `special_jobs`: haftalık şans 0,04, en az 26 hafta ara, 40. haftadan önce yok). Aynı anda tek özel iş. Brief'te ve kurulumda `"special": { type, story }`; sonuç `camp.special_result` ve geçmişte `history[].special`. Gelen kutusunda en üstte, kiremit şeritle; sihirbazda da aynı şerit. Reddetmenin cezası yok.
- **Kriz iletişimi:** müşterilerden birine acil iş. Hedef sabit (Sosyal Sorumluluk/İtibar), süre 2–3 hafta, kabul için 2 hafta. TV, radyo, sinema, açık hava, etkinlik ve sponsorluk kullanılamaz (`allowed_categories`). Puan 7+: fee kadar ek ücret, memnuniyet +12, güven +10. Puan 5'in altı: memnuniyet sıfırlanır, müşteri iş bitince gider. Arası: ek bir şey yok.
- **Olay bağlantısı:** "Müşteri skandalı"nda "Müşterinin yanında dur" seçilirse kriz işi de gelir (`client.crisis_job`).
- **Formül değişikliği (GDD 7):** kısa özel işte puan hedefi süreyle orantılı küçülür (`target_mult` = süre / aynı büyüklükteki sıradan işin ortalama süresi). Yoksa ham puan çalışılan günle büyüdüğü için 2–3 haftalık iş iyi oynansa da düşük puan alıyordu: ilk ölçümde bilgili bot kriz işlerinin %94'ünde başarısızdı. Kısa iş rekor çıtasını (`best_raw`) etkilemez. Acele işin hata çarpanı (×1,4) duruyor; risk orada.
- **Ölçüm (200 koşu × 10 yıl):**

  | | İflas 10 yıl | Ort. puan | Özel iş gelen / yapılan | Başarı / orta / başarısız |
  |---|---|---|---|---|
  | Bilgili, önce | %5,5 | 7,63 | — | — |
  | Bilgili, sonra | %2,0 | 7,64 | 8,9 / 2,4 | %67 / %24 / %8 |
  | Rastgele, önce | %52,5 | 4,76 | — | — |
  | Rastgele, sonra | %50,5 | 4,68 | 5,9 / 2,3 | %14 / %25 / %60 |

  İyi oynayana ödül, rastgele oynayana risk. Bot çoğu zaman meşgul olduğu için gelenlerin ancak dörtte birini alıyor.
- **Testler:** `tests/test_special_jobs.gd` (tek özel iş, aralık, yasak kanal, başarı ücreti ve güven, başarısızlıkta müşteri gider, orta puan, skandal bağlantısı, kayıt, kısa iş hedefi). `test_media` artık özel iş gelmeyen veriyle çalışır (ilk brief'i kullanıyor). `dialog_shots` özel iş karelerini çeker (`special_*`).

## K-157 — Özel iş: lansman yarışı (2026-12-02)
3. adımın ikinci parçası. Rakip ajanslar şimdiye dek yalnız ihalede ve ödüllerde görünüyordu; bu iş onları kampanya döngüsüne sokar.
- **İş:** portföydeki bir müşteri yeni ürün çıkarıyor, rakip marka da aynı anda. Rakip markanın kampanyasını bir rakip ajans yapıyor: müşterinin sektöründe uzman bir açık rakip, yoksa güce göre seçilen biri. Hedef sabit (Lansman), süre normal.
- **Kural:** rakibin puanı = 4,5 + itibar × 0,05 (+0,5 sektör uzmanıysa) ± 1 şans; 1–10 arası. Puanın rakibinkinden yüksekse kazanırsın. Değerler `data/special_jobs.json` `rival_score`.
- **Kazanırsan:** ücret kadar ek ödeme, itibar +2, rakibin itibarı −3, memnuniyet +8. **Kaybedersen:** memnuniyet −6 (ücretin yine ödenir).
- **Çerçeve genelleşti:** sonuç türü veride (`outcome`: `score` kriz, `rival` yarış); metin değişkenleri `story_args` / `rule_args`; kısa iş hedefi yalnız `short_job` türlerde. Geçmişte `special_type` da tutulur; denge aracı özel işleri türe göre yazar.
- **Ölçüm (200 koşu × 10 yıl, yapılan işlerin başarı oranı):** bilgili bot yarışların %78'ini, rastgele bot %41'ini kazanıyor; kriz işinde %67 / %14. İflas 10 yıl: bilgili %4,5, rastgele %48,5 (önce %5,5 ve %52,5; koşu gürültüsü içinde).
- **Testler:** `test_special_jobs.gd`'ye yarış brief'i (rakip seçili, hedef lansman) ve kazanma/kaybetme etkileri.

## K-158 — Özel iş: büyük olay kampanyası (2026-12-03)
3. adımın üçüncü parçası. Tarihten geriye plan yapmak yeni bir karar türü olsun; dönem ve takvim duygusu güçlensin.
- **Olaylar (`data/special_jobs.json` `big_event.events`):** Dünya Kupası (1994'ten 4 yılda bir, Haziran), Avrupa Şampiyonası (1992'den 4 yılda bir, Haziran), Yaz Olimpiyatları (1992'den 4 yılda bir, Temmuz).
- **Ne zaman gelir:** olaydan 8–14 hafta önce, her olay için bir kez %60 olasılıkla (`offer_chance`). Genel özel iş zarına ve aradaki boşluğa bağlı değil: ilk denemede genel zarla 10 yılda koşu başına 0,1 iş geliyordu. Aynı anda tek özel iş kuralı geçerli.
- **Kural:** süre olayın başlangıcına kadar kalan hafta; gelen kutusunda her hafta kısalır, geç kabul edilirse kalan süre az olur (kabul için en geç olaydan 4 hafta önce). Baskı ya da yapım gecikirse (`late_weeks` > 0) iş başarısız: memnuniyet −10.
- **Kolaylık:** medya bütçesi ×1,5; bu işte sponsorluk ve etkinlik kanalları ×1,3, yayın ×1,1 etkili (`channel_mult` → `category_er_mult`).
- **Ödül:** zamanında ve puan 6,5+ ise ücretin yarısı kadar ek ödeme, memnuniyet +6, itibar +1. Zamanında ama puan düşükse ek bir şey yok.
- **Formül (K-156'nın genişletilmesi):** özel işte puan hedefi süreyle iki yönde orantılı (0,1–3 kat). Uzun olay işi normal işin iki katı sürüyorsa iki kat emek beklenir. Önce yalnız kısaltıyordu; rastgele bot olay işlerinin %74'ünü başarıyordu. Süresi oranlanan iş rekor çıtasını etkilemez.
- **Ölçüm (200 koşu × 10 yıl, yapılan işler):** olay işi koşu başına ~1 yapılıyor; başarı bilgili %74, rastgele %8. İflas 10 yıl: bilgili %3,0, rastgele %51,5 (önceki ölçümlerle aynı aralıkta). Kriz %69 / %14, yarış %78 / %39.
- **Testler:** olay penceresi, sürenin olaya kadar sayılması ve geç kabulde kısalması, geç teslimde başarısızlık, olay başına bir kez gelme, iki yönlü hedef.

## K-159 — Köşeli duvarlar, ayrı dış cephe ve kapı kasaları (2026-12-03)
Orgo oynarken fark etti: "dış duvarlar iç duvarların rengini almamalı. köşeli olmalı duvarlar. Kapı çerçeveleri de
olmalı. kapı olduğu belli olmuyor". K-077'deki yuvarlak köşe ve yuvarlak uçlu pervaz kararı bununla değişti; K-148'in
iki sınırı ("dış yüzde iç duvar kâğıdı", "kapı üstünde lento yok") kapandı.
- **Kod:** duvar ve kapı kurma `src/world/wall_builder.gd` (`WallBuilder`); `OfficeWorld` yalnız çağırıyor.
  `WorldLook.wall_segments` kaldırıldı.
- **Dış cephe:** dış duvar iki yarım kalınlıkta katman. İçe bakan katman odanın rengini/duvar kâğıdını alır, dışa
  bakan katman `look.json walls.facade_color` (sıcak kum sıvası). İstenirse `walls.facade` ile doku takılabilir
  (wallpapers gibi `texture`/`tile`/`tint`); şimdilik yok. Kullanılmayan `outer_color` kaldırıldı.
- **Köşeler:** köşe yayları ve pervazın silindir uçları kalktı (`corner_radius` silindi). Bina köşesinde kuzey/güney
  duvarının cephe katmanı yarım kalınlık uzar; köşe boşluksuz ve üst üste binmeden dik kapanır. Pervaz duvardan her
  yana ve uçlarda aynı kadar ((pervaz − duvar)/2) taşar; uçlar kare.
- **Kapı kasası (`look.json door_frame`):** aynı çizgideki iki duvar parçası arasında 0,6–2,2 m boşluk kapı sayılır:
  giriş, hazır oda kapıları ve oyuncunun açtığı kapılar (K-116) kendiliğinden kasalanır. Boşluğun içinden başka bir
  duvar geçiyorsa kapı değildir. Daha geniş açıklık (ör. iki kapı yan yana birleşip 2,9 m olunca) kasasız kalır.
  - Orgo'nun seçimi: **tam boy kasa** (2,1 m). Yarım boy bölme duvarlarda kasa duvarın üstüne taşar; kapı uzaktan seçilir.
  - Koyu ahşap (#6B4A30 civarı), 12 cm dikme, 14 cm başlık, duvardan her yana 4 cm taşar. Dikmeler duvarın ucuna oturur,
    boşluğa yalnız 2 cm girer (duvar ucuyla aynı düzlemde titremesin); yürüme ve çarpışma hesabı değişmedi.
  - Dış duvardaki kapının (giriş) üstü duvar boyuna kadar lentoyla kapanır: içi odanın, dışı cephenin renginde.
  - Kuşbakışında kesilen dış duvardaki kasanın dikmeleri kesik boya iner, başlık ve lento gizlenir.
- **Testler:** `tests/test_wall_builder.gd` (yay parçası yok ve dört köşe kapanıyor; her ofiste girişin ve kapalı
  odaların kasası var; oyuncu kapısı kasalanıyor; dış duvarın cephesi cephe renginde ve 3D'de kasalar kuruluyor).

## K-160 — Ofisin çevresinde mahalle (2026-12-03)
Orgo: "çevre de çok boş. kamerayı sınıra kadar ittiğimizde boşluğu görüyoruz … kameranın mevcut kamera sınırına
geldiğimizde yine durur ama boş kesilmiş bir şey görmeyiz. sims oyunlarındaki gibi". Kamera sınırı değişmedi; ekrana
giren her yer dolu. Orgo'nun seçimi: komşu binalar **Blender modeli**.
- **Modeller (`tools/blender/models_town.py`, `assets/models/town/`):** iki tek katlı ev, iki iki katlı ev (renk
  çeşitleri), köşe dükkânı (tenteli vitrin), iki dört katlı apartman, altı katlı iş binası, üç renkte park etmiş araba.
  Ortak palet tarzında, dört yüzde pencere (arka sıradaki evlerin arkası ofisten görünür). Palete 6 renk eklendi
  (sona; eski modellerin renkleri kaymaz). Önde taşan saçak/tente modeli kaydırmasın diye taban ortalanıyor.
  Üretim: `blender --background --python tools/blender/build_all.py -- --only=house_small_a,...` (adlar `models_town.TARGETS`).
- **Yerleşim (`src/world/office_town.gd`, `OfficeTown`; ayarlar `models.json neighborhood` ve `town`):**
  - Binanın önündeki yol iki yöne `reach` kadar uzar (bina köşegeni × 1,8 + 50 m; ofis büyüdükçe kamera da
    uzaklaştığı için). Ana yola paralel yollar ve aralarında sırt sırta iki parsel sırası (19 m); ofisin iki yanında
    12 m ötede, sonra 46 m'de bir ara sokak. Kaldırım kesişen yolun şeridinde kesilir; şerit çizgileri ve yaya
    geçitleri tek çizimle (MultiMesh).
  - Her parselde yola bakan bir bina; karışım ofis seviyesine göre (1–2 ev ağırlıklı, 3 karışık, 4–5 apartman ve iş
    binası). Evlerin önünde çit (ofise 40 m'den yakınsa), bahçede ağaç, bazı kaldırım kenarlarında araba. Ana yolun iki
    kaldırımında ağaç ve lamba sırası.
  - Seçimler noktanın kendi özetinden (hash): her açılışta aynı, oyunun zarına (`state.rng`) dokunmaz. Yalnız görünüş.
  - Ofis parseli (bina + 6 m) boş kalır; mevcut bahçe ağaçları yollara ve komşu parsellere konmaz.
- **Çimen** mahallenin sonuna kadar (`look.json ground.town_pad`).
- **Sis kamerayla uzaklaşır** (`look.json environment.fog.follow_begin/follow_end`: kamera uzaklığı × 1,1 / × 2,1, en az
  eski 34 / 70 m). Önceden en büyük ofiste en uzaktan bakınca her şey sisin içinde kayboluyordu; küçük ofiste görünüş
  aynı.
- **Kapsam dışı:** hareket eden araba ve yayalar, gece ışıkları, döneme göre farklı araba modelleri.
- **Performans (perf_check, 60 çalışan, ofis 5):** ort. 6,0 ms (167 FPS), %99 9,2 ms; çizim çağrısı ~1000 (mahalle
  yokken 966). Hedef 16,7 ms.
- **Araç:** `screenshot.tscn -- --edge [--level=N]` en uzak yakınlıkta kaydırma sınırının dört köşesini çeker.
- **Testler (`tests/test_town.gd`):** her ofiste komşular ofise, yollara ve birbirine girmez ve parselinde; yol
  görüş alanının ötesine uzanır, iki yanda ara sokak, araba ve ağaç var; aynı plan her seferinde aynı; küçük ofis
  çevresi çoğunlukla ev, büyük ofis çevresi çoğunlukla apartman/iş binası; model dosyaları var. `test_models` model
  sayısına mahalleyi katıyor.

## K-161 — Mahalleyi doldurma: yan yol, parklar, bahçeler (2026-12-03)
Orgo: "etraf çok boş ofisin yanından bir yol daha arkaya gidebilir orada da binalar olabilir. belki bir park olabilir
vb. dünyayı doldur biraz."
- **Yan yol:** ilk ara sokak artık ofis parselinin hemen yanından geçiyor (`neighborhood.first_cross` 12 → 1 m); ofisin
  iki yanından arkaya giden yol var, arkasında da komşu sıralar.
- **Ofisin arkası park:** iki yan yolun arasındaki arka sıra her zaman park (`TownParks.park`). Ayrıca parsel karışımına
  `park` eklendi (her seviyede ~%10–12 ağırlık, `park.width` 24 m).
- **Park içi:** artı biçimli taş yollar, ortada çeşme, çevresinde çiçek tarhları ve çalılar, yolun iki yanında tarhlar,
  çeşmeye bakan banklar, lambalar, kenarda ağaç sırası, çeyreklerde dağınık ağaç ve çalı, bir çeyrekte oyun alanı
  (kum havuzu, kaydırak, salıncak).
- **Artık şeritler:** parsele sığmayan, ara sokak ya da ofis parseli önünde kalan şeritler boş kalmıyor; seyrek ağaç ve
  çalıyla dolduruluyor (`pocket`).
- **Bahçeler:** her binanın önünde kaldırımdan kapıya taş yürüme yolu (evlerde dar, apartman/dükkânda geniş); evlerde
  kapının bir yanında çalı, öbür yanında çiçek tarhı; arka bahçede iki ağaç ve çalı; geniş yan boşlukta çalı; evlerin
  arka bahçe çiti (sırt sırta iki sıranın ortak sınırına tek sıra çit).
- **Yeni Blender modelleri (`models_town.py`):** çeşme, oyun alanı, çiçek tarhı.
- **Toplu çizim (`ModelBatch`):** mahalledeki binalar, arabalar, ağaçlar, çalılar, tarhlar, çitler ve lambalar aynı
  model başına tek MultiMesh. Mahalle birkaç kat daha kalabalık olduğu hâlde çizim çağrısı aynı kaldı.
  Performans (60 çalışan, ofis 5): ort. 8,2 ms (122 FPS), %99 8,3 ms, çizim çağrısı ~1040. Hedef 16,7 ms.
- **Araç:** `screenshot.tscn -- --edge` artık ofisin arkasını da çekiyor (`edge_back`).
- **Testler (`test_town.gd`):** her ofiste en az bir park var ve parklar yola, ofise, parsellere girmiyor; ofisin
  arkası park; ofisin yanından arkaya giden yol binaya yakın.

## K-162 — Gerçek sokak ve akan hayat (2026-12-04)
Orgo (örnek bir oyunun ekran görüntüsüyle): "kaldırım hiç kaldırım gibi durmuyor… yaya geçidinin altında trafik çizgisi
devam ediyor. hiç kırmızı ışık falan yok. yürüyen rastgele insan yok. geçen araba yok. Evin arkasında bir kaldırım gibi
bir şeyin ucu gözüküyor… hayat akmıyor gibi." Örnekteki genel his (yaşayan mahalle) hedeflendi; o oyunun görünüşü
kopyalanmadı. Plan Orgo'nun onayıyla tek seferde yapıldı.
- **Sokaklar (`src/world/town_streets.gd`, `TownStreets`):**
  - Kaldırım yoldan 12 cm yüksek (`street_layout.sidewalk_top`), yol tarafında açık renk kenar taşı (`curb_*`).
  - Kavşak köşelerinde kaldırım karesi; kaldırım köşeyi döner.
  - Yaya geçidi kaldırım çizgisinin devamında (eskiden kavşağın 1,3 m dışındaydı); iki ucunda kaldırımdan yola inen
    rampa (`ramp_length`). Şerit çizgileri yaya geçidinden önce biter; geçidin önünde dur çizgisi.
  - Asfalt, kaldırım, rampa ve kenar taşları malzeme başına tek mesh: ayrı ayrı yüzlerce parça %99 kare süresini
    16,7 ms'ye çıkarıyordu, birleşince 10 ms'nin altına indi.
  - Binanın önündeki ağaç, lamba, bank, çalı, çit ve billboard kaldırımın üstünde durur (eskiden zemindeydi).
- **Trafik (`town_traffic.gd`, `TownTraffic`):** ofisin çevresindeki kavşaklarda (life_radius) dört trafik ışığı ve
  yaya geçidi levhası (Blender: `traffic_light`, `crossing_sign`). Işık döngüsü: yeşil 9 sn, sarı 2 sn, iki yön de
  kırmızı 1,5 sn; kavşaklar farklı fazda. Arabalar sağ şeritte gider, kırmızıda ve öndeki arabanın arkasında durur,
  sarıda ancak sert frenle durabilecekse geçer, kavşakta %35 döner; çemberden çıkan kenardan yeniden girer.
- **Yayalar (`town_walkers.gd`, `TownWalkers`):** çalışanlarla aynı modüler karakterler, yılın modasına göre rastgele
  kıyafet, tıklanmaz. Kaldırımda yürür; köşede düz devam eder (karşıya, kendi yönündeki trafik akarken = karşı yön
  kırmızıyken), köşeyi döner ya da kendi yolunu geçip döner; yaya geçidinde yola iner. Parktaki banklarda oturanlar.
  `OfficeCharacter.ground_y` eklendi (kaldırımda ayağı kaldırımın üstünde).
- **Hız:** oyuncu duraklatınca sokak durur; açık pencere saati tutarken ve gezinti modunda 1x akar (sokak pencere
  arkasında donmasın); oyun akarken oyun hızıyla, en çok 2x. Yalnız görüntü: kendi zarı var, oyunun zarına ve kayda
  dokunmaz. Sayılar `models.json neighborhood.life` (ofis seviyesine göre 6–14 araba, 8–14 yaya, 4 oturan).
- **Park park edilmiş arabalar yoldan kalktı** (geçen arabalarla çakışıyordu): her iki evden birinin önünde asfalt araba
  yolu ve arabası var; çit orada açılır.
- **Park yolları:** yoldan giriş, kapalı yürüyüş halkası, ortada çeşmeli taş meydan, meydanı halkaya bağlayan iki yan
  yol. "Evin arkasındaki kaldırım ucu" parkın çimende biten yoluydu; artık hiçbir yol çimende bitmiyor.
- **Sınır:** trafik ışıkları ve hareket yalnız ofisin çevresindeki çemberde; uzaktaki kavşaklarda yaya geçidi var, ışık yok.
- **Performans (perf_check, 60 çalışan, ofis 5):** ort. 8,3–9,1 ms, %99 9,5–13,9 ms, çizim çağrısı ~1020.
- **Testler (`tests/test_street_life.gd`):** iki yön asla birlikte yeşil değil ve üç renk sırayla yanıyor; 90 sn
  boyunca arabalar şeritten çıkmıyor ve bir saniyedir kırmızı olan kavşağa girmiyor; hayat oyunun zarını ve kaydını
  değiştirmiyor; duraklatınca sokak duruyor.

## K-163 — Daha ayrıntılı çevre (2026-12-04)
Orgo: "Çevre tasarımını daha detaylı yap". Plan Orgo'nun onayıyla tek seferde yapıldı.
- **Yeni Blender modelleri (`models_town.py`):** çöp kutusu, beton saksı, yangın musluğu, posta kutusu, bisiklet park
  yeri, otobüs durağı (camlı, banklı, durak levhalı), sokak adı levhası, tahterevalli, küçük göl, ikinci renk çiçek
  tarhı; üç dükkân çeşidi (fırın, berber, çiçekçi: tabela ve tente rengi, yazısız ikon, vitrinde ürünler; çiçekçinin
  önünde çiçek kovaları, berberin yanında berber direği).
- **Cephe ayrıntıları (modelin içinde, ek çizim yükü yok):** evlerde pencere altı çiçek kutusu, kapı lambası, paspas;
  apartmanlarda balkon saksıları ve yan duvarda klima dış üniteleri.
- **Yerleşim (`src/world/town_details.gd`, `TownDetails`; ayarlar `models.json neighborhood.furniture`, `bus_stop`,
  `street_sign`, `ground`, `shop_variants`):**
  - Kaldırım eşyaları 8 m'de bir, kaldırımın arsa tarafındaki kenarında (yaya çizgisinden ve yoldan uzak), sırayla çöp
    kutusu, saksı, lamba, yangın musluğu, bisiklet park yeri, posta kutusu. Kavşak, ofis önü, bahçe/araba yolu ve ağaç
    yakınında konmaz. Life çemberinin 1,4 katına kadar.
  - Otobüs durağı: ana yolda iki tane (bu yanda ilk ara sokaktan sonra, karşıda ofisin karşısı), istenen yere en yakın
    binalı parselin önünde, taş zeminli; o evin önüne çit ve araba yolu konmaz. Bankı yayaların oturma yerlerinden.
  - Sokak adı levhası: life çemberindeki kavşakların bir köşesinde; iki levhada yolların adı (Label3D). Adlar uydurma,
    `strings.csv` `STREET_NAME_1..14` (tr/en).
  - Yerde: şeritte rögar kapakları (26 m'de bir), asfalt yamaları, kavşak girişlerinde kaldırım dibinde yağmur
    ızgarası; parsellerin ve parkların çimeninde toprak lekeleri ve küçük çiçek kümeleri (binalar ve yollar dışında).
    Hepsi MultiMesh.
  - Bahçe ve park yolları kaldırımdan farklı taş: `look.json street.path` (karo dokusu, sıcak gri).
  - Dükkân parselleri üç çeşitten biri olur (`shop_variants`).
- **Park:** öbür arka çeyrekte tahterevalli; parkı 34 m'den genişse (ofisin arkasındaki) ön çeyrekte küçük göl; halka
  yolun ön köşelerinde parka bakan bank ve yanında çöp kutusu; çiçek tarhları iki renk sırayla.
- **Performans (perf_check, 60 çalışan, ofis 5):** önce ort. 8,2 ms / %99 9,3 ms; sonra ort. 8,1 ms / %99 8,3 ms,
  çizim çağrısı 1020 → 1061. Fark ölçüm gürültüsü içinde.
- **Testler (`test_town.gd`):** kaldırım eşyaları yolda ya da yaya çizgisinde değil; her ofiste ana yolda otobüs durağı
  var; dükkânlar birden çok çeşit.

## K-164 — Daha ayrıntılı mahalle modelleri (2026-12-04)
Orgo: "çevre çok güzel olmuş ama modellemeyi daha detaylı yapabilir misin?" Önce her model yakından çekildi; ağaç,
lamba, bank, çit, çalı ve insanlar (yapay zekâ modelleri) zaten ayrıntılıydı, dokunulmadı. Kutudan kurulmuş kaba olanlar
Blender betiğiyle yeniden yapıldı (Orgo onayıyla, tek seferde).
- **Dosyalar:** binalar `tools/blender/models_town_detail.py`, arabalar ve küçük eşyalar `models_street_detail.py`
  (400 satır kuralı); `models_town.py` eski kutu modelleri sildi, `TARGETS` bunlarla güncelleniyor.
- **Binalar:** içeri gömük, kasalı ve kayıtlı pencereler (denizlik, lento; evlerde panjur), panelli/camlı kapılar,
  konsollu saçak, basamak ve paspas, köşe taşları (evler) / köşe pilastrları (apartman), kat silmeleri, korniş, kiremit
  sıraları ve mahya, saçak altı tahtası, oluk ve yağmur boruları, bacada başlık. Dükkânda pilastrlar, alt kaplama,
  bölmeli vitrin, camlı kapı ve itme kolu, çerçeveli tabela, kavisli tente ve saçağı, demir kollar, çatıda klima, su
  deposu, kapak. Apartmanda çubuk korkuluklu balkonlar, merdivenli ve sütunlu giriş saçağı. İş binasında köşe
  kolonları, cam kayıtları, döşeme çizgileri, sütunlu cam giriş, çatı korkuluğu, makine dairesi, anten.
- **Arabalar:** jantlı lastik, kabarık çamurluk, tampon, ızgara, çerçeveli far/stop, plaka, ayna, kapı çizgisi ve
  kolları, eğik ön/arka cam ve yan camlar. Üç gövde: sedan, hatchback (kısa, dik arka), minibüs (yüksek kasa, sıra
  camlar, sürgülü kapı, tavan barları); renklerle altı model. Minibüs araba yoluna sığmadığı için yalnız trafikte
  (`neighborhood.parked_cars`); trafikte araba boyu 3,9 → 4,3 m.
- **Küçük eşyalar:** çıtalı çöp kutusu, kavisli posta kutusu, çerçeveli otobüs durağı (kolçaklı bank, tarife), trafik
  ışığında arka levha, güneşlik yanları, yaya düğmesi, cıvatalı kaide.
- **Üçgen:** bina ≤ 7.960, araba ≤ 2.820, küçük eşya ≤ 1.250 (sınırlar 8.000 / 3.000). Model ölçüleri `models.json`
  `town` güncellendi.
- **Performans (perf_check, 60 çalışan, ofis 5):** önce ort. 8,1 ms. Ayrıntılı modellerle 11,1 ms oldu; ölçüm farkın
  gölge haritasından geldiğini gösterdi (mahalle gölgesi kapalıyken 9 ms). Küçük eşyalar (taban < 1,3 m:
  `neighborhood.shadow_min`) artık gölge düşürmüyor → ort. 9,9–10,2 ms, %99 11,4–11,9 ms. Hedef 16,7 ms. Büyük modeller
  40 m'lik bölgelere ayrılarak toplu çiziliyor (`batch_chunk`); ölçülen kazancı küçük ama ekran dışı elemeye yarıyor.

## K-165 — Model hataları: kaldırım titremesi, boş bitkiler, mobilya ölçüsü (2026-12-04)
Orgo gezinti modunda gördü: "kaldırım flickrlanıyor. bitkilerin ağacın içi boş … koltuklar vb. çok küçük insanların
elleri klavyeye yetmiyor."
- **Kaldırım titremesi:** kenar taşının ve kaldırım diliminin yola bakan yüzleri aynı düzlemdeydi (z-fighting).
  Kaldırım dilimi artık kenar taşının arkasından başlıyor (`TownStreets`).
- **Boş ağaç ve çalılar:** yapay zekâ modellerinde yaprak kartları tek yüzlüydü ve içleri boştu. `models.json
  foliage`: listelenen modellerin (sokak ağacı, çalı, çit çalısı) kartları iki yüzlü çizilir ve içlerine koyu yeşil
  dolgu kütleleri konur (`ModelLibrary._foliage`; konum ve boyut modelin ölçüsüne oranla). Model dosyaları değişmedi.
- **Masa:** oturan karakter sandalyeyi masaya çeker (`props.desk.seat_pull` 0,25 m; yalnız görüntü, düzenin oturma
  noktası değişmedi), sandalye de onunla kayar; bilgisayar masanın ortasından oturan tarafa 10 cm (eskiden 10 cm öbür
  yana itilmişti: `equip_toward_seat`). Eller artık klavyede.
- **Mobilya ölçüsü:** kanepe görüntüde ×1,3 (`props.sofa.grow`; arkası duvarda kalır, odaya doğru büyür, düzendeki
  engel kutusu değişmez); ofis sandalyesi 0,5 → 0,58 m taban, boy 0,9 → 1,0 m.
- **Performans:** değişmedi (5. ofis, 60 çalışan: ort. ~10,2 ms).
- **Test:** `test_town` — bitki dolgusu sayısı ve kartların iki yüzlü olması.

## K-166 — Bitkilerin içi kendi yapraklarıyla, ağaca dallar, lavabo (2026-12-05)
Orgo: "bu bitkilerin içine koyduğunun renkleri bile tutmuyor ki … agaca dallar falan ekleyip … ayrıca lavabo da aşırı
küçük duruyor." K-165'teki düz yeşil dolgu kütleleri kaldırıldı.
- **İç katmanlar (`ModelLibrary._foliage`, `models.json foliage.shells`):** bitkinin kendi modelinin tepe merkezi
  etrafında küçültülmüş (ağaç 0,76 ve 0,5), döndürülmüş (55°, 130°) ve hafif koyulaştırılmış (×0,8, ×0,64) kopyaları
  içeri konur; doku ve renkler birebir aynı, boşluklar yapraklarla kapanır. Kartlar iki yüzlü kalır. Çalı ve çit
  çalısında da iki katman.
- **Dallar (`foliage.branches`):** sokak ağacında gövdenin %42 yüksekliğinden tepe tacına uzanan altı kabuk renginde dal.
- **Lavabo:** asıl sorun ölçüydü: lavabo modeli orantılı sığdırıldığı için musluk payıyla alçak ve dar kalıyor, yanındaki
  düz turuncu tezgâh kutularından aşağıda duruyordu. Artık lavabo modülü tam doldurur (`ModelLibrary.instance`
  `stretch`), tezgâh yüzeyi musluk payı düşülerek (`kitchen_sink.top_ratio` 0,76) yan tezgâhlarla aynı hizada. Yan
  modüller düz kutu yerine dolap gövdesi, kapak araları, kulplar, süpürgelik ve taşkın tezgâh tablası. Tezgâh görüntüde
  ×1,1 (`grow`; arkası duvarda).
- **Toplu çizim:** ağaçlar da bölgelere ayrılıyor (`batch_chunk_min` 3 → 2 m): iç katmanlarla iki katına çıkan üçgene
  rağmen 5. ofiste ort. 7,2 ms (önce ~10 ms).
- **Araç:** `screenshot.tscn -- --closeup` gezintide göz hizasından bina önü, çit çalısı ve mutfak lavabosu çeker.
- **Test:** `test_town` iç katman sayısı ve iki yüzlü kartlar.

## K-167 — Ofisin çatısı yalnız gezintide (2026-12-05)
Orgo: "ofisimizin çatısı yok. ama bu çatı sadece fps moda geçince gözükmeli. normalde olmamalı".
- **`TourRoof` (`src/world/tour_roof.gd`):** gezinti modu başlarken TourCamera tavanla birlikte kurar, bitince siler;
  kuşbakışında bina üstten açık kalır (içerisi görünsün). K-148'deki düz tavan içeriden görünmeye devam ediyor.
- **Biçim:** dört yanı eğimli kırma çatı, uzun kenar boyunca mahya; saçak duvardan 0,55 m taşar; kiremit görünümü karo
  dokusunun kiremit rengine boyanmasıyla (dünya koordinatında döşenir), iki yüzlü (saçak altından da görünür); alın
  tahtası, oluk ve mahya kapağı. Gölge düşürmez (güneş içeriyi aydınlatmaya devam eder).
- **Ölçü:** eğim 28° (20° denendi: binanın dibinden yalnız ince bir şerit görünüyordu). Ayarlar `look.json tour.roof`.
- **Araç:** `screenshot.tscn -- --closeup` artık yolun karşısından binayı da çeker (`close_roof`).
- **Test (`test_tour`):** kuşbakışında çatı yok, gezintide var, çıkınca kalkıyor.

## K-168 — Ofisler kat planlarına göre (2026-12-05)
Orgo: "bunları incele ve ofisleri bu planlara benzer olacak şekilde uyarla" (plan: `docs/reference/kat_planlari/`
Ajans-Kat-Planlari-Guncel.pdf; sayfa görüntüleri aynı klasörde). Bu parça ofis 1–4; kampüsün iki katı K-169'da.
- **Biçim (`office_layouts.json`, `RoomFixtures`):** odalar artık plandaki gibi elle yerleşiyor. Odada `desks`
  (tek tek, `row` sıra, `pairs` karşılıklı ada) ve `items` (eşya türü, kapladığı alan, yön, sandalye sayısı) varsa
  kendiliğinden döşeme (DeskLayout) yerine bunlar kullanılır. Odanın kapısı kenarın ortasında olmak zorunda değil
  (`door_at`, `door_width`), binanın girişi de (`entrance_at`): plandaki koridor uçları.
- **Yerleşimler:** Garaj (mutfak şeridi + WC + açık çalışma alanı, kanepe); Pasaj (ortada 2 m koridor — planda 1,5 m,
  yürüme ızgarasında tek hücre kalıyordu —, çalışma odası 3 karşılıklı çift, mutfak+masa, WC, oyun odası, müdür odası,
  toplantı odası; giriş doğuda); Atölye (koridor, iki çalışma odası, toplantı, müdür, dinlenme, mutfak, WC; giriş batıda);
  Plaza (koridor, üç çalışma odası + bir boş alan, merdiven/asansör, resepsiyon, toplantı, müdür, mutfak, WC).
- **Kapasite aynı kaldı (2/6/12/30):** masa sayısı kapasiteyi karşılıyor (3/7/13/32). Plaza'nın planında 16 masa vardı;
  kapasite 30 korunsun diye çalışma odalarına sıra eklendi (5'li üç sıra, 4'lü ikişer sıra). Kampüs (120 → 100) K-169'da.
- **Kurucu müdür odasında:** müdür odası olan ofislerde kurucunun masası orada (her zaman 0 numaralı masa); garajda
  planda büyük çizilen masa.
- **Yeni oda türleri (`room_types.json`):** koridor, müdür odası, WC, oyun odası, merdiven. Hepsi etkisiz (görünüş ve
  yürüme). Oyun odasındaki langırtın başı "dinlenme" bekleme noktası (masası olmayanlar oraya gider).
- **Oda çizme alanı:** eskiden yalnız "boş alan"a oda çizilebiliyordu; planlarda boş alan yok. Artık `replaceable`
  türlerin (boş alan, dinlenme odası, oyun odası) içine de çizilir, altta kalan eşyalar kalkar. Atölye: dinlenme odası
  (4×5); Plaza: kuzeydoğudaki boş oda (7×9,5) + resepsiyon. Eskisine göre daha az yer (atölye 60 → 20 m²,
  plaza 160 → 106 m²) — Orgo'ya soruldu.
- **Çalışma alanı (kalabalık/konfor):** çalışma odaları küçüldü; koridor ve müdür odası da çalışma alanı sayılır
  (`work_area`), yoksa pasajda 6 kişi kalabalık cezası alıyordu.
- **Dinlenme odası kapandı:** atölye ve plazada dinlenme odası artık kapılı oda → tükenmişlik etkisi (×1,5) bu
  ofislerde kendiliğinden geliyor (eskiden açık köşeydi, etkisizdi). Denge ölçümü aşağıda.
- **Eski kayıtlar (`LayoutMigration`, `layout_rev`):** planı değişen ofiste oyuncunun duvar işlemleri silinir; çizdiği
  odalar yeni planda yerine sığıyorsa kalır; eşyalar yerinde kalabiliyorsa kalır. Düşen her şeyin bedeli tam iade
  (`build.layout_change_refund` 1,0), kasa defterine "iade" olarak yazılır.
- **Modeller (`tools/blender/models_rooms.py`):** klozet, lavabo, langırt, dart tahtası (duvarda, yolu kapatmaz),
  resepsiyon bankosu, alçak dolap, merdiven, asansör. Toplantı/mutfak masalarına sandalye çiziliyor; tezgâh dönebiliyor.
- **Kod:** `OfficeLayout` 400 satırı geçti, yürüme ızgarası ve eşya sığdırma `LayoutGrid`'e (temel sınıf) ayrıldı.
- **Araç:** `screenshot.tscn -- --plan --level=N` tam tepeden dik çekim (planla yan yana koymak için). Karşılaştırmalar
  `docs/screenshots/kat_planlari/`.

## K-169 — Kampüs iki katlı, merdiven, asansör ve kat seçici (2026-12-05)
Orgo: "son binayı iki katlı yapma kararı aldım o yüzden merdiven ve iki kat arasında yukarı aşağı gitmemizi sağlayan bir
araç da yapman lazım. aynı sims,inzoi vb. oyunlarındaki gibi". Plan: `docs/reference/kat_planlari/5_kampus_*.png`.
- **Ölçü ve kapasite:** kampüs 44×32 tek kat → 30×20 iki kat (plandaki gibi). Masalar zeminde 45 (kurucu müdür
  odasında), üstte 55 → kapasite 120 → 100 (`offices.json`; Orgo onayladı). Denge ölçümü aşağıda.
- **Veri (`office_layouts.json` "floors", "links"):** her katın kendi odaları ve döşemesiz alanları (`voids`: iki kat
  yüksekliğindeki basket sahası ve bahçe, merdiven boşluğu; `rail` korkuluklu kenarlar). Geçitler: merdiven
  (`a` alt ayak, `lo`–`hi` basamaklar, `b` üst varış) ve asansör (`door` kapı önü, `inside` kabin).
- **Düzen (`OfficeLayout`):** zemin katın düzeni bütün katları tutar (`levels`); her katın duvarı, eşyası, yürüme
  ızgarası ayrı. Zemin katın `desks` listesi iki katın masalarını taşır ("floor" alanıyla) — masa sayısı, konfor ve
  masa atama değişmeden çalışsın diye. Oda etkileri (kapalı oda) ve çalışma alanı iki kattan toplanır; üst kattaki
  dinlenme odası kapalı olduğu için tükenmişlik etkisi kampüste geliyor (eskiden açık köşeydi).
- **Yol (`FloorRoute`):** başka kattaki hedefe en kısa toplam yürüyüşle; asansöre binmek 4 m yürümeye bedel
  (`look.json storeys.elevator_cost`) → kısa yolda merdiven, merdiven uzak kalınca asansör. Karakterler merdivende
  eğimli, asansörde kabinin içinde dikey çıkar (`OfficeCharacter.walk3`).
- **Görünüş (`OfficeStoreys`):** her kat kendi düğümünde, kat yüksekliği 3 m (`walls.floor_height`); üst katın
  zemini 0,3 m döşeme, alttaki katın tavanı. Alt katların dış duvarı döşemeye kadar uzar. Boşluklarda döşeme delik,
  kenarda korkuluk. Odalar arası 2 m'lik koridor açıklıklarına kapı kasası konmaz (iki ucu da oda köşesi).
- **Kat seçici (Sims gibi):** sağ altta, dokla aynı hizada krem kapsül: ▼ "Zemin kat / 1. kat" ▲; Page Up / Page Down.
  Seçili katın üstündeki katlar ve oradaki çalışanlar gizlenir, kamera o katın yüksekliğine çıkar, yalnız seçili katın
  kameraya bakan dış duvarları alçalır. Tek katlı ofiste görünmez. Taslaklarda yok; Orgo istediği için eklendi.
- **Gezinti modu:** merdivene alt ya da üst ağzından girilir, basamaklarda yükseklik kademeli artar, ortasında üst
  kata geçilir; üst katta boşluklara basılmaz. Tavan ve çatı en üst katın üstünde.
- **Şimdilik zemin katta:** inşa modu (eşya, duvar, oda çizme) yalnız zemin katta çalışıyor; üst kata eşya koymak
  ayrı iş. Kampüste oda çizilebilecek alan spor salonu ve bahçe (46 m²; eskiden 320 m² boş alan).
- **Modeller:** koşu bandı, kondisyon bisikleti, ağırlık rafı, basket potası (`models_rooms.py`); bahçede sokak bankı.
- **Kod:** `OfficeWorld`/`OfficeDressing` 400 satırı geçmesin diye çalışan etkinlikleri `OfficeActivity`'ye, mutfak
  tezgâhı `CounterBuilder`'a, kendiliğinden döşeme `RoomFixtures.auto`'ya taşındı.
- **Araç:** `screenshot.tscn -- --floor=1 [--staff=60] [--settle=25]`, gezinti çekiminde `tour_stairs`, `tour_upstairs`.
- **Denge ölçümü (K-168/K-169):** 10 yıl × 200 koşu: değişiklik öncesi ve sonrası birebir aynı (iflas %15 / %0,5,
  bilgili puan 7,62). 35 yıl × 60 koşu, bilgili bot: kapasite 100 ile 120 birebir aynı (kampüse Y24, ekip en çok ~33
  kişi; 100 sınırına hiç dayanmıyor). Kapasite düşüşü botların oyununu etkilemiyor.

## K-170 — Geliştirici kısayolu: F9 sonraki ofis (2026-12-05)
Orgo: "diğer ofisleri nasıl görebilirim? … illa oynamam mı lazım?" → "evet F9 kısayolunu ekle".
- Ana ekranda F9 bir sonraki ofis seviyesine geçer, 5'ten sonra garaja döner (`DevCycleOfficeCommand`). Sağ üstte
  "Geliştirici (F9): <ofis adı>" bildirimi çıkar.
- Yalnız geliştirme sürümünde (`OS.is_debug_build()`: editörden ya da proje klasöründen açılan oyun); Steam'e çıkan
  sürümde çalışmaz.
- Koşul ve para istemez, iade de yapmaz; oyuncunun çizdiği oda, duvar ve eşyalar taşınmadaki gibi bırakılır, masa
  kalitesi kalır. Kapasiteyi aşan çalışanlar işten çıkmaz (masası olmayan dinlenme alanında bekler).

## K-171 — Merdivenler, tam boy duvarlar, kapı üstü (2026-12-05)
Orgo (ekran görüntüleriyle): "duvarlar niye böyle. neden merdivenin çıkışı yok. merdiven neden ters? duvarlar neden
yarıya kadar? kapı kirişlerinin üstü neden boş?"
- **Kampüs merdiveni çevrildi:** ayağı merdiven odasının kapısına (güney) bakıyor, kuzeye çıkıyor; üst katta varış
  kuzey duvarın önünde, boşluğun korkuluğu güney/doğu/batıda. Eskiden kapıdan girince merdivenin yüksek ucu karşıya
  geliyordu.
- **Plaza merdiveni aşağı iniyor:** plaza bir kulenin katı; merdiven tavana dayanıp bitiyordu. Artık zemindeki
  korkuluklu boşluktan kulenin alt katlarına iniyor (`voids` "pit": kuyu duvarları ve dibi, altında çimen kesilir;
  eşyada `y` −3 m). Kimse kullanmıyor, süs.
- **Gezintide duvarlar tam boy:** bölme duvarları da dış duvar boyunda kuruluyor (tavana değiyor; kampüsün alt katında
  döşemeye kadar). Kuşbakışında eskisi gibi 1,3 m'ye iniyorlar (içerisi görünsün, Sims'teki kesik duvar görünümü).
- **Kapı üstü dolu:** iç kapıların başlığının üstü duvar boyuna kadar lento + pervaz (dış kapıda zaten vardı).
  Kuşbakışında alçak bölme duvarında kasa da duvar boyuna iner, başlık gizlenir (K-159'daki "tam boy kasa" seçimi
  kuşbakışında duvarın üstünde boşta duran kiriş bırakıyordu; Orgo beğenmedi).
- **Müdür odası duvarı** koyu kahve değil krem (`walls_by_room.manager`).

## K-172 — Üst kata eşya (2026-12-05)
Orgo: "üst kata da eşya koyabilelim".
- İnşa modu kat seçicideki **seçili kata** eşya koyar: fare o katın döşeme düzleminde, önizleme o katta, duvara
  yaslama o katın duvarlarına. Eşya kaydında `"floor"` (yoksa zemin); `PlaceFurnitureCommand`/`BuildSystem.place`
  kat alır. Kaldır aracı da seçili kattaki eşyayı satar.
- Her katın düzeni yalnız kendi katının eşyalarını taşır; eşyanın `index`i bütün listedeki sırası (satış ona göre).
  Üst kattaki eşyalar da konfor ve çeşitlilik sayılır (oda kalitesi).
- Döşemesiz alana (iki kat yüksekliğindeki saha, merdiven boşluğu) eşya konmaz (`furniture_free`; önceden zemin
  katta boşluk yoktu, sınanmamıştı).
- **Duvar, kapı ve oda çizme yalnız zemin katta:** üst kattayken bu araçlar "Üst katta yalnız eşya konur…" der.
  İstenirse ayrı iş.
- Eski kayıtların uydurulması (`LayoutMigration`) eşyayı kendi katında dener.

## K-173 — Oda içi yerleşimler mantıklı hâle (2026-12-05)
Orgo: "bence oda tasarımlarında bir sıkıntı var. eşyaların konumlandırmalarını vb. mantıklı bir şekilde yapar mısın?"
Her ofis tepeden çekilip oda oda gözden geçirildi; düzeltilenler:
- **Tezgâhlar duvarda:** plaza ve kampüs üst bant mutfağında tezgâh odanın ortasında boşta duruyordu; artık duvara
  dayalı (plaza doğu duvarı, kampüs kuzey duvarı), masa önünde.
- **Masa adaları ortada:** pasaj, atölye ve plazada masalar odanın bir köşesine yığılıp yarısı boş kalıyordu. Artık
  karşılıklı adalar odanın ortasında, kuzey duvarında ortalı beyaz tahta/kitaplık. Atölyedeki dağınık tek masalar
  3'lü adaya döndü. Plaza: 1. oda 4'lü iki ada (16), 2. ve 3. oda 2'li iki ada (8+8) — kapasite 30 korunuyor (32 + kurucu).
  Kampüsün üst bant odalarında adalar odanın ortasına indi.
- **Oturma köşeleri:** dinlenme odaları ve resepsiyonda kanepeler iki duvarda karşılıklı, ortada halı üstünde orta
  sehpa (yeni model `coffee_table`). Plaza resepsiyonunda banko kapıya bakıyor, arkasında sandalye; kanepeler aşağıda
  bekleme köşesi. `spot_gap`: sehpalı kanepenin önündeki boşluk kısa (oturan sehpanın içinde durmasın).
- **Müdür odaları:** kitaplık (duvara dayalı), misafir sandalyeleri, kanepe önünde sehpa.
- **Oyun odası:** langırt halının üstünde ortada, karşısında izleyici kanepesi, dart doğu duvarında.
- **WC:** klozetler eşit aralıklı, aralarında bölme (yeni model `stall_partition`), lavabo kapının yanında.
- **Atölye toplantı masası** odanın ortasında.
- Yeni eşya türleri (`models.json props`): `coffee_table`, `stall_partition`, `rug` (yere serili, yürüme yolunu
  kapatmaz; halı modelini kullanır).
- **Test:** halı testleri 2×2 m boş köşe kalmayan pasajdan atölyeye taşındı; duvar testindeki örnek duvar oyun
  odasında sehpa/halıdan uzağa (x = 4) kaydı.

## K-174 — Örnek görsel gibi: karşıdan kamera, oyuncak ev kesiği, yumuşak sıcak ışık (2026-12-06)
Orgo: "oyun hala istediğim gibi gözükmüyor yaa. buradaki gibi temiz gözükmesi için ne yapmamız lazım" (örnek: tek katlı
ofis, tepeden neredeyse izometrik, oyuncak ev gibi kesik). Beş maddelik planın 1. (kamera, kesik duvar) ve 2. (ışık,
renk) maddeleri; 3–5 (duvar giydirme, dekor, dış cephe) ve modellerin ayrıntılandırılması sırada.
- **Kamera:** 45° çapraz yerine binanın uzun yüzüne karşıdan (`camera.yaw` 0, `face_side`); bina ekranda yatay. Girişler
  çoğu ofiste kısa kenarda olduğu için girişe bakmak binayı ekranın derinliğine uzatıyordu. Eğim −50°, açılış kadrajı
  bina köşegeni × 1,2, bakılan nokta binanın ortası (`far_shift` 0). Q/E yine 90°.
- **Kesik duvar (Sims kesiği, örnekteki gibi):** seçili katta kameraya bakan dış duvar zemin hizasına (`cut_height`
  0,3 m) iner; kameranın önünden enine geçen bölme duvarları `partition_height` 1,05 m; arka dış duvar ve kameraya
  paralel duvarlar tam boy (örnekte de odaları ayıran dik duvarlar ve arka duvar tam). Orgo'nun ilk tarifinde "bütün
  duvarlar aynı alçak boy" vardı; örnek görsele göre yapıldı, Orgo'ya söylendi. Kesik bölmelerde kapı açıklığının
  üstünden duvar kapağı hizasında ahşap kiriş geçer. Duvar kapağı (pervaz) 0,30 × 0,10 m.
- **Işık:** AgX; pozlama 1,08, beyaz 8, kontrast 0,96; ortam ışığı sıcak ve daha güçlü (0,62); güneş 1,7, açısal boy
  1,6° (yumuşak gölge kenarı), gölge bulanıklığı 6, gölge saydamlığı 0,55; SSAO daha geniş ve yumuşak; parlama 0,15,
  bloom kapalı. Masa lambası 2,6 → 0,7 (ampul parıltısı 7 → 2), oda ışığı 0,6 → 0,4.
- **Renk:** parke koyu kırmızıdan açık bal rengine; koridor beyaz karodan parkeye (örnekteki gibi); dinlenme ve müdür
  odası parkesi de açıldı.
- **Performans (5. ofis, 60 çalışan):** ort. 9,3 ms (önce ~7 ms), %99 10,6 ms; hedef 16,7 ms. Artış çoğunlukla yumuşak
  gölgelerden (`sun.angular_distance`); gerekirse düşük kalitede kapatılabilir.
- **Görüntüler:** `docs/screenshots/gorunum/ofis_3_ornek_once_sonra.png`, `ofis_5_ornek_once_sonra.png` (örnek | önce |
  sonra).
- **Test:** `test_storeys.test_front_view_cuts_walls_like_a_dollhouse`.

## K-175 — Duvar giydirme, dekor, dış cephe (2026-12-06)
K-174'teki beş maddelik planın 3–5. maddeleri (Orgo: "Önce görünüş 3-5").
- **Duvarlar (`WallDressing`, `WorldLook.face_look`):** bölme duvarı artık iki yarım katman; her yüz kendi odasının duvar
  kâğıdını alır (eskiden düz krem panoydu). Kâğıdı tanımsız odalar `wallpapers.default` (yeşil yaprak deseni);
  koridor, müdür, dinlenme, oyun odası ve arşive kâğıt tanımlandı. Bütün iç yüzlerde süpürgelik. Aplik lambalar
  (ışık kaynağı yok, ampul parlar): bölmede aralıklı, dış duvarda uçlara yakın iki tane (ortada poster ve raf).
  Bölme duvarı yüzlerinin ortasında çerçeveli tablo (3 resim: manzara, soyut, bitki). Önünde boylu eşya (kitaplık,
  beyaz tahta) varsa tablo/aplik konmaz; duvar kesilince boyundan yüksekte kalanlar gizlenir.
- **Dekor:** koridorlarda yolluk; toplantı masalarının altında dikdörtgen halı; köşe saksıları daha çok odada ve
  oda başına 4'e kadar, uzun bitki standı eklendi. Yere serili kilimler zemin karosunun 2 cm üstünde (iç içe
  titremesin).
- **Dış cephe:** binanın dibinde 0,4 m kaide bandı; dış duvarlarda 3,4 m'de bir pencere, giriş (sokak) cephesinde
  pencere üstünde çizgili tente; zemin katta pencere altında yerde çiçek kasası. Pencere ve tente duvar kesilince
  gizlenir.
- **Örnekten kalan farklar:** örnekte bina yüksek bir kaidenin üstünde, öndeki cephe ve pencereler kuşbakışında
  görünüyor; bizde zemin yer seviyesinde olduğundan ön cephe kesiliyor, pencereler arka ve yan cephelerde ve gezintide
  görünüyor. Odalara özel tema eşyaları (çekim stüdyosu ışıkları, köşe koltuk vb.) yok; modeller işinde ele alınabilir.
- **Yeni modeller (`models_rooms.py`):** `wall_art_a/b/c`, `runner`, `rug_rect`, `window`, `awning`.
- **Performans (5. ofis, 60 çalışan):** ort. 10,0 ms (K-174'te 9,3), %99 12,1 ms; hedef 16,7 ms.
- **Görüntüler:** `docs/screenshots/gorunum/ofis_3_ornek_ve_giydirme.png`, `ofis_5_ornek_ve_giydirme.png`.

## K-176 — Ofis eşyası modelleri ayrıntılandı (2026-12-06)
Orgo: "modelleri tekrar elden geçir daha detaylı yap"; sıra: önce kamera/ışık (K-174), görünüş (K-175), sonra
modeller; ilk grup ofis eşyaları.
- **Kapsam:** kodla (Blender betiği) yapılmış ofis eşyaları ikinci sürüme geçti (`tools/blender/models_detail.py`,
  aynı adla `build_all.py` TARGETS'ta öncekilerin yerine): toplantı masası, resepsiyon, alçak dolap, langırt, klozet,
  lavabo, koşu bandı, kondisyon bisikleti, basket potası, tuvalet bölmesi. Masa, sandalye, kanepe, kitaplık ve
  mutfak lavabosu Tripo'dan gelen dokulu modeller; dokunulmadı.
- **Ayrıntılar:** masa üstünde dizüstü, defter, kalem, sürahi, bardak, saksı; resepsiyonda çıtalı panel, pirinç logo
  plakası, taş tabla, zil, telefon, evrak; dolapta sivri ayaklar, çerçeveli kapak, topuz, kitaplar, çiçekli vazo;
  langırtta kale, saha çizgileri, başlı oyuncular, kauçuk saplar, sayı boncukları, çapraz ayak bağı; klozette oturak
  halkası, kapak, çift basmalı düğme, kâğıt askısı; lavaboda çerçeveli ayna, raf, sabunluk, havlu; spor aletlerinde
  konsol, bardaklık, volan kapağı, pedal; potada pano çizgileri, file, sünger kaplama.
- **Ölçü düzeltmesi:** `models.json` boyları modellerin gerçek boyuyla eşitlendi (ör. masa 0,75 → 0,98 m: üstündeki
  sürahi dahil). Eskiden boy kısa yazıldığı için model orantılı küçülüyordu (toplantı masası, langırt). Oyun odasında
  langırtın alanı sapları da kapsıyor (1,4 × 1,14 m).
- **Performans (5. ofis):** ort. 9,3 ms. Model denetimi 139/139 sorunsuz.
- **Araç:** `model_preview.tscn -- --close --only=props.` (ölçü küpsüz yakın çekim).
- **Görüntü:** `docs/screenshots/gorunum/modeller_once_sonra.png` (her model için önce | sonra).

## K-177 — Mobilya modelleri ayrıntılandı (2026-12-06)
Modeller işinin ikinci grubu (Orgo: "Evet, mobilyalara geç"). Kodla yapılmış 9 satın alınan mobilya
`models_detail.py`'de ikinci sürüme geçti: semaver, filtre kahve, espresso, su sebili, beyaz tahta, ilham panosu,
pikap dolabı, ödül vitrini, neon tabela. Saksılar, raflı bitki, kitaplık, kedi, asılı saksı, çiçek kasası ve yuvarlak
halı Tripo modelleri; dokunulmadı.
- **Ortak:** içecek makinelerinin dolabı iki çerçeveli kapak, kulp, süpürgelik, taş tezgâh ve fayans arkalık;
  panoların ayağında tekerlek yuvası, ara bağlantı ve yükseklik ayarı.
- **Ayrıntılar:** semaverde kulp, musluk, tabaklı çay bardakları, şekerlik; filtre kahvede su haznesi penceresi,
  sürahide kahve, ışıklı düğme, kupa askısı, kahve paketi; espressoda portafiltre kolları, çift manometre, buhar
  çubuğu, ızgaralı tepsi, değirmen; sebilde bardak tüpü, ızgara, bilezikli damacana; beyaz tahtada çubuk grafik,
  mıknatıs, silgi; panoda polaroidler, iple bağlı iğneler, kartela, kuru çiçek; pikapta hoparlör ızgaraları, plak
  bölmesi, ton kolu, plak kapağı; vitrinde kapak çerçevesi, raf ışıkları, yıldızlı ödüller, plaketler; neonda vida,
  kablo ve güç kutusu.
- **Not:** paletteki "cam" rengi opak; vitrine cam konunca kupalar görünmüyordu, yalnız kapak çerçevesi kaldı.
- **Performans (5. ofis):** ort. 9,4 ms. Model denetimi 139/139.
- **Görüntü:** `docs/screenshots/gorunum/mobilyalar_once_sonra.png`.

## K-178 — Bilgisayar ve süs modelleri ayrıntılandı (2026-12-06)
Modeller işinin üçüncü grubu (Orgo: "Evet, devam et"). `models_detail.py`'de ikinci sürüm:
- **2010'lar bilgisayarı (`imak`):** ekranda masaüstü pencereleri, kamera noktası; önde ince klavye, fare ve mantar
  altlık (taban 0,6 × 0,28 m; models.json güncellendi).
- **Saksılar (küçük, orta):** tabaklı saksı, ağız bileziği ve süs bandı, toprakta çakıllar, kümelere uzanan dallar.
  Kümelerden taşan tek tek yaprak kartları denendi; düz çubuk gibi durduğu için kaldırıldı.
- **Petek raf:** açık renk arka panolar; saksı, mum, kitaplar ve kitap desteği, pirinç vazoda kuru dal, çerçeveli
  fotoğraf.
- **Akustik panel:** iki tonlu çıtalar, pirinç köşe başlıkları, önünde küçük raf, saksı ve kitap (derinlik 0,19 m).
- Diğer bilgisayarlar (386, G4, M-çip), raflı bitki, kitaplık, kedi, asılı saksı, çiçek kasası, halı ve sokak
  eşyalarının çoğu Tripo modelleri; dokunulmadı. Tablo, pencere, tente K-175'te yeni yapılmıştı.
- **Performans (5. ofis):** ort. 9,4 ms (%99 13,9 ms). Model denetimi 139/139.
- **Görüntü:** `docs/screenshots/gorunum/susler_once_sonra.png`.

## K-179 — Yumuşak köşeler (2026-12-06)
Orgo: "bu yaptığın modellerde texture eksikliği … ve keskin köşeleri olması" gözüne batıyor; köşelerle başlandı
(dokular için ChatGPT listesi `art/malzeme_dokulari_listesi.pdf` ve rehber 6.1'de; dokular gelince ayrı iş).
- **`Builder(soft=True)` (`tools/blender/common.py`):** her kutu ve silindirin keskin kenarına ince pah: parçanın en küçük
  ölçüsü × 0,12 (en çok 1,5 cm). İlk sürümde × 0,35 / en çok 9 cm idi; Orgo "kenarları yumuşak derken kast ettiğim bu
  değildi. hiçbir dolap böyle gözükmez" dedi (dolaplar şişkin yastık gibiydi). Klozet oturağı da kısa kutulardan
  boncuklu halka yerine düz disk oldu; 8 cm'den küçük parçalar tek basamaklı pah alır (üçgen şişmesin), 3 cm'den
  ince çizgi/etiket parçaları düz kalır. Sayılar `SOFT_*` sabitlerinde.
- **Kapsam:** kodla yapılmış bütün oda eşyaları, mobilyalar, süsler, merdiven, asansör, tablo, pencere, tente
  (`models_rooms.py`, `models_detail.py`, 36 model). Langırt ve ağırlık rafı yüzlerce küçük parçadan oluştuğu için
  yumuşatılmadı (üçgen sınırını aşıyordu); gövdelerinde zaten elle pah var. Neon tüplerde tek basamak.
- **Denetim:** 139/139 model sınırlar içinde. **Performans (5. ofis):** ort. 10,4 ms (önce 9,4), %99 13,6 ms;
  hedef 16,7 ms.
- **Görüntü:** `docs/screenshots/gorunum/yumusak_kose_once_sonra.png`.

## K-180 — Malzeme dokuları (2026-12-06)
Orgo'nun ChatGPT'ye ürettirdiği 9 doku (`mat_wood/metal/fabric/ceramic/paint/clay/stone/leaf/cork`, açık ve sade,
dikişsiz) kodla yapılmış eşyalara işlendi.
- **Hazırlama:** `art/incoming/textures/mat_*.png` → `tools/prepare_textures.gd` (`texture_prep.json`, tamamen gri:
  sat 0) → `assets/textures/surfaces/`. Renk dokudan değil paletten gelir; doku yalnızca açık/koyu desen verir.
- **Gölgelendirici (`src/world/surface_detail.gdshader`, `SurfaceDetail`):** modeller tek "palette" malzemesi
  kullandığı için her parçanın renk karesi UV'den bulunur ve kareye bağlı malzemenin dokusu modelin kendi ekseninde
  üç yönden (triplanar) döşenir; masa döndürülse de damar masayla döner, ölçeklenince sünmez. Dokunun parlaklığı
  ortalama ve sapmasına göre normalleştirilir; `contrast` bir sapmalık desenin rengi yüzde kaç değiştireceğidir
  (ahşap 0,07, porselen 0,012). Malzeme pürüzlülüğü de buradan (metal ve porselen daha parlak).
- **Eşleme `data/look.json` "surface_detail":** palet karesi adı → malzeme (`colors`); kare sırası Blender'ın yazdığı
  `assets/textures/palette_names.json` (common.write_palette_names). Tek renk birden çok malzemede kullanılıyorsa
  (krem: kapak ve saksı) en yaygın olan seçildi; değiştirmek için yalnız `colors`.
- **Kapsam:** `props`, `furniture`, `decor`, `equipment` klasörleri; mahalle (town/street) ve yaprak kartlı ağaç
  dokunmaz. Tripo modellerinin kendi dokusu var, onlar değişmez (malzemeleri "palette" değil).
- Model önbelleğe ilk yüklenirken bir kez değiştirilir (ortak mesh) → ek çizim çağrısı yok.
- **İlk ayar:** porselen ve boya 0,03/0,04 ile lekeli/kirli durdu; 0,012/0,02'ye indi, döşeme 0,8/1,2 m.
- **Performans (5. ofis):** ort. 9,05 ms (dokusuz 9,20 ms ölçüldü; fark gürültü), çizim çağrısı aynı (1639).
- **Görüntü:** `docs/screenshots/gorunum/dokular_once_sonra.png` (her çiftte solda önce).
