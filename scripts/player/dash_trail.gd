class_name DashTrail
extends Node
## Fading after-images left behind during a dash. Greybox: copies of the
## 16x32 box. Replace with sprite after-images once the art exists.

const GHOST_SIZE := Vector2(16.0, 32.0)
const GHOST_COLOR := Color(0.9, 0.3, 0.3, 0.5)
const FADE_TIME := 0.25

@export var dash: PlayerDash
## The node whose position the after-images copy (the Player).
@export var target: Node2D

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
	var ghost := ColorRect.new()
	ghost.size = GHOST_SIZE
	ghost.color = GHOST_COLOR
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Not a child of the Player, so it stays where it was left. Added next to
	# the Player and moved just before it, so it is drawn behind the Player
	# but above the floor. (A negative z_index would hide it under the floor.)
	var level := target.get_parent()
	level.add_child(ghost)
	level.move_child(ghost, target.get_index())
	ghost.global_position = target.global_position - Vector2(GHOST_SIZE.x * 0.5, GHOST_SIZE.y)
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(ghost.queue_free)
