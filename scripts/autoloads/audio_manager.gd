extends Node
## Oyunun müzik, ortam sesi ve ses efektleri (Autoload adı: AudioManager).
## Sesler res://assets/audio/ altında; bus'lar res://default_bus_layout.tres: Master, Music, SFX.
##
## Kanallar:
## - Müzik: iki oynatıcı arasında yumuşak geçiş (crossfade); aynı parça zaten çalıyorsa baştan başlamaz.
## - Ortam: psikiyatri odası uğultusu, kalp atışı (döngü, yumuşak giriş/çıkış).
## - Efektler: aynı anda birden çok ses için oynatıcı havuzu.
## - Özel: büyük kartopu hazırlama, siren, şok çınlaması (ayrı ayrı durdurulabilsin diye).
##
## Kendiliğinden yaptıkları (oyun sahnesine dokunmadan):
## - Sahne değişince müzik/ortam sesi `SCENE_AUDIO` tablosuna göre değişir.
## - Events.snow_fever_changed(true) -> combo sesi.
## - Oyuncunun Thrower'ı şarj etmeye başlayınca/bırakınca -> büyük kartopu hazırlama sesi.
## - Oyuncu kız kardeşe yaklaşınca -> ninni (horror lullaby) + kalp atışı.
## - Events.sister_killed -> şok çınlaması + yükselen polis sireni.
##
## Elle çağırmak için tek satırlık fonksiyonlar (örnek): AudioManager.play_small_throw()

const MUSIC_BUS := &"Music"
const SFX_BUS := &"SFX"
const SILENT_DB := -40.0
const SFX_POOL_SIZE := 8

## Ses adı -> dosya. Yeni bir ses eklemek için buraya bir satır yeter.
const SOUNDS: Dictionary = {
	"ui_click": preload("res://assets/audio/ui_click.mp3"),
	"music_gameplay": preload("res://assets/audio/music_gameplay.mp3"),
	"music_horror_lullaby": preload("res://assets/audio/music_horror_lullaby.ogg"),
	"amb_psychiatry_room": preload("res://assets/audio/amb_psychiatry_room.mp3"),
	"amb_heartbeat": preload("res://assets/audio/amb_heartbeat.mp3"),
	"big_snowball_charge": preload("res://assets/audio/sfx_big_snowball_charge.ogg"),
	"small_throw": preload("res://assets/audio/sfx_small_throw.wav"),
	"big_throw": preload("res://assets/audio/sfx_big_throw.wav"),
	"ice_slide": preload("res://assets/audio/sfx_ice_slide.wav"),
	"combo_active": preload("res://assets/audio/sfx_combo_active.wav"),
	"reload": preload("res://assets/audio/sfx_reload.wav"),
	"empty_ammo": preload("res://assets/audio/sfx_empty_ammo.wav"),
	"gunshot": preload("res://assets/audio/sfx_gunshot.mp3"),
	"police_siren": preload("res://assets/audio/sfx_police_siren.mp3"),
	"shock_ringing": preload("res://assets/audio/sfx_shock_ringing.mp3"),
	"reality_return": preload("res://assets/audio/sfx_reality_return.mp3"),
}

## Her sesin kendi seviyesi (dB). Listede olmayan 0 dB çalar.
const VOLUME_DB: Dictionary = {
	"music_gameplay": -8.0,
	"music_horror_lullaby": -3.0,
	"amb_psychiatry_room": -12.0,
	"amb_heartbeat": -4.0,
	"ui_click": -4.0,
	"police_siren": -4.0,
	"shock_ringing": -6.0,
}

## Sahne -> müzik ve ortam sesi. "" = sustur. Tabloda olmayan sahne sesi değiştirmez
## (ör. kartopu splash'i: menü müziği kararmaya kadar sürer).
const SCENE_AUDIO: Dictionary = {
	"res://scenes/ui/MainMenu.tscn": {"music": "music_gameplay", "ambience": ""},
	"res://scenes/ui/HowToPlay.tscn": {"music": "music_gameplay", "ambience": ""},
	"res://scenes/the_level.tscn": {"music": "music_gameplay", "ambience": ""},
	"res://scenes/intro/Intro.tscn": {"music": "", "ambience": "amb_psychiatry_room"},
	"res://scenes/ending/Ending.tscn": {"music": "", "ambience": "amb_psychiatry_room"},
}

## Oyuncu kız kardeşe bu kadar yatay mesafede yaklaşınca ninni ve kalp atışı başlar.
@export var sister_trigger_distance: float = 320.0

var _music_players: Array[AudioStreamPlayer] = []
var _music_index: int = 0
var _music_key: String = ""
var _ambience: AudioStreamPlayer
var _ambience_key: String = ""
var _charge: AudioStreamPlayer
var _ice: AudioStreamPlayer
var _siren: AudioStreamPlayer
var _ringing: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0
var _tweens: Dictionary = {}

var _scene: Node
var _sister_watch: Timer
var _sister_scene_started: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # Duraklatma menüsünde de geçişler sürsün.
	for key: String in ["music_gameplay", "music_horror_lullaby", "amb_psychiatry_room", "amb_heartbeat"]:
		_make_looping(SOUNDS[key])
	_music_players = [_make_player(MUSIC_BUS), _make_player(MUSIC_BUS)]
	_ambience = _make_player(MUSIC_BUS)
	_charge = _make_player(SFX_BUS)
	_ice = _make_player(SFX_BUS)
	_siren = _make_player(SFX_BUS)
	_ringing = _make_player(SFX_BUS)
	for i in SFX_POOL_SIZE:
		_sfx_pool.append(_make_player(SFX_BUS))

	_sister_watch = Timer.new()
	_sister_watch.wait_time = 0.25
	_sister_watch.timeout.connect(_check_sister_distance)
	add_child(_sister_watch)

	Events.snow_fever_changed.connect(_on_events_snow_fever_changed)
	Events.sister_killed.connect(play_sister_shot_sequence)
	get_tree().node_added.connect(_on_node_added)
	# İlk sahne bu scriptten önce ağaca girer.
	_check_scene_changed.call_deferred()


# --- Genel API -----------------------------------------------------------------

## Bir efekti bir kez çalar (aynı anda birden çok efekt çalabilir).
func play_sfx(key: String, volume_offset_db: float = 0.0, pitch: float = 1.0) -> void:
	if not SOUNDS.has(key):
		push_warning("AudioManager: bilinmeyen ses: %s" % key)
		return
	var player := _sfx_pool[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_pool.size()
	player.stream = SOUNDS[key]
	player.volume_db = _volume(key) + volume_offset_db
	player.pitch_scale = pitch
	player.play()


## Müziği değiştirir (yumuşak geçiş). "" müziği susturur.
func play_music(key: String, fade_seconds: float = 1.5) -> void:
	if key == _music_key:
		return
	_music_key = key
	var old_player := _music_players[_music_index]
	_fade_out(old_player, fade_seconds)
	if key.is_empty():
		return
	_music_index = 1 - _music_index
	_fade_in(_music_players[_music_index], key, fade_seconds)


func stop_music(fade_seconds: float = 1.5) -> void:
	play_music("", fade_seconds)


## Ortam sesini değiştirir (döngü). "" susturur.
func play_ambience(key: String, fade_seconds: float = 1.5) -> void:
	if key == _ambience_key:
		return
	_ambience_key = key
	if key.is_empty():
		_fade_out(_ambience, fade_seconds)
		return
	_fade_in(_ambience, key, fade_seconds)


func stop_ambience(fade_seconds: float = 1.5) -> void:
	play_ambience("", fade_seconds)


## Bus seviyesi (0..1), ileride ayarlara ses kaydırıcısı eklenirse: "Master", "Music", "SFX".
func set_bus_volume(bus: StringName, linear: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index >= 0:
		AudioServer.set_bus_volume_db(index, linear_to_db(clampf(linear, 0.0, 1.0)))


# --- Tek satırlık oyun fonksiyonları --------------------------------------------

func play_ui_click() -> void:
	play_sfx("ui_click")


func play_small_throw() -> void:
	play_sfx("small_throw", 0.0, randf_range(0.95, 1.05))


func play_big_throw() -> void:
	play_sfx("big_throw")


## Büyük kartopu hazırlanırken (basılı tutma) başlar, bırakınca stop_big_snowball_charge().
func start_big_snowball_charge() -> void:
	_start_on(_charge, "big_snowball_charge")


func stop_big_snowball_charge() -> void:
	_fade_out(_charge, 0.12)


## Buzda kayma başlayınca; kayma bitince stop_ice_slide().
func start_ice_slide() -> void:
	_start_on(_ice, "ice_slide")


func stop_ice_slide() -> void:
	_fade_out(_ice, 0.15)


func play_combo_active() -> void:
	play_sfx("combo_active")


func play_reload() -> void:
	play_sfx("reload")


func play_empty_ammo() -> void:
	play_sfx("empty_ammo")


func play_gunshot() -> void:
	play_sfx("gunshot")


## Kız kardeş sahnesi: müzik ninniye geçer, altında kalp atışı. Bir kez çalışır.
func play_sister_scene() -> void:
	if _sister_scene_started:
		return
	_sister_scene_started = true
	_sister_watch.stop()
	play_music("music_horror_lullaby", 2.5)
	play_ambience("amb_heartbeat", 2.0)


## Kız kardeş vurulunca: her şey susar, şok çınlaması başlar, altından polis sireni yükselir.
func play_sister_shot_sequence() -> void:
	_sister_watch.stop()
	stop_big_snowball_charge()
	stop_ice_slide()
	stop_music(0.4)
	stop_ambience(0.4)
	_start_on(_ringing, "shock_ringing")
	_start_on(_siren, "police_siren", SILENT_DB)
	_tween_volume(_siren, _volume("police_siren"), 4.0, 0.6)


## Final (psikiyatri) sahnesinde son cümleden sonra ekran kararırken.
func play_reality_return(fade_seconds: float = 2.0) -> void:
	play_sfx("reality_return")
	stop_ambience(fade_seconds)


# --- Sahne takibi ----------------------------------------------------------------

func _on_node_added(node: Node) -> void:
	if node.get_parent() == get_tree().root:
		_check_scene_changed.call_deferred()


func _check_scene_changed() -> void:
	var scene := get_tree().current_scene
	if scene == null or scene == _scene:
		return
	_scene = scene
	_on_scene_changed(scene)


func _on_scene_changed(scene: Node) -> void:
	_sister_watch.stop()
	_sister_scene_started = false
	stop_big_snowball_charge()
	stop_ice_slide()
	# Siren ve çınlama finale kadar sürer, orada yavaşça kaybolur.
	_fade_out(_siren, 2.5)
	_fade_out(_ringing, 2.5)

	var rule: Variant = SCENE_AUDIO.get(scene.scene_file_path)
	if rule is Dictionary:
		play_music(rule["music"])
		play_ambience(rule["ambience"])

	if scene.scene_file_path == "res://scenes/the_level.tscn":
		_hook_level(scene)


## Oyun sahnesinde: şarj sesi için oyuncunun Thrower'ına bağlanır, kız kardeş mesafesini izler.
func _hook_level(scene: Node) -> void:
	var player := get_tree().get_first_node_in_group(&"player")
	if player != null:
		var thrower := player.get_node_or_null("Thrower")
		if thrower != null and thrower.has_signal("charging_changed"):
			thrower.connect("charging_changed", _on_thrower_charging_changed)
	if scene.find_child("Sister", true, false) != null:
		_sister_watch.start()


func _check_sister_distance() -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	var sister: Node2D = null
	if _scene != null:
		sister = _scene.find_child("Sister", true, false) as Node2D
	if player == null or sister == null:
		_sister_watch.stop()
		return
	if absf(player.global_position.x - sister.global_position.x) <= sister_trigger_distance:
		play_sister_scene()


func _on_thrower_charging_changed(is_charging: bool) -> void:
	if is_charging:
		start_big_snowball_charge()
	else:
		stop_big_snowball_charge()


func _on_events_snow_fever_changed(active: bool) -> void:
	if active:
		play_combo_active()


# --- Yardımcılar ------------------------------------------------------------------

func _make_player(bus: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


## MP3 ve OGG dosyalarında döngü kaynağın kendi ayarıdır.
func _make_looping(stream: AudioStream) -> void:
	if "loop" in stream:
		stream.set("loop", true)


func _volume(key: String) -> float:
	return VOLUME_DB.get(key, 0.0)


func _start_on(player: AudioStreamPlayer, key: String, start_db: float = INF) -> void:
	_kill_tween(player)
	player.stream = SOUNDS[key]
	player.volume_db = _volume(key) if start_db == INF else start_db
	player.play()


func _fade_in(player: AudioStreamPlayer, key: String, seconds: float) -> void:
	_start_on(player, key, SILENT_DB)
	_tween_volume(player, _volume(key), seconds)


func _fade_out(player: AudioStreamPlayer, seconds: float) -> void:
	if not player.playing:
		return
	var tween := _tween_volume(player, SILENT_DB, seconds)
	tween.tween_callback(player.stop)


func _tween_volume(player: AudioStreamPlayer, target_db: float, seconds: float, delay: float = 0.0) -> Tween:
	_kill_tween(player)
	var tween := create_tween()
	tween.tween_property(player, "volume_db", target_db, maxf(seconds, 0.01)).set_delay(delay)
	_tweens[player] = tween
	return tween


func _kill_tween(player: AudioStreamPlayer) -> void:
	var tween: Tween = _tweens.get(player)
	if tween != null and tween.is_valid():
		tween.kill()
	_tweens.erase(player)
