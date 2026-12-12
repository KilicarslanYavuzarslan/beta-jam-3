class_name GameCamera
extends Camera2D
## Follow camera for the whole game: follows a target with smoothing, leans
## toward the cursor, stays inside the map bounds and zooms in integer steps.
## Integer zoom keeps every world pixel an exact multiple of screen pixels,
## which is what keeps pixel art crisp.

## The node to follow (the Player). Assigned in the level scene.
@export var target: Node2D
## Aim point relative to the target's origin. The Player's origin is at its
## feet, so this centres the view on the chest.
@export var follow_offset: Vector2 = Vector2(0.0, -16.0)

@export_group("Look ahead")
## How far the view leans toward the cursor (share of the cursor's distance
## from the screen centre).
@export_range(0.0, 1.0, 0.01) var look_ahead_ratio: float = 0.15
## Hard cap on the lean, in world pixels.
@export var max_look_ahead: float = 40.0

@export_group("Zoom")
@export_range(1, 8, 1) var zoom_level: int = 4:
	set(value):
		zoom_level = value
		zoom = Vector2.ONE * zoom_level
## Mouse wheel limits. Zooming out shows more of the map, so keep the
## minimum modest: it is a gameplay advantage, not just a visual option.
## At 4 the view (270 world px tall) still fits inside the 272 px map height;
## zooming out further would show the empty space around the map.
@export_range(1, 8, 1) var min_zoom_level: int = 4
@export_range(1, 8, 1) var max_zoom_level: int = 6

@export_group("Bounds")
## The camera never shows anything outside this rectangle (world pixels).
## Placeholder size; M4 sets it from the map sprite.
@export var world_bounds: Rect2i = Rect2i(-1024, -1024, 2048, 2048)


func _ready() -> void:
	zoom = Vector2.ONE * zoom_level
	limit_left = world_bounds.position.x
	limit_top = world_bounds.position.y
	limit_right = world_bounds.end.x
	limit_bottom = world_bounds.end.y
	# Start already on the target. Otherwise the smoothing glides the camera
	# from the world origin to the Player on the first frames.
	global_position = _follow_position()
	reset_smoothing()


func _physics_process(_delta: float) -> void:
	# Runs after the Player in the tree, so it sees the Player's new position.
	global_position = _follow_position()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"zoom_in"):
		_step_zoom(1)
	elif event.is_action_pressed(&"zoom_out"):
		_step_zoom(-1)


## Only touches `zoom_level` when it really changes. Re-assigning the same
## value on every extra wheel tick at the limit made the view flicker.
func _step_zoom(step: int) -> void:
	var new_level := clampi(zoom_level + step, min_zoom_level, max_zoom_level)
	if new_level != zoom_level:
		zoom_level = new_level


func _follow_position() -> Vector2:
	return target.global_position + follow_offset + _look_ahead_offset()


## Lean toward the cursor, measured on screen. Using the cursor's world
## position instead would feed back (moving the camera moves that point).
func _look_ahead_offset() -> Vector2:
	var from_centre := get_viewport().get_mouse_position() - get_viewport_rect().size * 0.5
	return (from_centre / zoom.x * look_ahead_ratio).limit_length(max_look_ahead)
