class_name PlayerUltimate
extends Node
## Right-click ultimate (M2 2.5). With a full combo bar it throws a giant
## snowball toward the cursor; where it lands, a circle blast hits every
## target inside. Reads the bar state from Events and aim from PlayerAim;
## never talks to the Player itself.

@export var aim: PlayerAim
@export var snowball_scene: PackedScene
@export var ring_scene: PackedScene
@export var stats: UltimateStats

var _bar_full: bool = false
## One ultimate at a time: the bar stays full until the blast lands.
var _in_flight: bool = false


func _ready() -> void:
	Events.combo_bar_changed.connect(_on_events_combo_bar_changed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ultimate") and _bar_full and not _in_flight:
		_cast()


func _cast() -> void:
	_in_flight = true
	var origin := aim.global_position
	var cursor_distance := origin.distance_to(aim.get_global_mouse_position())

	var ball: Snowball = snowball_scene.instantiate()
	# No collision: the giant ball flies over everything and only the blast hurts.
	ball.collision_mask = 0
	ball.reports_miss = false
	get_tree().current_scene.add_child(ball)
	ball.landed.connect(_on_ball_landed.bind(aim.direction))
	ball.launch(origin, aim.direction, clampf(cursor_distance, stats.min_range, stats.max_range), stats.ball)


func _on_events_combo_bar_changed(ratio: float) -> void:
	_bar_full = ratio >= 1.0


func _on_ball_landed(impact: Vector2, throw_direction: Vector2) -> void:
	var ring: AoeRing = ring_scene.instantiate()
	get_tree().current_scene.add_child(ring)
	ring.play(impact, stats.aoe_radius, stats.ring_color, stats.ring_fade_time)

	var circle := CircleShape2D.new()
	circle.radius = stats.aoe_radius
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, impact)
	query.collision_mask = stats.target_mask
	query.collide_with_areas = true
	query.collide_with_bodies = false

	for result in aim.get_world_2d().direct_space_state.intersect_shape(query, stats.max_targets):
		var hurtbox := result["collider"] as Hurtbox
		var push := (hurtbox.global_position - impact).normalized()
		hurtbox.take_hit(stats.aoe_damage, push if not push.is_zero_approx() else throw_direction)

	_in_flight = false
	# After the blast, so its own hits do not refill the bar that this empties.
	Events.ultimate_used.emit()
