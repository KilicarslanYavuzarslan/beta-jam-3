@tool
extends EditorScript
## ONE-SHOT: adds a DebugGrid behind the player in the_level.tscn so
## movement is visible. Run with File > Run (Ctrl+Shift+X). Delete after.

const LEVEL_PATH := "res://scenes/the_level.tscn"
const GRID_SCENE := preload("res://scenes/DebugGrid.tscn")


func _run() -> void:
	var level: Node2D = (load(LEVEL_PATH) as PackedScene).instantiate()
	var grid: DebugGrid = GRID_SCENE.instantiate()
	level.add_child(grid)
	level.move_child(grid, 0) # drawn first, so the player is on top
	grid.owner = level

	var packed := PackedScene.new()
	packed.pack(level)
	print("grid level save: ", error_string(ResourceSaver.save(packed, LEVEL_PATH)))
