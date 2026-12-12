extends Control
## Oyunun kapanış sahnesi (Ending / Outro).
## Akış: siyahtan açılış -> giriş yazısı -> VN diyalogları -> siyaha kararma -> "Oyun Bitti".
## Ana oyundan geçiş:
##     get_tree().change_scene_to_file("res://scenes/ending/Ending.tscn")
## Metinler: res://scenes/ending/ending_dialogue.json (her metin "tr" ve "en" olarak; LanguageManager seçer)
## Arka plan: "Background" (TextureRect, Keep Aspect Covered, Nearest filtre) ekranı tam kaplar.
## Giriş yazısı: JSON'da "intro" başlığı ve alt yazısı boşsa giriş ekranı atlanır.

## Diyaloglar bitip ekran tamamen karardığında yayınlanır.
signal ending_finished

enum State { FADING_IN, INTRO, TRANSITION, DIALOGUE, FADING_OUT, DONE }

## Giriş yazısı ve diyalogların bulunduğu JSON dosyası.
@export_file("*.json") var dialogue_file: String = "res://scenes/ending/ending_dialogue.json"
## Sahne bitince geçilecek sahne. Boş bırakılırsa ekran siyah kalır.
## Örnek: "res://scenes/ui/MainMenu.tscn"
@export_file("*.tscn") var next_scene_path: String = ""

@export_group("Süreler (saniye)")
## Sahne açılırken siyahtan aydınlanma süresi.
@export var fade_in_seconds: float = 1.0
## Giriş yazısının belirme / kaybolma süresi.
@export var intro_fade_seconds: float = 0.8
## Giriş yazısının ekranda kalma süresi (tuşla atlanabilir).
@export var intro_hold_seconds: float = 3.0
## Diyalog kutusunun belirme / kaybolma süresi.
@export var dialogue_box_fade_seconds: float = 0.4
## Sondaki siyaha kararma süresi.
@export var fade_out_seconds: float = 2.0

@onready var _intro_overlay: CenterContainer = %IntroOverlay
@onready var _intro_title: Label = %IntroTitle
@onready var _intro_subtitle: Label = %IntroSubtitle
@onready var _intro_timer: Timer = %IntroTimer
@onready var _dialogue_box: EndingDialogueBox = %DialogueBox
@onready var _fade: ColorRect = %Fade

var _state: State = State.FADING_IN
var _lines: Array[Dictionary] = []
var _line_index: int = -1
var _active_tween: Tween


func _ready() -> void:
	var data: Dictionary = _load_dialogue_data(dialogue_file)
	_lines = _parse_lines(data)
	_setup_intro(data)

	_intro_overlay.modulate.a = 0.0
	_dialogue_box.visible = false
	_dialogue_box.modulate.a = 0.0
	_fade.visible = true
	_fade.modulate.a = 1.0
	_intro_timer.one_shot = true
	_intro_timer.timeout.connect(_end_intro)
	LanguageManager.language_changed.connect(_on_language_changed)

	_state = State.FADING_IN
	_active_tween = create_tween()
	_active_tween.tween_property(_fade, "modulate:a", 0.0, fade_in_seconds)
	_active_tween.tween_callback(_start_intro)


func _unhandled_input(event: InputEvent) -> void:
	if not _is_advance_event(event):
		return
	get_viewport().set_input_as_handled()
	_advance()


# --- Akış -------------------------------------------------------------------

func _advance() -> void:
	match _state:
		State.INTRO:
			_end_intro()
		State.DIALOGUE:
			if _dialogue_box.is_typing():
				_dialogue_box.complete_line()
			else:
				_show_next_line()
		_:
			pass  # Geçişler sırasında girdi yok sayılır.


func _start_intro() -> void:
	_fade.visible = false
	if _intro_title.text.is_empty() and _intro_subtitle.text.is_empty():
		_start_dialogue()
		return
	_state = State.INTRO
	_intro_overlay.visible = true
	_active_tween = create_tween()
	_active_tween.tween_property(_intro_overlay, "modulate:a", 1.0, intro_fade_seconds)
	_active_tween.tween_callback(_intro_timer.start.bind(intro_hold_seconds))


func _end_intro() -> void:
	if _state != State.INTRO:
		return
	_state = State.TRANSITION
	_intro_timer.stop()
	_kill_active_tween()
	_active_tween = create_tween()
	_active_tween.tween_property(_intro_overlay, "modulate:a", 0.0, intro_fade_seconds)
	_active_tween.tween_callback(_intro_overlay.hide)
	_active_tween.tween_callback(_start_dialogue)


func _start_dialogue() -> void:
	if _lines.is_empty():
		push_warning("Ending: diyalog listesi boş, doğrudan kapanışa geçiliyor.")
		_start_ending()
		return
	_state = State.TRANSITION
	_dialogue_box.clear()
	_dialogue_box.visible = true
	_active_tween = create_tween()
	_active_tween.tween_property(_dialogue_box, "modulate:a", 1.0, dialogue_box_fade_seconds)
	_active_tween.tween_callback(_begin_dialogue)


func _begin_dialogue() -> void:
	_state = State.DIALOGUE
	_show_next_line()


func _show_next_line() -> void:
	_line_index += 1
	if _line_index >= _lines.size():
		_start_ending()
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


func _start_ending() -> void:
	_state = State.FADING_OUT
	_kill_active_tween()
	# Son cümleden sonra ekran kararırken "gerçekliğe dönüş" sesi; oda uğultusu kararmayla söner.
	AudioManager.play_reality_return(fade_out_seconds)
	_fade.visible = true
	_active_tween = create_tween()
	if _dialogue_box.visible:
		_active_tween.tween_property(_dialogue_box, "modulate:a", 0.0, dialogue_box_fade_seconds)
	_active_tween.tween_property(_fade, "modulate:a", 1.0, fade_out_seconds)
	_active_tween.tween_callback(_on_ending_finished)


func _on_ending_finished() -> void:
	_state = State.DONE
	print("Oyun Bitti")
	ending_finished.emit()
	_go_to_next_scene()


## Yer tutucu: ana menüye dönüş / yeniden başlatma burada yapılır.
func _go_to_next_scene() -> void:
	if next_scene_path.is_empty():
		return  # Şimdilik ekran siyah kalır.
	var error: Error = get_tree().change_scene_to_file(next_scene_path)
	if error != OK:
		push_error("Ending: sahneye geçilemedi: %s (hata %d)" % [next_scene_path, error])


# --- Veri -------------------------------------------------------------------

func _setup_intro(data: Dictionary) -> void:
	var intro: Variant = data.get("intro", {})
	if not intro is Dictionary:
		intro = {}
	_intro_title.text = LanguageManager.pick(intro.get("title", ""))
	_intro_subtitle.text = LanguageManager.pick(intro.get("subtitle", ""))
	_intro_subtitle.visible = not _intro_subtitle.text.is_empty()


static func _load_dialogue_data(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Ending: diyalog dosyası bulunamadı: %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		push_error("Ending: JSON okunamadı veya kökü { } değil: %s" % path)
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


# --- Yardımcılar ------------------------------------------------------------

static func _is_advance_event(event: InputEvent) -> bool:
	var key: InputEventKey = event as InputEventKey
	if key != null:
		return key.pressed and not key.echo and key.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]
	var mouse: InputEventMouseButton = event as InputEventMouseButton
	if mouse != null:
		return mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT
	return false


func _kill_active_tween() -> void:
	if _active_tween != null:
		_active_tween.kill()
		_active_tween = null
