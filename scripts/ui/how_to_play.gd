class_name HowToPlay
extends Control
## Controls screen shown once, right after the intro. Any key or mouse button
## continues to the level. A short input delay stops the click that ended the
## intro from skipping this screen by accident.

## The scene opened when the player continues.
@export_file("*.tscn") var next_scene: String
## Seconds for one fade of the blinking "press any key" line.
@export var blink_duration: float = 0.7

@onready var _prompt: Label = %Prompt


func _ready() -> void:
	set_process_unhandled_input(false)
	var blink := create_tween().set_loops()
	blink.tween_property(_prompt, "modulate:a", 0.25, blink_duration)
	blink.tween_property(_prompt, "modulate:a", 1.0, blink_duration)


func _unhandled_input(event: InputEvent) -> void:
	# Any key, mouse button or gamepad button; holding a key does not repeat.
	if event.is_pressed() and not event.is_echo():
		get_viewport().set_input_as_handled()
		get_tree().change_scene_to_file(next_scene)


func _on_input_timer_timeout() -> void:
	set_process_unhandled_input(true)
