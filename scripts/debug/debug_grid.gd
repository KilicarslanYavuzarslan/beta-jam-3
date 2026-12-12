class_name DebugGrid
extends Node2D
## Greybox reference grid so movement is visible while there is no map.
## Throwaway: replaced by the real test floor in section 1.9.

@export var cell_size: int = 32
@export var half_extent: int = 1024
@export var line_color: Color = Color(1, 1, 1, 0.15)
@export var axis_color: Color = Color(1, 1, 1, 0.5)


func _draw() -> void:
	for offset in range(-half_extent, half_extent + 1, cell_size):
		var color := axis_color if offset == 0 else line_color
		draw_line(Vector2(offset, -half_extent), Vector2(offset, half_extent), color)
		draw_line(Vector2(-half_extent, offset), Vector2(half_extent, offset), color)
