class_name OffscreenSleeper
extends VisibleOnScreenNotifier2D
## Puts its target to sleep while the target is outside the camera view:
## a disabled node stops its physics, its timers and its tweens, so far-away
## civilians and fighters cost nothing. The `rect` (set in the Inspector)
## is the "close enough to wake up" area, so make it bigger than the
## target's own sight range.
##
## A sleeping target also stops hearing its areas. Fighters give up chasing
## well inside this margin, so they never fall asleep with a stale target.

## The node that sleeps (normally the scene root this is a child of).
@export var target: Node


func _ready() -> void:
	# Asleep from the start; the notifier wakes the target as soon as it is
	# inside the margin. Mode "always" keeps this node itself running.
	target.process_mode = Node.PROCESS_MODE_DISABLED


func _on_screen_entered() -> void:
	target.process_mode = Node.PROCESS_MODE_INHERIT


func _on_screen_exited() -> void:
	target.process_mode = Node.PROCESS_MODE_DISABLED
