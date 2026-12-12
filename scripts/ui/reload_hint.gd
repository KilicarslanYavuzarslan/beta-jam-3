class_name ReloadHint
extends Label
## Blinking "(R) to reload" in the middle of the screen while the tray is
## empty and no reload is running. It only listens to PlayerAmmo.

@export var ammo: PlayerAmmo

var _blink_tween: Tween


func _ready() -> void:
	ammo.ammo_changed.connect(_on_ammo_changed)
	ammo.reload_started.connect(_on_reload_started)
	hide()


func _on_ammo_changed(current: int, _maximum: int) -> void:
	_set_shown(current == 0)


func _on_reload_started(_duration: float) -> void:
	_set_shown(false)


func _set_shown(shown: bool) -> void:
	if shown == visible:
		return
	visible = shown
	if _blink_tween:
		_blink_tween.kill()
	if shown:
		_blink_tween = create_tween().set_loops()
		_blink_tween.tween_property(self, "modulate:a", 0.35, 0.5)
		_blink_tween.tween_property(self, "modulate:a", 1.0, 0.5)
