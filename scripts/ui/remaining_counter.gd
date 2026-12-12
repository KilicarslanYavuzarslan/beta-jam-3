class_name RemainingCounter
extends Label
## Top-centre scoreboard: "KALAN OYUNCU: x". Leo always counts as one player,
## so the number is the civilians still standing plus one. Listens to Events only.


func _ready() -> void:
	Events.remaining_changed.connect(_on_events_remaining_changed)


func _on_events_remaining_changed(remaining: int) -> void:
	text = "KALAN OYUNCU: %d" % (remaining + 1)
