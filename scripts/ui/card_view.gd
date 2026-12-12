class_name CardView
extends TextureRect
## One card on the choice screen. It animates itself: lifts and grows when the
## mouse is over it, and reports a click through `chosen`. Where it rests
## (position, tilt) is decided by the screen that places it.

signal chosen(card: CardData)

const HOVER_LIFT := 50.0
const HOVER_SCALE := 1.15
const TWEEN_TIME := 0.15

var card: CardData
## Resting place and tilt, set by the screen after layout.
var rest_position: Vector2
var rest_rotation: float

var _hover_tween: Tween
var _locked: bool = false

@onready var _description: Label = $Description


func setup(card_data: CardData, description: String) -> void:
	card = card_data
	texture = card.picture
	_description.text = description


## Hover and clicks stop once a card is picked.
func lock() -> void:
	_locked = true


func _on_mouse_entered() -> void:
	if _locked:
		return
	z_index = 10
	_animate(rest_position + Vector2(0.0, -HOVER_LIFT), 0.0, HOVER_SCALE)


func _on_mouse_exited() -> void:
	if _locked:
		return
	z_index = 0
	_animate(rest_position, rest_rotation, 1.0)


func _on_gui_input(event: InputEvent) -> void:
	if _locked:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		chosen.emit(card)


func _animate(target_position: Vector2, target_rotation: float, target_scale: float) -> void:
	if _hover_tween:
		_hover_tween.kill()
	_hover_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_hover_tween.tween_property(self, "position", target_position, TWEEN_TIME)
	_hover_tween.tween_property(self, "rotation", target_rotation, TWEEN_TIME)
	_hover_tween.tween_property(self, "scale", Vector2.ONE * target_scale, TWEEN_TIME)
