class_name CardChoiceScreen
extends Control
## Appears a moment after the last police fighter is down. The game pauses, the cards
## deal in from below into a fan, the player picks one, the chosen card flies
## to the middle while the others drop away, then its buff is announced
## through Events and the game continues. Runs while paused (process mode).

const CARD_SIZE := Vector2(336.0, 432.0)
const SPACING := 400.0
const FAN_TILT := 0.07
const FAN_DROP := 30.0
const DEAL_DURATION := 0.5
const DEAL_STAGGER := 0.12
const OFFSCREEN_DROP := 700.0

@export var cards: Array[CardData] = []
@export var card_view_scene: PackedScene
## Explanation texts, one set per language. The set matching the language
## chosen in the settings (LanguageManager) is used; the first set is the
## fallback.
@export var text_sets: Array[CardTextSet] = []

var _views: Array[CardView] = []
## Cards already taken: later offers only show the others.
var _picked: Array[CardData] = []
var _offer: Array[CardData] = []

@onready var _dim: ColorRect = $Dim
@onready var _title: Label = $Title
@onready var _card_row: Control = $Cards
@onready var _open_delay: Timer = $OpenDelay
@onready var _close_delay: Timer = $CloseDelay


func _ready() -> void:
	Events.police_cleared.connect(_on_events_police_cleared)


func _on_events_police_cleared(_group: Node) -> void:
	_offer = cards.filter(func(card: CardData) -> bool: return not _picked.has(card))
	if _offer.is_empty():
		return
	# Let the last hit play out (camera shake, effects) before the game pauses.
	_open_delay.start()


func _on_open_delay_timeout() -> void:
	get_tree().paused = true
	modulate.a = 1.0
	show()
	_dim.modulate.a = 0.0
	_title.modulate.a = 0.0
	var reveal := create_tween().set_parallel(true)
	reveal.tween_property(_dim, "modulate:a", 1.0, 0.3)
	reveal.tween_property(_title, "modulate:a", 1.0, 0.5)
	_deal_cards()


## Cards start below the screen and fly into a gentle fan, one after another.
func _deal_cards() -> void:
	var centre := _card_row.size * 0.5
	for i in _offer.size():
		var view: CardView = card_view_scene.instantiate()
		_card_row.add_child(view)
		view.setup(_offer[i], _current_texts().text_for(_offer[i].buff))
		var offset := i - (_offer.size() - 1) * 0.5
		view.rest_position = centre + Vector2(offset * SPACING, absf(offset) * FAN_DROP) - CARD_SIZE * 0.5
		view.rest_rotation = offset * FAN_TILT
		view.position = view.rest_position + Vector2(0.0, OFFSCREEN_DROP)
		view.rotation = 0.0
		view.chosen.connect(_on_card_chosen)
		_views.append(view)
		var tween := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(view, "position", view.rest_position, DEAL_DURATION).set_delay(i * DEAL_STAGGER)
		tween.tween_property(view, "rotation", view.rest_rotation, DEAL_DURATION).set_delay(i * DEAL_STAGGER)


func _current_texts() -> CardTextSet:
	for text_set in text_sets:
		if text_set.locale == LanguageManager.language:
			return text_set
	return text_sets[0]


func _on_card_chosen(card: CardData) -> void:
	_picked.append(card)
	var middle := _card_row.size * 0.5 - CARD_SIZE * 0.5
	var tween := create_tween().set_parallel(true)
	for view in _views:
		view.lock()
		if view.card == card:
			view.z_index = 20
			tween.tween_property(view, "position", middle, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(view, "rotation", 0.0, 0.4)
			tween.tween_property(view, "scale", Vector2.ONE * 1.3, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else:
			tween.tween_property(view, "position:y", view.position.y + OFFSCREEN_DROP, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			tween.tween_property(view, "modulate:a", 0.0, 0.4)
	tween.tween_property(_title, "modulate:a", 0.0, 0.3)
	# Let the chosen card be admired for a moment before the game continues.
	_close_delay.start()
	Events.card_picked.emit(card)


func _on_close_delay_timeout() -> void:
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.3)
	fade.tween_callback(_close)


func _close() -> void:
	hide()
	for view in _views:
		view.queue_free()
	_views.clear()
	get_tree().paused = false
