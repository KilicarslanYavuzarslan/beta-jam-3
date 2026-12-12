class_name CharacterAnimator
extends Node
## Chooses the walk or idle animation (left or right) for a character sprite.
## It looks at the body twenty times a second with a Timer instead of every
## frame. NPCs face the way they move; the player faces the way it aims
## (set `aim`). The player also plays a charge pose while holding the throw
## button and a throw animation when a snowball leaves (set `ammo` and
## `thrower`; the sprite frames then need charge_* and throw_* animations).
## Fighters call begin_windup(), end_windup() and play_throw() instead.

const MOVING_SPEED := 5.0
## After a hit the facing is kept for this many update ticks, so a knockback
## slide does not turn the character around.
const FACING_HOLD_TICKS := 8

@export var sprite: AnimatedSprite2D
@export var body: CharacterBody2D
## Only for the player: face the aim direction instead of the walking direction.
@export var aim: PlayerAim
## Only for the player: a drop in ammo means a snowball was thrown.
@export var ammo: PlayerAmmo
@export var thrower: PlayerThrower
## Only for the player: how much faster a quick tap throw plays than the
## throw that follows a charge (1.0 = same speed).
@export var tap_throw_speed_scale: float = 1.6
## Only for NPCs: a hit freezes the facing for a moment.
@export var hurtbox: Hurtbox
## Only for NPCs: the lying sprite and its two pictures. The picture whose face
## looks the same way the character was looking is shown.
@export var dead_sprite: Sprite2D
@export var dead_texture_facing_left: Texture2D
@export var dead_texture_facing_right: Texture2D

## Only for civilians: one of these is picked at random when the character
## appears (for example a man or a woman). Leave empty to keep the scene's own
## pictures (fighters).
@export var looks: Array[NpcLook] = []

var _facing_right: bool = true
var _charging: bool = false
var _throwing: bool = false
## The throw that follows a charge continues from the held wind-up frame.
var _released_from_charge: bool = false
var _last_ammo: int = 0
var _hold_ticks: int = 0


func _ready() -> void:
	if not looks.is_empty():
		_apply_look(looks.pick_random())
	if not aim:
		# NPCs start looking a random way, so a crowd does not all face right.
		_facing_right = randf() < 0.5
	if hurtbox:
		hurtbox.hit_taken.connect(_on_hurtbox_hit_taken)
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
	elif _hold_ticks > 0:
		_hold_ticks -= 1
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


func _apply_look(look: NpcLook) -> void:
	sprite.sprite_frames = look.frames
	dead_texture_facing_left = look.dead_facing_left
	dead_texture_facing_right = look.dead_facing_right


## Look toward a horizontal direction (used by fighters facing their target).
func face_toward(horizontal_direction: float) -> void:
	_facing_right = horizontal_direction > 0.0


## A fighter raises its snowball: hold the wind-up pose.
func begin_windup() -> void:
	_charging = true
	sprite.play(&"charge_" + _side())


func end_windup() -> void:
	_charging = false


func play_throw() -> void:
	_throwing = true
	sprite.play(&"throw_" + _side())


func _side() -> String:
	return "right" if _facing_right else "left"


func _on_hurtbox_hit_taken(_damage: int, _direction: Vector2) -> void:
	_hold_ticks = FACING_HOLD_TICKS


func _on_ammo_ammo_changed(current: int, _maximum: int) -> void:
	var spent := _last_ammo - current
	_last_ammo = current
	if spent > 0:
		_throwing = true
		sprite.play(&"throw_" + _side())
		if _released_from_charge:
			sprite.set_frame_and_progress(1, 0.0)
		else:
			sprite.speed_scale = tap_throw_speed_scale
		_released_from_charge = false


func _on_thrower_charging_changed(is_charging: bool) -> void:
	_charging = is_charging
	_released_from_charge = not is_charging


## Connected to the sprite's animation_finished signal in the scene.
func _on_sprite_animation_finished() -> void:
	_throwing = false
	sprite.speed_scale = 1.0


## The character is down: stop animating and lie down with the face looking
## the way the character was looking.
## Called the moment health runs out, before the hit can change the facing.
func stop() -> void:
	$UpdateTimer.stop()
	dead_sprite.texture = dead_texture_facing_right if _facing_right else dead_texture_facing_left
