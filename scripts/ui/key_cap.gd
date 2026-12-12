class_name KeyCap
extends TextureRect
## One keyboard/mouse button picture with its name written inside. Pick the
## picture (small, medium, large) in the Inspector; the node sizes itself
## from it so the pixel art stays crisp.

## The text written inside the button, e.g. "R" or "SPACE".
@export var key_text: String = ""
## Whole-number zoom of the pixel art.
@export var pixel_scale: int = 3

@onready var _label: Label = $Label


func _ready() -> void:
	custom_minimum_size = texture.get_size() * pixel_scale
	_label.text = key_text
