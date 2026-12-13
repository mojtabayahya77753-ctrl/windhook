extends SceneTree
## يبني مواد اللعبة وبيئة العاصفة المشتركة (كل الموارد .tres عبر المحرك).

const MAT_DIR := "res://assets/materials"
const ENV_DIR := "res://assets/env"

const PICKUP_SHADER := "res://shaders/pickup_glow.gdshader"
const FOG_SHADER := "res://shaders/fog_card.gdshader"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(MAT_DIR))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ENV_DIR))
	var made: int = 0
	made += _save(_std("stone_platform", Color(0.34, 0.38, 0.43), 0.92, 0.0))
	made += _save(_std("stone_dark", Color(0.2, 0.24, 0.28), 0.95, 0.0))
	made += _save(_std("stone_warm", Color(0.42, 0.38, 0.34), 0.88, 0.0))
	made += _save(_glow("accent_cyan", Color(0.32, 0.88, 1.0), 2.6))
	made += _save(_glow("accent_amber", Color(1.0, 0.7, 0.22), 3.0))
	made += _save(_glow("accent_green", Color(0.4, 1.0, 0.6), 2.6))
	made += _save(_glow("danger_red", Color(1.0, 0.32, 0.3), 2.4))
	made += _save(_std("player_body", Color(0.8, 0.87, 0.93), 0.55, 0.1))
	made += _save(_std("player_scarf", Color(0.36, 0.86, 1.0), 0.6, 0.0, true))
	made += _save(_rope_material())
	made += _save(_pickup_material())
	made += _save(_fog_material())
	var env := _build_environment()
	var env_err := ResourceSaver.save(env, ENV_DIR + "/storm_env.tres")
	print("build_assets: materials=%d env=%s => %s" % [made, error_string(env_err), ENV_DIR + "/storm_env.tres"])
	quit(0 if env_err == OK else 1)


func _std(mat_name: String, albedo: Color, roughness: float, metallic: float, emissive: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_name = mat_name
	mat.albedo_color = albedo
	mat.roughness = roughness
	mat.metallic = metallic
	if emissive:
		mat.emission_enabled = true
		mat.emission = albedo
		mat.emission_energy_multiplier = 0.8
	return mat


func _glow(mat_name: String, color: Color, energy: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_name = mat_name
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = energy
	mat.disable_receive_shadows = true
	return mat


func _rope_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_name = "rope_cyan"
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.42, 0.9, 1.0)
	mat.vertex_color_use_as_albedo = true
	mat.emission_enabled = true
	mat.emission = Color(0.42, 0.9, 1.0)
	mat.emission_energy_multiplier = 1.8
	mat.no_depth_test = false
	return mat


func _pickup_material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.resource_name = "pickup_glow"
	var shader := load(PICKUP_SHADER) as Shader
	if shader != null:
		mat.shader = shader
	mat.set_shader_parameter("glow_color", Color(1.0, 0.72, 0.25))
	mat.set_shader_parameter("energy", 2.2)
	return mat


func _fog_material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.resource_name = "fog_card"
	var shader := load(FOG_SHADER) as Shader
	if shader != null:
		mat.shader = shader
	mat.set_shader_parameter("tint", Color(0.42, 0.62, 0.72))
	mat.set_shader_parameter("density", 0.32)
	return mat


func _save(mat: Material) -> int:
	var path := MAT_DIR + "/" + str(mat.resource_name) + ".tres"
	var err := ResourceSaver.save(mat, path)
	if err != OK:
		push_error("تعذّر حفظ المادة %s: %s" % [path, error_string(err)])
		return 0
	return 1


func _build_environment() -> Environment:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.055, 0.09, 0.14)
	sky_mat.sky_horizon_color = Color(0.24, 0.32, 0.38)
	sky_mat.sky_curve = 0.12
	sky_mat.ground_bottom_color = Color(0.02, 0.03, 0.045)
	sky_mat.ground_horizon_color = Color(0.14, 0.18, 0.22)
	sky_mat.sun_angle_max = 24.0
	sky_mat.sun_curve = 0.12
	sky_mat.energy_multiplier = 0.85
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.55
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.05
	env.tonemap_white = 6.0

	env.glow_enabled = true
	env.glow_intensity = 0.75
	env.glow_strength = 1.05
	env.glow_bloom = 0.12
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_hdr_threshold = 1.05
	env.glow_hdr_scale = 1.6

	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color(0.3, 0.42, 0.5)
	env.fog_light_energy = 0.7
	env.fog_sun_scatter = 0.2
	env.fog_density = 0.011
	env.fog_aerial_perspective = 0.55
	env.fog_sky_affect = 0.35

	env.ssao_enabled = true
	env.ssao_radius = 1.4
	env.ssao_intensity = 1.3
	env.ssao_power = 1.6
	env.ssao_detail = 0.6

	env.ssil_enabled = true
	env.ssil_intensity = 0.8
	env.ssil_radius = 5.0

	# اختيار GI واحد واضح: SDFGI لأن المستويات مفتوحة وتتغير فيها الإضاءة ديناميكيًا.
	env.sdfgi_enabled = true
	env.sdfgi_use_occlusion = true
	env.sdfgi_read_sky_light = true
	env.sdfgi_bounce_feedback = 0.4
	env.sdfgi_cascades = 3
	env.sdfgi_min_cell_size = 0.3
	env.sdfgi_energy = 1.0

	env.adjustment_enabled = true
	env.adjustment_brightness = 1.02
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.08
	return env
