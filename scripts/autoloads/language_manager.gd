extends Node
## Oyunun dili: Türkçe ("tr") veya İngilizce ("en"). Autoload adı: LanguageManager.
##
## - Seçilen dil user://settings.cfg dosyasına kaydedilir ve oyun açılınca geri yüklenir.
##   İlk açılışta bilgisayarın dili Türkçeyse "tr", değilse "en" seçilir.
## - Metinler: res://localization/strings.json içindeki "strings" Godot'nun
##   TranslationServer'ına yüklenir. Bir Label/Button metni bir anahtarla birebir aynıysa
##   Godot onu kendisi çevirir ve dil değişince kendiliğinden yeniler. Mevcut sahnelerde
##   bu yüzden hiçbir değişiklik gerekmez.
## - Görseller: "textures" listesindeki orijinal (İngilizce) görsel bir TextureRect,
##   TextureButton veya Sprite2D'de göründüğünde, dil Türkçeyse "tr" karşılığıyla değişir.
##   Orijinaller UID ile verilir; görsel klasörü taşınsa da eşleşme bozulmaz.
## - Koddan: LanguageManager.text("ANAHTAR"), LanguageManager.pick({"tr": "..", "en": ".."}),
##   LanguageManager.set_language("en"), sinyal: language_changed(language).

signal language_changed(language: String)

const SUPPORTED_LANGUAGES: PackedStringArray = ["tr", "en"]
const FALLBACK_LANGUAGE := "en"
const SETTINGS_PATH := "user://settings.cfg"
const STRINGS_PATH := "res://localization/strings.json"
const TEXTURE_PROPERTIES: PackedStringArray = ["texture", "texture_normal"]
const META_ORIGINAL := "l10n_original_"
const META_APPLIED := "l10n_applied_"

var language: String = FALLBACK_LANGUAGE

## Orijinal görselin yolu -> { "tr": "res://...", ... }
var _texture_remap: Dictionary = {}


func _ready() -> void:
	var data: Dictionary = _load_json(STRINGS_PATH)
	var strings: Variant = data.get("strings", {})
	var textures: Variant = data.get("textures", [])
	if strings is Dictionary:
		_register_translations(strings)
	if textures is Array:
		_build_texture_remap(textures)
	language = _load_saved_language()
	TranslationServer.set_locale(language)
	get_tree().node_added.connect(_on_node_added)
	# Oyun açılırken ilk sahne bu scriptten önce ağaca girer; onu da bir kez tara.
	_refresh_textures.call_deferred(get_tree().root)


## Dili değiştirir, kaydeder ve açık ekrandaki metin ve görselleri hemen yeniler.
func set_language(new_language: String) -> void:
	if not new_language in SUPPORTED_LANGUAGES or new_language == language:
		return
	language = new_language
	TranslationServer.set_locale(language)
	_save_language()
	_refresh_textures(get_tree().root)
	language_changed.emit(language)


## strings.json'daki bir anahtarın aktif dildeki karşılığı (yoksa anahtarın kendisi).
func text(key: String) -> String:
	return String(TranslationServer.translate(key))


## {"tr": "...", "en": "..."} biçimindeki bir değerden aktif dili seçer. Düz metni aynen döndürür.
func pick(value: Variant) -> String:
	if value is Dictionary:
		var options: Dictionary = value
		if options.has(language):
			return str(options[language])
		return str(options.get(FALLBACK_LANGUAGE, ""))
	return str(value)


# --- Ayar dosyası -----------------------------------------------------------

func _load_saved_language() -> String:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		var saved := str(config.get_value("general", "language", ""))
		if saved in SUPPORTED_LANGUAGES:
			return saved
	var system_language := OS.get_locale_language()
	return system_language if system_language in SUPPORTED_LANGUAGES else FALLBACK_LANGUAGE


func _save_language() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)  # Dosyadaki diğer ayarlar korunur; yoksa sorun değil.
	config.set_value("general", "language", language)
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		push_warning("LanguageManager: ayarlar kaydedilemedi (hata %d)" % error)


# --- Metinler ---------------------------------------------------------------

func _register_translations(strings: Dictionary) -> void:
	for lang in SUPPORTED_LANGUAGES:
		var translation := Translation.new()
		translation.locale = lang
		for key: Variant in strings:
			var entry: Variant = strings[key]
			if entry is Dictionary and (entry as Dictionary).has(lang):
				translation.add_message(str(key), str(entry[lang]))
		TranslationServer.add_translation(translation)


# --- Görseller --------------------------------------------------------------

func _build_texture_remap(entries: Array) -> void:
	for entry: Variant in entries:
		if not entry is Dictionary:
			continue
		var original_ref := str(entry.get("original", ""))
		if not ResourceLoader.exists(original_ref):
			push_warning("LanguageManager: orijinal görsel bulunamadı: %s" % original_ref)
			continue
		var original := load(original_ref) as Texture2D
		if original == null:
			continue
		var targets := {}
		for lang in SUPPORTED_LANGUAGES:
			if (entry as Dictionary).has(lang):
				targets[lang] = str(entry[lang])
		_texture_remap[original.resource_path] = targets


func _on_node_added(node: Node) -> void:
	if not _texture_remap.is_empty() and _is_texture_node(node):
		# Ertelenir: sahne kurulurken görseli koddan atayan düğümler de yakalansın.
		_apply_texture.call_deferred(node)


func _refresh_textures(node: Node) -> void:
	if _is_texture_node(node):
		_apply_texture(node)
	for child in node.get_children():
		_refresh_textures(child)


func _is_texture_node(node: Node) -> bool:
	return node is TextureRect or node is TextureButton or node is Sprite2D


func _apply_texture(node: Node) -> void:
	if not is_instance_valid(node):
		return
	for property in TEXTURE_PROPERTIES:
		if not property in node:
			continue
		var current := node.get(property) as Texture2D
		if current == null:
			continue
		var original_path := current.resource_path
		# Şu anki görseli biz koyduysak asıl (İngilizce) görselin yolunu hatırla.
		if node.get_meta(META_APPLIED + property, "") == original_path:
			original_path = node.get_meta(META_ORIGINAL + property, original_path)
		if not _texture_remap.has(original_path):
			continue
		var targets: Dictionary = _texture_remap[original_path]
		var target_path := str(targets.get(language, original_path))
		node.set_meta(META_ORIGINAL + property, original_path)
		node.set_meta(META_APPLIED + property, target_path)
		if target_path != current.resource_path:
			var target := load(target_path) as Texture2D
			if target != null:
				node.set(property, target)


static func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("LanguageManager: dosya bulunamadı: %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		push_error("LanguageManager: JSON okunamadı: %s" % path)
		return {}
	return parsed
