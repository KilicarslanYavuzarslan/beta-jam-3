class_name SnowFeverConfetti
extends Control
## Screen-edge placeholder confetti particles during Snow Fever (M2 2.4).

var _left_particles: CPUParticles2D
var _right_particles: CPUParticles2D


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_left_particles = _create_emitter(Vector2(20, 540), Vector2(1, -0.25))
	_right_particles = _create_emitter(Vector2(1900, 540), Vector2(-1, -0.25))
	add_child(_left_particles)
	add_child(_right_particles)

	Events.snow_fever_changed.connect(_on_snow_fever_changed)


func _create_emitter(pos: Vector2, dir: Vector2) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = pos
	p.emitting = false
	p.amount = 55
	p.lifetime = 1.8
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(12, 520)
	p.direction = dir.normalized()
	p.spread = 35.0
	p.initial_velocity_min = 180.0
	p.initial_velocity_max = 340.0
	p.gravity = Vector2(0, 160)
	p.scale_amount_min = 6.0
	p.scale_amount_max = 11.0
	p.color = Color(1.0, 0.85, 0.2, 1.0)
	return p


func _on_snow_fever_changed(active: bool) -> void:
	_left_particles.emitting = active
	_right_particles.emitting = active
