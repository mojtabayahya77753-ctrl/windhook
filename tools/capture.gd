extends Node
## يلتقط لقطات الشاشة الحقيقية (نافذة فعلية، لا headless) إلى جذر المشروع:
## out_menu.png, out_level_select.png, out_level_1.png, out_level_2.png, out_level_3.png.
## التشغيل: godot --path . res://tools/capture.tscn

const SHOTS: Array[String] = ["out_menu.png", "out_level_select.png", "out_level_1.png", "out_level_2.png", "out_level_3.png"]

var _saved: Array[String] = []
var _done: bool = false


func _ready() -> void:
	_watchdog()
	DisplayServer.window_set_size(Vector2i(1280, 720))
	get_window().size = Vector2i(1280, 720)
	await get_tree().process_frame

	await _shoot_scene("res://scenes/main_menu.tscn", "out_menu.png", 1.2)
	await _shoot_scene("res://scenes/level_select.tscn", "out_level_select.png", 0.6)
	await _shoot_scene("res://levels/level_01.tscn", "out_level_1.png", 1.6)
	await _shoot_scene("res://levels/level_02.tscn", "out_level_2.png", 1.6)
	await _shoot_scene("res://levels/level_03.tscn", "out_level_3.png", 1.6)

	_done = true
	var missing := 0
	for name in SHOTS:
		if not _saved.has(name):
			missing += 1
			print("  ✗ لم تُحفظ ", name)
	print("capture: saved=%d/%d missing=%d" % [_saved.size(), SHOTS.size(), missing])
	get_tree().quit(0 if missing == 0 else 1)


func _watchdog() -> void:
	var waited := 0.0
	while not _done and waited < 90.0:
		await get_tree().create_timer(0.25).timeout
		waited += 0.25
	if not _done:
		print("capture: timeout")
		get_tree().quit(2)


func _shoot_scene(path: String, file_name: String, wait_seconds: float) -> void:
	if not ResourceLoader.exists(path):
		print("  ✗ مشهد مفقود: ", path)
		return
	var packed := load(path) as PackedScene
	var node := packed.instantiate()
	add_child(node)
	await get_tree().create_timer(0.25).timeout
	# نُبقي المشهد حيًا لعدة إطارات حتى تستقر الكاميرا والظلال.
	await get_tree().create_timer(wait_seconds).timeout
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		print("  ✗ صورة فارغة: ", file_name)
		node.queue_free()
		return
	image.save_png("res://" + file_name)
	print("  ✓ ", file_name, " ", image.get_width(), "×", image.get_height())
	_saved.append(file_name)
	node.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
