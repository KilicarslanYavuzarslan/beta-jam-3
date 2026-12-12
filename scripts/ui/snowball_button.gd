class_name SnowballButton
extends TextureButton
## A menu button that is just a snowball picture (the label is drawn in the
## art). Hover or keyboard focus tints and enlarges it, pressing it shrinks
## it. Everything is one short Tween; nothing runs per frame.

@export var hover_tint: Color = Color(1.3, 1.3, 1.55, 1.0)
@export var hover_scale: float = 1.1
@export var pressed_scale: float = 0.9
@export var tween_duration: float = 0.1

var _tween: Tween


func _ready() -> void:
	pivot_offset = size * 0.5


func _animate_to(tint: Color, target_scale: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel()
	_tween.tween_property(self, "modulate", tint, tween_duration)
	_tween.tween_property(self, "scale", Vector2.ONE * target_scale, tween_duration)


func _show_highlight() -> void:
	_animate_to(hover_tint, hover_scale)


func _show_normal() -> void:
	_animate_to(Color.WHITE, 1.0)


func _on_resized() -> void:
	pivot_offset = size * 0.5


func _on_mouse_entered() -> void:
	_show_highlight()


func _on_mouse_exited() -> void:
	_show_normal()


func _on_focus_entered() -> void:
	_show_highlight()


func _on_focus_exited() -> void:
	_show_normal()


func _on_button_down() -> void:
	_animate_to(hover_tint, pressed_scale)


func _on_button_up() -> void:
	_show_highlight()
