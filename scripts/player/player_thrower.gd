class_name PlayerThrower
extends Node
## Throw component. A quick click throws the tap snowball; holding the button
## charges a big one that is thrown on release. Reads aim from PlayerAim and
## spends ammo through PlayerAmmo; never talks to the Player itself.

## Emitted when charging starts (true) or ends (false).
signal charging_changed(is_charging: bool)
## 0..1 progress of the charge, every frame while charging.
signal charge_ratio_changed(ratio: float)

@export var aim: PlayerAim
@export var ammo: PlayerAmmo
@export var snowball_scene: PackedScene
@export var tap_stats: SnowballStats
@export var charged_stats: SnowballStats

## Card buff: multiplies the flight speed of every thrown snowball.
var ball_speed_buff: float = 1.0

var _holding: bool = false
var _charging: bool = false
var _held_time: float = 0.0

@onready var _cooldown: Timer = $Cooldown


func _ready() -> void:
	set_process(false) # only runs while the button is held


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"throw"):
		_start_hold()
	elif event.is_action_released(&"throw"):
		_release_hold()


func _process(delta: float) -> void:
	_held_time += delta
	if not _charging:
		var can_charge := _held_time >= charged_stats.charge_start_delay \
				and ammo.can_spend(charged_stats.ammo_cost)
		if not can_charge:
			return
		_charging = true
		charging_changed.emit(true)
	var charged_for := _held_time - charged_stats.charge_start_delay
	charge_ratio_changed.emit(clampf(charged_for / charged_stats.charge_time, 0.0, 1.0))


func _start_hold() -> void:
	# Cooldown is checked first so clicking during it does not count as an
	# "empty tray" click.
	if not _cooldown.is_stopped():
		return
	if not ammo.can_spend(tap_stats.ammo_cost):
		ammo.refuse_throw()
		return
	_holding = true
	_held_time = 0.0
	set_process(true)


func _release_hold() -> void:
	if not _holding:
		return
	_holding = false
	set_process(false)
	var stats := tap_stats
	if _charging:
		_charging = false
		charging_changed.emit(false)
		stats = charged_stats
	if ammo.try_consume(stats.ammo_cost):
		_throw(stats)


func _throw(stats: SnowballStats) -> void:
	var origin := aim.global_position
	var cursor_distance := origin.distance_to(aim.get_global_mouse_position())

	var snowball: Snowball = snowball_scene.instantiate()
	# Not a child of the Player, or it would move along with the Player.
	get_tree().current_scene.add_child(snowball)
	snowball.launch(origin, aim.direction, clampf(cursor_distance, stats.min_range, stats.max_range), stats)
	snowball.boost_speed(ball_speed_buff)
	_cooldown.start(stats.throw_cooldown)
