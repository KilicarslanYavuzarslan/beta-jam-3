class_name ChargeIndicator
extends Node2D
## A snowball above the player's head that grows and turns blue while a big
## throw is charging. Only listens to PlayerThrower's signals.

const MIN_SCALE := 0.4
const MAX_SCALE := 1.1
const FULL_COLOR := Color(0.6, 0.85, 1.0)

@export var thrower: PlayerThrower

@onready var _ball: Sprite2D = $Ball


func _ready() -> void:
	hide()
	thrower.charging_changed.connect(_on_thrower_charging_changed)
	thrower.charge_ratio_changed.connect(_on_thrower_charge_ratio_changed)


func _on_thrower_charging_changed(is_charging: bool) -> void:
	visible = is_charging


func _on_thrower_charge_ratio_changed(ratio: float) -> void:
	scale = Vector2.ONE * lerpf(MIN_SCALE, MAX_SCALE, ratio)
	_ball.modulate = Color.WHITE.lerp(FULL_COLOR, ratio)
