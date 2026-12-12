class_name PoliceGate
extends Wall
## An invisible wall that stops the player until one group of police (a
## container node such as `Police`) is completely down. Only the player is
## blocked (layer 8); police, civilians and snowballs pass through it.
## While the player stands next to the closed gate, the "defeat everyone"
## hint is switched on through Events.

@export var police: Node

@onready var _near_area: Area2D = $NearArea


func _ready() -> void:
	super()
	Events.police_cleared.connect(_on_events_police_cleared)


func _on_events_police_cleared(group: Node) -> void:
	if group != police:
		return
	# Deferred: this runs inside a physics callback of the killing snowball.
	set_deferred("collision_layer", 0)
	_near_area.set_deferred("monitoring", false)
	Events.gate_warning_changed.emit(false)


func _on_near_area_body_entered(_body: Node2D) -> void:
	Events.gate_warning_changed.emit(true)


func _on_near_area_body_exited(_body: Node2D) -> void:
	Events.gate_warning_changed.emit(false)
