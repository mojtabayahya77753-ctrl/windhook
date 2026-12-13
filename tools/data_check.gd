extends SceneTree
## فحص بيانات اللعبة كاملة: كل Resource في data/ وlevels/configs + markers كل مستوى.
## لا يستخدم أسماء الأصناف في وقت الترجمة، حتى يعمل بـ --script بلا autoloads.
## يطبع سطرًا واحدًا: configs=N markers=M errors=0

var _errors: Array[String] = []
var _configs: int = 0
var _markers: int = 0
var _anchors: int = 0


func _initialize() -> void:
	_check_player()
	_check_balance()
	_check_medals()
	_check_enemies()
	_check_items()
	_check_levels()
	_report()


func _report() -> void:
	for message in _errors:
		print("  ✗ ", message)
	print("configs=%d markers=%d errors=%d" % [_configs, _markers, _errors.size()])
	print("anchors=%d levels=%d" % [_anchors, _level_paths().size()])
	quit(0 if _errors.is_empty() else 1)


func _fail(message: String) -> void:
	_errors.append(message)


func _resource(path: String) -> Resource:
	var res: Resource = null
	if ResourceLoader.exists(path):
		res = ResourceLoader.load(path)
	return res


func _level_paths() -> Array[String]:
	return [
		"res://levels/configs/level_01.tres",
		"res://levels/configs/level_02.tres",
		"res://levels/configs/level_03.tres",
	]


func _script_path(node: Node) -> String:
	var script := node.get_script() as Script
	if script == null:
		return ""
	return script.resource_path


# ------------------------------------------------------------------ configs

func _check_player() -> void:
	var cfg := _resource("res://data/player/player.tres")
	_configs += 1
	_expect(cfg != null, "player.tres لا يُحمَّل")
	if cfg == null:
		return
	_expect_near(float(cfg.get("grapple_range")), 55.0, "grapple_range يجب أن يكون 55 م")
	_expect_near(float(cfg.get("grapple_aim_assist_deg")), 14.0, "grapple_aim_assist_deg يجب أن يكون 14°")
	_expect_near(float(cfg.get("grapple_tangent_accel")), 12.0, "grapple_tangent_accel يجب أن يكون 12 م/ث²")
	_expect_near(float(cfg.get("grapple_damping")), 0.05, "grapple_damping يجب أن يكون 0.05/ث")
	_expect_near(float(cfg.get("grapple_reel_in")), 6.0, "grapple_reel_in يجب أن يكون 6 م/ث")
	_expect_near(float(cfg.get("grapple_reel_out")), 8.0, "grapple_reel_out يجب أن يكون 8 م/ث")
	_expect_near(float(cfg.get("grapple_release_boost")), 0.06, "grapple_release_boost يجب أن يكون 0.06")
	_expect_near(float(cfg.get("grapple_fov_kick_time")), 0.25, "grapple_fov_kick_time يجب أن يكون 0.25 ث")
	_expect_near(float(cfg.get("grapple_blocked_timeout")), 0.25, "grapple_blocked_timeout يجب أن يكون 0.25 ث")
	_expect(float(cfg.get("grapple_max_rope")) > float(cfg.get("grapple_range")), "grapple_max_rope يجب أن يتجاوز المدى")
	_expect(int(cfg.get("grapple_rope_segments")) == 12, "grapple_rope_segments يجب أن يكون 12")
	_expect_near(float(cfg.get("max_speed")), 28.0, "max_speed يجب أن يكون 28 م/ث")
	_expect(int(cfg.get("max_hearts")) >= 1, "max_hearts يجب أن يكون ≥ 1")
	_expect(int(cfg.get("max_shields")) >= 0, "max_shields سالب")
	_expect(float(cfg.get("dash_speed")) > 0.0 and float(cfg.get("dash_duration")) > 0.0, "إعدادات الاندفاع غير صالحة")
	_expect(float(cfg.get("camera_distance")) > 0.0, "camera_distance يجب أن يكون > 0")
	_expect(float(cfg.get("run_speed")) > 0.0, "run_speed يجب أن يكون > 0")


func _check_balance() -> void:
	var cfg := _resource("res://data/game/balance.tres")
	_configs += 1
	_expect(cfg != null, "balance.tres لا يُحمَّل")
	if cfg == null:
		return
	_expect(float(cfg.get("time_bonus_multiplier")) > 0.0, "time_bonus_multiplier يجب أن يكون > 0")
	_expect(float(cfg.get("fall_penalty_multiplier")) >= 0.0, "fall_penalty_multiplier سالب")
	_expect(float(cfg.get("enemy_damage_multiplier")) >= 0.0, "enemy_damage_multiplier سالب")
	_expect(float(cfg.get("enemy_speed_multiplier")) > 0.0, "enemy_speed_multiplier يجب أن يكون > 0")


func _check_medals() -> void:
	var table := _resource("res://data/effects/medals.tres")
	_configs += 1
	_expect(table != null, "medals.tres لا يُحمَّل")
	if table == null:
		return
	var gold := float(table.get("gold_offset"))
	var silver := float(table.get("silver_offset"))
	var bronze := float(table.get("bronze_offset"))
	_expect(gold <= silver, "عتبة الذهبي يجب أن تكون ≤ الفضي")
	_expect(silver <= bronze, "عتبة الفضي يجب أن تكون ≤ البرونزي")
	_expect(int(table.call("medal_for", 30.0, 55.0)) == 3, "زمن تحت Par يجب أن يكون ذهبيًا")
	_expect(int(table.call("medal_for", 65.0, 55.0)) == 2, "Par+10 يجب أن يكون فضيًا")
	_expect(int(table.call("medal_for", 80.0, 55.0)) == 1, "Par+25 يجب أن يكون برونزيًا")
	_expect(int(table.call("medal_for", 120.0, 55.0)) == 0, "زمن بعيد يجب ألا يمنح ميدالية")
	for key in ["gold_name_ar", "silver_name_ar", "bronze_name_ar"]:
		_expect(not str(table.get(key)).is_empty(), "اسم ميدالية فارغ (%s)" % key)


func _check_enemies() -> void:
	var kinds: Array[int] = []
	for path in ["res://data/enemies/sentry.tres", "res://data/enemies/wisp.tres", "res://data/enemies/warden.tres"]:
		_configs += 1
		var cfg := _resource(path)
		_expect(cfg != null, "%s لا يُحمَّل" % path)
		if cfg == null:
			continue
		kinds.append(int(cfg.get("kind")))
		_expect(float(cfg.get("sight_range")) > 0.0, "%s: sight_range غير صالح" % path)
		_expect(float(cfg.get("leash_range")) >= float(cfg.get("sight_range")), "%s: leash_range يجب أن يغطي sight_range" % path)
		_expect(int(cfg.get("damage")) >= 0, "%s: damage سالب" % path)
		_expect(not str(cfg.get("display_name_ar")).is_empty(), "%s: الاسم العربي فارغ" % path)
		_expect(float(cfg.get("telegraph_time")) > 0.0, "%s: telegraph_time يجب أن يكون > 0" % path)
	_expect(kinds.size() == 3 and kinds[0] != kinds[1] and kinds[1] != kinds[2] and kinds[0] != kinds[2], "الأنواع الثلاثة يجب أن تكون مختلفة")


func _check_items() -> void:
	var kinds: Array[int] = []
	for path in ["res://data/items/shield_cell.tres", "res://data/items/time_shard.tres", "res://data/items/wind_cell.tres"]:
		_configs += 1
		var cfg := _resource(path)
		_expect(cfg != null, "%s لا يُحمَّل" % path)
		if cfg == null:
			continue
		var kind := int(cfg.get("kind"))
		kinds.append(kind)
		_expect(float(cfg.get("pickup_radius")) > 0.0, "%s: pickup_radius غير صالح" % path)
		_expect(not str(cfg.get("display_name_ar")).is_empty(), "%s: الاسم العربي فارغ" % path)
		_expect(not str(cfg.get("description_ar")).is_empty(), "%s: الوصف العربي فارغ" % path)
		if kind == 1:
			_expect(float(cfg.get("time_bonus")) > 0.0, "%s: time_bonus يجب أن يكون > 0" % path)
		if kind == 2:
			_expect(float(cfg.get("wind_speed_multiplier")) > 1.0, "%s: wind_speed_multiplier يجب أن يكون > 1" % path)
		if kind == 0:
			_expect(int(cfg.get("max_shields")) >= 1, "%s: max_shields يجب أن يكون ≥ 1" % path)
	_expect(kinds.size() == 3 and kinds[0] != kinds[1] and kinds[1] != kinds[2], "أنواع الأدوات الثلاثة يجب أن تكون مختلفة")


# ------------------------------------------------------------------ levels

func _check_levels() -> void:
	var expected := {
		1: {"time": 110.0, "par": 55.0},
		2: {"time": 130.0, "par": 70.0},
		3: {"time": 150.0, "par": 85.0},
	}
	var seen: Array[int] = []
	for path in _level_paths():
		_configs += 1
		var cfg := _resource(path)
		_expect(cfg != null, "%s لا يُحمَّل" % path)
		if cfg == null:
			continue
		var index := int(cfg.get("index"))
		seen.append(index)
		_expect(expected.has(index), "مستوى برقم غير متوقع: %d" % index)
		if expected.has(index):
			_expect_near(float(cfg.get("time_limit")), expected[index]["time"] as float, "level_%02d: time_limit" % index)
			_expect_near(float(cfg.get("par_time")), expected[index]["par"] as float, "level_%02d: par_time" % index)
		_expect(int(cfg.get("required_cores")) == 3, "level_%02d: required_cores يجب أن يكون 3" % index)
		_expect(float(cfg.get("par_time")) < float(cfg.get("time_limit")), "level_%02d: par_time يجب أن يقل عن time_limit" % index)
		var scene_path := str(cfg.get("scene_path"))
		_expect(scene_path.begins_with("res://levels/"), "level_%02d: scene_path غريب" % index)
		_expect(ResourceLoader.exists(scene_path), "level_%02d: المشهد %s غير موجود" % [index, scene_path])
		_expect(cfg.get("medal_table") != null, "level_%02d: medal_table فارغ" % index)
		_expect(not str(cfg.get("display_name_ar")).is_empty(), "level_%02d: الاسم العربي فارغ" % index)
		_expect(not str(cfg.get("tagline_ar")).is_empty(), "level_%02d: الوصف العربي فارغ" % index)
		_expect(float(cfg.get("kill_height")) < 0.0, "level_%02d: kill_height يجب أن يكون سالبًا" % index)
		_expect(float(cfg.get("fall_time_penalty")) >= 0.0, "level_%02d: fall_time_penalty سالب" % index)
		_scan_level_scene(index, scene_path)
	_expect(seen.size() == 3 and seen.has(1) and seen.has(2) and seen.has(3), "يجب أن توجد المستويات 1 و2 و3")


func _scan_level_scene(index: int, scene_path: String) -> void:
	var packed := ResourceLoader.load(scene_path) as PackedScene
	if packed == null:
		_fail("level_%02d: المشهد لا يُحمَّل" % index)
		return
	var root := packed.instantiate()
	if root == null:
		_fail("level_%02d: المشهد لا يُنشأ" % index)
		return
	var cores := 0
	var core_ids: Array[String] = []
	var enemies := 0
	var items := 0
	var checkpoints := 0
	var orders: Array[int] = []
	var goal := 0
	var spawn := 0
	var anchors := 0
	var enemies_without_config := 0
	var items_without_config := 0
	for node in _walk(root):
		var script_path := _script_path(node)
		if script_path.ends_with("core_spawn.gd"):
			cores += 1
			core_ids.append(str(node.get("id")))
			_expect(not str(node.get("id")).is_empty(), "level_%02d: نواة بلا id" % index)
			_expect(float(node.get("pickup_radius")) > 0.0, "level_%02d: نواة %s بنصف قطر غير صالح" % [index, node.get("id")])
		elif script_path.ends_with("enemy_spawn.gd"):
			enemies += 1
			if node.get("config") == null:
				enemies_without_config += 1
			_expect(not str(node.get("id")).is_empty(), "level_%02d: عدو بلا id" % index)
		elif script_path.ends_with("item_spawn.gd"):
			items += 1
			if node.get("config") == null:
				items_without_config += 1
			_expect(not str(node.get("id")).is_empty(), "level_%02d: أداة بلا id" % index)
		elif script_path.ends_with("checkpoint.gd"):
			checkpoints += 1
			orders.append(int(node.get("order")))
		elif script_path.ends_with("goal_gate.gd"):
			goal += 1
			_expect(node.get_node_or_null("CollisionShape3D") != null, "level_%02d: البوابة بلا CollisionShape3D" % index)
			_expect(node.get_node_or_null("Ring") != null, "level_%02d: البوابة بلا Ring" % index)
		elif script_path.ends_with("grapple_anchor.gd"):
			anchors += 1
		if node.name == "Spawn":
			spawn += 1
	_markers += cores + enemies + items + checkpoints + goal + spawn
	_anchors += anchors
	var level_name := "level_%02d" % index
	var required := 3
	_expect(cores >= required, "%s: نوى %d < المطلوب %d" % [level_name, cores, required])
	_expect(_unique_strings(core_ids).size() == core_ids.size(), "%s: معرّفات نوى مكررة" % level_name)
	_expect(enemies >= 1, "%s: لا يوجد أعداء" % level_name)
	_expect(enemies <= 6, "%s: أعداء أكثر من اللازم (%d)" % [level_name, enemies])
	_expect(enemies_without_config == 0, "%s: %d نقطة عدو بلا EnemyConfig" % [level_name, enemies_without_config])
	_expect(items >= 1, "%s: لا توجد أدوات" % level_name)
	_expect(items_without_config == 0, "%s: %d نقطة أداة بلا ItemConfig" % [level_name, items_without_config])
	_expect(checkpoints >= 2 and checkpoints <= 4, "%s: يجب 2..4 checkpoints (وُجد %d)" % [level_name, checkpoints])
	_expect(_unique_ints(orders).size() == orders.size(), "%s: ترتيب checkpoints مكرر" % level_name)
	_expect(orders.has(1), "%s: لا يوجد checkpoint بالترتيب 1" % level_name)
	_expect(goal == 1, "%s: يجب بوابة Goal واحدة (وُجد %d)" % [level_name, goal])
	_expect(spawn == 1, "%s: يجب Spawn واحد (وُجد %d)" % [level_name, spawn])
	_expect(anchors >= 3, "%s: مراسي خطّاف قليلة (%d)" % [level_name, anchors])
	_expect(root.get_node_or_null("WorldEnvironment") != null, "%s: بلا WorldEnvironment" % level_name)
	_expect(root.get_node_or_null("Sun") is DirectionalLight3D, "%s: بلا DirectionalLight3D باسم Sun" % level_name)
	_expect(root.get_node_or_null("Geometry") != null, "%s: بلا Geometry" % level_name)
	_expect(root.get_script() != null, "%s: بلا LevelRoot" % level_name)
	root.free()


# ------------------------------------------------------------------ helpers

func _walk(node: Node) -> Array[Node]:
	var out: Array[Node] = [node]
	for child in node.get_children():
		out.append_array(_walk(child))
	return out


func _unique_strings(values: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for v in values:
		if not out.has(v):
			out.append(v)
	return out


func _unique_ints(values: Array[int]) -> Array[int]:
	var out: Array[int] = []
	for v in values:
		if not out.has(v):
			out.append(v)
	return out


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_fail(message)


func _expect_near(value: float, expected: float, message: String) -> void:
	if absf(value - expected) > 0.001:
		_fail("%s (القيمة %s، المتوقع %s)" % [message, str(value), str(expected)])
