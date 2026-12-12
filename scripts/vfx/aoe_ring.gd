class_name AoeRing
extends Node2D
## Placeholder blast marker: a filled circle that fades out and removes itself.

var _radius: float = 0.0
var _color: Color = Color.WHITE


func play(at: Vector2, radius: float, color: Color, fade_time: float) -> void:
	global_position = at
	_radius = radius
	_color = color
	queue_redraw()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, fade_time)
	tween.tween_callback(queue_free)


func _draw() -> void:
	draw_circle(Vector2.ZERO, _radius, _color)
