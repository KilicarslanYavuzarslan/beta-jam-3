class_name DashTrail
extends Node
## Fading after-images left behind during a dash: copies of the character's
## current sprite frame, tinted a cold blue.

const GHOST_COLOR := Color(0.7, 0.85, 1.0, 0.55)
const FADE_TIME := 0.25

@export var dash: PlayerDash
## The node whose position the after-images copy (the Player).
@export var target: Node2D
## The character sprite whose current frame is copied.
@export var sprite: AnimatedSprite2D

@onready var _spawn_timer: Timer = $SpawnTimer


func _ready() -> void:
	dash.dash_started.connect(_on_dash_dash_started)
	dash.dash_finished.connect(_on_dash_dash_finished)


func _on_dash_dash_started(_direction: Vector2) -> void:
	_spawn_ghost()
	_spawn_timer.start()


func _on_dash_dash_finished() -> void:
	_spawn_timer.stop()


func _on_spawn_timer_timeout() -> void:
	_spawn_ghost()


func _spawn_ghost() -> void:
	var ghost := Sprite2D.new()
	ghost.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.centered = false
	ghost.offset = sprite.offset
	ghost.modulate = GHOST_COLOR
	# Not a child of the Player, so it stays where it was left. Added next to
	# the Player and moved just before it, so it is drawn behind the Player
	# but above the floor. (A negative z_index would hide it under the floor.)
	var level := target.get_parent()
	level.add_child(ghost)
	level.move_child(ghost, target.get_index())
	ghost.global_position = sprite.global_position
	# Physics interpolation would otherwise slide the new ghost in from the
	# map origin over its first tick, showing it at wrong spots.
	ghost.reset_physics_interpolation()
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(ghost.queue_free)
