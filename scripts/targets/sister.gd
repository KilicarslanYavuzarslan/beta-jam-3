class_name Sister
extends Node2D
## The little sister standing at the end of the street. One snowball hit makes
## her lie down (the dead picture) and ends the game. She only reports it:
## whoever wants to react (the level's ending) listens to the signal.

signal killed

@export var alive_texture: Texture2D
@export var dead_texture: Texture2D

@onready var _sprite: Sprite2D = $Sprite
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _gun_shot: AudioStreamPlayer = $GunShot


func _ready() -> void:
	_show(alive_texture)


func _on_hurtbox_hit_taken(_damage: int, _direction: Vector2) -> void:
	# Only the first hit counts.
	_hurtbox.set_deferred("collision_layer", 0)
	_show(dead_texture)
	# The fatal snowball comes with one gunshot, only here at the very end.
	_gun_shot.play()
	killed.emit()
	Events.sister_killed.emit()


## Both pictures are drawn from the feet at the bottom centre of the node.
func _show(texture: Texture2D) -> void:
	_sprite.texture = texture
	_sprite.offset = Vector2(-texture.get_width() * 0.5, -texture.get_height())
