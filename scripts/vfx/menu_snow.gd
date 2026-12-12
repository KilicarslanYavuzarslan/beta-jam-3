class_name MenuSnow
extends Control
## Falling snow behind a menu: two particle layers (small slow flakes far
## away, bigger faster flakes close) for depth. The emitters sit just above
## the top edge and are stretched over the full width whenever the screen is
## resized. No per-frame code: the particles run on their own.

@onready var _layers: Array[CPUParticles2D] = [$Far, $Near]


func _ready() -> void:
	_fit_emitters()


func _on_resized() -> void:
	_fit_emitters()


func _fit_emitters() -> void:
	for layer in _layers:
		layer.position = Vector2(size.x * 0.5, -20.0)
		layer.emission_rect_extents = Vector2(size.x * 0.5 + 40.0, 10.0)
