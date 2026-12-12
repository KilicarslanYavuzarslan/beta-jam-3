class_name CharacterAnimator
extends Node
## Chooses the walk or idle animation (left or right) for a character sprite.
## It looks at the body twenty times a second with a Timer instead of every
## frame. NPCs face the way they move; the player faces the way it aims
## (set `aim`).

const MOVING_SPEED := 5.0

@export var sprite: AnimatedSprite2D
@export var body: CharacterBody2D
## Only for the player: face the aim direction instead of the walking direction.
@export var aim: PlayerAim

var _facing_right: bool = true


func _on_update_timer_timeout() -> void:
	var velocity := body.velocity
	if aim:
		_facing_right = aim.direction.x >= 0.0
	elif absf(velocity.x) > MOVING_SPEED:
		_facing_right = velocity.x > 0.0
	var side := "right" if _facing_right else "left"
	var action := "walk" if velocity.length() > MOVING_SPEED else "idle"
	sprite.play(StringName(action + "_" + side))


## Stops animating for good (the character is down).
func stop() -> void:
	$UpdateTimer.stop()
