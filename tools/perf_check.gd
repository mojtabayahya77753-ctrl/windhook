extends Node
## قياس الأداء تحليليًا: يُنشئ كل مستوى فعليًا (لاعب + أعداء + نوى + أدوات + HUD)
## ثم يحسب عدد نداءات الرسم وعدد المثلثات من الشبكات الحقيقية في المشهد.
## في الوضع headless لا يرسم المحرك شيئًا، لذلك لا يُقاس زمن الإطار — يُقاس الحمل فقط.
## يُجمَّد المستوى قبل العدّ كي لا يتغير الرقم حسب لحظة وميض إنذار أو مقذوف في الجو:
## نفس النتيجة في كل تشغيل، لكن الوميض اللحظي والمقذوفات غير محسوبين (وهم أصغر من هامش الميزانية).

const LEVELS: Array[String] = [
	"res://levels/level_01.tscn",
	"res://levels/level_02.tscn",
	"res://levels/level_03.tscn",
]
const MAX_DRAW_CALLS: int = 350
const MAX_TRIANGLES: int = 250_000
const MAX_LOAD_MS: float = 1500.0

var _failures: Array[String] = []
var _done: bool = false


func _ready() -> void:
	_watchdog()
	var total_draws := 0
	var total_tris := 0
	var lines: Array[String] = []
	for path in LEVELS:
		var stats := await _measure(path)
		total_draws += int(stats["draw_calls"])
		total_tris += int(stats["triangles"])
		lines.append("%s draw_calls=%d triangles=%d meshes=%d controls=%d load_ms=%.1f" % [
			path.get_file(), int(stats["draw_calls"]), int(stats["triangles"]),
			int(stats["meshes"]), int(stats["controls"]), float(stats["load_ms"]),
		])
	_done = true
	for line in lines:
		print("  ✓ ", line)
	for message in _failures:
		print("  ✗ ", message)
	print("levels=%d max_draw_calls=%d max_triangles=%d total_draw_calls=%d total_triangles=%d failed=%d" % [
		LEVELS.size(), MAX_DRAW_CALLS, MAX_TRIANGLES, total_draws, total_tris, _failures.size(),
	])
	print("note: headless لا يقيس زمن الإطار؛ الأرقام أعلاه حمل هندسي فعلي من المشاهد المُنشأة.")
	get_tree().quit(0 if _failures.is_empty() else 1)


func _watchdog() -> void:
	var waited := 0.0
	while not _done and waited < 60.0:
		await get_tree().create_timer(0.25).timeout
		waited += 0.25
	if not _done:
		print("perf_check: timeout")
		get_tree().quit(2)


func _measure(path: String) -> Dictionary:
	var stats := {"draw_calls": 0, "triangles": 0, "meshes": 0, "controls": 0, "load_ms": 0.0}
	if not ResourceLoader.exists(path):
		_failures.append("مشهد مفقود: %s" % path)
		return stats
	var started := Time.get_ticks_msec()
	var packed := load(path) as PackedScene
	if packed == null:
		_failures.append("مشهد لا يُحمَّل: %s" % path)
		return stats
	var level := packed.instantiate()
	if level == null:
		_failures.append("مشهد لا يُنشأ: %s" % path)
		return stats
	# نُجمّد المعالجة قبل الإدخال: _ready يعمل ويُنشئ الأعداء والنوى، لكن لا يدور منطق
	# اللعب بعدها — فالقياس لا يتأثر بلحظة وميض إنذار أو مقذوف في الجو (نفس الرقم كل تشغيل).
	level.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(level)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().process_frame
	stats["load_ms"] = float(Time.get_ticks_msec() - started)

	await get_tree().process_frame

	var counters := {"draw_calls": 0, "triangles": 0, "meshes": 0, "controls": 0}
	_count_node(level, true, counters)
	stats["draw_calls"] = counters["draw_calls"]
	stats["triangles"] = counters["triangles"]
	stats["meshes"] = counters["meshes"]
	stats["controls"] = counters["controls"]

	if int(stats["draw_calls"]) > MAX_DRAW_CALLS:
		_failures.append("%s: نداءات الرسم %d > %d" % [path.get_file(), int(stats["draw_calls"]), MAX_DRAW_CALLS])
	if int(stats["triangles"]) > MAX_TRIANGLES:
		_failures.append("%s: المثلثات %d > %d" % [path.get_file(), int(stats["triangles"]), MAX_TRIANGLES])
	if float(stats["load_ms"]) > MAX_LOAD_MS:
		_failures.append("%s: التحميل %.0f مللي > %.0f" % [path.get_file(), float(stats["load_ms"]), MAX_LOAD_MS])

	level.queue_free()
	await get_tree().process_frame
	return stats


func _count_node(node: Node, parent_visible: bool, counters: Dictionary) -> void:
	var visible := parent_visible
	if node is CanvasItem:
		visible = visible and (node as CanvasItem).visible
	elif node is Node3D:
		visible = visible and (node as Node3D).visible
	if visible:
		if node is MeshInstance3D:
			var instance := node as MeshInstance3D
			var mesh := instance.mesh
			if mesh != null:
				counters["meshes"] += 1
				counters["draw_calls"] += maxi(1, mesh.get_surface_count())
				counters["triangles"] += _triangles(mesh)
		elif node is MultiMeshInstance3D:
			var multi := node as MultiMeshInstance3D
			if multi.multimesh != null:
				var mesh := multi.multimesh.mesh
				var per_instance := 0
				if mesh != null:
					per_instance = _triangles(mesh)
					counters["draw_calls"] += maxi(1, mesh.get_surface_count())
				else:
					counters["draw_calls"] += 1
				counters["triangles"] += per_instance * maxi(1, multi.multimesh.instance_count)
		elif node is GPUParticles3D:
			counters["draw_calls"] += 1
		elif node is Control:
			# كل Control مرئي يُحسب تقريبًا نداء رسم واحدًا (لوحات، نصوص، أشرطة).
			counters["controls"] += 1
			counters["draw_calls"] += 1
	for child in node.get_children():
		_count_node(child, visible, counters)


func _triangles(mesh: Mesh) -> int:
	var total := 0
	for surface in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(surface)
		if arrays.is_empty():
			continue
		var indices: Variant = arrays[Mesh.ARRAY_INDEX]
		if indices is PackedInt32Array and (indices as PackedInt32Array).size() >= 3:
			total += (indices as PackedInt32Array).size() / 3
			continue
		var verts: Variant = arrays[Mesh.ARRAY_VERTEX]
		if verts is PackedVector3Array:
			total += (verts as PackedVector3Array).size() / 3
	return total
