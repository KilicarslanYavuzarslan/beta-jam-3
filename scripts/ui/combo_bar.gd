class_name ComboBar
extends Control
## HUD combo bar. Fills with hits, turns gold during Snow Fever and shows the
## hit streak. Hidden while there is nothing to show. Listens to Events only.

const BAR_COLOR := Color(0.25, 0.85, 1.0)
const FEVER_COLOR := Color(1.0, 0.88, 0.15)

var _ratio: float = 0.0
var _streak: int = 0
var _fever: bool = false

@onready var _bar: ProgressBar = $Bar
@onready var _label: Label = $Label
@onready var _fill: StyleBoxFlat = _bar.get_theme_stylebox(&"fill")


func _ready() -> void:
	Events.combo_bar_changed.connect(_on_events_combo_bar_changed)
	Events.streak_changed.connect(_on_events_streak_changed)
	Events.snow_fever_changed.connect(_on_events_snow_fever_changed)
	_refresh()


func _on_events_combo_bar_changed(ratio: float) -> void:
	_ratio = ratio
	_refresh()


func _on_events_streak_changed(streak: int) -> void:
	_streak = streak
	_refresh()


func _on_events_snow_fever_changed(active: bool) -> void:
	_fever = active
	_refresh()


func _refresh() -> void:
	visible = _ratio > 0.0 or _streak > 0 or _fever
	_bar.value = _ratio * 100.0
	_fill.bg_color = FEVER_COLOR if _fever else BAR_COLOR
	if _fever:
		_label.text = "SNOW FEVER! x%d" % _streak
	elif _ratio >= 1.0:
		_label.text = "SAĞ TIK: ULTIMATE"
	else:
		_label.text = "COMBO x%d" % _streak
