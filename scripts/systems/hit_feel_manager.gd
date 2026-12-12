class_name HitFeelManager
extends Node
## Hit-stop and camera shake (M2 2.6). Reacts to Events and reads every
## number from a GameFeel Resource. No per-frame work: shake is one Tween.

@export var feel: GameFeel
## The camera to shake. Assigned in the level scene.
@export var camera: Camera2D

var _shake_tween: Tween
var _hit_stop_active: bool = false


func _ready() -> void:
	Events.target_hit.connect(_on_events_target_hit)
	Events.ultimate_used.connect(_on_events_ultimate_used)


func _exit_tree() -> void:
	# A scene reload during a freeze would otherwise leave the game in slow motion.
	Engine.time_scale = 1.0


func _on_events_target_hit(_target: Node, _damage: int, _direction: Vector2) -> void:
	_shake(feel.shake_strength)
	_hit_stop()


func _on_events_ultimate_used() -> void:
	_shake(feel.shake_strength * feel.ultimate_shake_multiplier)


## The shake fades out over shake_duration; a new one replaces the old.
func _shake(strength: float) -> void:
	if _shake_tween:
		_shake_tween.kill()
	_shake_tween = create_tween()
	_shake_tween.tween_method(_apply_shake, strength, 0.0, feel.shake_duration)
	_shake_tween.tween_callback(_apply_shake.bind(0.0))


func _apply_shake(strength: float) -> void:
	camera.offset = Vector2(randf_range(-strength, strength), randf_range(-strength, strength))


## Brief near-freeze. The timer ignores time scale so it ends in real time.
func _hit_stop() -> void:
	if _hit_stop_active:
		return
	_hit_stop_active = true
	Engine.time_scale = feel.hit_stop_time_scale
	await get_tree().create_timer(feel.hit_stop_duration, true, false, true).timeout
	Engine.time_scale = 1.0
	_hit_stop_active = false
