class_name RemainingCounter
extends Label
## Top-centre arcade scoreboard: "KALAN OYUNCU: x" (Leo + active civilians).
## Listens only to Events signals.

var _remaining_civilians: int = 0


func _ready() -> void:
	Events.civilian_registered.connect(_on_civilian_registered)
	Events.civilian_downed.connect(_on_civilian_downed)
	_refresh_text()


func _on_civilian_registered(_civilian: Node) -> void:
	_remaining_civilians += 1
	_refresh_text()


func _on_civilian_downed(_civilian: Node) -> void:
	_remaining_civilians = maxi(_remaining_civilians - 1, 0)
	_refresh_text()


func _refresh_text() -> void:
	text = "KALAN OYUNCU: %d" % (_remaining_civilians + 1)
