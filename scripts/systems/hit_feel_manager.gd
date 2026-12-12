class_name HitFeelManager
extends Node
## Applies hit-stop and camera shake from a GameFeel Resource (M2 2.6).

@export var feel: GameFeel

var _camera: Camera2D
var _shake_intensity: float = 0.0
var _hit_stop_active: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_camera = get_viewport().get_camera_2d()
	Events.target_hit.connect(_on_target_hit)
	Events.ultimate_used.connect(_on_ultimate_used)


func _process(delta: float) -> void:
	if _camera == null or not is_instance_valid(_camera):
		_camera = get_viewport().get_camera_2d()
		if _camera == null:
			return

	if _shake_intensity > 0.0:
		_camera.offset = Vector2(
			randf_range(-_shake_intensity, _shake_intensity),
			randf_range(-_shake_intensity, _shake_intensity)
		)
		_shake_intensity = move_toward(_shake_intensity, 0.0, feel.shake_decay * delta)
	elif _camera.offset != Vector2.ZERO:
		_camera.offset = Vector2.ZERO


func _on_target_hit(_target: Node, damage: int, _direction: Vector2) -> void:
	if feel == null:
		return
	var mult: float = feel.ultimate_shake_multiplier if damage >= 5 else 1.0
	_shake_intensity = maxf(_shake_intensity, feel.shake_strength * mult)
	_trigger_hit_stop(feel.hit_stop_duration)


func _on_ultimate_used() -> void:
	if feel == null:
		return
	_shake_intensity = maxf(_shake_intensity, feel.shake_strength * 1.4)


func _trigger_hit_stop(duration: float) -> void:
	if _hit_stop_active or duration <= 0.0:
		return
	_hit_stop_active = true
	Engine.time_scale = feel.hit_stop_time_scale
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0
	_hit_stop_active = false
