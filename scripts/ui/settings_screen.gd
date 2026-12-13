class_name SettingsScreen
extends Control
## شاشة الإعدادات الكاملة (من القائمة الرئيسية).

const MAIN_MENU := "res://scenes/main_menu.tscn"

@onready var back_button: Button = $Margin/VBox/BackButton


func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioManager.start_ambience()
	back_button.pressed.connect(_on_back)
	back_button.mouse_entered.connect(_hover)


func _on_back() -> void:
	AudioManager.play_ui(&"click")
	get_tree().change_scene_to_file(MAIN_MENU)


func _hover() -> void:
	AudioManager.play_ui(&"click", -16.0)
