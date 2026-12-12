class_name GateHint
extends Control
## Shown while the player stands at a closed police gate: a frosty "block"
## fades in along the right side of the screen and "DEFEAT EVERYONE" blinks
## in the middle. It only listens to Events.

const FROST_FADE_TIME := 0.3

var _blink_tween: Tween
var _frost_tween: Tween

@onready var _frost: Control = $FrostOverlay
@onready var _text: Label = $Text


func _ready() -> void:
	Events.gate_warning_changed.connect(_on_events_gate_warning_changed)
	_frost.modulate.a = 0.0


func _on_events_gate_warning_changed(active: bool) -> void:
	if _frost_tween:
		_frost_tween.kill()
	if _blink_tween:
		_blink_tween.kill()
	_frost_tween = create_tween()
	if active:
		show()
		_frost_tween.tween_property(_frost, "modulate:a", 1.0, FROST_FADE_TIME)
		_blink_tween = create_tween().set_loops()
		_blink_tween.tween_property(_text, "modulate:a", 0.35, 0.5)
		_blink_tween.tween_property(_text, "modulate:a", 1.0, 0.5)
	else:
		_frost_tween.tween_property(_frost, "modulate:a", 0.0, FROST_FADE_TIME)
		_frost_tween.tween_callback(hide)
