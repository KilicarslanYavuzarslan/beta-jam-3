class_name PoliceProgress
extends Node
## Counts the police of one group (a container node such as `Police`) and
## announces when the last one of that group is down. Other police groups
## further along the street do not count.

@export var police: Node

var _remaining: int = 0


func _ready() -> void:
	Events.fighter_downed.connect(_on_events_fighter_downed)
	# Deferred: the whole scene must be ready before counting.
	_count_police.call_deferred()


func _count_police() -> void:
	_remaining = police.get_child_count()


func _on_events_fighter_downed(fighter: Node) -> void:
	if not police.is_ancestor_of(fighter):
		return
	_remaining -= 1
	if _remaining == 0:
		Events.police_cleared.emit(police)
