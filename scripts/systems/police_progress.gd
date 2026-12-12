class_name PoliceProgress
extends Node
## Counts the police still standing and announces when the last one is down.
## Fighters are found through their group, so they do not know about this node.

const FIGHTER_GROUP := &"fighters"

var _remaining: int = 0


func _ready() -> void:
	Events.fighter_downed.connect(_on_events_fighter_downed)
	# Deferred: the whole scene must be ready before counting.
	_count_fighters.call_deferred()


func _count_fighters() -> void:
	_remaining = get_tree().get_nodes_in_group(FIGHTER_GROUP).size()


func _on_events_fighter_downed(_fighter: Node) -> void:
	_remaining -= 1
	if _remaining == 0:
		Events.police_cleared.emit()
