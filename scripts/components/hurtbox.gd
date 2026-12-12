class_name Hurtbox
extends Area2D
## The area that projectiles hit. It covers the whole body (not just the
## feet), on the owner's collision layer. It only reports hits; the owner
## decides what a hit does.

## `direction` is the way the projectile was travelling.
signal hit_taken(damage: int, direction: Vector2)

## True on targets the player attacks (civilians, fighters): their hits feed
## the combo through Events. Leave false for the player's own hurtbox.
@export var reports_hits: bool = false


func take_hit(damage: int, direction: Vector2) -> void:
	if reports_hits:
		Events.target_hit.emit(owner, damage, direction)
	hit_taken.emit(damage, direction)
