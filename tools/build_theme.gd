extends SceneTree
## يبني ثيم المشروع الوحيد: بطاقات داكنة، حدود سماوية، حالات hover/focus/pressed، خط Cairo.

const OUT_PATH := "res://ui/theme/main_theme.tres"
const FONT_PATH := "res://assets/fonts/Cairo-Variable.ttf"

const BG_DEEP := Color(0.055, 0.082, 0.114)
const BG_CARD := Color(0.078, 0.114, 0.153)
const BG_CARD_HOVER := Color(0.106, 0.157, 0.208)
const BG_PRESSED := Color(0.135, 0.204, 0.267)
const BORDER := Color(0.235, 0.518, 0.643)
const BORDER_DIM := Color(0.153, 0.267, 0.333)
const CYAN := Color(0.42, 0.9, 1.0)
const AMBER := Color(0.98, 0.72, 0.25)
const TEXT := Color(0.906, 0.945, 0.973)
const TEXT_MUTED := Color(0.643, 0.737, 0.8)
const TEXT_DIM := Color(0.447, 0.541, 0.612)
const GREEN := Color(0.42, 0.95, 0.6)
const RED := Color(1.0, 0.42, 0.4)

var _font: FontFile


func _initialize() -> void:
	var font_res := load(FONT_PATH)
	if font_res is FontFile:
		_font = font_res as FontFile
	else:
		push_error("build_theme: تعذّر تحميل خط Cairo من %s" % FONT_PATH)
		quit(1)
		return
	var theme := Theme.new()
	theme.default_font = _font
	theme.default_font_size = 18
	_build_buttons(theme)
	_build_labels(theme)
	_build_panels(theme)
	_build_sliders(theme)
	_build_misc(theme)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://ui/theme"))
	var err := ResourceSaver.save(theme, OUT_PATH)
	print("build_theme: font=%s styles=%d => %s" % [_font.get_font_name(), theme.get_stylebox_type_list().size(), error_string(err)])
	quit(0 if err == OK else 1)


func _build_buttons(theme: Theme) -> void:
	theme.set_stylebox("normal", "Button", _flat(BG_CARD, BORDER_DIM, 1, 10, 14))
	theme.set_stylebox("hover", "Button", _flat(BG_CARD_HOVER, BORDER, 1, 10, 14))
	theme.set_stylebox("pressed", "Button", _flat(BG_PRESSED, CYAN, 2, 10, 14))
	theme.set_stylebox("disabled", "Button", _flat(Color(0.07, 0.09, 0.11), Color(0.13, 0.17, 0.2), 1, 10, 14))
	var focus := _flat(Color(0, 0, 0, 0), CYAN, 2, 11, 15)
	focus.draw_center = false
	theme.set_stylebox("focus", "Button", focus)
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", CYAN)
	theme.set_color("font_pressed_color", "Button", Color(0.06, 0.1, 0.13))
	theme.set_color("font_focus_color", "Button", TEXT)
	theme.set_color("font_disabled_color", "Button", TEXT_DIM)
	theme.set_font_size("font_size", "Button", 20)
	theme.set_constant("h_separation", "Button", 10)
	theme.set_constant("outline_size", "Button", 0)

	# زر رئيسي مميز (سماوي).
	theme.set_type_variation("PrimaryButton", "Button")
	theme.set_stylebox("normal", "PrimaryButton", _flat(Color(0.13, 0.33, 0.42), CYAN, 1, 10, 14))
	theme.set_stylebox("hover", "PrimaryButton", _flat(Color(0.18, 0.43, 0.53), Color(0.7, 0.97, 1.0), 2, 10, 14))
	theme.set_stylebox("pressed", "PrimaryButton", _flat(Color(0.08, 0.22, 0.3), Color(0.9, 1.0, 1.0), 2, 10, 14))
	theme.set_stylebox("disabled", "PrimaryButton", _flat(Color(0.07, 0.09, 0.11), Color(0.13, 0.17, 0.2), 1, 10, 14))
	var focus_primary := _flat(Color(0, 0, 0, 0), AMBER, 2, 11, 15)
	focus_primary.draw_center = false
	theme.set_stylebox("focus", "PrimaryButton", focus_primary)
	theme.set_color("font_color", "PrimaryButton", Color(0.93, 0.99, 1.0))
	theme.set_color("font_hover_color", "PrimaryButton", Color(1, 1, 1))
	theme.set_color("font_pressed_color", "PrimaryButton", Color(0.85, 0.98, 1.0))
	theme.set_color("font_disabled_color", "PrimaryButton", TEXT_DIM)
	theme.set_font_size("font_size", "PrimaryButton", 21)

	# زر خطر (أحمر).
	theme.set_type_variation("DangerButton", "Button")
	theme.set_color("font_hover_color", "DangerButton", RED)
	theme.set_stylebox("hover", "DangerButton", _flat(BG_CARD_HOVER, RED, 1, 10, 14))


func _build_labels(theme: Theme) -> void:
	theme.set_color("font_color", "Label", TEXT)
	theme.set_font_size("font_size", "Label", 18)
	theme.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.85))

	_variation_label(theme, "TitleLabel", 52, Color(0.92, 0.98, 1.0))
	_variation_label(theme, "SubtitleLabel", 22, TEXT_MUTED)
	_variation_label(theme, "HeadingLabel", 30, Color(0.88, 0.96, 1.0))
	_variation_label(theme, "CardTitle", 24, Color(0.9, 0.97, 1.0))
	_variation_label(theme, "MutedLabel", 15, TEXT_MUTED)
	_variation_label(theme, "HintLabel", 14, TEXT_DIM)
	_variation_label(theme, "AccentLabel", 20, CYAN)
	_variation_label(theme, "AmberLabel", 20, AMBER)
	_variation_label(theme, "DangerLabel", 20, RED)
	_variation_label(theme, "SuccessLabel", 20, GREEN)


func _variation_label(theme: Theme, variation: StringName, font_size: int, color: Color) -> void:
	theme.set_type_variation(variation, "Label")
	theme.set_font_size("font_size", variation, font_size)
	theme.set_color("font_color", variation, color)


func _build_panels(theme: Theme) -> void:
	theme.set_stylebox("panel", "Panel", _flat(BG_DEEP, BORDER_DIM, 1, 14, 18))
	theme.set_stylebox("panel", "PanelContainer", _flat(BG_CARD, BORDER_DIM, 1, 14, 18))
	theme.set_type_variation("CardPanel", "PanelContainer")
	theme.set_stylebox("panel", "CardPanel", _flat(BG_CARD, BORDER_DIM, 1, 14, 18))
	theme.set_type_variation("GlassPanel", "PanelContainer")
	theme.set_stylebox("panel", "GlassPanel", _flat(Color(0.05, 0.08, 0.11, 0.85), BORDER, 1, 16, 20))
	theme.set_type_variation("HudPanel", "PanelContainer")
	theme.set_stylebox("panel", "HudPanel", _flat(Color(0.04, 0.07, 0.1, 0.72), BORDER_DIM, 1, 10, 12))
	theme.set_type_variation("InsetPanel", "PanelContainer")
	theme.set_stylebox("panel", "InsetPanel", _flat(Color(0.035, 0.055, 0.075, 0.9), Color(0.1, 0.15, 0.19), 1, 8, 10))


func _build_sliders(theme: Theme) -> void:
	var track := _flat(Color(0.055, 0.08, 0.11), BORDER_DIM, 1, 6, 6)
	track.content_margin_top = 5.0
	track.content_margin_bottom = 5.0
	theme.set_stylebox("slider", "HSlider", track)
	var fill := _flat(Color(0.12, 0.32, 0.4), CYAN, 1, 6, 6)
	fill.content_margin_top = 5.0
	fill.content_margin_bottom = 5.0
	theme.set_stylebox("grabber_area", "HSlider", fill)
	theme.set_stylebox("grabber_area_highlight", "HSlider", _flat(Color(0.16, 0.42, 0.52), Color(0.7, 0.97, 1.0), 1, 6, 6))
	theme.set_icon("grabber", "HSlider", _circle_texture(26, CYAN))
	theme.set_icon("grabber_highlight", "HSlider", _circle_texture(28, Color(0.75, 0.98, 1.0)))
	theme.set_icon("grabber_disabled", "HSlider", _circle_texture(24, TEXT_DIM))
	theme.set_constant("center_grabber", "HSlider", 0)


func _build_misc(theme: Theme) -> void:
	theme.set_color("font_color", "CheckBox", TEXT)
	theme.set_color("font_hover_color", "CheckBox", CYAN)
	theme.set_color("font_pressed_color", "CheckBox", TEXT)
	theme.set_font_size("font_size", "CheckBox", 18)
	theme.set_stylebox("normal", "CheckBox", _flat(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 6, 4))
	theme.set_stylebox("hover", "CheckBox", _flat(Color(0.1, 0.15, 0.2, 0.6), BORDER, 1, 6, 4))
	theme.set_stylebox("pressed", "CheckBox", _flat(Color(0.1, 0.15, 0.2, 0.6), CYAN, 1, 6, 4))

	theme.set_stylebox("background", "ProgressBar", _flat(Color(0.05, 0.08, 0.11), BORDER_DIM, 1, 5, 4))
	theme.set_stylebox("fill", "ProgressBar", _flat(Color(0.14, 0.4, 0.5), CYAN, 0, 5, 4))
	theme.set_color("font_color", "ProgressBar", TEXT)

	theme.set_stylebox("panel", "PopupMenu", _flat(BG_CARD, BORDER, 1, 8, 8))
	theme.set_color("font_color", "PopupMenu", TEXT)
	theme.set_color("font_hover_color", "PopupMenu", CYAN)

	theme.set_stylebox("normal", "LineEdit", _flat(Color(0.04, 0.07, 0.09), BORDER_DIM, 1, 8, 10))
	theme.set_stylebox("focus", "LineEdit", _flat(Color(0.04, 0.07, 0.09), CYAN, 1, 8, 10))
	theme.set_color("font_color", "LineEdit", TEXT)
	theme.set_color("caret_color", "LineEdit", CYAN)

	theme.set_stylebox("separator", "HSeparator", _flat(Color(0.14, 0.24, 0.3, 0.7), Color(0, 0, 0, 0), 0, 0, 1))
	theme.set_constant("separation", "HSeparator", 14)


func _flat(bg: Color, border: Color, border_width: int, radius: int, margin: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(radius)
	box.content_margin_left = float(margin)
	box.content_margin_right = float(margin)
	box.content_margin_top = float(maxi(6, margin - 4))
	box.content_margin_bottom = float(maxi(6, margin - 4))
	box.anti_aliasing = true
	return box


func _circle_texture(size_px: int, color: Color) -> ImageTexture:
	var img := Image.create(size_px, size_px, false, Image.FORMAT_RGBA8)
	var center := Vector2(size_px * 0.5, size_px * 0.5)
	var radius := size_px * 0.5 - 1.0
	for y in size_px:
		for x in size_px:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(center)
			var alpha := clampf(radius - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(color.r, color.g, color.b, alpha))
	return ImageTexture.create_from_image(img)
