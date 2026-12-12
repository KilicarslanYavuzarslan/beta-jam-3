extends Control
## Ana menünün ayarlar bölümü: sağ üstte dişli (ayarlar) düğmesi ve açılan panelde
## dil seçimi. Dil düğmeleri görseldir (türkçe.png / english.png); aktif dil belirgin,
## diğeri soluk görünür. Dil seçildiği anda ekrandaki metinler ve görseller
## LanguageManager üzerinden yenilenir. Menünün kendi scriptine dokunmaz; ana menü
## sahnesine tek bir düğüm olarak eklenir.

const ACTIVE_COLOR := Color(1, 1, 1, 1)
const INACTIVE_COLOR := Color(1, 1, 1, 0.4)
const INACTIVE_HOVER_COLOR := Color(1, 1, 1, 0.75)

@onready var _open_button: TextureButton = %OpenButton
@onready var _panel: Control = %Panel
@onready var _turkish_button: TextureButton = %TurkishButton
@onready var _english_button: TextureButton = %EnglishButton
@onready var _back_button: Button = %BackButton

## Dil kodu -> o dili seçen düğme.
@onready var _language_buttons: Dictionary = {"tr": _turkish_button, "en": _english_button}


func _ready() -> void:
	_panel.hide()
	_open_button.pressed.connect(_open)
	_back_button.pressed.connect(_close)
	for language: String in _language_buttons:
		var button: TextureButton = _language_buttons[language]
		button.pressed.connect(LanguageManager.set_language.bind(language))
		button.mouse_entered.connect(_on_language_button_hover.bind(button, true))
		button.mouse_exited.connect(_on_language_button_hover.bind(button, false))
	LanguageManager.language_changed.connect(_on_language_changed)
	_keep_focus_inside_panel()
	_sync_language_buttons()


func _unhandled_input(event: InputEvent) -> void:
	if _panel.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _open() -> void:
	_sync_language_buttons()
	_panel.show()
	_open_button.hide()
	_back_button.grab_focus()


func _close() -> void:
	_panel.hide()
	_open_button.show()


func _on_language_changed(_language: String) -> void:
	_sync_language_buttons()


## Klavye/gamepad ile gezinirken odak panelin dışına (arkadaki menü düğmelerine) kaçmasın.
func _keep_focus_inside_panel() -> void:
	_link_focus(_turkish_button, _english_button, _english_button, _back_button, _back_button)
	_link_focus(_english_button, _turkish_button, _turkish_button, _back_button, _back_button)
	_link_focus(_back_button, _back_button, _back_button, _turkish_button, _turkish_button)
	_turkish_button.focus_next = _turkish_button.get_path_to(_english_button)
	_english_button.focus_next = _english_button.get_path_to(_back_button)
	_back_button.focus_next = _back_button.get_path_to(_turkish_button)
	_turkish_button.focus_previous = _turkish_button.get_path_to(_back_button)
	_english_button.focus_previous = _english_button.get_path_to(_turkish_button)
	_back_button.focus_previous = _back_button.get_path_to(_english_button)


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
