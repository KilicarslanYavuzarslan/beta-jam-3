@tool
extends EditorScript
## ONE-SHOT setup for section 1.1. Run with this script open:
## File > Run (Ctrl+Shift+X). Delete this file once it worked.
##
## 1) project.godot: adds input actions and names physics layers 1-6.
## 2) the_level.tscn: replaces TestBox with a Player, and moves the
##    GameCamera under the Player so the view follows while testing
##    (proper smoothing and limits come in 1.3).

const LEVEL_PATH := "res://scenes/the_level.tscn"
const PLAYER_SCENE := preload("res://scenes/Player.tscn")
const LAYER_NAMES: Array[String] = [
	"player", "civilian", "fighter", "player_projectile",
	"enemy_projectile", "world",
]


func _run() -> void:
	_setup_project_settings()
	_setup_level()


func _setup_project_settings() -> void:
	_add_key_action(&"move_up", KEY_W)
	_add_key_action(&"move_down", KEY_S)
	_add_key_action(&"move_left", KEY_A)
	_add_key_action(&"move_right", KEY_D)
	_add_key_action(&"dash", KEY_SPACE)
	_add_key_action(&"reload", KEY_R)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	_add_action(&"throw", click)
	for i in LAYER_NAMES.size():
		ProjectSettings.set_setting(
			"layer_names/2d_physics/layer_%d" % (i + 1), LAYER_NAMES[i])
	print("project settings save: ", error_string(ProjectSettings.save()))


func _add_key_action(action: StringName, keycode: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	_add_action(action, event)


func _add_action(action: StringName, event: InputEvent) -> void:
	ProjectSettings.set_setting(
		"input/%s" % action, {"deadzone": 0.2, "events": [event]})


func _setup_level() -> void:
	var level: Node2D = (load(LEVEL_PATH) as PackedScene).instantiate()
	var old_box := level.get_node("TestBox")
	level.remove_child(old_box)
	old_box.free()
	var camera := level.get_node("GameCamera")
	level.remove_child(camera)

	var player: Player = PLAYER_SCENE.instantiate()
	level.add_child(player)
	player.owner = level
	# Needed so a node added under the Player instance is saved with the level.
	level.set_editable_instance(player, true)
	player.add_child(camera)
	camera.owner = level

	var packed := PackedScene.new()
	packed.pack(level)
	print("level save: ", error_string(ResourceSaver.save(packed, LEVEL_PATH)))
