class_name UltimateHint
extends Control
## Snowball icon with "RMB" under it: tells the player that right-click
## casts the ultimate. Shown only while the combo bar is full. Listens to
## Events only.


func _ready() -> void:
	Events.combo_bar_changed.connect(_on_events_combo_bar_changed)
	hide()


func _on_events_combo_bar_changed(ratio: float) -> void:
	visible = ratio >= 1.0
