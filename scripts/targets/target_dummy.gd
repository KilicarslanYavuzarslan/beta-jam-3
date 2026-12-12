class_name TargetDummy
extends Node2D
## Test target for M1: flashes when hit, "falls" when its health runs out
## and stands up again after a moment so testing can continue.

@export var respawn_time: float = 1.5

var _flash_tween: Tween

@onready var _body: ColorRect = $Body
@onready var _health: Health = $Health
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _respawn_timer: Timer = $RespawnTimer


func _on_hurtbox_hit_taken(damage: int, _direction: Vector2) -> void:
	_health.take_damage(damage)
	if _flash_tween:
		_flash_tween.kill()
	_body.modulate = Color(2.5, 2.5, 2.5)
	_flash_tween = create_tween()
	_flash_tween.tween_property(_body, "modulate", Color.WHITE, 0.15)


func _on_health_health_depleted() -> void:
	_body.hide()
	# Deferred: this runs inside a physics callback of the snowball.
	_hurtbox.set_deferred("monitorable", false)
	_respawn_timer.start(respawn_time)


func _on_respawn_timer_timeout() -> void:
	_health.restore()
	_body.show()
	_hurtbox.monitorable = true
