class_name PlayerUltimate
extends Node
## Right-click Ultimate (M2 2.5): launches a giant snowball toward the cursor
## (clamped to max_range) that deals circle AoE damage on landing and empties
## the combo bar.

@export var snowball_scene: PackedScene = preload("res://scenes/Snowball.tscn")
@export var max_range: float = 220.0
@export var speed: float = 420.0
@export var arc_peak_height: float = 42.0
@export var scale_multiplier: float = 2.6
@export var aoe_radius: float = 68.0
@export var aoe_damage: int = 5

@onready var _player: Node2D = get_parent()


func _ready() -> void:
	if not InputMap.has_action(&"ultimate"):
		InputMap.add_action(&"ultimate")
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_RIGHT
		InputMap.action_add_event(&"ultimate", ev)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ultimate"):
		_try_cast_ultimate()


func _try_cast_ultimate() -> void:
	if not Events.combo_is_full:
		return

	Events.ultimate_used.emit()

	var start: Vector2 = _player.global_position
	var mouse_world: Vector2 = _player.get_global_mouse_position()
	var to_mouse: Vector2 = mouse_world - start
	var dist: float = clampf(to_mouse.length(), 16.0, max_range)
	var dir: Vector2 = to_mouse.normalized() if to_mouse.length() > 0.001 else Vector2.RIGHT

	var ball := snowball_scene.instantiate() as Area2D
	ball.collision_mask = 0
	get_tree().current_scene.add_child(ball)

	var stats := SnowballStats.new()
	stats.speed = speed
	stats.arc_peak_height = arc_peak_height
	stats.size_scale = scale_multiplier
	stats.damage = aoe_damage

	ball.launch(start, dir, dist, stats)
	ball.tree_exiting.connect(_on_ultimate_landed.bind(start + dir * dist, dir))


func _on_ultimate_landed(impact_pos: Vector2, dir: Vector2) -> void:
	if not is_inside_tree():
		return

	_spawn_aoe_ring(impact_pos)

	var space: PhysicsDirectSpaceState2D = _player.get_world_2d().direct_space_state
	var shape := CircleShape2D.new()
	shape.radius = aoe_radius

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, impact_pos)
	query.collide_with_areas = true
	query.collide_with_bodies = false

	var hits: Array[Dictionary] = space.intersect_shape(query, 32)
	for hit in hits:
		var hurtbox := hit.get("collider") as Hurtbox
		if hurtbox != null:
			var push_dir: Vector2 = (hurtbox.global_position - impact_pos).normalized()
			if push_dir.is_zero_approx():
				push_dir = dir
			hurtbox.take_hit(aoe_damage, push_dir)


func _spawn_aoe_ring(pos: Vector2) -> void:
	var ring := Polygon2D.new()
	var points := PackedVector2Array()
	var segments: int = 28
	for i in segments:
		var angle: float = (float(i) / float(segments)) * TAU
		points.append(Vector2.from_angle(angle) * aoe_radius)
	ring.polygon = points
	ring.color = Color(0.75, 0.92, 1.0, 0.55)
	ring.global_position = pos
	get_tree().current_scene.add_child(ring)

	var tween := ring.create_tween()
	tween.tween_property(ring, "modulate:a", 0.0, 0.35)
	tween.tween_callback(ring.queue_free)
