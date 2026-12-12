class_name PlayerAmmo
extends Node
## The 6-slot tray: how many snowballs are left and the timed reload.
## Other nodes (the HUD tray, the thrower) react to its signals or ask it
## questions; it knows nothing about them.

signal ammo_changed(current: int, maximum: int)
signal reload_started(duration: float)
signal reload_finished
## A throw was refused: tray empty, not enough ammo, or mid-reload.
signal throw_denied
## The tray got more slots (a card buff).
signal capacity_changed(extra_slots: int)

@export var stats: AmmoStats

var current: int
var max_ammo: int

@onready var _reload_timer: Timer = $ReloadTimer


func _ready() -> void:
	max_ammo = stats.max_ammo
	current = max_ammo
	ammo_changed.emit(current, max_ammo)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"reload"):
		start_reload()


## True if a throw costing `amount` is possible right now (enough slots and
## no reload running). Changes nothing.
func can_spend(amount: int) -> bool:
	return current >= amount and _reload_timer.is_stopped()


## Shows the "refused" feedback without spending anything.
func refuse_throw() -> void:
	throw_denied.emit()


## Spends `amount` slots and returns true, or refuses and returns false.
func try_consume(amount: int) -> bool:
	if not can_spend(amount):
		throw_denied.emit()
		return false
	current -= amount
	ammo_changed.emit(current, max_ammo)
	return true


func start_reload() -> void:
	if current == max_ammo or not _reload_timer.is_stopped():
		return
	_reload_timer.start(stats.reload_time)
	reload_started.emit(stats.reload_time)


func _on_reload_timer_timeout() -> void:
	current = max_ammo
	ammo_changed.emit(current, max_ammo)
	reload_finished.emit()


## Card buff: a bigger tray, filled with the new slots right away.
func add_slots(extra_slots: int) -> void:
	max_ammo += extra_slots
	current += extra_slots
	capacity_changed.emit(extra_slots)
	ammo_changed.emit(current, max_ammo)
