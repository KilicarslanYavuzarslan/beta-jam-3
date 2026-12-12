class_name AimCursor
extends Node
## Swaps the mouse arrow for a small aim dot while the level is being played.
## The normal arrow comes back when a screen with buttons appears (death or
## level clear) and when the level is left, so menus keep their usual cursor.

@export var dot_texture: Texture2D
## The point of the picture that counts as the mouse position.
@export var hotspot: Vector2 = Vector2(8.0, 8.0)


func _ready() -> void:
	Events.player_died.connect(_use_arrow)
	Events.level_cleared.connect(_use_arrow)
	Events.sister_killed.connect(_use_arrow)
	Input.set_custom_mouse_cursor(dot_texture, Input.CURSOR_ARROW, hotspot)


func _exit_tree() -> void:
	_use_arrow()


func _use_arrow() -> void:
	Input.set_custom_mouse_cursor(null, Input.CURSOR_ARROW)
