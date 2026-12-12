class_name AmmoTray
extends Control
## HUD view of the ammo tray. Draws one square per slot and only reacts to
## PlayerAmmo's signals; it never changes ammo itself.

const SLOT_SIZE := Vector2(40.0, 40.0)
const FULL_COLOR := Color(1.0, 1.0, 1.0, 1.0)
const EMPTY_COLOR := Color(1.0, 1.0, 1.0, 0.15)
const DENIED_COLOR := Color(1.0, 0.35, 0.35, 1.0)

@export var ammo: PlayerAmmo
## The icon drawn for each tray slot.
@export var slot_icon: Texture2D

var _slots: Array[TextureRect] = []
var _flash_tween: Tween
var _reload_tween: Tween
var _hint_tween: Tween

@onready var _slot_row: HBoxContainer = $Slots
@onready var _reload_bar: ColorRect = $ReloadBar
@onready var _reload_hint: Label = $ReloadHint


func _ready() -> void:
	for i in ammo.stats.max_ammo:
		_add_slot()
	ammo.capacity_changed.connect(_on_capacity_changed)
	ammo.ammo_changed.connect(_on_ammo_changed)
	ammo.reload_started.connect(_on_reload_started)
	ammo.reload_finished.connect(_on_reload_finished)
	ammo.throw_denied.connect(_on_throw_denied)
	_reload_bar.hide()
	_reload_hint.hide()
	_on_ammo_changed(ammo.current, ammo.max_ammo)


func _on_capacity_changed(extra_slots: int) -> void:
	for i in extra_slots:
		_add_slot()


func _add_slot() -> void:
	var slot := TextureRect.new()
	slot.texture = slot_icon
	slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	slot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	slot.custom_minimum_size = SLOT_SIZE
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slot_row.add_child(slot)
	_slots.append(slot)


func _on_ammo_changed(current: int, _maximum: int) -> void:
	for i in _slots.size():
		_slots[i].modulate = FULL_COLOR if i < current else EMPTY_COLOR
	_set_hint_visible(current == 0)


## The "(R) to reload" hint blinks while the tray is empty and no reload runs.
func _set_hint_visible(shown: bool) -> void:
	if shown == _reload_hint.visible:
		return
	_reload_hint.visible = shown
	if _hint_tween:
		_hint_tween.kill()
	if shown:
		_hint_tween = create_tween().set_loops()
		_hint_tween.tween_property(_reload_hint, "modulate:a", 0.35, 0.5)
		_hint_tween.tween_property(_reload_hint, "modulate:a", 1.0, 0.5)


func _on_reload_started(duration: float) -> void:
	_set_hint_visible(false)
	_reload_bar.scale.x = 0.0
	_reload_bar.show()
	_reload_tween = create_tween()
	_reload_tween.tween_property(_reload_bar, "scale:x", 1.0, duration)


func _on_reload_finished() -> void:
	_reload_bar.hide()


## Brief red flash on the whole tray.
func _on_throw_denied() -> void:
	if _flash_tween:
		_flash_tween.kill()
	modulate = DENIED_COLOR
	_flash_tween = create_tween()
	_flash_tween.tween_property(self, "modulate", Color.WHITE, 0.25)
