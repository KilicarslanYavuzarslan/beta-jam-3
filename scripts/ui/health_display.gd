class_name HealthDisplay
extends Control
## HUD view of the player's health: a pixel-art bar that fills in steps and
## turns red when health is low. It only listens to Events and never changes
## health itself.

## At or below this share of full health the red bar texture is used.
@export_range(0.0, 1.0, 0.05) var low_health_fraction: float = 0.4
@export var normal_fill: Texture2D
@export var low_fill: Texture2D
@export var fill_tween_duration: float = 0.2

var _tween: Tween

@onready var _bar: TextureProgressBar = $Bar


func _ready() -> void:
	Events.player_health_changed.connect(_on_events_player_health_changed)


func _on_events_player_health_changed(current: int, maximum: int) -> void:
	_bar.max_value = maximum
	var is_low := float(current) / float(maximum) <= low_health_fraction
	_bar.texture_progress = low_fill if is_low else normal_fill
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_bar, "value", current, fill_tween_duration)
