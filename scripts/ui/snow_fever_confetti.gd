class_name SnowFeverConfetti
extends Control
## Soft fog drifting in from both screen edges while Snow Fever is active
## (M2 2.4). The emitters sit on anchored edge nodes, so they follow the
## screen size.

@onready var _left: CPUParticles2D = $LeftEdge/Particles
@onready var _right: CPUParticles2D = $RightEdge/Particles


func _ready() -> void:
	Events.snow_fever_changed.connect(_on_events_snow_fever_changed)


func _on_events_snow_fever_changed(active: bool) -> void:
	_left.emitting = active
	_right.emitting = active
