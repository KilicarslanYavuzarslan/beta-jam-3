class_name EndingDialogueBox
extends Control
## Visual Novel tarzı diyalog kutusu. Arka plan görselindeki boş kutunun üstüne oturur;
## konumu Ending.tscn'de görsele göre oran (anchor) olarak verilir.
## Konuşan adı boşsa (anlatıcı) ad kutusu gizlenir. Yazı harf harf (typewriter) gelir.
## Zamanlama Tween ile yapılır; _process kullanılmaz.

## Bir satırın yazımı bittiğinde (doğal olarak ya da atlanarak) yayınlanır.
signal line_completed

## Saniyede yazılan harf sayısı. 0 veya altı: metin anında görünür.
@export var characters_per_second: float = 40.0
## Devam işaretinin yanıp sönme yarım periyodu (saniye).
@export var indicator_blink_seconds: float = 0.45

@onready var _name_panel: PanelContainer = %NamePanel
@onready var _name_label: Label = %NameLabel
@onready var _text_label: Label = %TextLabel
@onready var _continue_indicator: Label = %ContinueIndicator

var _type_tween: Tween
var _blink_tween: Tween


func _ready() -> void:
	# Yazı akarken kelimeler satır atlamasın diye şekillendirmeden SONRA gizle.
	_text_label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	clear()


## Yeni bir satır gösterir ve typewriter efektini başlatır.
func show_line(speaker: String, text: String) -> void:
	_kill_type_tween()
	_set_indicator_visible(false)

	var clean_speaker: String = speaker.strip_edges()
	_name_panel.visible = not clean_speaker.is_empty()
	_name_label.text = clean_speaker

	_text_label.text = text
	_text_label.visible_ratio = 0.0

	var char_count: int = text.length()
	if char_count == 0 or characters_per_second <= 0.0:
		complete_line()
		return

	var duration: float = float(char_count) / characters_per_second
	_type_tween = create_tween()
	_type_tween.tween_property(_text_label, "visible_ratio", 1.0, duration)
	_type_tween.finished.connect(_on_typing_finished)


## Yazı akıyorsa anında tamamlar.
func complete_line() -> void:
	_kill_type_tween()
	_text_label.visible_ratio = 1.0
	_on_typing_finished()


func is_typing() -> bool:
	return _type_tween != null and _type_tween.is_running()


func clear() -> void:
	_kill_type_tween()
	_set_indicator_visible(false)
	_name_panel.visible = false
	_name_label.text = ""
	_text_label.text = ""


func _on_typing_finished() -> void:
	_type_tween = null
	_set_indicator_visible(true)
	line_completed.emit()


func _kill_type_tween() -> void:
	if _type_tween != null:
		_type_tween.kill()
		_type_tween = null


func _set_indicator_visible(value: bool) -> void:
	if _blink_tween != null:
		_blink_tween.kill()
		_blink_tween = null
	_continue_indicator.visible = value
	_continue_indicator.modulate.a = 1.0
	if not value:
		return
	_blink_tween = create_tween().set_loops()
	_blink_tween.tween_property(_continue_indicator, "modulate:a", 0.2, indicator_blink_seconds)
	_blink_tween.tween_property(_continue_indicator, "modulate:a", 1.0, indicator_blink_seconds)
