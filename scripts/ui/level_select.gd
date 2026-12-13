class_name LevelSelect
extends Control
## اختيار المستويات: 3 بطاقات تُظهر أفضل زمن وميدالية، والمقفلة واضحة.

const MAIN_MENU := "res://scenes/main_menu.tscn"

@onready var cards: HBoxContainer = $Margin/VBox/Cards
@onready var back_button: Button = $Margin/VBox/BackButton
@onready var summary_label: Label = $Margin/VBox/Summary


func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioManager.start_ambience()
	back_button.pressed.connect(_on_back)
	back_button.mouse_entered.connect(_hover)
	var levels := DataDB.levels()
	var table := DataDB.medals()
	var unlocked := 0
	for i in mini(levels.size(), cards.get_child_count()):
		var cfg := levels[i]
		var card := cards.get_child(i)
		_fill_card(card, cfg, table)
		if SaveManager.is_unlocked(cfg.index):
			unlocked += 1
	summary_label.text = "المستويات المفتوحة: %d من %d  •  الذهبي يحتاج Par أو أقل" % [unlocked, levels.size()]


func _fill_card(card: Node, cfg: LevelConfig, table: MedalTable) -> void:
	var name_label := card.get_node_or_null("VBox/Name") as Label
	if name_label != null:
		name_label.text = cfg.display_name_ar
	var tagline := card.get_node_or_null("VBox/Tagline") as Label
	if tagline != null:
		tagline.text = cfg.tagline_ar
	var stat := card.get_node_or_null("VBox/Stats") as Label
	if stat != null:
		if SaveManager.best_time(cfg.index) < 0.0:
			stat.text = "لم تُلعب بعد\nPar: %d ث" % int(cfg.par_time)
		else:
			var medal := SaveManager.best_medal(cfg.index)
			stat.text = "أفضل زمن: %s\n%s  •  Par: %d ث" % [_fmt(SaveManager.best_time(cfg.index)), table.medal_name(medal), int(cfg.par_time)]
		stat.modulate = table.medal_color(SaveManager.best_medal(cfg.index))
	var play := card.get_node_or_null("VBox/Play") as Button
	var lock := card.get_node_or_null("VBox/Lock") as Label
	var open := SaveManager.is_unlocked(cfg.index)
	if play != null:
		play.disabled = not open
		play.text = "العب" if open else "مقفل"
		play.pressed.connect(_play.bind(cfg.index))
		play.mouse_entered.connect(_hover)
	if lock != null:
		lock.visible = not open
		lock.text = "أكمل المستوى السابق لفتح هذا"


func _play(index: int) -> void:
	AudioManager.play_ui(&"click")
	var cfg := DataDB.level(index)
	if cfg == null:
		return
	SaveManager.current_level = index
	SaveManager.save_progress()
	get_tree().change_scene_to_file(cfg.scene_path)


func _on_back() -> void:
	AudioManager.play_ui(&"click")
	get_tree().change_scene_to_file(MAIN_MENU)


func _hover() -> void:
	AudioManager.play_ui(&"click", -16.0)


func _fmt(seconds: float) -> String:
	var total := int(round(seconds))
	return "%d:%02d" % [total / 60, total % 60]
