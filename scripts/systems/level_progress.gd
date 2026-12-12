class_name LevelProgress
extends Node
## Counts the civilians still standing (not downed, not run away) and
## announces when the level is cleared. Civilians are found through their group, so they do not need to
## know about this node.

const CIVILIAN_GROUP := &"civilians"

var _remaining: int = 0


func _ready() -> void:
	Events.civilian_downed.connect(_on_events_civilian_downed)
	Events.civilian_escaped.connect(_on_events_civilian_downed)
	# Deferred: the whole scene (all civilians) must be ready before counting.
	_count_civilians.call_deferred()


func _count_civilians() -> void:
	_remaining = get_tree().get_nodes_in_group(CIVILIAN_GROUP).size()
	Events.remaining_changed.emit(_remaining)


func _on_events_civilian_downed(_civilian: Node) -> void:
	_remaining -= 1
	Events.remaining_changed.emit(_remaining)
	if _remaining == 0:
		Events.level_cleared.emit()
