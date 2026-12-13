class_name Wisp
extends EnemyBase
## الشبح: يتجول، يكتشف على 9 م، يطارد بسرعة 9 م/ث، وينفجر عند اللمس.

var _chasing: bool = false
var _wander: float = 0.0
var _dead: bool = false
var _respawn_left: float = 0.0
var _telegraph_left: float = 0.0
var _charging: bool = false
var _base_y: float = 0.0


func _ready() -> void:
	super._ready()
	if Engine.is_editor_hint():
		return
	_base_y = global_position.y
	_wander = randf() * TAU


func _behaviour(delta: float) -> void:
	if _dead:
		_respawn_left -= delta
		if _respawn_left <= 0.0:
			_revive()
		return

	var dist := player_distance()
	if dist <= sight_range():
		_chasing = true

	if _chasing and player != null and not _charging:
		var dir := player_direction()
		global_position += dir * scaled_speed(config.move_speed) * delta
		rotation.y = atan2(-dir.x, -dir.z)
		rotation.x = lerp_angle(rotation.x, asin(clampf(dir.y, -1.0, 1.0)) * 0.4, 0.1)
		if dist <= config.explode_radius * 1.7:
			_charging = true
			_telegraph_left = config.telegraph_time
			set_telegraph(true)
			AudioManager.play_sfx(&"click", -3.0, 1.7)
	else:
		_wander += delta * 0.8
		global_position.x = spawn_position.x + cos(_wander) * 2.6
		global_position.z = spawn_position.z + sin(_wander * 0.77) * 2.6
		global_position.y = _base_y + sin(_wander * 1.31) * 0.5
		rotation.y += delta * 0.7

	if _charging:
		_telegraph_left -= delta
		if _telegraph_left <= 0.0:
			_explode()


func _explode() -> void:
	_charging = false
	set_telegraph(false)
	if player != null and is_instance_valid(player):
		if global_position.distance_to(player.global_position) <= config.explode_radius:
			var dmg := damage_amount()
			if dmg > 0:
				player.take_damage(dmg, global_position)
	var burst := _spawn_burst()
	if burst != null:
		var tw := burst.create_tween()
		tw.set_parallel(true)
		tw.tween_property(burst, "scale", Vector3.ONE * 3.2, 0.35)
		tw.tween_property(burst, "transparency", 1.0, 0.35)
	_dead = true
	visible = false
	_respawn_left = config.respawn_time
	_chasing = false


func _spawn_burst() -> MeshInstance3D:
	var burst := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = config.explode_radius
	sphere.height = config.explode_radius * 2.0
	burst.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(config.accent_color.r, config.accent_color.g, config.accent_color.b, 0.55)
	mat.no_depth_test = true
	burst.material_override = mat
	burst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	burst.scale = Vector3.ONE * 0.2
	var scene := get_tree().current_scene
	if scene == null:
		return null
	scene.add_child(burst)
	burst.global_position = global_position
	burst.create_tween().tween_callback(burst.queue_free).set_delay(0.5)
	return burst


func _revive() -> void:
	_dead = false
	visible = true
	global_position = spawn_position
	_base_y = spawn_position.y
