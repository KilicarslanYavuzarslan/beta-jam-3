@tool
extends EditorScript

const LEVEL_PATH := "res://scenes/the_level.tscn"
const COUNTER_SCRIPT := "res://scripts/ui/remaining_counter.gd"


func _run() -> void:
	var level_scene: PackedScene = load(LEVEL_PATH)
	var level_root := level_scene.instantiate()
	var hud := level_root.get_node_or_null("HUD")
	if hud == null:
		push_error("HUD node not found in the_level.tscn")
		level_root.queue_free()
		return

	var existing := hud.get_node_or_null("RemainingCounter")
	if existing != null:
		existing.queue_free()

	var label := Label.new()
	label.name = "RemainingCounter"
	label.set_script(load(COUNTER_SCRIPT))
	label.text = "KALAN OYUNCU: 1"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	label.offset_left = 0.0
	label.offset_top = 12.0
	label.offset_right = 0.0
	label.offset_bottom = 36.0
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)

	hud.add_child(label)
	label.owner = level_root

	var packed := PackedScene.new()
	if packed.pack(level_root) == OK:
		ResourceSaver.save(packed, LEVEL_PATH)
	level_root.queue_free()
	print("M2 2.2 RemainingCounter added successfully.")
