class_name StoryScene
extends Control
## Visual-novel style page player: a picture behind, the text typing out in a
## box at the bottom. A click (or Space/Enter) first finishes the typing, the
## next one turns the page. After the last page it loads `story.next_scene`.

const CHARACTERS_PER_SECOND := 40.0

@export var story: StoryData

var _page_index: int = -1
var _typing_tween: Tween

@onready var _background: TextureRect = $Background
@onready var _text: Label = $TextBox/Margin/Text
@onready var _hint: Label = $TextBox/Hint


func _ready() -> void:
	_next_page()


func _unhandled_input(event: InputEvent) -> void:
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if clicked or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if _typing_tween.is_running():
			_finish_typing()
		else:
			_next_page()


func _next_page() -> void:
	_page_index += 1
	if _page_index >= story.pages.size():
		get_tree().change_scene_to_file(story.next_scene)
		return
	var page := story.pages[_page_index]
	_background.texture = page.background
	_text.text = page.text
	_text.visible_characters = 0
	_hint.hide()
	_typing_tween = create_tween()
	_typing_tween.tween_property(_text, "visible_ratio", 1.0, maxf(page.text.length() / CHARACTERS_PER_SECOND, 0.1)).from(0.0)
	_typing_tween.finished.connect(_finish_typing)


func _finish_typing() -> void:
	_typing_tween.kill()
	_text.visible_ratio = 1.0
	_hint.show()
