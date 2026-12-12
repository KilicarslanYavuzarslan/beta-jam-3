class_name LevelClearScreen
extends Control
## Shown when every civilian is down. For now it only offers a restart; the
## real ending flow replaces it in a later milestone.

@onready var _restart_button: Button = $Panel/Box/RestartButton
@onready var _show_delay: Timer = $ShowDelay


func _ready() -> void:
	Events.level_cleared.connect(_on_events_level_cleared)


func _on_events_level_cleared() -> void:
	# A short beat so the last hit can land before the screen appears.
	_show_delay.start()


func _on_show_delay_timeout() -> void:
	show()
	_restart_button.grab_focus()


func _on_restart_button_pressed() -> void:
	get_tree().reload_current_scene()
