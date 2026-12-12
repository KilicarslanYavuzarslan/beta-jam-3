extends Control
## Start'a basınca açılan kısa geçiş: kartopu uzaktan ekrana doğru hızla büyür,
## dönerek gelir (büyük kartopu atış sesi) ve ekrana çarpar (beyaz flaş + sarsıntı + ses), sonra kararıp
## psikolog sahnesine (Intro) geçer. Tıklama / Space / Enter ile hemen geçilir.
## Tamamen Tween ile çalışır; _process kullanmaz.

## Splash bitince açılacak sahne.
@export_file("*.tscn") var next_scene_path: String = "res://scenes/intro/Intro.tscn"

@export_group("Kartopu")
## Uçuşun başındaki boyut (1.0 = sahnedeki boyut).
@export var start_scale: float = 0.05
## Çarpma anındaki boyut; ekranı taşacak kadar büyük.
@export var end_scale: float = 2.2
@export var fly_seconds: float = 0.55
## Uçarken toplam dönüş (derece).
@export var spin_degrees: float = 270.0

@export_group("Çarpma")
@export var flash_seconds: float = 0.1
@export var shake_strength: float = 30.0
@export var shake_steps: int = 6
## Çarpmadan sonra beyaz ekranda bekleme.
@export var hold_seconds: float = 0.3
## Sonraki sahneye geçmeden önce siyaha kararma.
@export var fade_seconds: float = 0.35

var _leaving: bool = false
var _sequence: Tween

@onready var _ball: TextureRect = %Ball
@onready var _flash: ColorRect = %Flash
@onready var _fade: ColorRect = %Fade
@onready var _impact_sound: AudioStreamPlayer = %ImpactSound


func _ready() -> void:
	_ball.scale = Vector2.ONE * start_scale
	_ball.rotation_degrees = -spin_degrees
	_flash.modulate.a = 0.0
	_fade.modulate.a = 0.0

	AudioManager.play_big_throw()
	_sequence = create_tween()
	# Hızlanarak yaklaşır (uzaktan kameraya doğru).
	_sequence.tween_property(_ball, "scale", Vector2.ONE * end_scale, fly_seconds) \
			.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	_sequence.parallel().tween_property(_ball, "rotation_degrees", 0.0, fly_seconds) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_sequence.tween_callback(_impact_sound.play)
	_sequence.tween_property(_flash, "modulate:a", 1.0, flash_seconds)
	_add_shake(_sequence)
	_sequence.tween_interval(hold_seconds)
	_sequence.tween_callback(_leave)


func _unhandled_input(event: InputEvent) -> void:
	if _is_skip_event(event):
		get_viewport().set_input_as_handled()
		_leave()


## Çarpmada kartopu birkaç kez sarsılır, sarsıntı giderek azalır.
func _add_shake(tween: Tween) -> void:
	var rest := _ball.position
	var step_time := flash_seconds * 2.0 / maxf(shake_steps, 1)
	for i in shake_steps:
		var strength := shake_strength * (1.0 - float(i) / shake_steps)
		var offset := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength
		tween.parallel().tween_property(_ball, "position", rest + offset, step_time).set_delay(i * step_time)
	tween.parallel().tween_property(_ball, "position", rest, step_time).set_delay(shake_steps * step_time)


func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	if _sequence != null:
		_sequence.kill()
	var fade := create_tween()
	fade.tween_property(_fade, "modulate:a", 1.0, fade_seconds)
	fade.tween_callback(_go_next)


func _go_next() -> void:
	var error: Error = get_tree().change_scene_to_file(next_scene_path)
	if error != OK:
		push_error("SnowballSplash: sahneye geçilemedi: %s (hata %d)" % [next_scene_path, error])


static func _is_skip_event(event: InputEvent) -> bool:
	var key := event as InputEventKey
	if key != null:
		return key.pressed and not key.echo and key.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]
	var mouse := event as InputEventMouseButton
	if mouse != null:
		return mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT
	return false
