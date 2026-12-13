extends Node
## إعدادات اللاعب المحفوظة في user://settings.cfg (تعيش بعد إعادة التشغيل).

signal changed

const SETTINGS_PATH := "user://settings.cfg"

## مستوى صوت الباص الرئيسي (dB).
var master_db: float = 0.0
## مستوى صوت الموسيقى (dB).
var music_db: float = -16.0
## مستوى صوت المؤثرات (dB).
var sfx_db: float = -7.0
## مضاعف حساسية الفأرة فوق قيمة player.tres.
var sensitivity_scale: float = 1.0
## عكس محور Y للكاميرا.
var invert_y: bool = false
## تشغيل ملء الشاشة.
var fullscreen: bool = false


func _ready() -> void:
	load_settings()
	apply_display()


## يقرأ الإعدادات من القرص إن وُجدت.
func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	master_db = float(cfg.get_value("audio", "master_db", master_db))
	music_db = float(cfg.get_value("audio", "music_db", music_db))
	sfx_db = float(cfg.get_value("audio", "sfx_db", sfx_db))
	sensitivity_scale = clampf(float(cfg.get_value("input", "sensitivity_scale", sensitivity_scale)), 0.1, 3.0)
	invert_y = bool(cfg.get_value("input", "invert_y", invert_y))
	fullscreen = bool(cfg.get_value("video", "fullscreen", fullscreen))


## يكتب الإعدادات إلى القرص ويطبّقها فورًا.
func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master_db", master_db)
	cfg.set_value("audio", "music_db", music_db)
	cfg.set_value("audio", "sfx_db", sfx_db)
	cfg.set_value("input", "sensitivity_scale", sensitivity_scale)
	cfg.set_value("input", "invert_y", invert_y)
	cfg.set_value("video", "fullscreen", fullscreen)
	var err := cfg.save(SETTINGS_PATH)
	if err != OK:
		push_warning("تعذّر حفظ الإعدادات: %s" % err)
	apply_audio()
	apply_display()
	changed.emit()


## يطبّق مستويات الصوت على الباصات الموجودة.
func apply_audio() -> void:
	_set_bus_db(&"Master", master_db)
	_set_bus_db(&"Music", music_db)
	_set_bus_db(&"SFX", sfx_db)


func _set_bus_db(bus_name: StringName, db: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, db)


## يطبّق ملء الشاشة (يُهمل في التشغيل headless).
func apply_display() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var want := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != want:
		DisplayServer.window_set_mode(want)
