class_name ResultScreen
extends CanvasLayer
## شاشة النتيجة: الوقت، الميدالية، أفضل زمن، إعادة/التالي/القائمة.

const MAIN_MENU := "res://scenes/main_menu.tscn"

@onready var title_label: Label = $Panel/VBox/Title
@onready var reason_label: Label = $Panel/VBox/Reason
@onready var time_label: Label = $Panel/VBox/TimeLabel
@onready var medal_label: Label = $Panel/VBox/MedalLabel
@onready var best_label: Label = $Panel/VBox/BestLabel
@onready var retry_button: Button = $Panel/VBox/Buttons/Retry
@onready var next_button: Button = $Panel/VBox/Buttons/Next
@onready var menu_button: Button = $Panel/VBox/Buttons/Menu

var data: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	retry_button.pressed.connect(_on_retry)
	next_button.pressed.connect(_on_next)
	menu_button.pressed.connect(_on_menu)
	for child in $Panel/VBox/Buttons.get_children():
		if child is Button:
			(child as Button).mouse_entered.connect(_hover)


## يملأ الشاشة ببيانات المستوى.
func setup(result: Dictionary) -> void:
	data = result
	var success := bool(data.get("success", false))
	title_label.text = "أكملت %s" % str(data.get("level_name", "")) if success else "انتهت المحاولة"
	title_label.modulate = Color(0.75, 1.0, 0.85) if success else Color(1.0, 0.6, 0.55)
	reason_label.text = "" if success else str(data.get("reason", "فشل"))
	reason_label.visible = not success
	time_label.text = "الوقت: %s" % _fmt(float(data.get("elapsed", 0.0)))
	var medal_color: Color = data.get("medal_color", Color.WHITE)
	medal_label.text = "الميدالية: %s" % str(data.get("medal_name", "—"))
	medal_label.modulate = medal_color
	var best := float(data.get("best", -1.0))
	best_label.text = "أفضل زمن: %s" % ("—" if best < 0.0 else _fmt(best))
	next_button.disabled = int(data.get("next_index", 0)) <= 0
	next_button.visible = next_button.disabled == false
	retry_button.grab_focus()


func _on_retry() -> void:
	AudioManager.play_ui(&"click")
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_next() -> void:
	AudioManager.play_ui(&"click")
	var next_index := int(data.get("next_index", 0))
	if next_index <= 0:
		return
	var cfg := DataDB.level(next_index)
	if cfg == null:
		return
	SaveManager.current_level = next_index
	SaveManager.save_progress()
	get_tree().paused = false
	get_tree().change_scene_to_file(cfg.scene_path)


func _on_menu() -> void:
	AudioManager.play_ui(&"click")
	get_tree().paused = false
	AudioManager.stop_ambience()
	get_tree().change_scene_to_file(MAIN_MENU)


func _hover() -> void:
	AudioManager.play_ui(&"click", -18.0)


func _fmt(seconds: float) -> String:
	var total := int(round(seconds))
	return "%d:%02d" % [total / 60, total % 60]
