extends Node
## فحص الواجهة على 1280×720: القائمة، اختيار المستوى، الإعدادات، HUD، الإيقاف، النتيجة.
## يُشغَّل كمشهد (لا بـ --script) حتى تتوفر autoloads. يطبع issues=0.

const VIEW := Vector2(1280, 720)

var _issues: Array[String] = []
var _checks: int = 0
var _done: bool = false
var _stage: String = "البداية"


func _ready() -> void:
	_watchdog()
	get_window().size = Vector2i(1280, 720)
	await get_tree().process_frame
	await get_tree().process_frame
	var vp := get_viewport().get_visible_rect().size
	_check(vp.x >= VIEW.x - 0.5 and vp.y >= VIEW.y - 0.5, "حجم العرض %s أصغر من 1280×720" % str(vp))

	_stage = "main_menu"
	await _check_main_menu(vp)
	print("  → main_menu ok, checks=", _checks)
	_stage = "level_select"
	await _check_level_select(vp)
	print("  → level_select ok, checks=", _checks)
	_stage = "settings"
	await _check_settings(vp)
	print("  → settings ok, checks=", _checks)
	_stage = "hud"
	await _check_hud(vp)
	print("  → hud ok, checks=", _checks)
	_stage = "pause"
	await _check_pause(vp)
	print("  → pause ok, checks=", _checks)
	_stage = "result"
	await _check_result(vp)
	print("  → result ok, checks=", _checks)

	_done = true
	for message in _issues:
		print("  ✗ ", message)
	print("ui_check: screens=6 checks=%d issues=%d viewport=%dx%d" % [
		_checks, _issues.size(), int(vp.x), int(vp.y),
	])
	get_tree().quit(0 if _issues.is_empty() else 1)


## يمنع تعليق الفحص إن توقّفت إحدى الشاشات عن إكمال التهيئة.
func _watchdog() -> void:
	var waited := 0.0
	while not _done and waited < 25.0:
		await get_tree().create_timer(0.25).timeout
		waited += 0.25
	if not _done:
		print("ui_check: timeout في الشاشة «%s» — checks=%d" % [_stage, _checks])
		for message in _issues:
			print("  ✗ ", message)
		get_tree().quit(2)


# ------------------------------------------------------------------ helpers

func _fail(message: String) -> void:
	_issues.append(message)


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_fail(message)


func _open(path: String) -> Node:
	if not ResourceLoader.exists(path):
		_fail("مشهد مفقود: %s" % path)
		return null
	var packed := ResourceLoader.load(path) as PackedScene
	if packed == null:
		_fail("مشهد لا يُحمَّل: %s" % path)
		return null
	var node := packed.instantiate()
	if node == null:
		_fail("مشهد لا يُنشأ: %s" % path)
		return null
	add_child(node)
	await get_tree().process_frame
	await get_tree().process_frame
	return node


func _close(node: Node) -> void:
	if node != null and is_instance_valid(node):
		node.queue_free()
		await get_tree().process_frame


func _inside(control: Control, vp: Vector2, label: String) -> void:
	var rect := control.get_global_rect()
	_check(control.is_visible_in_tree(), "%s غير مرئي" % label)
	_check(rect.size.x > 1.0 and rect.size.y > 1.0, "%s بحجم صفري (%s)" % [label, str(rect.size)])
	_check(rect.position.x >= -2.0 and rect.position.y >= -2.0, "%s يخرج من أعلى/يسار الشاشة (%s)" % [label, str(rect.position)])
	_check(rect.end.x <= vp.x + 2.0, "%s يخرج من يمين الشاشة (%.1f > %.1f)" % [label, rect.end.x, vp.x])
	_check(rect.end.y <= vp.y + 2.0, "%s يخرج من أسفل الشاشة (%.1f > %.1f)" % [label, rect.end.y, vp.y])


func _button_ok(button: Button, vp: Vector2, label: String) -> void:
	_inside(button, vp, label)
	_check(button.size.y >= 40.0, "%s منخفض جدًا (%.0f)" % [label, button.size.y])
	_check(button.size.x >= 160.0, "%s ضيق جدًا (%.0f)" % [label, button.size.x])
	_check(not button.text.is_empty(), "%s بلا نص" % label)


func _text_ok(label: Label, needed: String) -> void:
	_check(label != null, "%s مفقود" % needed)
	if label == null:
		return
	_check(not label.text.strip_edges().is_empty(), "%s نصه فارغ" % needed)


func _node(root: Node, path: String) -> Node:
	var found := root.get_node_or_null(path)
	_check(found != null, "عقدة مفقودة: %s" % path)
	return found


# ------------------------------------------------------------------ screens

func _check_main_menu(vp: Vector2) -> void:
	var menu := await _open("res://scenes/main_menu.tscn")
	if menu == null:
		return
	var vbox := _node(menu, "Margin/VBox")
	_check(vbox is VBoxContainer, "القائمة: VBox مفقود")
	if vbox is VBoxContainer:
		_check((vbox as VBoxContainer).get_child_count() >= 10, "القائمة: عناصر ناقصة")
	var title := _node(menu, "Margin/VBox/Title") as Label
	_text_ok(title, "عنوان القائمة")
	if title != null:
		_check(title.get_theme_font_size("font_size") >= 40, "عنوان القائمة صغير جدًا")
	for name in ["ContinueButton", "NewGameButton", "LevelsButton", "SettingsButton", "QuitButton"]:
		var button := _node(menu, "Margin/VBox/" + name) as Button
		if button != null:
			_button_ok(button, vp, "زر " + name)
	_text_ok(_node(menu, "Margin/VBox/BestLabel") as Label, "BestLabel")
	_text_ok(_node(menu, "Margin/VBox/HintLabel") as Label, "HintLabel")
	var font: Font = title.get_theme_font("font") if title != null else null
	_check(font != null, "الثيم بلا خط افتراضي (Cairo)")
	if font != null:
		var font_name := font.get_font_name()
		var font_path := font.resource_path
		_check(font_name.contains("Cairo") or font_path.contains("Cairo"),
			"الخط المطبق ليس Cairo (%s / %s)" % [font_name, font_path])
	var back := _node(menu, "Bg") as ColorRect
	if back != null:
		_check(back.material is ShaderMaterial, "خلفية القائمة بلا shader العاصفة")
	await _close(menu)


func _check_level_select(vp: Vector2) -> void:
	var screen := await _open("res://scenes/level_select.tscn")
	if screen == null:
		return
	var cards := _node(screen, "Margin/VBox/Cards") as HBoxContainer
	if cards == null:
		await _close(screen)
		return
	_check(cards.get_child_count() == 3, "اختيار المستوى: عدد البطاقات %d" % cards.get_child_count())
	for i in cards.get_child_count():
		var card := cards.get_child(i) as Control
		_check(card != null, "بطاقة %d ليست Control" % (i + 1))
		if card == null:
			continue
		_inside(card, vp, "بطاقة %d" % (i + 1))
		_check(card.size.y >= 300.0, "بطاقة %d قصيرة (%.0f)" % [i + 1, card.size.y])
		var name_label := card.get_node_or_null("VBox/Name") as Label
		_text_ok(name_label, "اسم البطاقة %d" % (i + 1))
		var tag := card.get_node_or_null("VBox/Tagline") as Label
		_text_ok(tag, "وصف البطاقة %d" % (i + 1))
		var stats := card.get_node_or_null("VBox/Stats") as Label
		_text_ok(stats, "إحصاء البطاقة %d" % (i + 1))
		var play := card.get_node_or_null("VBox/Play") as Button
		_check(play != null, "زر لعب البطاقة %d مفقود" % (i + 1))
		if play != null:
			_check(play.size.y >= 40.0, "زر لعب البطاقة %d منخفض" % (i + 1))
			_check(play.size.x >= 120.0, "زر لعب البطاقة %d ضيق" % (i + 1))
		var lock := card.get_node_or_null("VBox/Lock") as Label
		_check(lock != null, "قفل البطاقة %d مفقود" % (i + 1))
	_text_ok(_node(screen, "Margin/VBox/Summary") as Label, "ملخص الاختيار")
	var back := _node(screen, "Margin/VBox/BackButton") as Button
	if back != null:
		_button_ok(back, vp, "زر رجوع المستويات")
	await _close(screen)


func _check_settings(vp: Vector2) -> void:
	var screen := await _open("res://scenes/settings.tscn")
	if screen == null:
		return
	var panel := _node(screen, "Margin/VBox/Panel/Inner/SettingsPanel")
	if panel != null:
		_inside(panel as Control, vp, "لوحة الإعدادات")
	for key in ["Master", "Music", "Sfx", "Sens"]:
		var slider := _node(screen, "Margin/VBox/Panel/Inner/SettingsPanel/Grid/%sSlider" % key) as HSlider
		_check(slider != null, "منزلق %s مفقود" % key)
		if slider != null:
			_check(slider.max_value > slider.min_value, "منزلق %s بمدى صفري" % key)
			_check(slider.step > 0.0, "منزلق %s بلا خطوة" % key)
		_text_ok(_node(screen, "Margin/VBox/Panel/Inner/SettingsPanel/Grid/%sValue" % key) as Label, "قيمة %s" % key)
	var invert := _node(screen, "Margin/VBox/Panel/Inner/SettingsPanel/InvertCheck") as CheckBox
	_check(invert != null, "خيار عكس Y مفقود")
	var fullscreen := _node(screen, "Margin/VBox/Panel/Inner/SettingsPanel/FullscreenCheck") as CheckBox
	_check(fullscreen != null, "خيار ملء الشاشة مفقود")
	var back := _node(screen, "Margin/VBox/BackButton") as Button
	if back != null:
		_button_ok(back, vp, "زر رجوع الإعدادات")
	await _close(screen)


func _check_hud(vp: Vector2) -> void:
	var hud := await _open("res://scenes/ui/hud.tscn")
	if hud == null:
		return
	var time_label := _node(hud, "Root/TopLeft/TimeLabel") as Label
	_text_ok(time_label, "ساعة HUD")
	var cores := _node(hud, "Root/TopLeft/CoresLabel") as Label
	_text_ok(cores, "عدّاد النوى")
	var vitals := _node(hud, "Root/TopRight/Vitals") as Control
	var reticle := _node(hud, "Root/Reticle") as Control
	var dash := _node(hud, "Root/DashBar") as Control
	var message := _node(hud, "Root/Message") as Label
	var flash := _node(hud, "Root/Flash") as ColorRect
	for pair in [[time_label, "ساعة HUD"], [cores, "عدّاد النوى"], [vitals, "القلوب"], [dash, "شريط الاندفاع"], [message, "رسالة HUD"]]:
		var control := pair[0] as Control
		if control != null:
			_inside(control, vp, pair[1] as String)
	if reticle != null:
		_check(reticle.get_global_rect().size.x >= 100.0, "التصويب غير ممتد على الشاشة")
	if flash != null:
		_check(flash.color.a <= 0.01, "وميض الشاشة ظاهر في البداية")
	if dash != null:
		_check(dash.get_global_rect().position.y > vp.y * 0.8, "شريط الاندفاع ليس أسفل الشاشة")
	if hud.has_method("set_clock"):
		hud.call("set_clock", 42.0, 68.0, 110.0)
		if time_label != null:
			_check(time_label.text.contains("0:42"), "ساعة HUD لا تعرض الوقت الصحيح: %s" % time_label.text)
	if hud.has_method("set_cores"):
		hud.call("set_cores", 2, 3)
		if cores != null:
			_check(cores.text.contains("2") and cores.text.contains("3"), "عدّاد النوى لا يتحدث")
	if hud.has_method("set_health"):
		hud.call("set_health", 2, 1)
	if hud.has_method("show_message"):
		hud.call("show_message", "اجمع 3 نوى")
		if message != null:
			_check(message.text.contains("3"), "رسالة HUD لا تظهر")
	await _close(hud)


func _check_pause(vp: Vector2) -> void:
	var pause := await _open("res://scenes/ui/pause.tscn")
	if pause == null:
		return
	var panel := _node(pause, "Panel") as Control
	if panel != null:
		_inside(panel, vp, "لوحة الإيقاف")
	for name in ["ResumeButton", "RestartButton", "SettingsButton", "MenuButton"]:
		var button := _node(pause, "Panel/VBox/" + name) as Button
		if button != null:
			_button_ok(button, vp, "زر " + name)
			_check(_inside_of(button, panel), "زر %s خارج اللوحة" % name)
	var settings_panel := pause.get_node_or_null("SettingsPanel") as Control
	_check(settings_panel != null, "لوحة إعدادات الإيقاف مفقودة")
	if settings_panel != null:
		_check(settings_panel.visible == false, "لوحة الإعدادات ظاهرة افتراضيًا")
		_check(settings_panel.get_node_or_null("Grid/MasterSlider") != null, "منزلق الصوت مفقود في الإيقاف")
	var bg := pause.get_node_or_null("SettingsBg") as Control
	_check(bg != null and bg.visible == false, "خلفية الإعدادات غير مهيأة")
	await _close(pause)


func _check_result(vp: Vector2) -> void:
	var result := await _open("res://scenes/ui/result.tscn")
	if result == null:
		return
	var panel := _node(result, "Panel") as Control
	if panel != null:
		_inside(panel, vp, "لوحة النتيجة")
	if result.has_method("setup"):
		result.call("setup", {
			"success": true,
			"elapsed": 63.5,
			"medal": 3,
			"medal_name": "ذهبية",
			"medal_color": Color(0.98, 0.75, 0.14),
			"best": 63.5,
			"prev_best": -1.0,
			"new_best": true,
			"level_index": 1,
			"level_name": "الأبراج المهدّمة",
			"next_index": 2,
			"par_time": 55.0,
		})
	var title := _node(result, "Panel/VBox/Title") as Label
	_text_ok(title, "عنوان النتيجة")
	if title != null:
		_check(title.text.contains("الأبراج"), "عنوان النتيجة لا يذكر المستوى: %s" % title.text)
	var time_label := _node(result, "Panel/VBox/TimeLabel") as Label
	if time_label != null:
		_check(time_label.text.contains("1:04") or time_label.text.contains("1:03"), "زمن النتيجة غير صحيح: %s" % time_label.text)
	var medal := _node(result, "Panel/VBox/MedalLabel") as Label
	if medal != null:
		_check(medal.text.contains("ذهبية"), "اسم الميدالية لا يظهر: %s" % medal.text)
	for name in ["Retry", "Next", "Menu"]:
		var button := _node(result, "Panel/VBox/Buttons/" + name) as Button
		if button != null:
			_button_ok(button, vp, "زر نتيجة " + name)
	var next := result.get_node_or_null("Panel/VBox/Buttons/Next") as Button
	if next != null:
		_check(not next.disabled, "زر المستوى التالي معطّل رغم وجود مستوى تالٍ")
	if result.has_method("setup"):
		result.call("setup", {"success": false, "reason": "نفد وقت العاصفة", "elapsed": 110.0, "next_index": 0})
	var reason := result.get_node_or_null("Panel/VBox/Reason") as Label
	if reason != null:
		_check(reason.visible and reason.text.contains("نفد"), "سبب الفشل لا يظهر")
	await _close(result)


func _inside_of(child: Control, parent: Control) -> bool:
	if child == null or parent == null:
		return false
	var c := child.get_global_rect()
	var p := parent.get_global_rect()
	return c.position.x >= p.position.x - 1.0 and c.position.y >= p.position.y - 1.0 \
		and c.end.x <= p.end.x + 1.0 and c.end.y <= p.end.y + 1.0
