class_name PauseMenu
extends CanvasLayer
## شاشة الإيقاف المؤقت: متابعة، إعادة، إعدادات، القائمة.

const MAIN_MENU := "res://scenes/main_menu.tscn"

@onready var resume_button: Button = $Panel/VBox/ResumeButton
@onready var restart_button: Button = $Panel/VBox/RestartButton
@onready var settings_button: Button = $Panel/VBox/SettingsButton
@onready var menu_button: Button = $Panel/VBox/MenuButton
@onready var settings_panel: SettingsPanel = $SettingsPanel
@onready var settings_bg: ColorRect = $SettingsBg

var level: LevelRoot


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	settings_panel.visible = false
	settings_bg.visible = false
	resume_button.pressed.connect(_on_resume)
	restart_button.pressed.connect(_on_restart)
	settings_button.pressed.connect(_on_settings)
	menu_button.pressed.connect(_on_menu)
	for child in $Panel/VBox.get_children():
		if child is Button:
			(child as Button).mouse_entered.connect(_hover)
	resume_button.grab_focus()


func bind(target: LevelRoot) -> void:
	level = target


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		_on_resume()


func _on_resume() -> void:
	if level != null:
		level.toggle_pause()
	else:
		get_tree().paused = false


func _on_restart() -> void:
	if level != null:
		level.restart_level()


func _on_settings() -> void:
	settings_panel.visible = not settings_panel.visible
	settings_bg.visible = settings_panel.visible
	AudioManager.play_ui(&"click")


func _on_menu() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioManager.stop_ambience()
	get_tree().change_scene_to_file(MAIN_MENU)


func _hover() -> void:
	AudioManager.play_ui(&"click", -18.0)
