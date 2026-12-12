class_name Hurtbox
extends Area2D
## The area that projectiles hit. It covers the whole body (not just the
## feet), on the owner's collision layer. It only reports hits; the owner
## decides what a hit does.

## `direction` is the way the projectile was travelling.
signal hit_taken(damage: int, direction: Vector2)


func take_hit(damage: int, direction: Vector2) -> void:
	hit_taken.emit(damage, direction)
