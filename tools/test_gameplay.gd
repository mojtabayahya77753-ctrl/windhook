extends Node
## اختبار اللعب الشامل: حسابات الخطّاف، حبل حقيقي مع لاعب وكاميرا ومرساة،
## ثم تحميل مستوى 1 والتحقق من عقوده (وقت، لاعب، نوى، أعداء، بوابة، HUD).
## يطبع checks=N ok:true عند النجاح، ويخرج بالرمز 1 عند أي فشل.

const PLAYER_SCENE := "res://scenes/player/player.tscn"
const ANCHOR_SCENE := "res://scenes/grapple_anchor.tscn"

var _checks: int = 0
var _failures: Array[String] = []
var _done: bool = false
var _stage: String = "init"

var _player: Player
var _hook: GrappleHook
var _anchor: Area3D
var _world: Node3D
var _released_speed: float = -1.0
var _released_count: int = 0
var _blocked_count: int = 0


func _ready() -> void:
	_watchdog()
	_stage = "grapple_math"
	_test_grapple_math()
	_stage = "grapple_hook"
	await _test_grapple_hook()
	_stage = "level"
	await _test_level()
	_done = true
	for message in _failures:
		print("  ✗ ", message)
	var ok := _failures.is_empty()
	print("checks=%d failed=%d ok=%s" % [_checks, _failures.size(), str(ok)])
	get_tree().quit(0 if ok else 1)


func _watchdog() -> void:
	var waited := 0.0
	while not _done and waited < 40.0:
		await get_tree().create_timer(0.25).timeout
		waited += 0.25
	if not _done:
		print("test_gameplay: timeout في المرحلة «%s» — checks=%d" % [_stage, _checks])
		get_tree().quit(2)


# ------------------------------------------------------------------ helpers

func _check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(message)


func _near(value: float, expected: float, tolerance: float, message: String) -> void:
	_checks += 1
	if absf(value - expected) > tolerance:
		_failures.append("%s (القيمة %.4f، المتوقع %.4f ± %.4f)" % [message, value, expected, tolerance])


func _vec_near(value: Vector3, expected: Vector3, tolerance: float, message: String) -> void:
	_near(value.x, expected.x, tolerance, message + " [x]")
	_near(value.y, expected.y, tolerance, message + " [y]")
	_near(value.z, expected.z, tolerance, message + " [z]")


# ------------------------------------------------------------------ math

func _test_grapple_math() -> void:
	var cfg: PlayerConfig = DataDB.player()
	# الأرقام السبعة الحرجة للخطّاف كما في القسم 4 من المواصفات.
	_near(cfg.grapple_range, 55.0, 0.001, "مدى الخطّاف 55 م")
	_near(cfg.grapple_aim_assist_deg, 14.0, 0.001, "مساعدة التصويب 14°")
	_near(cfg.grapple_tangent_accel, 12.0, 0.001, "تسارع مماسي 12 م/ث²")
	_near(cfg.grapple_damping, 0.05, 0.0001, "تخميد 0.05/ث")
	_near(cfg.grapple_reel_in, 6.0, 0.001, "لف الحبل 6 م/ث")
	_near(cfg.grapple_reel_out, 8.0, 0.001, "إرخاء الحبل 8 م/ث")
	_near(cfg.grapple_release_boost, 0.06, 0.0001, "دفعة التحرير 6%")
	_near(cfg.grapple_fov_kick_time, 0.25, 0.0001, "ركلة FOV 0.25 ث")
	_near(cfg.grapple_blocked_timeout, 0.25, 0.0001, "مهلة الحجب 0.25 ث")
	_check(cfg.grapple_rope_segments == 12, "الحبل يجب أن يُرسم بـ 12 مقطعًا")
	_check(cfg.grapple_max_rope > 55.0 and cfg.grapple_max_rope <= 60.0, "طول الحبل الأقصى يجب أن يكون بين 55 و60")
	_near(cfg.max_speed, 28.0, 0.001, "السرعة القصوى 28 م/ث")

	# pick_target
	var origin := Vector3.ZERO
	var fwd := Vector3(0, 0, -1)
	_check(GrappleMath.pick_target(origin, fwd, [Vector3(0, 0, -20)], 55.0, 14.0) == 0, "هدف أمام اللاعب داخل المدى يجب أن يُلتقط")
	_check(GrappleMath.pick_target(origin, fwd, [Vector3(0, 0, -70)], 55.0, 14.0) == -1, "هدف خارج المدى يجب ألا يُلتقط")
	_check(GrappleMath.pick_target(origin, fwd, [Vector3(30, 0, -20)], 55.0, 14.0) == -1, "هدف خارج مخروط 14° يجب ألا يُلتقط")
	var edge := Vector3(sin(deg_to_rad(13.0)), 0, -cos(deg_to_rad(13.0))) * 20.0
	_check(GrappleMath.pick_target(origin, fwd, [edge], 55.0, 14.0) == 0, "هدف على 13° يجب أن يُلتقط (هامش)")
	var wide := Vector3(sin(deg_to_rad(20.0)), 0, -cos(deg_to_rad(20.0))) * 20.0
	_check(GrappleMath.pick_target(origin, fwd, [wide], 55.0, 14.0) == -1, "هدف على 20° يجب ألا يُلتقط")
	var tiny := Vector3(0.0, 0.0, -15.0)
	_check(GrappleMath.pick_target(origin, fwd, [Vector3(0.6, 0, -8), Vector3(1, 0, -20)], 55.0, 14.0) == 1, "الأصغر زاويةً يفوز على الأقرب")
	var tie := Vector3(2, 0, -20)
	_check(GrappleMath.pick_target(origin, fwd, [Vector3(0, 0, -30), tie], 55.0, 14.0) == 0, "عند تساوي الزاوية يفوز الأقرب")
	_check(GrappleMath.pick_target(origin, fwd, [], 55.0, 14.0) == -1, "بلا أهداف يرجع -1")
	_check(GrappleMath.pick_target(origin, Vector3.ZERO, [tiny], 55.0, 14.0) == -1, "اتجاه صفري يرجع -1")

	# constrain
	var anchor := Vector3(0, 10, 0)
	var inside := GrappleMath.constrain(Vector3(0, 5, 0), anchor, 6.0, Vector3(1, 0, 0))
	_check(inside["constrained"] == false, "داخل طول الحبل لا يُقيَّد")
	_vec_near(inside["position"], Vector3(0, 5, 0), 0.001, "الداخل لا يتغير موضعه")
	var outside := GrappleMath.constrain(Vector3(0, 20, 0), anchor, 6.0, Vector3(0, 3, 0))
	_check(outside["constrained"] == true, "خارج طول الحبل يُقيَّد")
	_near((outside["position"] as Vector3).distance_to(anchor), 6.0, 0.001, "الموضع المقيد على سطح الكرة")
	_vec_near(outside["velocity"], Vector3.ZERO, 0.001, "السرعة الشعاعية للخارج تُحذف")
	var inward := GrappleMath.constrain(Vector3(0, 20, 0), anchor, 6.0, Vector3(0, -4, 0))
	_near((inward["velocity"] as Vector3).length(), 4.0, 0.001, "السرعة إلى الداخل تبقى")
	var tangential := GrappleMath.constrain(Vector3(0, 20, 0), anchor, 6.0, Vector3(5, 0, 0))
	_near((tangential["velocity"] as Vector3).length(), 5.0, 0.001, "السرعة المماسية تبقى")

	# boost
	_near(GrappleMath.release_boost(Vector3(10, 0, 0), 0.06).x, 10.6, 0.0001, "دفعة التحرير +6%")
	_near(GrappleMath.release_boost(Vector3(10, 0, 0), 0.9).x, 15.0, 0.0001, "الدفعة تُقيَّد عند +50%")
	_near(GrappleMath.release_boost(Vector3(10, 0, 0), -1.0).x, 10.0, 0.0001, "الدفعة السالبة لا تُبطئ")

	# tangential_input
	var pos := Vector3(0, 5, 0)
	var accel := GrappleMath.tangential_input(Vector3.ZERO, pos, anchor, Vector3(1, 0, 0), 12.0, 0.1)
	_near(accel.x, 1.2, 0.0001, "التسارع المماسي = 12 × 0.1")
	_near(accel.y, 0.0, 0.0001, "التسارع المماسي لا يزيد الشعاع")
	var radial_wish := GrappleMath.tangential_input(Vector3.ZERO, pos, anchor, Vector3(0, 1, 0), 12.0, 0.1)
	_near(radial_wish.length(), 0.0, 0.0001, "رغبة شعاعية لا تضيف تسارعًا")
	var mixed := GrappleMath.tangential_input(Vector3.ZERO, pos, anchor, Vector3(1, 1, 0), 12.0, 0.1)
	_near(mixed.length(), 1.2, 0.0001, "المركبة الشعاعية تُزال من الرغبة")

	# damp / clamp / finite
	_near(GrappleMath.damp(Vector3(10, 0, 0), 0.05, 1.0).x, 9.5, 0.0001, "تخميد 0.05 يبقي 95% في ثانية")
	_near(GrappleMath.damp(Vector3(10, 0, 0), 50.0, 1.0).x, 0.0, 0.0001, "التخميد لا يقلب الإشارة")
	_near(GrappleMath.clamp_speed(Vector3(100, 0, 0), 28.0).length(), 28.0, 0.0001, "السرعة تُقيَّد عند 28")
	_near(GrappleMath.clamp_speed(Vector3(3, 0, 0), 28.0).length(), 3.0, 0.0001, "السرعة الأقل تبقى")
	_near(GrappleMath.clamp_speed(Vector3.ZERO, 28.0).length(), 0.0, 0.0001, "الصفر لا ينتج NaN")
	_check(not GrappleMath.is_finite_vec(Vector3(NAN, 0, 0)), "NaN يُكتشف")
	_check(not GrappleMath.is_finite_vec(Vector3(0, INF, 0)), "INF يُكتشف")
	_check(GrappleMath.is_finite_vec(Vector3(1, 2, 3)), "القيم الطبيعية تُقبل")
	_check(GrappleMath.rope_exceeded(Vector3(0, 61, 0), Vector3.ZERO, 60.0), "61 م تتجاوز الحبل")
	_check(not GrappleMath.rope_exceeded(Vector3(0, 59, 0), Vector3.ZERO, 60.0), "59 م داخل الحبل")


# ------------------------------------------------------------------ hook

func _test_grapple_hook() -> void:
	_world = Node3D.new()
	_world.name = "HookWorld"
	add_child(_world)

	_player = (load(PLAYER_SCENE) as PackedScene).instantiate() as Player
	_world.add_child(_player)
	_player.global_position = Vector3.ZERO
	# نعطّل فيزياء اللاعب أثناء الاختبار حتى لا تفك الحبل تلقائيًا (الالتقاط "مضغوط").
	_player.set_physics_process(false)

	_anchor = (load(ANCHOR_SCENE) as PackedScene).instantiate() as Area3D
	_world.add_child(_anchor)
	var cam := _player.get_node("CameraPivot/SpringArm3D/Camera3D") as Camera3D
	_check(cam != null, "اللاعب يملك كاميرا")
	if cam != null:
		# نضع المرساة على محور نظر الكاميرا تمامًا: زاوية 0°.
		_anchor.global_position = cam.global_position + (-cam.global_basis.z) * 20.0

	await get_tree().physics_frame
	await get_tree().physics_frame

	_hook = _player.get_node("GrappleHook") as GrappleHook
	_check(_hook != null, "اللاعب يملك عقدة GrappleHook")
	if _hook == null:
		return
	_hook.released.connect(_on_released)
	_hook.blocked.connect(_on_blocked)

	_check(get_tree().get_nodes_in_group("grappleable").size() >= 1, "المرساة تنضم لمجموعة grappleable")

	_hook.update_hover()
	_check(_hook.has_valid_target(), "التصويب يجد مرساة أمام الكاميرا")
	_check(_hook.get_hover_target() == _anchor, "الهدف المختار هو المرساة الصحيحة")

	# 1) التقاط: طول الحبل = مسافة الإرفاق
	_check(_hook.try_attach(), "try_attach ينجح أمام مرساة صالحة")
	_check(_hook.is_attached(), "الحبل مُعلَّق بعد الالتقاط")
	var distance := _player.global_position.distance_to(_anchor.global_position)
	_near(_hook.get_rope_length(), distance, 0.01, "طول الحبل = مسافة الالتقاط")
	_check(_hook.get_rope_length() >= 1.0, "طول الحبل لا يقل عن متر واحد")

	# 2) اللف والإرخاء بمعدل 6/8 م/ث
	var before := _hook.get_rope_length()
	Input.action_press(&"reel_in")
	_hook.physics_step(0.1, Vector3.ZERO)
	Input.action_release(&"reel_in")
	_near(before - _hook.get_rope_length(), 0.6, 0.01, "اللف يقلل الحبل 6 م/ث")
	var reeled := _hook.get_rope_length()
	Input.action_press(&"reel_out")
	_hook.physics_step(0.1, Vector3.ZERO)
	Input.action_release(&"reel_out")
	_near(_hook.get_rope_length() - reeled, 0.8, 0.01, "الإرخاء يزيد الحبل 8 م/ث")

	# 3) التحكم المماسي (12 م/ث²) والتخميد
	_player.velocity = Vector3.ZERO
	_hook.physics_step(0.1, Vector3(1, 0, 0))
	_near(_player.velocity.x, 1.2 * 0.995, 0.01, "التحكم المماسي يضيف 12 × 0.1")
	_near(_player.velocity.y, 0.0, 0.01, "التحكم المماسي لا يدفع شعاعيًا")

	# 4) لا دفع: الحبل يمنع التمدد ولا يدفع اللاعب بعيدًا
	var point := _anchor.global_position
	var outward := (_player.global_position - point).normalized()
	var tangent_vec := Vector3.RIGHT - outward * Vector3.RIGHT.dot(outward)
	tangent_vec = tangent_vec.normalized()
	_player.global_position = point + outward * (_hook.get_rope_length() + 5.0)
	_player.velocity = outward * 10.0 + tangent_vec * 3.0
	_hook.post_move(0.016)
	_near(_player.global_position.distance_to(point), _hook.get_rope_length(), 0.02, "post_move يعيد اللاعب لسطح الحبل")
	_near(_player.velocity.dot(outward), 0.0, 0.02, "الحبل يحذف السرعة الشعاعية (لا دفع)")
	_near(_player.velocity.length(), 3.0, 0.05, "الحبل يحفظ السرعة المماسية")

	# 5) سقف السرعة وغياب NaN
	_player.velocity = Vector3(100, 0, 0)
	_hook.post_move(0.016)
	_check(_player.velocity.length() <= 28.001, "السرعة القصوى لا تتجاوز 28")
	_check(GrappleMath.is_finite_vec(_player.velocity), "السرعة تبقى أرقامًا منتهية")

	# 6) حبل 12 مقطعًا: 13 رأسًا لخط واحد
	_hook.call("_draw_rope", Vector3.ZERO, Vector3(0, 5, 0))
	var mesh := _hook.get_node("RopeMesh") as MeshInstance3D
	var arrays := (mesh.mesh as ImmediateMesh).surface_get_arrays(0)
	var verts := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
	_check(verts.size() == 13, "الحبل 12 مقطعًا = 13 رأسًا (وُجد %d)" % verts.size())

	# 7) التحرير بدفعة +6% مع إشارة
	_player.velocity = Vector3(10, 0, 0)
	_released_speed = -1.0
	_hook.release(true)
	_near(_player.velocity.x, 10.6, 0.01, "التحرير الحقيقي يضيف 6%")
	_check(not _hook.is_attached(), "الحبل ينفك بعد release")
	_check(_released_count == 1, "إشارة released تُطلق مرة")
	_near(_released_speed, 10.6, 0.01, "الإشارة تحمل السرعة بعد الدفعة")

	# 8) الفك التلقائي عند تجاوز 60 م
	_check(_hook.try_attach(), "إعادة الالتقاط بعد التحرير")
	_player.global_position = _anchor.global_position + Vector3(0, 0, -61.0)
	_hook.physics_step(0.016, Vector3.ZERO)
	_check(not _hook.is_attached(), "الحبل ينفك تلقائيًا بعد 60 م")

	# 9) NaN لا يسرب سرعة فاسدة
	_player.global_position = Vector3.ZERO
	_player.velocity = Vector3.ZERO
	_check(_hook.try_attach(), "إعادة الالتقاط قبل اختبار NaN")
	_player.velocity = Vector3(NAN, NAN, NAN)
	_hook.physics_step(0.016, Vector3.ZERO)
	_check(not _hook.is_attached(), "السرعة الفاسدة تفك الحبل")
	_check(_player.velocity == Vector3.ZERO, "السرعة تُصفَّر عند NaN")

	# 10) الفك التلقائي عند الحجب 0.25 ث
	_player.global_position = Vector3.ZERO
	_player.velocity = Vector3.ZERO
	_check(_hook.try_attach(), "إعادة الالتقاط قبل اختبار الحجب")
	var wall := StaticBody3D.new()
	wall.name = "TestWall"
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(20, 20, 1)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(0, 4, -9)
	_world.add_child(wall)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_blocked_count = 0
	var steps := 0
	while _hook.is_attached() and steps < 40:
		_hook.physics_step(0.02, Vector3.ZERO)
		steps += 1
	_check(not _hook.is_attached(), "الحبل ينفك تلقائيًا عند الحجب")
	_check(_blocked_count >= 1, "إشارة blocked تُطلق عند الحجب")
	_check(steps >= 13 and steps <= 20, "الحجب يستغرق 0.25 ث تقريبًا (%d خطوة × 0.02)" % steps)

	# 11) بلا هدف صالح: try_attach يفشل
	wall.queue_free()
	_anchor.queue_free()
	await get_tree().process_frame
	await get_tree().physics_frame
	_hook.update_hover()
	_check(not _hook.has_valid_target(), "لا هدف بعد إزالة المراسي")
	_check(not _hook.try_attach(), "try_attach يفشل بلا هدف")

	_world.queue_free()
	await get_tree().process_frame


func _on_released(speed: float) -> void:
	_released_count += 1
	_released_speed = speed


func _on_blocked() -> void:
	_blocked_count += 1


# ------------------------------------------------------------------ level

func _test_level() -> void:
	var packed := load("res://levels/level_01.tscn") as PackedScene
	_check(packed != null, "مشهد level_01 يُحمَّل")
	if packed == null:
		return
	var level := packed.instantiate()
	add_child(level)
	await get_tree().physics_frame
	await get_tree().physics_frame

	_check(level.get("is_running") == true, "المستوى يبدأ بالتشغيل")
	_near(float(level.get("time_left")), 110.0, 1.0, "وقت مستوى 1 = 110 ث")
	_check(level.get("is_finished") == false, "المستوى غير منتهٍ في البداية")
	_near(float(level.get("elapsed")), 0.0, 2.0, "العداد يبدأ من الصفر")

	var player := level.get("player") as Player
	_check(player != null and is_instance_valid(player), "اللاعب يُنشأ داخل المستوى")
	if player != null:
		_check(player.is_in_group("player"), "اللاعب في مجموعة player")
		_check(player.grapple != null, "لاعب المستوى يملك خطّافًا جاهزًا")
		_check(int(level.get("cores_required")) == 3, "المستوى يطلب 3 نوى")

	var cores := level.get_node_or_null("Cores")
	var core_count := 0
	if cores != null:
		for child in cores.get_children():
			var script := child.get_script() as Script
			if script != null and script.resource_path.ends_with("core.gd") and not script.resource_path.ends_with("core_spawn.gd"):
				core_count += 1
	_check(core_count == 3, "3 نوى عاصفة تُنشأ (وُجدت %d)" % core_count)
	var enemy_spawns := level.get_node_or_null("EnemySpawns")
	_check(enemy_spawns != null and enemy_spawns.get_child_count() >= 1, "نقاط أعداء موجودة")
	var enemies := get_tree().get_nodes_in_group("enemies")
	_check(enemies.size() >= 1, "عدو واحد على الأقل نشط في العالم")
	var gate := level.get_node_or_null("Goal")
	_check(gate != null, "بوابة الهدف موجودة")
	if gate != null:
		_check(gate.get("is_open") == false, "البوابة مقفلة قبل جمع النوى")
	var hud := level.get_node_or_null("HUD")
	_check(hud != null, "HUD مبني داخل المستوى")

	# مسار كامل داخل مستوى 1: نوى ← فتح البوابة ← نقطة تفتيش ← نتيجة.
	await _traverse_level(level, player, gate, "L1")

	level.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

	# نفس المسار الكامل في المستويين 2 و3: لا يكفي أن يُحمَّلا، يجب أن يُلعَبا حتى البوابة.
	for path in ["res://levels/level_02.tscn", "res://levels/level_03.tscn"]:
		var other_packed := load(path) as PackedScene
		_check(other_packed != null, "%s يُحمَّل" % path.get_file())
		if other_packed == null:
			continue
		var other := other_packed.instantiate()
		add_child(other)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var label := "L%d" % int(other.get("config").index)
		_check(other.get("player") != null, "%s: اللاعب يُنشأ" % label)
		await _traverse_level(other, other.get("player") as Player, other.get_node_or_null("Goal"), label)
		other.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame

	# نفاد الوقت يفشل المستوى ويكتب النتيجة (على نسخة جديدة كي لا يتعارض مع المسار الناجح)
	var timeout_level := packed.instantiate()
	add_child(timeout_level)
	await get_tree().physics_frame
	await get_tree().physics_frame
	timeout_level.set("time_left", 0.01)
	await get_tree().physics_frame
	await get_tree().process_frame
	_check(timeout_level.get("is_finished") == true, "نفاد الوقت ينهي المستوى")
	_check(timeout_level.get("is_running") == false, "المستوى يتوقف بعد الفشل")

	timeout_level.queue_free()
	await get_tree().process_frame


## يمشي داخل المستوى كما يفعل لاعب حقيقي: يجمع النوى الثلاث، يمرّ بنقطة تفتيش، يعبر البوابة.
## الأعداء تُجمَّد معالجتهم لأن هذا اختبار منطق التقدّم لا اختبار قتال (القتال مغطى في فحوص أخرى).
func _traverse_level(level: Node, player: Player, gate: Node, label: String) -> void:
	if player == null or gate == null:
		_check(false, "%s: لاعب أو بوابة مفقودة" % label)
		return
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy):
			(enemy as Node).process_mode = Node.PROCESS_MODE_DISABLED

	var snapshot := {
		"times": SaveManager.best_times.duplicate(true),
		"medals": SaveManager.best_medals.duplicate(true),
		"unlocked": SaveManager.unlocked,
		"current": SaveManager.current_level,
	}
	var result_box: Array[Dictionary] = []
	level.connect("level_finished", func(data: Dictionary) -> void: result_box.append(data))

	var cores: Array[StormCore] = []
	for child in level.get_node("Cores").get_children():
		if child is StormCore:
			cores.append(child as StormCore)
	_check(cores.size() == 3, "%s: ٣ نوى جاهزة للمسار الكامل" % label)

	for i in cores.size():
		var core := cores[i]
		if not is_instance_valid(core):
			_check(false, "%s: النواة %d اختفت قبل جمعها" % [label, i + 1])
			continue
		player.velocity = Vector3.ZERO
		player.global_position = core.global_position
		await get_tree().physics_frame
		await get_tree().physics_frame
		_check(int(level.get("cores_collected")) == i + 1, "%s: التقاط النواة %d يزيد العدّاد" % [label, i + 1])
		if i < cores.size() - 1:
			_check(not bool(gate.get("is_open")), "%s: البوابة تبقى مقفلة قبل النواة الأخيرة" % label)
	_check(bool(gate.get("is_open")), "%s: جمع 3 نوى يفتح البوابة" % label)

	# نقاط التفتيش: في بعض المستويات تقع نواة فوق نقطة تفتيش، فتُفعَّل أثناء عبور النوى.
	# نختبر القاعدة الحقيقية: أعلى ترتيب غير نشط يُفعَّل عند لمسه، والرجوع لا يُرجع الترتيب.
	var checkpoints := level.get_node_or_null("Checkpoints")
	var orders: Array[int] = []
	var by_order: Dictionary = {}
	if checkpoints != null:
		for child in checkpoints.get_children():
			if child is Checkpoint:
				var cp_order := int((child as Checkpoint).order)
				orders.append(cp_order)
				by_order[cp_order] = child
	orders.sort()
	_check(orders.size() >= 2, "%s: نقطتا تفتيش على الأقل (%d)" % [label, orders.size()])
	if orders.size() >= 2:
		var base_order := int(level.get("_active_order"))
		var next_order := -1
		for cp_order in orders:
			if cp_order > base_order:
				next_order = cp_order
				break
		if next_order == -1:
			_check(base_order == orders[orders.size() - 1], "%s: كل النقاط فُعّلت أثناء العبور" % label)
		else:
			var target := by_order[next_order] as Node3D
			player.velocity = Vector3.ZERO
			player.global_position = target.global_position + Vector3.UP * 0.6
			await get_tree().physics_frame
			await get_tree().physics_frame
			_check(int(level.get("_active_order")) == next_order, "%s: نقطة التفتيش %d تصبح النشطة" % [label, next_order])
			var respawn: Transform3D = level.get("_active_checkpoint")
			_check(respawn.origin.distance_to(target.global_position) < 0.2, "%s: نقطة التفتيش %d تصبح نقطة العودة" % [label, next_order])

			# لمس نقطة أقدم لا يتراجع بالترتيب المحفوظ
			player.global_position = (by_order[1] as Node3D).global_position + Vector3.UP * 0.6
			await get_tree().physics_frame
			await get_tree().physics_frame
			_check(int(level.get("_active_order")) == next_order, "%s: نقطة تفتيش أقدم لا تُرجع الترتيب" % label)

	player.velocity = Vector3.ZERO
	player.global_position = (gate as Node3D).global_position
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().process_frame
	_check(bool(level.get("is_finished")), "%s: عبور البوابة ينهي المستوى" % label)
	_check(not result_box.is_empty(), "%s: إشارة level_finished تُطلق" % label)
	if not result_box.is_empty():
		var result := result_box[0]
		_check(bool(result.get("success")), "%s: النتيجة success=true" % label)
		_check(float(result.get("elapsed")) >= 0.0, "%s: النتيجة تحمل زمنًا صالحًا" % label)
		_check(String(result.get("medal_name")) != "", "%s: النتيجة تحمل اسم ميدالية" % label)
		_check(int(result.get("level_index")) == int(level.get("config").index), "%s: النتيجة تخص المستوى الصحيح" % label)
		_check(level.get("_result_layer") != null, "%s: شاشة النتيجة تُبنى بعد العبور" % label)
	_check(SaveManager.best_time(int(level.get("config").index)) >= 0.0, "%s: أفضل زمن محفوظ" % label)

	# نعيد الحفظ كما كان كي لا يلوّث الاختبار تقدّم اللاعب الحقيقي
	SaveManager.best_times = snapshot["times"]
	SaveManager.best_medals = snapshot["medals"]
	SaveManager.unlocked = int(snapshot["unlocked"])
	SaveManager.current_level = int(snapshot["current"])
	SaveManager.save_progress()
