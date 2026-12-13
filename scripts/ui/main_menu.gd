class_name MainMenu
extends Control
## القائمة الرئيسية: متابعة، لعبة جديدة، المستويات، الإعدادات، خروج.

const LEVEL_SELECT := "res://scenes/level_select.tscn"
const SETTINGS_SCENE := "res://scenes/settings.tscn"

@onready var continue_button: Button = $Margin/VBox/ContinueButton
@onready var new_game_button: Button = $Margin/VBox/NewGameButton
@onready var levels_button: Button = $Margin/VBox/LevelsButton
@onready var settings_button: Button = $Margin/VBox/SettingsButton
@onready var quit_button: Button = $Margin/VBox/QuitButton
@onready var best_label: Label = $Margin/VBox/BestLabel


func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioManager.start_ambience()
	continue_button.disabled = not SaveManager.has_save()
	continue_button.pressed.connect(_on_continue)
	new_game_button.pressed.connect(_on_new_game)
	levels_button.pressed.connect(_go.bind(LEVEL_SELECT))
	settings_button.pressed.connect(_go.bind(SETTINGS_SCENE))
	quit_button.pressed.connect(_on_quit)
	for child in $Margin/VBox.get_children():
		if child is Button:
			var b := child as Button
			b.mouse_entered.connect(_hover)
	continue_button.grab_focus()
	_update_best()


func _update_best() -> void:
	var best := SaveManager.best_time(1)
	if best < 0.0:
		best_label.text = "لا يوجد زمن مسجّل بعد — الميداليات في انتظارك."
		return
	var table := DataDB.medals()
	var medal := SaveManager.best_medal(1)
	best_label.text = "أفضل زمن للمستوى الأول: %s  •  %s" % [_fmt(best), table.medal_name(medal)]


func _hover() -> void:
	AudioManager.play_ui(&"click", -16.0)


func _on_continue() -> void:
	_go(SaveManager.continue_scene_path())


func _on_new_game() -> void:
	SaveManager.current_level = 1
	SaveManager.save_progress()
	var cfg := DataDB.level(1)
	_go(cfg.scene_path if cfg != null else "res://levels/level_01.tscn")


func _on_quit() -> void:
	AudioManager.play_ui(&"click")
	get_tree().quit()


func _go(path: String) -> void:
	AudioManager.play_ui(&"click")
	if path.is_empty():
		return
	get_tree().change_scene_to_file(path)


func _fmt(seconds: float) -> String:
	var total := int(round(seconds))
	return "%d:%02d" % [total / 60, total % 60]
