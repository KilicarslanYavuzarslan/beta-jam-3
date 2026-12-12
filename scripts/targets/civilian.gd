class_name Civilian
extends CharacterBody2D
## 16x32 greybox civilian: wanders, flees from the player, reacts to hits
## (stun / knockback) and goes "Down" (snow angel) when health reaches zero.

enum State { IDLE, WANDER, FLEE, DOWN }

signal civilian_downed(civilian: Civilian)

@export var stats: CivilianStats
@export var player_group: StringName = &"player"
@export var street_bounds: Rect2 = Rect2(64.0, -64.0, 2272.0, 128.0)

var _state: State = State.IDLE
var _wander_dir: Vector2 = Vector2.ZERO
var _knockback_velocity: Vector2 = Vector2.ZERO
var _player: Node2D

@onready var _body: ColorRect = $Body
@onready var _angel_mark: ColorRect = $SnowAngelMark
@onready var _health: Health = $Health
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _state_timer: Timer = $StateTimer


func _ready() -> void:
	_angel_mark.hide()
	_health.max_health = 1
	_health.current = 1
	_state_timer.timeout.connect(_on_state_timer_timeout)
	_hurtbox.hit_taken.connect(_on_hurtbox_hit_taken)
	_health.health_depleted.connect(_on_health_health_depleted)
	_player = get_tree().get_first_node_in_group(player_group) as Node2D
	Events.civilian_registered.emit(self)
	_enter_idle()


func _physics_process(delta: float) -> void:
	if _state == State.DOWN:
		velocity = Vector2.ZERO
		return

	if not _knockback_velocity.is_zero_approx():
		velocity = _knockback_velocity
		_knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, stats.knockback_damping * delta)
		move_and_slide()
		_clamp_to_street()
		return

	if _state != State.FLEE and _can_see_player():
		_enter_flee()

	match _state:
		State.IDLE:
			velocity = velocity.move_toward(Vector2.ZERO, stats.deceleration * delta)
		State.WANDER:
			var target_vel := _wander_dir * stats.wander_speed
			velocity = velocity.move_toward(target_vel, stats.acceleration * delta)
		State.FLEE:
			if _player == null or not is_instance_valid(_player):
				_enter_idle()
				return
			var away_dir := global_position - _player.global_position
			var dist := away_dir.length()
			if dist > stats.safe_distance:
				_enter_wander()
				return
			var flee_dir := away_dir.normalized() if dist > 0.001 else Vector2.RIGHT
			velocity = velocity.move_toward(flee_dir * stats.flee_speed, stats.acceleration * delta)

	move_and_slide()
	_clamp_to_street()


func _clamp_to_street() -> void:
	var clamped_x := clampf(global_position.x, street_bounds.position.x, street_bounds.end.x)
	var clamped_y := clampf(global_position.y, street_bounds.position.y, street_bounds.end.y)
	if clamped_x != global_position.x:
		global_position.x = clamped_x
		_wander_dir.x = -_wander_dir.x
	if clamped_y != global_position.y:
		global_position.y = clamped_y
		_wander_dir.y = -_wander_dir.y


func _can_see_player() -> bool:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(player_group) as Node2D
	if _player == null:
		return false
	return global_position.distance_to(_player.global_position) <= stats.sight_range


func _enter_idle() -> void:
	_state = State.IDLE
	_state_timer.start(randf_range(stats.idle_duration_min, stats.idle_duration_max))


func _enter_wander() -> void:
	_state = State.WANDER
	var angle := randf() * TAU
	_wander_dir = Vector2.from_angle(angle)
	_state_timer.start(randf_range(stats.wander_duration_min, stats.wander_duration_max))


func _enter_flee() -> void:
	_state = State.FLEE
	_state_timer.stop()


func _enter_down() -> void:
	_state = State.DOWN
	_state_timer.stop()
	_knockback_velocity = Vector2.ZERO
	_hurtbox.set_deferred("monitorable", false)
	$FootShape.set_deferred("disabled", true)
	_body.hide()
	_angel_mark.show()
	civilian_downed.emit(self)
	Events.civilian_downed.emit(self)


func _flash_hit() -> void:
	var tween := create_tween()
	_body.modulate = Color(2.5, 2.5, 2.5)
	tween.tween_property(_body, "modulate", Color.WHITE, 0.14)


func _on_hurtbox_hit_taken(damage: int, direction: Vector2) -> void:
	if _state == State.DOWN:
		return
	_flash_hit()
	Events.target_hit.emit(self, damage, direction)
	_health.take_damage(damage)
	if _health.current == 0:
		return
	if damage >= stats.heavy_hit_damage_threshold:
		var push_dir := direction.normalized() if not direction.is_zero_approx() else Vector2.RIGHT
		_knockback_velocity = push_dir * stats.knockback_speed
	_state = State.IDLE
	_state_timer.start(stats.stun_duration)


func _on_health_health_depleted() -> void:
	_enter_down()


func _on_state_timer_timeout() -> void:
	if _state == State.IDLE:
		_enter_wander()
	elif _state == State.WANDER:
		_enter_idle()
