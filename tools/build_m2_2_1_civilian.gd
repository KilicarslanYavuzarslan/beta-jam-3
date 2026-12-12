@tool
extends EditorScript

const STATS_PATH := "res://resources/stats/civilian_stats.tres"
const SCENE_PATH := "res://scenes/Civilian.tscn"
const SCRIPT_PATH := "res://scripts/targets/civilian.gd"
const HEALTH_SCRIPT := "res://scripts/components/health.gd"
const HURTBOX_SCRIPT := "res://scripts/components/hurtbox.gd"


func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://resources/stats")
	DirAccess.make_dir_recursive_absolute("res://scenes")

	var stats := CivilianStats.new()
	stats.wander_speed = 28.0
	stats.flee_speed = 55.0
	stats.sight_range = 95.0
	stats.safe_distance = 150.0
	stats.stun_duration = 0.9
	ResourceSaver.save(stats, STATS_PATH)

	var root := CharacterBody2D.new()
	root.name = "Civilian"
	root.set_script(load(SCRIPT_PATH))
	root.set("stats", load(STATS_PATH))
	root.collision_layer = 1 << 1
	root.collision_mask = 1 << 5
	root.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

	var foot_shape := CollisionShape2D.new()
	foot_shape.name = "FootShape"
	var foot_rect := RectangleShape2D.new()
	foot_rect.size = Vector2(12.0, 6.0)
	foot_shape.shape = foot_rect
	foot_shape.position = Vector2(0.0, -3.0)
	root.add_child(foot_shape)
	foot_shape.owner = root

	var body := ColorRect.new()
	body.name = "Body"
	body.size = Vector2(16.0, 32.0)
	body.position = Vector2(-8.0, -32.0)
	body.color = Color(0.35, 0.78, 0.95, 1.0)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(body)
	body.owner = root

	var angel := ColorRect.new()
	angel.name = "SnowAngelMark"
	angel.size = Vector2(24.0, 12.0)
	angel.position = Vector2(-12.0, -12.0)
	angel.color = Color(0.92, 0.97, 1.0, 0.85)
	angel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(angel)
	angel.owner = root

	var hurtbox := Area2D.new()
	hurtbox.name = "Hurtbox"
	hurtbox.set_script(load(HURTBOX_SCRIPT))
	hurtbox.collision_layer = 1 << 1
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	hurtbox.monitorable = true
	var hb_shape := CollisionShape2D.new()
	hb_shape.name = "Shape"
	var hb_rect := RectangleShape2D.new()
	hb_rect.size = Vector2(22.0, 36.0)
	hb_shape.shape = hb_rect
	hb_shape.position = Vector2(0.0, -18.0)
	hurtbox.add_child(hb_shape)
	root.add_child(hurtbox)
	hurtbox.owner = root
	hb_shape.owner = root

	var health := Health.new()
	health.name = "Health"
	health.max_health = 2
	root.add_child(health)
	health.owner = root

	var timer := Timer.new()
	timer.name = "StateTimer"
	timer.one_shot = true
	root.add_child(timer)
	timer.owner = root

	var packed := PackedScene.new()
	if packed.pack(root) == OK:
		ResourceSaver.save(packed, SCENE_PATH)
	root.queue_free()
	print("M2 2.1 Civilian updated (2 HP, bounds, wider hurtbox).")ds
