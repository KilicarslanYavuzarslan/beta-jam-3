class_name ComboBar
extends Control
## HUD combo bar drawn as stage pictures: stage 0 is empty, the last stage is
## full (one snowball per stage). It flashes only while it is full (ultimate ready).
## Hidden while there is nothing to show (and no Snow Fever). Listens to Events only.

## One picture per stage, empty first. Its length sets how many stages exist.
@export var stages: Array[Texture2D] = []

## Colour multiplier of the fill at the bright end of the pulse.
@export var pulse_tint: Color = Color(1.5, 1.5, 1.9, 1.0)
@export var pulse_duration: float = 0.45

var _ratio: float = 0.0
var _fever: bool = false
var _pulse_tween: Tween

@onready var _bar: TextureRect = $Bar


func _ready() -> void:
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
	# Small epsilon so float sums like 0.6000000000000001 land on their stage.
	_bar.texture = stages[floori(_ratio * (stages.size() - 1) + 0.001)]
	_set_pulsing(_ratio >= 1.0)


## A looping Tween instead of per-frame code; it only runs while the pulse is on.
func _set_pulsing(active: bool) -> void:
	if _pulse_tween:
		_pulse_tween.kill()
	_bar.modulate = Color.WHITE
	if not active:
		return
	_pulse_tween = create_tween().set_loops()
	_pulse_tween.tween_property(_bar, "modulate", pulse_tint, pulse_duration)
	_pulse_tween.tween_property(_bar, "modulate", Color.WHITE, pulse_duration)
