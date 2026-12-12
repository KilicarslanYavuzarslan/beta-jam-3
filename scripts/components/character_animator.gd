class_name CharacterAnimator
extends Node
## Chooses the walk or idle animation (left or right) for a character sprite.
## It looks at the body twenty times a second with a Timer instead of every
## frame. NPCs face the way they move; the player faces the way it aims
## (set `aim`). The player also plays a charge pose while holding the throw
## button and a throw animation when a snowball leaves (set `ammo` and
## `thrower`; the sprite frames then need charge_* and throw_* animations).

const MOVING_SPEED := 5.0

@export var sprite: AnimatedSprite2D
@export var body: CharacterBody2D
## Only for the player: face the aim direction instead of the walking direction.
@export var aim: PlayerAim
## Only for the player: a drop in ammo means a snowball was thrown.
@export var ammo: PlayerAmmo
@export var thrower: PlayerThrower

var _facing_right: bool = true
var _charging: bool = false
var _throwing: bool = false
var _last_ammo: int = 0


func _ready() -> void:
	if ammo:
		# The ammo announced itself before this node was listening.
		_last_ammo = ammo.current
		ammo.ammo_changed.connect(_on_ammo_ammo_changed)
	if thrower:
		thrower.charging_changed.connect(_on_thrower_charging_changed)


func _on_update_timer_timeout() -> void:
	var velocity := body.velocity
	if aim:
		_facing_right = aim.direction.x >= 0.0
	elif absf(velocity.x) > MOVING_SPEED:
		_facing_right = velocity.x > 0.0
	if _throwing:
		return
	var side := _side()
	if _charging:
		sprite.play(&"charge_" + side)
		return
	var action := "walk" if velocity.length() > MOVING_SPEED else "idle"
	sprite.play(StringName(action + "_" + side))


func _side() -> String:
	return "right" if _facing_right else "left"


func _on_ammo_ammo_changed(current: int, _maximum: int) -> void:
	var spent := _last_ammo - current
	_last_ammo = current
	if spent > 0:
		_throwing = true
		sprite.play(&"throw_" + _side())


func _on_thrower_charging_changed(is_charging: bool) -> void:
	_charging = is_charging


## Connected to the sprite's animation_finished signal in the scene.
func _on_sprite_animation_finished() -> void:
	_throwing = false


## Stops animating for good (the character is down).
func stop() -> void:
	$UpdateTimer.stop()
