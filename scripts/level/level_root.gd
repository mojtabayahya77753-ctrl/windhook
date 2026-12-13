class_name LevelRoot
extends Node3D
## جذر المستوى: يقرأ LevelConfig، يولد اللاعب والأعداء والأدوات، يدير الوقت والنوى والبوابة.

const PLAYER_SCENE := "res://scenes/player/player.tscn"
const CORE_SCENE := "res://scenes/core/core.tscn"
const ITEM_SCENE := "res://scenes/items/item_pickup.tscn"
const SENTRY_SCENE := "res://scenes/enemies/sentry.tscn"
const WISP_SCENE := "res://scenes/enemies/wisp.tscn"
const WARDEN_SCENE := "res://scenes/enemies/warden.tscn"
const HUD_SCENE := "res://scenes/ui/hud.tscn"
const PAUSE_SCENE := "res://scenes/ui/pause.tscn"
const RESULT_SCENE := "res://scenes/ui/result.tscn"

signal level_finished(result: Dictionary)

## إعدادات هذا المستوى.
@export var config: LevelConfig
## مشهد اللاعب (اتركه فارغًا لاستخدام الافتراضي).
@export var player_scene: PackedScene

var player: Player
var elapsed: float = 0.0
var time_left: float = 0.0
var cores_collected: int = 0
var cores_required: int = 3
var is_running: bool = false
var is_finished: bool = false
var balance: BalanceConfig

var _hud: CanvasLayer
var _pause_layer: CanvasLayer
var _result_layer: CanvasLayer
var _gate: GoalGate
var _spawn: Marker3D
var _checkpoints: Array[Checkpoint] = []
var _active_checkpoint: Transform3D = Transform3D.IDENTITY
var _active_order: int = 0
var _bounds_warned: bool = false
var _message_timer: float = 0.0


func _ready() -> void:
	if config == null:
		config = DataDB.level(1)
	if config == null:
		push_error("LevelRoot: لا يوجد LevelConfig.")
		return
	balance = DataDB.balance()
	time_left = config.time_limit
	cores_required = config.required_cores
	_spawn = get_node_or_null("Spawn") as Marker3D
	_gate = get_node_or_null("Goal") as GoalGate
	if _gate != null:
		_gate.set_open(false)
		_gate.player_entered.connect(_on_goal_entered)
	_collect_checkpoints()
	_spawn_player()
	_spawn_cores()
	_spawn_enemies()
	_spawn_items()
	_build_ui()
	is_running = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_say("اجمع %d نوى عاصفة ثم اعبر البوابة" % cores_required)
	AudioManager.start_ambience()


func _exit_tree() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _physics_process(delta: float) -> void:
	if not is_running or is_finished:
		return
	elapsed += delta
	time_left = maxf(0.0, time_left - delta)
	if _hud != null and _hud.has_method("set_clock"):
		_hud.set_clock(time_left, elapsed, config.time_limit)
	_tick_checkpoints()
	_tick_fall()
	_tick_message(delta)
	if time_left <= 0.0:
		_fail_level("نفد وقت العاصفة")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") and not is_finished:
		toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"restart"):
		restart_level()
		get_viewport().set_input_as_handled()


# ------------------------------------------------------------------ spawning

func _spawn_player() -> void:
	var scene := player_scene
	if scene == null and ResourceLoader.exists(PLAYER_SCENE):
		scene = load(PLAYER_SCENE) as PackedScene
	if scene == null:
		push_error("LevelRoot: مشهد اللاعب غير موجود.")
		return
	player = scene.instantiate() as Player
	if player == null:
		return
	add_child(player)
	var start := Transform3D(Basis.IDENTITY, Vector3(0.0, 2.0, 0.0))
	if _spawn != null:
		start = _spawn.global_transform
	player.global_transform = start
	player.set_spawn(start)
	_active_checkpoint = start
	player.died.connect(_on_player_died)
	player.health_changed.connect(_on_health_changed)


func _spawn_cores() -> void:
	if not ResourceLoader.exists(CORE_SCENE):
		return
	var scene := load(CORE_SCENE) as PackedScene
	var container := get_node_or_null("Cores")
	if scene == null or container == null:
		return
	for node in find_children("*", "", true, false):
		if not (node is CoreSpawn):
			continue
		var marker := node as CoreSpawn
		var core := scene.instantiate() as StormCore
		if core == null:
			continue
		container.add_child(core)
		core.global_position = marker.global_position + Vector3.UP * marker.float_height
		core.core_id = marker.id
		core.set_pickup_radius(marker.pickup_radius)
		core.collected.connect(_on_core_collected)


func _spawn_enemies() -> void:
	var container := Node3D.new()
	container.name = "EnemiesRuntime"
	add_child(container)
	for node in find_children("*", "", true, false):
		if not (node is EnemySpawn):
			continue
		var marker := node as EnemySpawn
		if marker.config == null:
			continue
		var path := SENTRY_SCENE
		match marker.config.kind:
			EnemyConfig.Kind.WISP:
				path = WISP_SCENE
			EnemyConfig.Kind.WARDEN:
				path = WARDEN_SCENE
		if not ResourceLoader.exists(path):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var enemy := scene.instantiate() as EnemyBase
		if enemy == null:
			continue
		enemy.config = marker.config
		container.add_child(enemy)
		enemy.global_position = marker.global_position + Vector3.UP * marker.spawn_height
		var targets: Array[Vector3] = []
		for child in marker.get_children():
			if child is Node3D:
				targets.append((child as Node3D).global_position)
		enemy.patrol_targets = targets


func _spawn_items() -> void:
	if not ResourceLoader.exists(ITEM_SCENE):
		return
	var scene := load(ITEM_SCENE) as PackedScene
	var container := get_node_or_null("ItemSpawns")
	if scene == null or container == null:
		return
	for node in find_children("*", "", true, false):
		if not (node is ItemSpawn):
			continue
		var marker := node as ItemSpawn
		if marker.config == null:
			continue
		var item := scene.instantiate() as ItemPickup
		if item == null:
			continue
		item.config = marker.config
		container.add_child(item)
		item.global_position = marker.global_position + Vector3.UP * marker.float_height
		item.picked.connect(_on_item_picked)


func _collect_checkpoints() -> void:
	for node in find_children("*", "", true, false):
		if node is Checkpoint:
			_checkpoints.append(node as Checkpoint)
	_checkpoints.sort_custom(func(a: Checkpoint, b: Checkpoint) -> bool: return a.order < b.order)


# ------------------------------------------------------------------ gameplay

func _on_core_collected(_core: StormCore) -> void:
	cores_collected += 1
	AudioManager.play_sfx(&"core_pickup")
	if _hud != null and _hud.has_method("set_cores"):
		_hud.set_cores(cores_collected, cores_required)
	_say("نواة %d/%d" % [cores_collected, cores_required])
	if cores_collected >= cores_required:
		if _gate != null:
			_gate.set_open(true)
		AudioManager.play_sfx(&"gate_open")
		_say("البوابة مفتوحة! اعبر الآن")


func _on_item_picked(item: ItemPickup) -> void:
	var cfg := item.config
	if cfg == null or player == null:
		return
	match cfg.kind:
		ItemConfig.Kind.SHIELD_CELL:
			player.add_shields(1, cfg.max_shields)
			AudioManager.play_sfx(&"core_pickup", -2.0, 0.85)
			_say("خلية درع +1")
		ItemConfig.Kind.TIME_SHARD:
			var bonus := cfg.time_bonus
			if balance != null:
				bonus *= balance.time_bonus_multiplier
			time_left = minf(config.time_limit, time_left + bonus)
			AudioManager.play_sfx(&"time_shard")
			_say("شظية وقت +%.0f ث" % bonus)
		ItemConfig.Kind.WIND_CELL:
			player.apply_wind_boost(cfg.wind_boost_time)
			player.refill_dash()
			AudioManager.play_sfx(&"checkpoint", -2.0, 1.2)
			_say("خلية ريح: اندفاع جاهز وسرعة ×%.2f" % cfg.wind_speed_multiplier)


func _on_health_changed(hearts: int, shields: int) -> void:
	if _hud != null and _hud.has_method("set_health"):
		_hud.set_health(hearts, shields)


func _tick_checkpoints() -> void:
	if player == null or _checkpoints.is_empty():
		return
	for cp in _checkpoints:
		if cp.order <= _active_order:
			continue
		if player.global_position.distance_to(cp.global_position) <= cp.radius:
			_active_order = cp.order
			_active_checkpoint = cp.global_transform
			AudioManager.play_sfx(&"checkpoint", -2.0)
			_say("حفظ checkpoint %d" % cp.order)


func _tick_fall() -> void:
	if player == null or is_finished:
		return
	if player.global_position.y < config.kill_height:
		var penalty := config.fall_time_penalty
		if balance != null:
			penalty *= balance.fall_penalty_multiplier
		time_left = maxf(0.0, time_left - penalty)
		player.teleport_to(_active_checkpoint)
		if _hud != null and _hud.has_method("flash"):
			_hud.flash()
		_say("سقطت! -%.0f ث" % penalty)


func _tick_message(delta: float) -> void:
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0 and _hud != null and _hud.has_method("clear_message"):
			_hud.clear_message()


func _on_goal_entered(_p: Player) -> void:
	if is_finished:
		return
	if cores_collected < cores_required:
		_say("البوابة مقفلة: تحتاج %d نوى" % (cores_required - cores_collected))
		return
	_complete_level()


func _on_player_died() -> void:
	_fail_level("نفدت القلوب")


func _complete_level() -> void:
	if is_finished:
		return
	is_finished = true
	is_running = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var table: MedalTable = config.medal_table if config.medal_table != null else DataDB.medals()
	var medal := table.medal_for(elapsed, config.par_time)
	var record := SaveManager.record_result(config.index, elapsed, medal)
	AudioManager.play_sfx(&"win")
	var data := {
		"success": true,
		"elapsed": elapsed,
		"medal": medal,
		"medal_name": table.medal_name(medal),
		"medal_color": table.medal_color(medal),
		"best": record["best"],
		"prev_best": record["prev_best"],
		"new_best": record["new_best"],
		"level_index": config.index,
		"level_name": config.display_name_ar,
		"next_index": (config.index + 1) if config.index < SaveManager.LEVEL_COUNT else 0,
		"par_time": config.par_time,
	}
	level_finished.emit(data)
	_show_result(data)


func _fail_level(reason: String) -> void:
	if is_finished:
		return
	is_finished = true
	is_running = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioManager.play_sfx(&"lose")
	var data := {
		"success": false,
		"reason": reason,
		"elapsed": elapsed,
		"medal": MedalTable.Medal.NONE,
		"medal_name": "فشل",
		"medal_color": Color(1.0, 0.4, 0.35),
		"best": SaveManager.best_time(config.index),
		"prev_best": SaveManager.best_time(config.index),
		"new_best": false,
		"level_index": config.index,
		"level_name": config.display_name_ar,
		"next_index": 0,
		"par_time": config.par_time,
	}
	level_finished.emit(data)
	_show_result(data)


# ------------------------------------------------------------------ ui

func _build_ui() -> void:
	if ResourceLoader.exists(HUD_SCENE):
		var hud_scene := load(HUD_SCENE) as PackedScene
		if hud_scene != null:
			_hud = hud_scene.instantiate() as CanvasLayer
			if _hud != null:
				add_child(_hud)
				if _hud.has_method("bind"):
					_hud.bind(player)
				if _hud.has_method("set_cores"):
					_hud.set_cores(0, cores_required)
				if _hud.has_method("set_health") and player != null:
					_hud.set_health(player.hearts, player.shields)


func toggle_pause() -> void:
	if is_finished:
		return
	if get_tree().paused:
		get_tree().paused = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		AudioManager.duck_music(false)
		if _pause_layer != null:
			_pause_layer.queue_free()
			_pause_layer = null
	else:
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		AudioManager.duck_music(true)
		if ResourceLoader.exists(PAUSE_SCENE):
			var scene := load(PAUSE_SCENE) as PackedScene
			if scene != null:
				_pause_layer = scene.instantiate() as CanvasLayer
				if _pause_layer != null:
					add_child(_pause_layer)
					if _pause_layer.has_method("bind"):
						_pause_layer.bind(self)


func restart_level() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	AudioManager.stop_ambience()
	get_tree().reload_current_scene()


func _show_result(data: Dictionary) -> void:
	if _hud != null:
		_hud.visible = false
	if not ResourceLoader.exists(RESULT_SCENE):
		return
	var scene := load(RESULT_SCENE) as PackedScene
	if scene == null:
		return
	_result_layer = scene.instantiate() as CanvasLayer
	if _result_layer == null:
		return
	add_child(_result_layer)
	if _result_layer.has_method("setup"):
		_result_layer.call("setup", data)


func _say(text: String, duration: float = 2.4) -> void:
	if _hud != null and _hud.has_method("show_message"):
		_hud.show_message(text)
	_message_timer = duration
