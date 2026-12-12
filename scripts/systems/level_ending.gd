class_name LevelEnding
extends Node
## Takes the player to the ending scene a moment after the little sister is
## hit, so the dead picture can be seen first.

@export_file("*.tscn") var ending_scene: String
@export var delay: float = 2.0

@onready var _timer: Timer = $Timer


func _ready() -> void:
	Events.sister_killed.connect(_on_events_sister_killed)


func _on_events_sister_killed() -> void:
	_timer.start(delay)


func _on_timer_timeout() -> void:
	get_tree().change_scene_to_file(ending_scene)
