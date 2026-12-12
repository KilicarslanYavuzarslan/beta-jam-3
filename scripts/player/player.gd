class_name Player
extends CharacterBody2D
## Top-down player body. Movement and dash motion live here; aiming,
## throwing, ammo and the dash state are child components that this node
## calls down to or listens to.

@export var stats: PlayerStats

var _charge_multiplier: float = 1.0
var _fever_multiplier: float = 1.0
## Card buff: multiplies walking speed.
var move_speed_buff: float = 1.0

@onready var _aim: PlayerAim = $Aim
@onready var _thrower: PlayerThrower = $Thrower
@onready var _dash: PlayerDash = $Dash
@onready var _ammo: PlayerAmmo = $Ammo
@onready var _body: Control = $Body
@onready var _end_pose: Sprite2D = $EndPose
@onready var _charge_indicator: Node2D = $ChargeIndicator


func _ready() -> void:
	_thrower.charging_changed.connect(_on_thrower_charging_changed)
	_dash.dash_finished.connect(_on_dash_dash_finished)
	Events.snow_fever_changed.connect(_on_snow_fever_changed)
	Events.card_picked.connect(_on_events_card_picked)
	Events.sister_killed.connect(_on_events_sister_killed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"dash"):
		# Dash where you are moving; when standing still, toward the cursor.
		var input_direction := _read_input()
		_dash.try_start(input_direction.normalized() if input_direction != Vector2.ZERO else _aim.direction)


func _physics_process(delta: float) -> void:
	if _dash.is_dashing:
		velocity = _dash.velocity_for(delta)
		move_and_slide()
		_dash.advance(get_real_velocity().length() * delta)
		return

	var input_direction := _read_input()
	var total_multiplier := _charge_multiplier * _fever_multiplier * move_speed_buff
	var target_velocity := input_direction * stats.max_speed * total_multiplier
	# Accelerate while a key is held, brake harder when released: no sliding.
	var rate := stats.acceleration if input_direction != Vector2.ZERO else stats.deceleration
	velocity = velocity.move_toward(target_velocity, rate * delta)
	move_and_slide()


## get_vector clamps diagonals to length 1, so 8-way movement is not faster.
func _read_input() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")


func _on_thrower_charging_changed(is_charging: bool) -> void:
	_charge_multiplier = stats.charge_speed_multiplier if is_charging else 1.0


func _on_snow_fever_changed(active: bool) -> void:
	_fever_multiplier = stats.snow_fever_speed_multiplier if active else 1.0


func _on_dash_dash_finished() -> void:
	# Without this the dash speed would bleed off slowly and slide the player.
	velocity = velocity.limit_length(stats.max_speed * _fever_multiplier * move_speed_buff)


## Applies a picked card to the parts it buffs.
func _on_events_card_picked(card: CardData) -> void:
	match card.buff:
		CardData.Buff.MORE_AMMO:
			_ammo.add_slots(int(card.amount))
		CardData.Buff.MOVE_SPEED:
			move_speed_buff += card.amount
		CardData.Buff.BALL_SPEED:
			_thrower.ball_speed_buff += card.amount


## The game is over: swap to the gun-holding picture and freeze completely
## (no input, no motion, no animation) while the ending waits.
func _on_events_sister_killed() -> void:
	_body.hide()
	_charge_indicator.hide()
	_end_pose.show()
	process_mode = Node.PROCESS_MODE_DISABLED
