@tool
class_name Wall
extends StaticBody2D
## Greybox wall: a rectangle you size in the Inspector (`size`). Its origin
## is the top-left corner. Blocks the player and snowballs (world layer).

@export var size: Vector2 = Vector2(128.0, 16.0):
	set(value):
		size = value
		if is_node_ready():
			_apply_size()

@onready var _shape: CollisionShape2D = $Shape
@onready var _visual: ColorRect = $Visual


func _ready() -> void:
	_apply_size()


func _apply_size() -> void:
	# A new shape per wall, so walls of different sizes never share one.
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	_shape.shape = rectangle
	_shape.position = size * 0.5
	_visual.size = size
