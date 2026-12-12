class_name Fighter
extends CharacterBody2D
## 16x32 greybox fighter. Wanders until the player comes into sight, then
## chases along a navigation path and gives up when the player gets far away.
## In range it stands still for a wind-up (snowball raised), then throws; a
## hit during the wind-up cancels the throw. It has more health than a
## civilian and does not flee when hit.
##
## Self-contained: it finds the player through its own SightArea / SafeArea
## (the player's body entering or leaving them), so the scene runs alone.

enum State { IDLE, WANDER, CHASE, ATTACK, STUNNED, DOWN }

@export var stats: FighterStats
@export var feel: GameFeel
## The snowball a fighter throws (an enemy_projectile scene).
@export var snowball_scene: PackedScene

var _state: State = State.IDLE
var _wander_dir: Vector2 = Vector2.ZERO
var _knockback_velocity: Vector2 = Vector2.ZERO
## The player while it is inside the give-up area, otherwise null.
var _target: Node2D
var _flash_tween: Tween
var _windup_tween: Tween

@onready var _body: ColorRect = $Body
@onready var _angel_mark: ColorRect = $SnowAngelMark
@onready var _health: Health = $Health
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _state_timer: Timer = $StateTimer
@onready var _path_timer: Timer = $PathTimer
@onready var _cooldown_timer: Timer = $CooldownTimer
@onready var _warning_mark: Sprite2D = $WarningMark
@onready var _throw_sound: AudioStreamPlayer2D = $ThrowSound
@onready var _animator: CharacterAnimator = $CharacterAnimator
@onready var _agent: NavigationAgent2D = $NavigationAgent2D
@onready var _foot_shape: CollisionShape2D = $FootShape
@onready var _sight_shape: CollisionShape2D = $SightArea/Shape
@onready var _give_up_shape: CollisionShape2D = $GiveUpArea/Shape


func _ready() -> void:
	_angel_mark.hide()
	_health.max_health = stats.max_health
	_health.restore()
	# Fresh shapes so the radii come from this fighter's stats only.
	_sight_shape.shape = _make_circle(stats.sight_range)
	_give_up_shape.shape = _make_circle(stats.give_up_distance)
	_path_timer.wait_time = stats.path_refresh_interval
	_enter_idle()


func _physics_process(delta: float) -> void:
	if not _knockback_velocity.is_zero_approx():
		velocity = _knockback_velocity
		_knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, stats.knockback_damping * delta)
		move_and_slide()
		if _state == State.DOWN and _knockback_velocity.is_zero_approx():
			_settle()
		return

	match _state:
		State.IDLE, State.STUNNED, State.ATTACK:
			velocity = velocity.move_toward(Vector2.ZERO, stats.deceleration * delta)
		State.WANDER:
			velocity = velocity.move_toward(_wander_dir * stats.wander_speed, stats.acceleration * delta)
		State.CHASE:
			velocity = velocity.move_toward(_chase_velocity(), stats.acceleration * delta)

	move_and_slide()
	# Turn around when a wander walks into a wall.
	if _state == State.WANDER and get_slide_collision_count() > 0:
		_wander_dir = _wander_dir.bounce(get_slide_collision(0).get_normal())


## Where to go while chasing: along the navigation path, or nowhere once close enough.
func _chase_velocity() -> Vector2:
	var close_enough := global_position.distance_to(_target.global_position) <= stats.stop_distance
	if close_enough or _agent.is_navigation_finished():
		return Vector2.ZERO
	return global_position.direction_to(_agent.get_next_path_position()) * stats.chase_speed


func _make_circle(radius: float) -> CircleShape2D:
	var circle := CircleShape2D.new()
	circle.radius = radius
	return circle


func _enter_idle() -> void:
	_state = State.IDLE
	_path_timer.stop()
	_state_timer.start(randf_range(stats.idle_duration_min, stats.idle_duration_max))


func _enter_wander() -> void:
	_state = State.WANDER
	_wander_dir = Vector2.from_angle(randf() * TAU)
	_state_timer.start(randf_range(stats.wander_duration_min, stats.wander_duration_max))


func _enter_chase() -> void:
	_state = State.CHASE
	_state_timer.stop()
	_agent.target_position = _target.global_position
	_path_timer.start()


## Wind-up: stand still with the snowball raised. The throw happens when the
## state timer ends (see _on_state_timer_timeout).
func _enter_attack() -> void:
	_state = State.ATTACK
	_animator.face_toward(_target.global_position.x - global_position.x)
	_path_timer.stop()
	_state_timer.start(stats.windup_duration)
	_animator.begin_windup()
	_warning_mark.show()
	_windup_tween = create_tween()
	_windup_tween.tween_property(_body, "modulate", Color(1.0, 0.45, 0.4), stats.windup_duration)


func _end_windup() -> void:
	_animator.end_windup()
	if _windup_tween:
		_windup_tween.kill()
	_warning_mark.hide()
	_body.modulate = Color.WHITE


func _throw() -> void:
	_animator.face_toward(_target.global_position.x - global_position.x)
	_animator.play_throw()
	var origin := global_position + Vector2(0.0, -stats.throw_height)
	var aim_point := _target.global_position + Vector2(0.0, -stats.throw_height)
	var snowball: Snowball = snowball_scene.instantiate()
	# Not a child of the fighter, or it would move along with it.
	get_tree().current_scene.add_child(snowball)
	snowball.launch(origin, origin.direction_to(aim_point), stats.throw_stats.max_range, stats.throw_stats)
	_throw_sound.play()
	_cooldown_timer.start(stats.attack_cooldown)


func _enter_stunned() -> void:
	_end_windup()
	_state = State.STUNNED
	_state_timer.start(stats.stun_duration)
	_path_timer.stop()


func _enter_down() -> void:
	_end_windup()
	_state = State.DOWN
	Events.fighter_downed.emit(self)
	_cooldown_timer.stop()
	_state_timer.stop()
	_path_timer.stop()
	# Deferred: this runs inside a physics callback of the snowball.
	_hurtbox.set_deferred("monitorable", false)
	_hurtbox.set_deferred("collision_layer", 0)
	_body.hide()
	_angel_mark.show()
	if _knockback_velocity.is_zero_approx():
		_settle()


## Down for good: stop all processing and let the player walk over the angel.
func _settle() -> void:
	velocity = Vector2.ZERO
	_foot_shape.set_deferred("disabled", true)
	set_physics_process(false)


func _flash_hit() -> void:
	if _flash_tween:
		_flash_tween.kill()
	_body.modulate = Color.WHITE * feel.hit_flash_brightness
	_flash_tween = create_tween()
	_flash_tween.tween_property(_body, "modulate", Color.WHITE, feel.hit_flash_duration)


func _on_hurtbox_hit_taken(damage: int, direction: Vector2) -> void:
	if damage >= stats.heavy_hit_damage_threshold:
		var push_dir := direction.normalized() if not direction.is_zero_approx() else Vector2.RIGHT
		_knockback_velocity = push_dir * stats.knockback_speed
	_health.take_damage(damage)
	if _state != State.DOWN:
		_enter_stunned()
	# After the state change: ending a wind-up resets the body colour.
	_flash_hit()


func _on_health_health_depleted() -> void:
	_enter_down()


func _on_state_timer_timeout() -> void:
	match _state:
		State.IDLE:
			_enter_wander()
		State.WANDER:
			_enter_idle()
		State.ATTACK:
			_end_windup()
			# The player may have left the give-up area during the wind-up.
			if _target:
				_throw()
				_enter_chase()
			else:
				_enter_idle()
		State.STUNNED:
			if _target:
				_enter_chase()
			else:
				_enter_idle()


func _on_path_timer_timeout() -> void:
	_agent.target_position = _target.global_position
	var in_range := global_position.distance_to(_target.global_position) <= stats.attack_range
	if in_range and _cooldown_timer.is_stopped():
		_enter_attack()


func _on_sight_area_body_entered(body: Node2D) -> void:
	_target = body
	if _state == State.IDLE or _state == State.WANDER:
		_enter_chase()


func _on_give_up_area_body_exited(_body: Node2D) -> void:
	_target = null
	if _state == State.CHASE:
		_enter_idle()
