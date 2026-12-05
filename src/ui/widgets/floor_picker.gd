class_name FloorPicker
extends PanelContainer
## K-169: kat seçici (Sims gibi). Çok katlı ofiste sağ altta krem kapsül: aşağı ok, hangi kat, yukarı ok. Seçili katın
## üstündekiler gizlenir (OfficeWorld.set_view_floor); PageUp/PageDown da aynı işi yapar. Tek katlı ofiste görünmez.
## Ölçüler data/ui_layout.json "floor_picker".

var _office: OfficeView
var _label: Label
var _up: Button
var _down: Button


func _init(office: OfficeView) -> void:
	_office = office
	var cfg: Dictionary = DataDB.data.raw["ui_layout.json"]["floor_picker"]
	add_theme_stylebox_override("panel", CozyTheme.box(CozyTheme.CREAM_LIGHT, 999, CozyTheme.BORDER, 1, true, Vector2(10.0, 4.0)))
	custom_minimum_size = Vector2(float(cfg["size"][0]), float(cfg["size"][1]))
	var row: HBoxContainer = UiUtil.hbox(6)
	add_child(row)
	_down = _arrow(ClockDirection.CLOCKWISE, "TIP_FLOOR_DOWN", -1, int(cfg["icon"]))
	row.add_child(_down)
	_label = UiUtil.label("", int(cfg["font"]), CozyTheme.FOREST)
	_label.add_theme_font_override("font", CozyTheme.strong_font())
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_label)
	_up = _arrow(ClockDirection.COUNTERCLOCKWISE, "TIP_FLOOR_UP", 1, int(cfg["icon"]))
	row.add_child(_up)


## Ok: ikon paketindeki sağa ok, yukarı ya da aşağı çevrilmiş (pakette yukarı/aşağı ok yok; "arrow-up" gelir grafiği).
func _arrow(turn: ClockDirection, tip: String, step: int, px: int) -> Button:
	var b: Button = UiUtil.icon_button("chevron-right", tr(tip), func() -> void:
		_office.world.set_view_floor(_office.world.view_floor + step), px)
	var tex: Texture2D = UiUtil.icon_texture("chevron-right", px)
	if tex != null:
		var img: Image = tex.get_image()
		img.rotate_90(turn)
		b.icon = ImageTexture.create_from_image(img)
	b.theme_type_variation = "PauseButton"
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return b


## Sağ alta, dokla aynı hizaya yerleşir.
func place(parent: Control) -> void:
	var cfg: Dictionary = DataDB.data.raw["ui_layout.json"]["floor_picker"]
	parent.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_right = -float(cfg["right"])
	offset_bottom = -float(cfg["bottom"])


func _process(_delta: float) -> void:
	var w: OfficeWorld = _office.world if _office != null else null
	var count: int = w.floor_count() if w != null else 1
	visible = count > 1 and w.tour == null
	if not visible:
		return
	_label.text = tr("UI_FLOOR_GROUND") if w.view_floor == 0 else tr("UI_FLOOR_N") % w.view_floor
	_down.disabled = w.view_floor <= 0
	_up.disabled = w.view_floor >= count - 1
