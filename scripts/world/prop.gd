@tool
class_name Prop
extends StaticBody2D
## A collidable street decoration. Pick its look with `data`; place it by its
## ground point. It draws above the characters (z_index in the scene) so
## people walk behind trunks and benches. Runs in the editor too, so the
## picture and collision show while you place it.

@export var data: PropData:
	set(value):
		data = value
		if is_node_ready():
			_apply_data()

@onready var _sprite: Sprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape


func _ready() -> void:
	_apply_data()


func _apply_data() -> void:
	_sprite.texture = data.texture
	_sprite.offset = Vector2(-data.texture.get_width() * 0.5, -data.texture.get_height())
	# A new shape per prop, so props of different sizes never share one.
	var rectangle := RectangleShape2D.new()
	rectangle.size = data.footprint
	_shape.shape = rectangle
	_shape.position = Vector2(0.0, -data.footprint.y * 0.5)
