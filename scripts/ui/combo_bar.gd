class_name ComboBar
extends ProgressBar
## Top HUD combo bar that fills on hits and turns golden during Snow Fever.

var _fever: bool = false
var _fill_style: StyleBoxFlat
var _label: Label


func _ready() -> void:
	min_value = 0.0
	max_value = 100.0
	value = 0.0
	show_percentage = false

	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.1, 0.12, 0.18, 0.75)
	bg_style.set_corner_radius_all(3)
	add_theme_stylebox_override("background", bg_style)

	_fill_style = StyleBoxFlat.new()
	_fill_style.bg_color = Color(0.25, 0.85, 1.0, 1.0)
	_fill_style.set_corner_radius_all(3)
	add_theme_stylebox_override("fill", _fill_style)

	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.add_theme_font_size_override("font_size", 16)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 3)
	add_child(_label)

	Events.combo_changed.connect(_on_combo_changed)
	Events.snow_fever_changed.connect(_on_snow_fever_changed)
	hide()


func _on_combo_changed(streak: int, ratio: float) -> void:
	if streak <= 0 and not _fever:
		value = 0.0
		hide()
		return

	show()
	value = ratio * 100.0
	if _fever:
		_label.text = "SNOW FEVER! x%d" % streak
	else:
		_label.text = "COMBO x%d" % streak


func _on_snow_fever_changed(active: bool) -> void:
	_fever = active
	if active:
		_fill_style.bg_color = Color(1.0, 0.88, 0.15, 1.0)
	else:
		_fill_style.bg_color = Color(0.25, 0.85, 1.0, 1.0)
