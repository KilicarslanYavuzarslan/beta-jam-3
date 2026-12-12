@tool
extends EditorScript
## ONE-SHOT setup for section 1.0. Run with this script open:
## File > Run (Ctrl+Shift+X). Delete this file once it worked.
##
## It edits res://scenes/the_level.tscn:
##  - sets nearest texture filtering on the root (children inherit it)
##  - adds a GameCamera instance
##  - adds a 16x32 test box with its feet on the world origin

const LEVEL_PATH := "res://scenes/the_level.tscn"
const CAMERA_SCENE := preload("res://scenes/GameCamera.tscn")


func _run() -> void:
	var level: Node2D = (load(LEVEL_PATH) as PackedScene).instantiate()
	level.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var camera: GameCamera = CAMERA_SCENE.instantiate()
	level.add_child(camera)
	camera.owner = level

	# Placeholder: feet at (0, 0), so the box spans x -8..8, y -32..0.
	var box := ColorRect.new()
	box.name = "TestBox"
	box.size = Vector2(16, 32)
	box.position = Vector2(-8, -32)
	box.color = Color(0.9, 0.3, 0.3)
	level.add_child(box)
	box.owner = level

	var packed := PackedScene.new()
	packed.pack(level)
	var err := ResourceSaver.save(packed, LEVEL_PATH)
	print("1.0 setup done, save result: ", error_string(err))
