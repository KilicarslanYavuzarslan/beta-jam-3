@tool
extends EditorScript
## ONE-SHOT setup for section 1.3. Run with this script open:
## File > Run (Ctrl+Shift+X). Delete this file once it worked.
##
## 1) project.godot: adds zoom_in / zoom_out (mouse wheel).
## 2) the_level.tscn: moves the camera out from under the Player to the
##    level root, pointing at the Player, and drops the editable-children
##    override on the Player instance.

const LEVEL_PATH := "res://scenes/the_level.tscn"
const CAMERA_SCENE := preload("res://scenes/GameCamera.tscn")


func _run() -> void:
	_add_wheel_action(&"zoom_in", MOUSE_BUTTON_WHEEL_UP)
	_add_wheel_action(&"zoom_out", MOUSE_BUTTON_WHEEL_DOWN)
	print("project settings save: ", error_string(ProjectSettings.save()))
	_setup_level()


func _add_wheel_action(action: StringName, button: MouseButton) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	ProjectSettings.set_setting(
		"input/%s" % action, {"deadzone": 0.2, "events": [event]})


func _setup_level() -> void:
	var level: Node2D = (load(LEVEL_PATH) as PackedScene).instantiate()
	var player: Player = level.get_node("Player")
	var old_camera := player.get_node("GameCamera")
	player.remove_child(old_camera)
	old_camera.free()
	level.set_editable_instance(player, false)

	var camera: GameCamera = CAMERA_SCENE.instantiate()
	camera.target = player
	level.add_child(camera) # after the Player so it updates after it
	camera.owner = level

	var packed := PackedScene.new()
	packed.pack(level)
	print("level save: ", error_string(ResourceSaver.save(packed, LEVEL_PATH)))
