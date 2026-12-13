class_name SettingsPanel
extends VBoxContainer
## لوحة الإعدادات: Master/Music/SFX بالـ dB، حساسية الفأرة، عكس Y، ملء الشاشة.

@onready var master_slider: HSlider = $Grid/MasterSlider
@onready var music_slider: HSlider = $Grid/MusicSlider
@onready var sfx_slider: HSlider = $Grid/SfxSlider
@onready var sens_slider: HSlider = $Grid/SensSlider
@onready var master_value: Label = $Grid/MasterValue
@onready var music_value: Label = $Grid/MusicValue
@onready var sfx_value: Label = $Grid/SfxValue
@onready var sens_value: Label = $Grid/SensValue
@onready var invert_check: CheckBox = $InvertCheck
@onready var fullscreen_check: CheckBox = $FullscreenCheck

var _loading: bool = false


func _ready() -> void:
	_loading = true
	master_slider.set_value_no_signal(Settings.master_db)
	music_slider.set_value_no_signal(Settings.music_db)
	sfx_slider.set_value_no_signal(Settings.sfx_db)
	sens_slider.set_value_no_signal(Settings.sensitivity_scale)
	invert_check.button_pressed = Settings.invert_y
	fullscreen_check.button_pressed = Settings.fullscreen
	_loading = false
	master_slider.value_changed.connect(_on_master)
	music_slider.value_changed.connect(_on_music)
	sfx_slider.value_changed.connect(_on_sfx)
	sens_slider.value_changed.connect(_on_sens)
	invert_check.toggled.connect(_on_invert)
	fullscreen_check.toggled.connect(_on_fullscreen)
	_refresh_labels()


func _on_master(value: float) -> void:
	Settings.master_db = value
	_apply_and_save()


func _on_music(value: float) -> void:
	Settings.music_db = value
	_apply_and_save()


func _on_sfx(value: float) -> void:
	Settings.sfx_db = value
	_apply_and_save()


func _on_sens(value: float) -> void:
	Settings.sensitivity_scale = value
	_apply_and_save()


func _on_invert(value: bool) -> void:
	Settings.invert_y = value
	_apply_and_save()


func _on_fullscreen(value: bool) -> void:
	Settings.fullscreen = value
	_apply_and_save()


func _apply_and_save() -> void:
	if _loading:
		return
	_refresh_labels()
	Settings.save_settings()


func _refresh_labels() -> void:
	master_value.text = "%d dB" % int(round(master_slider.value))
	music_value.text = "%d dB" % int(round(music_slider.value))
	sfx_value.text = "%d dB" % int(round(sfx_slider.value))
	sens_value.text = "×%.2f" % sens_slider.value
