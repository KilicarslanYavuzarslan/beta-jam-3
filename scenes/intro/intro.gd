extends Control
## Oyunun başlangıç ara sahnesi (Intro Cutscene).
## Akış: siyahtan açılış -> VN diyalog(lar)ı -> siyaha kararma -> "Oyun Başlıyor" -> ana oyun.
## Start menüsünden geçiş:
##     get_tree().change_scene_to_file("res://scenes/intro/Intro.tscn")
## Metinler: res://scenes/intro/intro_dialogue.json (her metin "tr" ve "en" olarak; LanguageManager seçer)
## Diyalog kutusu, bitiş sahnesindeki bileşenin (res://scenes/ending/DialogueBox.tscn) bir örneğidir;
## o dosya değiştirilmeden yalnızca kullanılır.

## Ekran tamamen karardığında, ana oyuna geçmeden hemen önce yayınlanır.
signal intro_finished

enum State { FADING_IN, DIALOGUE, FADING_OUT, DONE }

## Diyalogların bulunduğu JSON dosyası.
@export_file("*.json") var dialogue_file: String = "res://scenes/intro/intro_dialogue.json"
## Ara sahne bitince açılacak ana oyun sahnesi. Boşsa sadece konsola yazılır.
## Şu an Start menüsünün açtığı oyun sahnesi: "res://scenes/the_level.tscn"
@export_file("*.tscn") var next_scene_path: String = ""

@export_group("Süreler (saniye)")
## Sahne açılırken siyahtan aydınlanma ve diyalog kutusunun belirme süresi.
@export var fade_in_seconds: float = 0.8
## Diyalog kutusunun kaybolma süresi.
@export var dialogue_box_fade_seconds: float = 0.3
## Oyuna geçmeden önceki siyaha kararma süresi.
@export var fade_out_seconds: float = 1.2

@onready var _dialogue_box: EndingDialogueBox = %DialogueBox
@onready var _fade: ColorRect = %Fade

var _state: State = State.FADING_IN
var _lines: Array[Dictionary] = []
var _line_index: int = -1
var _active_tween: Tween


func _ready() -> void:
	_lines = _parse_lines(_load_dialogue_data(dialogue_file))

	_dialogue_box.clear()
	_dialogue_box.visible = true
	_dialogue_box.modulate.a = 0.0
	_fade.visible = true
	_fade.modulate.a = 1.0
	LanguageManager.language_changed.connect(_on_language_changed)

	_state = State.FADING_IN
	_active_tween = create_tween().set_parallel()
	_active_tween.tween_property(_fade, "modulate:a", 0.0, fade_in_seconds)
	_active_tween.tween_property(_dialogue_box, "modulate:a", 1.0, fade_in_seconds)
	_active_tween.chain().tween_callback(_begin_dialogue)


func _unhandled_input(event: InputEvent) -> void:
	if not _is_advance_event(event):
		return
	get_viewport().set_input_as_handled()
	if _state != State.DIALOGUE:
		return
	if _dialogue_box.is_typing():
		_dialogue_box.complete_line()
	else:
		_show_next_line()


# --- Akış -------------------------------------------------------------------

func _begin_dialogue() -> void:
	_fade.visible = false
	_state = State.DIALOGUE
	_show_next_line()


func _show_next_line() -> void:
	_line_index += 1
	if _line_index >= _lines.size():
		_start_transition()
		return
	_show_current_line()


## Şu anki satırı aktif dilde gösterir (harf harf yazılarak).
func _show_current_line() -> void:
	var line: Dictionary = _lines[_line_index]
	_dialogue_box.show_line(LanguageManager.pick(line["speaker"]), LanguageManager.pick(line["text"]))


## Dil değişirse ekrandaki satır yeni dilde, tamamlanmış olarak yeniden gösterilir.
func _on_language_changed(_language: String) -> void:
	if _state == State.DIALOGUE and _line_index >= 0 and _line_index < _lines.size():
		_show_current_line()
		_dialogue_box.complete_line()


func _start_transition() -> void:
	_state = State.FADING_OUT
	if _active_tween != null:
		_active_tween.kill()
	_fade.visible = true
	_active_tween = create_tween()
	_active_tween.tween_property(_dialogue_box, "modulate:a", 0.0, dialogue_box_fade_seconds)
	_active_tween.tween_property(_fade, "modulate:a", 1.0, fade_out_seconds)
	_active_tween.tween_callback(_on_intro_finished)


func _on_intro_finished() -> void:
	_state = State.DONE
	print("Oyun Başlıyor")
	intro_finished.emit()
	_go_to_game()


## Yer tutucu: ana oyun sahnesine geçiş. next_scene_path'i Inspector'dan ver ya da
## buraya tek satır yaz: get_tree().change_scene_to_file("res://scenes/the_level.tscn")
func _go_to_game() -> void:
	if next_scene_path.is_empty():
		return  # Şimdilik ekran siyah kalır.
	var error: Error = get_tree().change_scene_to_file(next_scene_path)
	if error != OK:
		push_error("Intro: sahneye geçilemedi: %s (hata %d)" % [next_scene_path, error])


# --- Veri -------------------------------------------------------------------

static func _load_dialogue_data(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Intro: diyalog dosyası bulunamadı: %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		push_error("Intro: JSON okunamadı veya kökü { } değil: %s" % path)
		return {}
	return parsed


static func _parse_lines(data: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var raw_lines: Variant = data.get("lines", [])
	if not raw_lines is Array:
		return result
	for entry: Variant in raw_lines:
		if not entry is Dictionary:
			continue
		# Değerler düz metin ya da {"tr": "...", "en": "..."} olabilir; dil gösterirken seçilir.
		result.append({
			"speaker": entry.get("speaker", ""),
			"text": entry.get("text", ""),
		})
	return result


static func _is_advance_event(event: InputEvent) -> bool:
	var key: InputEventKey = event as InputEventKey
	if key != null:
		return key.pressed and not key.echo and key.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]
	var mouse: InputEventMouseButton = event as InputEventMouseButton
	if mouse != null:
		return mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT
	return false
