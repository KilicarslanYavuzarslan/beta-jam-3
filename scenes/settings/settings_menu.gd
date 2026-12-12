extends Control
## Ayarlar: sağ üstte dişli düğmesi ve açılan panel. Panelde dil seçimi var
## (türkçe.png / english.png; aktif dil belirgin, diğeri soluk). Dil seçildiği anda
## ekrandaki metinler ve görseller LanguageManager üzerinden yenilenir.
##
## Ana menüde de oyunda da aynı sahne kullanılır. Oyunda (`in_game` açık):
## - panel açıkken oyun durur, kapanınca eski hâline döner (kart ekranı açıksa durmaya devam eder),
## - Esc paneli açar/kapatır,
## - "Ana menüye dön" ve "Oyundan çık" düğmeleri görünür.
## Bulunduğu sahnenin scriptine dokunmaz; sahneye tek bir düğüm olarak eklenir.

const ACTIVE_COLOR := Color(1, 1, 1, 1)
const INACTIVE_COLOR := Color(1, 1, 1, 0.4)
const INACTIVE_HOVER_COLOR := Color(1, 1, 1, 0.75)

## Oyun içi menü: oyunu durdurur ve çıkış düğmelerini gösterir.
@export var in_game: bool = false
## "Ana menüye dön" düğmesinin açtığı sahne.
@export_file("*.tscn") var main_menu_scene: String = "res://scenes/ui/MainMenu.tscn"

## Panel açılmadan önce oyun duruyor muydu (kart seçimi gibi).
var _was_paused: bool = false

@onready var _open_button: TextureButton = %OpenButton
@onready var _panel: Control = %Panel
@onready var _turkish_button: TextureButton = %TurkishButton
@onready var _english_button: TextureButton = %EnglishButton
@onready var _exit_to_menu_button: Button = %ExitToMenuButton
@onready var _exit_game_button: Button = %ExitGameButton
@onready var _back_button: Button = %BackButton

## Dil kodu -> o dili seçen düğme.
@onready var _language_buttons: Dictionary = {"tr": _turkish_button, "en": _english_button}


func _ready() -> void:
	_panel.hide()
	_exit_to_menu_button.visible = in_game
	_exit_game_button.visible = in_game
	_open_button.pressed.connect(_open)
	_back_button.pressed.connect(_close)
	_exit_to_menu_button.pressed.connect(_on_exit_to_menu_pressed)
	_exit_game_button.pressed.connect(_on_exit_game_pressed)
	for language: String in _language_buttons:
		var button: TextureButton = _language_buttons[language]
		button.pressed.connect(LanguageManager.set_language.bind(language))
		button.mouse_entered.connect(_on_language_button_hover.bind(button, true))
		button.mouse_exited.connect(_on_language_button_hover.bind(button, false))
	for button: BaseButton in [_open_button, _back_button, _exit_to_menu_button, _exit_game_button, _turkish_button, _english_button]:
		button.pressed.connect(AudioManager.play_ui_click)
	LanguageManager.language_changed.connect(_on_language_changed)
	if in_game:
		# Ölüm ekranı ve final geçişi sırasında ayarlar kapanır ve gizlenir.
		Events.player_died.connect(_hide_menu)
		Events.sister_killed.connect(_hide_menu)
	_keep_focus_inside_panel()
	_sync_language_buttons()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _panel.visible:
		get_viewport().set_input_as_handled()
		_close()
	elif in_game and _open_button.visible:
		get_viewport().set_input_as_handled()
		_open()


func _open() -> void:
	_sync_language_buttons()
	_panel.show()
	_open_button.hide()
	_back_button.grab_focus()
	if in_game:
		_was_paused = get_tree().paused
		get_tree().paused = true


func _close() -> void:
	_panel.hide()
	_open_button.show()
	if in_game:
		get_tree().paused = _was_paused


## Oyunun durma durumuna dokunmaz: ölüm ekranı oyunu kendisi durdurur.
func _hide_menu() -> void:
	_panel.hide()
	hide()


func _on_exit_to_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene)


func _on_exit_game_pressed() -> void:
	get_tree().quit()


func _on_language_changed(_language: String) -> void:
	_sync_language_buttons()


## Klavye/gamepad ile gezinirken odak panelin dışına (arkadaki düğmelere) kaçmasın.
## Dil düğmeleri yan yana, altındaki düğmeler alt alta ve döngüsel.
func _keep_focus_inside_panel() -> void:
	var column: Array[Control] = []
	for button: Button in [_exit_to_menu_button, _exit_game_button, _back_button]:
		if button.visible:
			column.append(button)
	var first: Control = column[0]
	var last: Control = column[column.size() - 1]
	_link_focus(_turkish_button, _english_button, _english_button, last, first)
	_link_focus(_english_button, _turkish_button, _turkish_button, last, first)
	for i in column.size():
		var above: Control = column[i - 1] if i > 0 else _turkish_button
		var below: Control = column[i + 1] if i < column.size() - 1 else _turkish_button
		_link_focus(column[i], column[i], column[i], above, below)
	var order: Array[Control] = [_turkish_button, _english_button]
	order.append_array(column)
	for i in order.size():
		order[i].focus_next = order[i].get_path_to(order[(i + 1) % order.size()])
		order[i].focus_previous = order[i].get_path_to(order[i - 1])


func _link_focus(button: Control, left: Control, right: Control, top: Control, bottom: Control) -> void:
	button.focus_neighbor_left = button.get_path_to(left)
	button.focus_neighbor_right = button.get_path_to(right)
	button.focus_neighbor_top = button.get_path_to(top)
	button.focus_neighbor_bottom = button.get_path_to(bottom)


## Aktif dilin düğmesi tam renkli, diğeri soluk.
func _sync_language_buttons() -> void:
	for language: String in _language_buttons:
		var button: TextureButton = _language_buttons[language]
		button.modulate = ACTIVE_COLOR if language == LanguageManager.language else INACTIVE_COLOR


## Soluk düğmenin üstüne gelince biraz belirginleşir; aktif düğme hep tam renkli kalır.
func _on_language_button_hover(button: TextureButton, hovered: bool) -> void:
	if button == _language_buttons.get(LanguageManager.language):
		return
	button.modulate = INACTIVE_HOVER_COLOR if hovered else INACTIVE_COLOR
