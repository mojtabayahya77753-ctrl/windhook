extends SceneTree
## تأسيس مشروع Windhook: Input Map + Autoloads + إعدادات الفيزياء/العرض.
## يُشغّل مرة واحدة: godot --headless --path . --script tools/bootstrap.gd

const ACTIONS: Dictionary = {
	&"move_forward": [KEY_W, KEY_UP],
	&"move_back": [KEY_S, KEY_DOWN],
	&"move_left": [KEY_A, KEY_LEFT],
	&"move_right": [KEY_D, KEY_RIGHT],
	&"jump": [KEY_SPACE],
	&"dash": [KEY_SHIFT],
	&"grapple": [KEY_E],
	&"reel_in": [KEY_W],
	&"reel_out": [KEY_S],
	&"pause": [KEY_ESCAPE],
	&"restart": [KEY_R],
}

const AUTOLOADS: Array[Array] = [
	["Settings", "res://scripts/autoload/settings.gd"],
	["SaveManager", "res://scripts/autoload/save_manager.gd"],
	["AudioManager", "res://scripts/autoload/audio_manager.gd"],
]


func _initialize() -> void:
	print("bootstrap: دليل المشروع = ", ProjectSettings.globalize_path("res://"))
	_setup_input_map()
	_setup_autoloads()
	_setup_project_settings()
	var err := ProjectSettings.save()
	print("bootstrap: حفظ project.godot => ", error_string(err))
	print("bootstrap: actions=%d autoloads=%d" % [ACTIONS.size(), AUTOLOADS.size()])
	quit(0 if err == OK else 1)


func _setup_input_map() -> void:
	for action: StringName in ACTIONS:
		var keys: Array = ACTIONS[action]
		var events: Array = []
		for keycode: int in keys:
			var ev := InputEventKey.new()
			ev.physical_keycode = keycode
			events.append(ev)
		ProjectSettings.set_setting(
			"input/%s" % action,
			{"deadzone": 0.2, "events": events}
		)
	# زر الفأرة الأيمن للخطاف (يُضاف فوق E).
	var grapple_key := ProjectSettings.get_setting("input/grapple", {}) as Dictionary
	var grapple_events: Array = grapple_key.get("events", [])
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_RIGHT
	grapple_events.append(mouse)
	ProjectSettings.set_setting("input/grapple", {"deadzone": 0.2, "events": grapple_events})


func _setup_autoloads() -> void:
	for entry: Array in AUTOLOADS:
		var autoload_name: String = entry[0]
		var path: String = entry[1]
		ProjectSettings.set_setting("autoload/%s" % autoload_name, "*%s" % path)


func _setup_project_settings() -> void:
	ProjectSettings.set_setting("application/run/main_scene", "res://scenes/main_menu.tscn")
	ProjectSettings.set_setting("application/config/name", "Windhook")
	ProjectSettings.set_setting("rendering/renderer/rendering_method", "forward_plus")
	ProjectSettings.set_setting("rendering/anti_aliasing/quality/msaa_3d", 2)
	ProjectSettings.set_setting("rendering/environment/defaults/default_clear_color", Color(0.04, 0.06, 0.09, 1.0))
	ProjectSettings.set_setting("physics/common/physics_ticks_per_second", 60)
	ProjectSettings.set_setting("physics/common/max_physics_steps_per_frame", 8)
	ProjectSettings.set_setting("display/window/size/viewport_width", 1280)
	ProjectSettings.set_setting("display/window/size/viewport_height", 720)
	ProjectSettings.set_setting("display/window/stretch/mode", "canvas_items")
	ProjectSettings.set_setting("display/window/stretch/aspect", "expand")
	ProjectSettings.set_setting("input_devices/pointing/emulate_touch_from_mouse", false)
	ProjectSettings.set_setting("gui/theme/custom", "res://ui/theme/main_theme.tres")
	ProjectSettings.set_setting("gui/theme/default_font_multichannel_signed_distance_field", true)
	ProjectSettings.set_setting("rendering/lights_and_shadows/directional_shadow/soft_shadow_filter_quality", 3)
	ProjectSettings.set_setting("rendering/global_illumination/sdfgi/probe_ray_count", 1)
	ProjectSettings.set_setting("rendering/global_illumination/sdfgi/frames_to_converge", 4)
