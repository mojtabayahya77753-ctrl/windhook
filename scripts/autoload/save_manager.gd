extends Node
## حفظ التقدم: أفضل زمن وميدالية لكل مستوى، والمستويات المفتوحة.

signal progress_changed

const SAVE_PATH := "user://save.cfg"
const LEVEL_COUNT: int = 3

## أفضل زمن لكل مستوى (مفتاح int، قيمة float بالثواني).
var best_times: Dictionary = {}
## أفضل ميدالية لكل مستوى (مفتاح int، قيمة int من MedalTable.Medal).
var best_medals: Dictionary = {}
## المستوى الذي فُتح (1..LEVEL_COUNT).
var unlocked: int = 1
## مستوى "متابعة".
var current_level: int = 1


func _ready() -> void:
	load_progress()


## هل يوجد أي تقدم محفوظ؟
func has_save() -> bool:
	return unlocked > 1 or not best_times.is_empty()


## يقرأ التقدم من user://save.cfg.
func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	unlocked = clampi(int(cfg.get_value("progress", "unlocked", 1)), 1, LEVEL_COUNT)
	current_level = clampi(int(cfg.get_value("progress", "current_level", 1)), 1, LEVEL_COUNT)
	var times: Dictionary = cfg.get_value("best_times", "times", {})
	for key in times.keys():
		var lvl := int(str(key))
		best_times[lvl] = float(times[key])
	var medals: Dictionary = cfg.get_value("best_medals", "medals", {})
	for key in medals.keys():
		var lvl2 := int(str(key))
		best_medals[lvl2] = int(medals[key])


## يكتب التقدم إلى القرص.
func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked", unlocked)
	cfg.set_value("progress", "current_level", current_level)
	var times: Dictionary = {}
	for key in best_times.keys():
		times[str(key)] = best_times[key]
	cfg.set_value("best_times", "times", times)
	var medals: Dictionary = {}
	for key in best_medals.keys():
		medals[str(key)] = best_medals[key]
	cfg.set_value("best_medals", "medals", medals)
	var err := cfg.save(SAVE_PATH)
	if err != OK:
		push_warning("تعذّر حفظ التقدم: %s" % err)
	progress_changed.emit()


## هل المستوى مفتوح؟
func is_unlocked(index: int) -> bool:
	return index <= unlocked


## أفضل زمن (أو -1 إن لم يُلعب).
func best_time(index: int) -> float:
	return float(best_times.get(index, -1.0))


## أفضل ميدالية (أو NONE).
func best_medal(index: int) -> int:
	return int(best_medals.get(index, MedalTable.Medal.NONE))


## يسجل نتيجة مستوى ويعيد قاموسًا: best, prev_best, new_best, unlocked_next.
func record_result(index: int, elapsed: float, medal: int) -> Dictionary:
	var prev := best_time(index)
	var is_new := prev < 0.0 or elapsed < prev
	if is_new:
		best_times[index] = elapsed
	var prev_medal := best_medal(index)
	if MedalTable.rank(medal) > MedalTable.rank(prev_medal):
		best_medals[index] = medal
	var unlocked_next := false
	if index >= unlocked and index < LEVEL_COUNT:
		unlocked = index + 1
		unlocked_next = true
	current_level = clampi(index + 1, 1, LEVEL_COUNT)
	save_progress()
	return {
		"best": best_time(index),
		"prev_best": prev,
		"new_best": is_new,
		"unlocked_next": unlocked_next,
	}


## يمسح التقدم كله (يُستخدم من شاشة الإعدادات إن لزم).
func reset_progress() -> void:
	best_times.clear()
	best_medals.clear()
	unlocked = 1
	current_level = 1
	save_progress()


## مسار مشهد "متابعة".
func continue_scene_path() -> String:
	var cfg := DataDB.level(clampi(current_level, 1, LEVEL_COUNT))
	if cfg != null:
		return cfg.scene_path
	return "res://levels/level_01.tscn"
