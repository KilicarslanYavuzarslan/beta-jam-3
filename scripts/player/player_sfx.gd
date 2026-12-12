class_name PlayerSfx
extends Node
## Plays the player's sounds. It only listens (ammo and dash signals, Events)
## and never changes anything. Each sound has its own AudioStreamPlayer child,
## so the streams are swapped in the Inspector, not in code.

@export var ammo: PlayerAmmo
@export var dash: PlayerDash

var _last_ammo: int = 0

@onready var _throw_small: AudioStreamPlayer = $ThrowSmall
@onready var _throw_big: AudioStreamPlayer = $ThrowBig
@onready var _empty: AudioStreamPlayer = $Empty
@onready var _reload: AudioStreamPlayer = $Reload
@onready var _dash: AudioStreamPlayer = $Dash
@onready var _hit: AudioStreamPlayer = $Hit
@onready var _target_down: AudioStreamPlayer = $TargetDown
@onready var _fever: AudioStreamPlayer = $Fever


func _ready() -> void:
	# The ammo announced itself before this node was listening.
	_last_ammo = ammo.current
	ammo.ammo_changed.connect(_on_ammo_ammo_changed)
	ammo.throw_denied.connect(_empty.play)
	ammo.reload_started.connect(_on_ammo_reload_started)
	dash.dash_started.connect(_on_dash_dash_started)
	Events.target_hit.connect(_on_events_target_hit)
	Events.civilian_downed.connect(_on_events_civilian_downed)
	Events.snow_fever_changed.connect(_on_events_snow_fever_changed)


## A drop of one slot is the tap throw, two slots the charged throw. A rise is a reload.
func _on_ammo_ammo_changed(current: int, _maximum: int) -> void:
	var spent := _last_ammo - current
	_last_ammo = current
	if spent == 1:
		_throw_small.play()
	elif spent >= 2:
		_throw_big.play()


func _on_ammo_reload_started(_duration: float) -> void:
	_reload.play()


func _on_dash_dash_started(_direction: Vector2) -> void:
	_dash.play()


func _on_events_target_hit(_target: Node, _damage: int, _direction: Vector2) -> void:
	_hit.play()


func _on_events_civilian_downed(_civilian: Node) -> void:
	_target_down.play()


func _on_events_snow_fever_changed(active: bool) -> void:
	if active:
		_fever.play()
