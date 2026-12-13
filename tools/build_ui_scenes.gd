extends SceneTree
## يبني مشاهد الواجهة الستة: HUD، إيقاف مؤقت، نتيجة، إعدادات، اختيار مستوى، قائمة رئيسية.

const THEME := "res://ui/theme/main_theme.tres"
const STORM_SHADER := "res://shaders/menu_storm.gdshader"

var _ok: int = 0
var _fail: int = 0


func _initialize() -> void:
	_build_hud()
	_build_pause()
	_build_result()
	_build_settings()
	_build_level_select()
	_build_main_menu()
	print("build_ui_scenes: saved=%d failed=%d" % [_ok, _fail])
	quit(0 if _fail == 0 else 1)


# ------------------------------------------------------------------ helpers

func _place(c: Control, l: float, t: float, r: float, b: float, ol: float, ot: float, orr: float, ob: float) -> Control:
	c.anchor_left = l
	c.anchor_top = t
	c.anchor_right = r
	c.anchor_bottom = b
	c.offset_left = ol
	c.offset_top = ot
	c.offset_right = orr
	c.offset_bottom = ob
	return c


func _full(c: Control) -> Control:
	_place(c, 0, 0, 1, 1, 0, 0, 0, 0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE if not (c is Container) else c.mouse_filter
	return c


func _label(parent: Node, node_name: String, text: String, variation: String = "", align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.name = node_name
	l.text = text
	l.horizontal_alignment = align
	if variation != "":
		l.theme_type_variation = variation
	parent.add_child(l)
	return l


func _button(parent: Node, node_name: String, text: String, variation: String = "") -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = text
	b.custom_minimum_size = Vector2(340, 52)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	if variation != "":
		b.theme_type_variation = variation
	parent.add_child(b)
	return b


func _vbox(parent: Node, node_name: String) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.name = node_name
	v.add_theme_constant_override("separation", 12)
	parent.add_child(v)
	return v


func _hbox(parent: Node, node_name: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.name = node_name
	h.add_theme_constant_override("separation", 18)
	parent.add_child(h)
	return h


func _backdrop(canvas: Node) -> ColorRect:
	var bg := ColorRect.new()
	bg.name = "Bg"
	bg.color = Color(0.035, 0.055, 0.08)
	_full(bg)
	canvas.add_child(bg)
	return bg


func _storm_material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	var shader := load(STORM_SHADER) as Shader
	if shader != null:
		mat.shader = shader
	return mat


func _save(root: Node, path: String) -> void:
	_set_owner(root, root)
	var packed := PackedScene.new()
	if packed.pack(root) != OK:
		push_error("pack فشل: %s" % path)
		_fail += 1
		root.free()
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var err := ResourceSaver.save(packed, path)
	if err != OK:
		push_error("حفظ فشل %s: %s" % [path, error_string(err)])
		_fail += 1
	else:
		_ok += 1
		print("  ✓ ", path, " nodes=", root.get_child_count())
	root.free()


func _set_owner(node: Node, owner_root: Node) -> void:
	for child in node.get_children():
		child.owner = owner_root
		_set_owner(child, owner_root)


# ------------------------------------------------------------------ HUD

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	layer.layer = 10
	layer.set_script(load("res://scripts/ui/hud.gd"))
	var root := Control.new()
	root.name = "Root"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var top_left := _vbox(root, "TopLeft")
	_place(top_left, 0, 0, 0, 0, 24, 16, 520, 110)
	var time_label := _label(top_left, "TimeLabel", "وقت العاصفة: 1:50  /  1:50", "AccentLabel")
	time_label.add_theme_font_size_override("font_size", 24)
	var cores_label := _label(top_left, "CoresLabel", "النوى: 0 / 3", "AmberLabel")

	var top_right := _vbox(root, "TopRight")
	_place(top_right, 1, 0, 1, 0, -300, 16, -24, 110)
	var vitals := Control.new()
	vitals.name = "Vitals"
	vitals.set_script(load("res://scripts/ui/vitals_display.gd"))
	vitals.custom_minimum_size = Vector2(260, 56)
	vitals.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_right.add_child(vitals)

	var reticle := Control.new()
	reticle.name = "Reticle"
	_full(reticle)
	reticle.set_script(load("res://scripts/ui/reticle.gd"))
	reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(reticle)

	var dash := Control.new()
	dash.name = "DashBar"
	dash.set_script(load("res://scripts/ui/dash_meter.gd"))
	dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dash.custom_minimum_size = Vector2(240, 14)
	root.add_child(dash)
	_place(dash, 0.5, 1, 0.5, 1, -120, -58, 120, -44)

	var message := _label(root, "Message", "", "HeadingLabel", HORIZONTAL_ALIGNMENT_CENTER)
	message.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	message.add_theme_constant_override("outline_size", 8)
	message.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(message, 0.5, 0, 0.5, 0, -420, 88, 420, 140)
	message.modulate.a = 0.0

	var flash := ColorRect.new()
	flash.name = "Flash"
	flash.color = Color(1.0, 0.25, 0.2, 0.0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full(flash)
	root.add_child(flash)
	_save(layer, "res://scenes/ui/hud.tscn")


# ------------------------------------------------------------------ pause

func _build_pause() -> void:
	var layer := CanvasLayer.new()
	layer.name = "PauseMenu"
	layer.layer = 20
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	layer.set_script(load("res://scripts/ui/pause.gd"))
	_backdrop(layer).color = Color(0.02, 0.035, 0.05, 0.78)

	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.theme_type_variation = "GlassPanel"
	layer.add_child(panel)
	_place(panel, 0.5, 0.5, 0.5, 0.5, -530, -240, -30, 240)
	var v := _vbox(panel, "VBox")
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_label(v, "Title", "إيقاف مؤقت", "TitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_label(v, "Hint", "اضغط Esc للمتابعة", "MutedLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_button(v, "ResumeButton", "متابعة", "PrimaryButton")
	_button(v, "RestartButton", "إعادة المستوى")
	_button(v, "SettingsButton", "الإعدادات")
	_button(v, "MenuButton", "القائمة الرئيسية", "DangerButton")
	for child in v.get_children():
		if child is Button:
			(child as Button).size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var settings_bg := ColorRect.new()
	settings_bg.name = "SettingsBg"
	settings_bg.color = Color(0.04, 0.07, 0.1, 0.96)
	settings_bg.visible = false
	layer.add_child(settings_bg)
	_place(settings_bg, 0.5, 0.5, 0.5, 0.5, 30, -250, 610, 250)

	var sp := VBoxContainer.new()
	sp.name = "SettingsPanel"
	sp.set_script(load("res://scripts/ui/settings_panel.gd"))
	sp.visible = false
	sp.add_theme_constant_override("separation", 8)
	layer.add_child(sp)
	_place(sp, 0.5, 0.5, 0.5, 0.5, 50, -230, 590, 230)
	_fill_settings(sp)
	_save(layer, "res://scenes/ui/pause.tscn")


# ------------------------------------------------------------------ result

func _build_result() -> void:
	var layer := CanvasLayer.new()
	layer.name = "ResultScreen"
	layer.layer = 25
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	layer.set_script(load("res://scripts/ui/result.gd"))
	_backdrop(layer).color = Color(0.02, 0.035, 0.05, 0.82)

	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.theme_type_variation = "GlassPanel"
	layer.add_child(panel)
	_place(panel, 0.5, 0.5, 0.5, 0.5, -320, -240, 320, 240)
	var v := _vbox(panel, "VBox")
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_label(v, "Title", "أكملت المستوى", "TitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_label(v, "Reason", "", "DangerLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_label(v, "TimeLabel", "الوقت: 0:00", "HeadingLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_label(v, "MedalLabel", "الميدالية: —", "AmberLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_label(v, "BestLabel", "أفضل زمن: —", "MutedLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_label(v, "ParHint", "الذهبي: زمن Par أو أقل  •  الفضي: +15 ث  •  البرونزي: +30 ث", "HintLabel", HORIZONTAL_ALIGNMENT_CENTER)
	var buttons := _hbox(v, "Buttons")
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	for spec in [["Retry", "إعادة"], ["Next", "المستوى التالي", "PrimaryButton"], ["Menu", "القائمة"]]:
		var b := _button(buttons, str(spec[0]), str(spec[1]), str(spec[2]) if spec.size() > 2 else "")
		b.custom_minimum_size = Vector2(170, 50)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_save(layer, "res://scenes/ui/result.tscn")


# ------------------------------------------------------------------ settings

func _fill_settings(parent: Node) -> void:
	var grid := GridContainer.new()
	grid.name = "Grid"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 10)
	parent.add_child(grid)
	_slider_row(grid, "Master", "الصوت الرئيسي", -40.0, 6.0, 1.0)
	_slider_row(grid, "Music", "الموسيقى", -40.0, 0.0, 1.0)
	_slider_row(grid, "Sfx", "المؤثرات", -40.0, 0.0, 1.0)
	_slider_row(grid, "Sens", "حساسية الفأرة", 0.1, 3.0, 0.05)

	var invert := CheckBox.new()
	invert.name = "InvertCheck"
	invert.text = "عكس محور Y"
	parent.add_child(invert)
	var fullscreen := CheckBox.new()
	fullscreen.name = "FullscreenCheck"
	fullscreen.text = "ملء الشاشة"
	parent.add_child(fullscreen)
	_label(parent, "Hint", "المؤثرات كلها مُولّدة إجرائيًا داخل اللعبة.", "HintLabel")


func _slider_row(grid: GridContainer, key: String, title: String, min_v: float, max_v: float, step: float) -> void:
	var l := _label(grid, key + "Title", title, "MutedLabel")
	l.custom_minimum_size = Vector2(150, 32)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var s := HSlider.new()
	s.name = key + "Slider"
	s.min_value = min_v
	s.max_value = max_v
	s.step = step
	s.custom_minimum_size = Vector2(260, 34)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grid.add_child(s)
	var val := _label(grid, key + "Value", "0 dB", "AccentLabel")
	val.custom_minimum_size = Vector2(70, 32)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


func _build_settings() -> void:
	var screen := Control.new()
	screen.name = "Settings"
	screen.set_script(load("res://scripts/ui/settings_screen.gd"))
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.name = "Bg"
	bg.color = Color(0.035, 0.055, 0.08)
	bg.material = _storm_material()
	_full(bg)
	screen.add_child(bg)

	var margin := MarginContainer.new()
	margin.name = "Margin"
	_full(margin)
	margin.add_theme_constant_override("margin_left", 80)
	margin.add_theme_constant_override("margin_right", 80)
	margin.add_theme_constant_override("margin_top", 48)
	margin.add_theme_constant_override("margin_bottom", 48)
	screen.add_child(margin)
	var v := _vbox(margin, "VBox")
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_label(v, "Title", "الإعدادات", "TitleLabel")
	_label(v, "Subtitle", "كل التغييرات تُحفظ فورًا في user://settings.cfg", "MutedLabel")
	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.theme_type_variation = "CardPanel"
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(panel)
	var inner := _vbox(panel, "Inner")
	var sp := VBoxContainer.new()
	sp.name = "SettingsPanel"
	sp.set_script(load("res://scripts/ui/settings_panel.gd"))
	sp.add_theme_constant_override("separation", 8)
	inner.add_child(sp)
	_fill_settings(sp)
	_button(v, "BackButton", "رجوع", "PrimaryButton")
	_save(screen, "res://scenes/settings.tscn")


# ------------------------------------------------------------------ level select

func _build_level_select() -> void:
	var screen := Control.new()
	screen.name = "LevelSelect"
	screen.set_script(load("res://scripts/ui/level_select.gd"))
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.name = "Bg"
	bg.color = Color(0.035, 0.055, 0.08)
	bg.material = _storm_material()
	_full(bg)
	screen.add_child(bg)

	var margin := MarginContainer.new()
	margin.name = "Margin"
	_full(margin)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 56)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	screen.add_child(margin)
	var v := _vbox(margin, "VBox")
	v.add_theme_constant_override("separation", 12)
	_label(v, "Title", "اختر المستوى", "TitleLabel")
	_label(v, "Subtitle", "كل مستوى مصمم لتعلّم جانب من الخطّاف: المدى، التأرجح، ثم الدقة.", "SubtitleLabel")
	var cards := _hbox(v, "Cards")
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		_make_card(cards, i + 1)
	_label(v, "Summary", "المستويات المفتوحة: 1 من 3", "MutedLabel")
	_button(v, "BackButton", "رجوع")
	_save(screen, "res://scenes/level_select.tscn")


func _make_card(cards: HBoxContainer, index: int) -> void:
	var card := PanelContainer.new()
	card.name = "Card%d" % index
	card.theme_type_variation = "CardPanel"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(0, 340)
	cards.add_child(card)
	var v := _vbox(card, "VBox")
	v.add_theme_constant_override("separation", 10)
	_label(v, "Index", "%02d" % index, "AccentLabel")
	var name_label := _label(v, "Name", "المستوى %d" % index, "CardTitle")
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var tag := _label(v, "Tagline", "", "MutedLabel")
	tag.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tag.custom_minimum_size = Vector2(0, 60)
	var spacer := Control.new()
	spacer.name = "Spacer"
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(spacer)
	_label(v, "Stats", "لم تُلعب بعد", "AccentLabel").autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var play := _button(v, "Play", "العب", "PrimaryButton")
	play.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lock := _label(v, "Lock", "", "DangerLabel")
	lock.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lock.visible = false


# ------------------------------------------------------------------ main menu

func _build_main_menu() -> void:
	var screen := Control.new()
	screen.name = "MainMenu"
	screen.set_script(load("res://scripts/ui/main_menu.gd"))
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.name = "Bg"
	bg.color = Color(0.03, 0.05, 0.075)
	bg.material = _storm_material()
	_full(bg)
	screen.add_child(bg)

	var streak := ColorRect.new()
	streak.name = "Vignette"
	streak.color = Color(0.02, 0.05, 0.08, 0.0)
	_full(streak)
	screen.add_child(streak)

	var margin := MarginContainer.new()
	margin.name = "Margin"
	_full(margin)
	margin.add_theme_constant_override("margin_left", 96)
	margin.add_theme_constant_override("margin_right", 96)
	margin.add_theme_constant_override("margin_top", 56)
	margin.add_theme_constant_override("margin_bottom", 56)
	screen.add_child(margin)
	var v := _vbox(margin, "VBox")
	v.add_theme_constant_override("separation", 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var title := _label(v, "Title", "خطّاف الريح", "TitleLabel")
	title.add_theme_font_size_override("font_size", 76)
	var sub := _label(v, "Subtitle", "تأرجح بين أبراج العاصفة، اجمع النوى، ولا تسقط.", "SubtitleLabel")
	sub.add_theme_font_size_override("font_size", 24)
	var line := HSeparator.new()
	line.name = "Line"
	line.custom_minimum_size = Vector2(420, 2)
	line.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(line)
	var spacer := Control.new()
	spacer.name = "Spacer"
	spacer.custom_minimum_size = Vector2(0, 18)
	v.add_child(spacer)
	_button(v, "ContinueButton", "متابعة", "PrimaryButton")
	_button(v, "NewGameButton", "لعبة جديدة")
	_button(v, "LevelsButton", "المستويات")
	_button(v, "SettingsButton", "الإعدادات")
	_button(v, "QuitButton", "خروج", "DangerButton")
	var best := _label(v, "BestLabel", "لا يوجد زمن مسجّل بعد — الميداليات في انتظارك.", "MutedLabel")
	best.custom_minimum_size = Vector2(560, 30)
	var hint := _label(v, "HintLabel", "WASD للحركة • Space للقفز • Shift للاندفاع • زر الفأرة الأيمن للخطّاف • عجلة الفأرة للف/إرخاء • Esc للإيقاف", "HintLabel")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(720, 40)
	_save(screen, "res://scenes/main_menu.tscn")
