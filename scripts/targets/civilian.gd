class_name Civilian
extends CharacterBody2D
## 16x32 greybox civilian. Wanders around, flees when the player comes close,
## freezes when hit (stun), gets knocked back by heavy hits, and lies down as
## a "snow angel" when its health runs out. Hearing a snowball land or hit
## something nearby (Events.snowball_noise) makes it panic: it runs away along
## the street and leaves the level (off screen, or fading out after a while).
##
## Self-contained: it finds the player through its own SightArea / SafeArea
## (the player's body entering or leaving them), so the scene works on its own.

enum State { IDLE, WANDER, FLEE, PANIC, STUNNED, DOWN }

@export var stats: CivilianStats
@export var feel: GameFeel

var _state: State = State.IDLE
var _wander_dir: Vector2 = Vector2.ZERO
var _knockback_velocity: Vector2 = Vector2.ZERO
## The player while it is inside the safe area, otherwise null.
var _threat: Node2D
var _flash_tween: Tween
## Heard a snowball: runs away and leaves once the panic is over.
var _panicked: bool = false
var _panic_dir: Vector2 = Vector2.RIGHT
var _escaping: bool = false

@onready var _body: ColorRect = $Body
@onready var _angel_mark: ColorRect = $SnowAngelMark
@onready var _health: Health = $Health
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _state_timer: Timer = $StateTimer
@onready var _foot_shape: CollisionShape2D = $FootShape
@onready var _sight_shape: CollisionShape2D = $SightArea/Shape
@onready var _safe_shape: CollisionShape2D = $SafeArea/Shape
@onready var _sleeper: OffscreenSleeper = $OffscreenSleeper


func _ready() -> void:
	_angel_mark.hide()
	_health.max_health = stats.max_health
	_health.restore()
	# Fresh shapes so the radii come from this civilian's stats only.
	_sight_shape.shape = _make_circle(stats.sight_range)
	_safe_shape.shape = _make_circle(stats.safe_distance)
	Events.snowball_noise.connect(_on_events_snowball_noise)
	_sleeper.screen_exited.connect(_on_sleeper_screen_exited)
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
		State.IDLE, State.STUNNED:
			velocity = velocity.move_toward(Vector2.ZERO, stats.deceleration * delta)
		State.WANDER:
			velocity = velocity.move_toward(_wander_dir * stats.wander_speed, stats.acceleration * delta)
		State.FLEE:
			var away := global_position - _threat.global_position
			var flee_dir := away.normalized() if not away.is_zero_approx() else Vector2.RIGHT
			velocity = velocity.move_toward(flee_dir * stats.flee_speed, stats.acceleration * delta)
		State.PANIC:
			velocity = velocity.move_toward(_panic_dir * stats.panic_speed, stats.acceleration * delta)

	move_and_slide()
	# Turn around when a wander walks into a wall.
	if _state == State.WANDER and get_slide_collision_count() > 0:
		_wander_dir = _wander_dir.bounce(get_slide_collision(0).get_normal())


func _make_circle(radius: float) -> CircleShape2D:
	var circle := CircleShape2D.new()
	circle.radius = radius
	return circle


func _enter_idle() -> void:
	_state = State.IDLE
	_state_timer.start(randf_range(stats.idle_duration_min, stats.idle_duration_max))


func _enter_wander() -> void:
	_state = State.WANDER
	_wander_dir = Vector2.from_angle(randf() * TAU)
	_state_timer.start(randf_range(stats.wander_duration_min, stats.wander_duration_max))


func _enter_flee() -> void:
	_state = State.FLEE
	_state_timer.stop()


## Runs away from the noise, mostly along the street (left or right).
func _enter_panic(noise_at: Vector2) -> void:
	_state = State.PANIC
	_panicked = true
	var away := global_position - noise_at
	var side := signf(away.x)
	if is_zero_approx(side):
		side = 1.0 if randf() < 0.5 else -1.0
	var vertical := clampf(away.y / maxf(away.length(), 1.0), -0.4, 0.4)
	_panic_dir = Vector2(side, vertical).normalized()
	_state_timer.start(stats.panic_duration)


func _enter_stunned() -> void:
	_state = State.STUNNED
	_state_timer.start(stats.stun_duration)


func _enter_down() -> void:
	_state = State.DOWN
	_state_timer.stop()
	# Deferred: this runs inside a physics callback of the snowball.
	_hurtbox.set_deferred("monitorable", false)
	_hurtbox.set_deferred("collision_layer", 0)
	_body.hide()
	_angel_mark.show()
	Events.civilian_downed.emit(self)
	if _knockback_velocity.is_zero_approx():
		_settle()


## Panic over while still in view: fade out and leave (keeps running meanwhile).
func _escape() -> void:
	if _escaping:
		return
	_escaping = true
	_state_timer.stop()
	_hurtbox.set_deferred("monitorable", false)
	_hurtbox.set_deferred("collision_layer", 0)
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, stats.escape_fade_duration)
	fade.tween_callback(_leave_level)


func _leave_level() -> void:
	if is_queued_for_deletion():
		return
	Events.civilian_escaped.emit(self)
	queue_free()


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
	_flash_hit()
	if damage >= stats.heavy_hit_damage_threshold:
		var push_dir := direction.normalized() if not direction.is_zero_approx() else Vector2.RIGHT
		_knockback_velocity = push_dir * stats.knockback_speed
	_health.take_damage(damage)
	if _state != State.DOWN:
		_enter_stunned()


func _on_health_health_depleted() -> void:
	_enter_down()


func _on_state_timer_timeout() -> void:
	match _state:
		State.IDLE:
			_enter_wander()
		State.WANDER:
			_enter_idle()
		State.PANIC:
			_escape()
		State.STUNNED:
			if _panicked:
				_enter_panic(global_position - _panic_dir)
			elif _threat:
				_enter_flee()
			else:
				_enter_idle()


func _on_sight_area_body_entered(body: Node2D) -> void:
	_threat = body
	if _state == State.IDLE or _state == State.WANDER:
		_enter_flee()


func _on_safe_area_body_exited(_body: Node2D) -> void:
	_threat = null
	if _state == State.FLEE:
		_enter_wander()


func _on_events_snowball_noise(at: Vector2) -> void:
	if _state == State.DOWN or _state == State.PANIC or _escaping:
		return
	if global_position.distance_to(at) > stats.hearing_range:
		return
	if _state == State.STUNNED:
		# Runs off as soon as the stun is over (see the state timer).
		_panicked = true
		_panic_dir = (global_position - at).normalized() if global_position != at else Vector2.RIGHT
		return
	_enter_panic(at)


## A panicking civilian that runs out of view is gone for good.
func _on_sleeper_screen_exited() -> void:
	if _panicked and _state != State.DOWN:
		_leave_level()
