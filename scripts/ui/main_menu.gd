class_name MainMenu
extends Control
## Placeholder main menu: start, credits, exit. Button signals are connected
## in the editor. The level to start is an Inspector value, so the menu does
## not depend on any other scene.

@export_file("*.tscn") var game_scene: String

@onready var _menu_box: Control = $MenuBox
@onready var _credits_box: Control = $CreditsBox
@onready var _click_sound: AudioStreamPlayer = $ClickSound
@onready var _start_delay: Timer = $StartDelay


func _on_start_button_pressed() -> void:
	_click_sound.play()
	# A short beat so the click is heard before the level loads.
	_start_delay.start()


func _on_start_delay_timeout() -> void:
	get_tree().change_scene_to_file(game_scene)


func _on_credits_button_pressed() -> void:
	_click_sound.play()
	_menu_box.hide()
	_credits_box.show()


func _on_back_button_pressed() -> void:
	_click_sound.play()
	_credits_box.hide()
	_menu_box.show()


func _on_exit_button_pressed() -> void:
	get_tree().quit()
