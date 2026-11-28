class_name FinanceChart
extends Control
## Finans ekranındaki küçük sütun grafik (UI-2d): son ayların geliri, eskiden yeniye; son ay koyu yeşil.
## UI-4: altta ay kısaltmaları; gelir yoksa ortada "Henüz gelir yok" (boş kutu bozuk görünüyordu).

const LABEL_H: float = 16.0

var values: Array[float] = []
var expenses: Array[float] = []  # S8: her ayın gideri (gelirin yanında kiremit renkli ince sütun)
var months: Array[String] = []  # values ile aynı sırada ay kısaltmaları
var empty_text: String = ""
var gap_ratio: float = 0.06  # K-153: karnede 45 yıllık sütun için küçük aralık


func _draw() -> void:
	var font: Font = get_theme_default_font()
	var base_y: float = size.y - 2.0 - (LABEL_H if not months.is_empty() else 0.0)
	draw_line(Vector2(0.0, base_y), Vector2(size.x, base_y), CozyTheme.BORDER, 1.0)
	var n: int = maxi(values.size(), months.size())
	var gap: float = size.x * gap_ratio
	var w: float = (size.x - gap * float(n + 1)) / float(maxi(1, n))
	for i: int in months.size():
		var x: float = gap + float(i) * (w + gap)
		# K-153: sütundan geniş yazı (karnede yıllar) sütunun ortasına taşarak yazılır, kesilmez.
		var tw: float = font.get_string_size(months[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var lx: float = clampf(x + (w - tw) * 0.5, 0.0, maxf(0.0, size.x - tw))
		draw_string(font, Vector2(lx, size.y - 3.0), months[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, CozyTheme.MUTED)
	var top: float = 0.0
	for v: float in values + expenses:
		top = maxf(top, v)
	if top <= 0.0:
		if not empty_text.is_empty():
			draw_string(font, Vector2(0.0, base_y * 0.5 + 6.0), empty_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 13,
				CozyTheme.MUTED)
		return
	var pair: bool = not expenses.is_empty()
	var bw: float = w * 0.5 - 1.0 if pair else w
	for i: int in values.size():
		var x: float = gap + float(i) * (w + gap)
		var h: float = maxf(2.0, (base_y - 6.0) * values[i] / top)
		var col: Color = CozyTheme.FOREST_LIGHT if i == values.size() - 1 else CozyTheme.SAGE
		draw_style_box(CozyTheme.box(col, 3, Color.TRANSPARENT, 0, false, Vector2.ZERO), Rect2(x, base_y - h, bw, h))
		if pair and i < expenses.size() and expenses[i] > 0.0:
			var eh: float = maxf(2.0, (base_y - 6.0) * expenses[i] / top)
			var ecol: Color = CozyTheme.TERRA if i == values.size() - 1 else CozyTheme.TERRA_SOFT.darkened(0.08)
			draw_style_box(CozyTheme.box(ecol, 3, Color.TRANSPARENT, 0, false, Vector2.ZERO), Rect2(x + bw + 2.0, base_y - eh, bw, eh))
