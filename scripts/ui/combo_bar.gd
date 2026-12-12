class_name ComboBar
extends Control
## HUD combo bar made of two pictures (empty and full). It fills with hits
## and brightens while the ultimate is ready or Snow Fever is on. Hidden
## while there is nothing to show. Listens to Events only.

## Colour multiplier of the fill at the bright end of the pulse.
@export var pulse_tint: Color = Color(1.5, 1.5, 1.9, 1.0)
@export var pulse_duration: float = 0.45
@export var fill_tween_duration: float = 0.15

var _ratio: float = 0.0
var _fever: bool = false
var _fill_tween: Tween
var _pulse_tween: Tween

@onready var _bar: TextureProgressBar = $Bar
@onready var _ultimate_icon: Control = $UltimateIcon
@onready var _ultimate_key: Control = $UltimateKey


func _ready() -> void:
	_bar.max_value = 1.0
	Events.combo_bar_changed.connect(_on_events_combo_bar_changed)
	Events.snow_fever_changed.connect(_on_events_snow_fever_changed)
	_refresh()


func _on_events_combo_bar_changed(ratio: float) -> void:
	_ratio = ratio
	_refresh()


func _on_events_snow_fever_changed(active: bool) -> void:
	_fever = active
	_refresh()


func _refresh() -> void:
	visible = _ratio > 0.0 or _fever
	if _fill_tween:
		_fill_tween.kill()
	_fill_tween = create_tween()
	_fill_tween.tween_property(_bar, "value", _ratio, fill_tween_duration)
	_set_pulsing(_ratio >= 1.0 or _fever)
	# The right-click hint only shows while the ultimate can be cast.
	_ultimate_icon.visible = _ratio >= 1.0
	_ultimate_key.visible = _ratio >= 1.0


## A looping Tween instead of per-frame code; it only runs while the pulse is on.
func _set_pulsing(active: bool) -> void:
	if _pulse_tween:
		_pulse_tween.kill()
	_bar.tint_progress = Color.WHITE
	if not active:
		return
	_pulse_tween = create_tween().set_loops()
	_pulse_tween.tween_property(_bar, "tint_progress", pulse_tint, pulse_duration)
	_pulse_tween.tween_property(_bar, "tint_progress", Color.WHITE, pulse_duration)
