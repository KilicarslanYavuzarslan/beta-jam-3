class_name DeathScreen
extends Control
## When the player dies: fade the game to black, then fade in the "you lost"
## screen with a restart button. The game is paused meanwhile (this node keeps
## running because of its process mode), so nothing can hurt or move the player.

@export var stats: PlayerHealthStats

@onready var _fade: ColorRect = $Fade
@onready var _lost_panel: Control = $LostPanel
@onready var _restart_button: Button = $LostPanel/Box/RestartButton


func _ready() -> void:
	Events.player_died.connect(_on_events_player_died)


func _on_events_player_died() -> void:
	get_tree().paused = true
	show()
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, stats.death_fade_duration)
	tween.tween_callback(_show_lost_panel)
	tween.tween_property(_lost_panel, "modulate:a", 1.0, stats.lost_screen_fade_duration)


func _show_lost_panel() -> void:
	_lost_panel.show()
	_restart_button.grab_focus()


func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
