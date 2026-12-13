extends SceneTree
## يبني كل ملفات data/ وlevels/configs/ عبر المحرك: لاعب، توازن، ميداليات، أعداء، أدوات، مستويات.

const PLAYER_PATH := "res://data/player/player.tres"
const BALANCE_PATH := "res://data/game/balance.tres"
const MEDALS_PATH := "res://data/effects/medals.tres"
const ENEMY_DIR := "res://data/enemies"
const ITEM_DIR := "res://data/items"
const LEVEL_DIR := "res://levels/configs"

var _saved: int = 0
var _failed: int = 0


func _initialize() -> void:
	for dir in [PLAYER_PATH.get_base_dir(), BALANCE_PATH.get_base_dir(), MEDALS_PATH.get_base_dir(), ENEMY_DIR, ITEM_DIR, LEVEL_DIR]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var medals := _make_medals()
	_save(medals, MEDALS_PATH)
	_save(_make_player(), PLAYER_PATH)
	_save(_make_balance(), BALANCE_PATH)
	var sentry := _make_sentry()
	var wisp := _make_wisp()
	var warden := _make_warden()
	_save(sentry, ENEMY_DIR + "/sentry.tres")
	_save(wisp, ENEMY_DIR + "/wisp.tres")
	_save(warden, ENEMY_DIR + "/warden.tres")
	_save(_make_shield_cell(), ITEM_DIR + "/shield_cell.tres")
	_save(_make_time_shard(), ITEM_DIR + "/time_shard.tres")
	_save(_make_wind_cell(), ITEM_DIR + "/wind_cell.tres")
	for i in 3:
		_save(_make_level(i + 1, medals), LEVEL_DIR + "/level_0%d.tres" % (i + 1))
	print("build_data: saved=%d failed=%d" % [_saved, _failed])
	quit(0 if _failed == 0 else 1)


func _save(res: Resource, path: String) -> void:
	var err := ResourceSaver.save(res, path)
	if err != OK:
		push_error("تعذّر حفظ %s: %s" % [path, error_string(err)])
		_failed += 1
	else:
		_saved += 1


func _make_medals() -> MedalTable:
	var table := MedalTable.new()
	table.gold_offset = 0.0
	table.silver_offset = 15.0
	table.bronze_offset = 30.0
	table.gold_name_ar = "ذهبي"
	table.silver_name_ar = "فضي"
	table.bronze_name_ar = "برونزي"
	table.none_name_ar = "أكملت"
	table.gold_color = Color(0.98, 0.75, 0.14)
	table.silver_color = Color(0.82, 0.87, 0.92)
	table.bronze_color = Color(0.82, 0.55, 0.3)
	table.none_color = Color(0.56, 0.66, 0.74)
	return table


func _make_player() -> PlayerConfig:
	var cfg := PlayerConfig.new()
	cfg.run_speed = 7.2
	cfg.ground_accel = 26.0
	cfg.ground_decel = 30.0
	cfg.air_control = 10.0
	cfg.jump_velocity = 6.8
	cfg.gravity_multiplier = 1.25
	cfg.coyote_time = 0.12
	cfg.jump_buffer = 0.12
	cfg.max_fall_speed = 38.0
	cfg.dash_speed = 16.0
	cfg.dash_duration = 0.15
	cfg.dash_cooldown = 1.1
	cfg.air_dashes = 1
	cfg.max_hearts = 3
	cfg.invulnerability_time = 1.2
	cfg.knockback_force = 7.5
	cfg.hurt_shake = 0.45
	cfg.max_shields = 2
	cfg.grapple_range = 55.0
	cfg.grapple_aim_assist_deg = 14.0
	cfg.grapple_tangent_accel = 12.0
	cfg.grapple_damping = 0.05
	cfg.grapple_reel_in = 6.0
	cfg.grapple_reel_out = 8.0
	cfg.grapple_release_boost = 0.06
	cfg.grapple_fov_kick_time = 0.25
	cfg.grapple_fov_kick = 8.0
	cfg.grapple_max_rope = 60.0
	cfg.grapple_blocked_timeout = 0.25
	cfg.grapple_rope_segments = 12
	cfg.max_speed = 28.0
	cfg.mouse_sensitivity = 0.0022
	cfg.camera_distance = 5.0
	cfg.pitch_min = -65.0
	cfg.pitch_max = 55.0
	cfg.camera_pivot_height = 1.2
	return cfg


func _make_balance() -> BalanceConfig:
	var cfg := BalanceConfig.new()
	cfg.enemy_speed_multiplier = 1.0
	cfg.enemy_damage_multiplier = 1.0
	cfg.enemy_sight_multiplier = 1.0
	cfg.time_bonus_multiplier = 1.0
	cfg.fall_penalty_multiplier = 1.0
	return cfg


func _make_sentry() -> EnemyConfig:
	var cfg := EnemyConfig.new()
	cfg.kind = EnemyConfig.Kind.SENTRY
	cfg.display_name_ar = "المرصد"
	cfg.accent_color = Color(1.0, 0.35, 0.3)
	cfg.move_mode = EnemyConfig.MoveMode.ROTATE
	cfg.move_speed = 0.0
	cfg.rotate_speed_deg = 26.0
	cfg.sight_range = 20.0
	cfg.telegraph_time = 0.35
	cfg.attack_cooldown = 1.7
	cfg.damage = 1
	cfg.projectile_speed = 14.0
	cfg.projectile_lifetime = 3.0
	return cfg


func _make_wisp() -> EnemyConfig:
	var cfg := EnemyConfig.new()
	cfg.kind = EnemyConfig.Kind.WISP
	cfg.display_name_ar = "الشبح"
	cfg.accent_color = Color(0.78, 0.5, 1.0)
	cfg.move_mode = EnemyConfig.MoveMode.STATIC
	cfg.move_speed = 9.0
	cfg.sight_range = 9.0
	cfg.telegraph_time = 0.28
	cfg.attack_cooldown = 8.0
	cfg.damage = 1
	cfg.explode_radius = 1.4
	cfg.respawn_time = 8.0
	return cfg


func _make_warden() -> EnemyConfig:
	var cfg := EnemyConfig.new()
	cfg.kind = EnemyConfig.Kind.WARDEN
	cfg.display_name_ar = "الحارس"
	cfg.accent_color = Color(1.0, 0.55, 0.2)
	cfg.move_mode = EnemyConfig.MoveMode.PATROL
	cfg.move_speed = 2.4
	cfg.sight_range = 12.0
	cfg.telegraph_time = 0.6
	cfg.attack_cooldown = 3.0
	cfg.damage = 0
	cfg.push_range = 7.0
	cfg.push_angle_deg = 60.0
	cfg.push_force = 12.0
	cfg.push_height = 1.0
	return cfg


func _make_shield_cell() -> ItemConfig:
	var cfg := ItemConfig.new()
	cfg.kind = ItemConfig.Kind.SHIELD_CELL
	cfg.display_name_ar = "خلية الدرع"
	cfg.description_ar = "تمتص إصابة واحدة كاملة، بحد أقصى خليتان."
	cfg.accent_color = Color(0.42, 0.9, 1.0)
	cfg.icon_text = "◆"
	cfg.permanent = false
	cfg.respawn_time = 25.0
	cfg.max_shields = 2
	cfg.pickup_radius = 1.6
	cfg.spin_speed = 80.0
	return cfg


func _make_time_shard() -> ItemConfig:
	var cfg := ItemConfig.new()
	cfg.kind = ItemConfig.Kind.TIME_SHARD
	cfg.display_name_ar = "شظية الوقت"
	cfg.description_ar = "تضيف 8 ثوانٍ إلى وقت العاصفة، وتختفي نهائيًا."
	cfg.accent_color = Color(0.5, 0.98, 0.72)
	cfg.icon_text = "✦"
	cfg.permanent = true
	cfg.respawn_time = 25.0
	cfg.time_bonus = 8.0
	cfg.pickup_radius = 1.6
	cfg.spin_speed = 120.0
	return cfg


func _make_wind_cell() -> ItemConfig:
	var cfg := ItemConfig.new()
	cfg.kind = ItemConfig.Kind.WIND_CELL
	cfg.display_name_ar = "خلية الريح"
	cfg.description_ar = "تعيد الاندفاع فورًا وتمنح سرعة ×1.15 لثلاث ثوانٍ."
	cfg.accent_color = Color(0.72, 0.86, 1.0)
	cfg.icon_text = "≈"
	cfg.permanent = false
	cfg.respawn_time = 20.0
	cfg.wind_boost_time = 3.0
	cfg.wind_speed_multiplier = 1.15
	cfg.pickup_radius = 1.6
	cfg.spin_speed = 100.0
	return cfg


func _make_level(index: int, medals: MedalTable) -> LevelConfig:
	var cfg := LevelConfig.new()
	cfg.index = index
	match index:
		1:
			cfg.display_name_ar = "الأبراج المهدّمة"
			cfg.tagline_ar = "تعلّم الخطّاف بين أبراج متقاربة."
			cfg.time_limit = 110.0
			cfg.par_time = 55.0
		2:
			cfg.display_name_ar = "حقول العواصف"
			cfg.tagline_ar = "تأرجح طويل فوق الفراغ، وأشباح تحاصر الهواء."
			cfg.time_limit = 130.0
			cfg.par_time = 70.0
		_:
			cfg.display_name_ar = "قلب الإعصار"
			cfg.tagline_ar = "مسار مركّب وحرّاس يدفعونك عن المسار."
			cfg.time_limit = 150.0
			cfg.par_time = 85.0
	cfg.scene_path = "res://levels/level_0%d.tscn" % index
	cfg.required_cores = 3
	cfg.fall_time_penalty = 3.0
	cfg.kill_height = -30.0
	cfg.medal_table = medals
	return cfg
