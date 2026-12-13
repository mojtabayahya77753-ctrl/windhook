class_name Warden
extends EnemyBase
## الحارس: دورية على نقاط، يدفع اللاعب (بلا ضرر) داخل نافذة 60° ومدى 7 م بعد تلغراف 0.6 ث.

var _patrol_index: int = 0
var _facing: Vector3 = Vector3.FORWARD
var _cooldown: float = 0.0
var _telegraph_left: float = 0.0
var _charging: bool = false


func _behaviour(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)

	if not _charging:
		_patrol(delta)

	var to_player := player_direction(true)
	var dist := global_position.distance_to(player.global_position)
	if not _charging and _cooldown <= 0.0 and dist <= config.push_range:
		var angle := rad_to_deg(acos(clampf(_facing.normalized().dot(to_player), -1.0, 1.0)))
		if angle <= config.push_angle_deg * 0.5:
			_charging = true
			_telegraph_left = config.telegraph_time
			set_telegraph(true)
			AudioManager.play_sfx(&"click", -4.0, 0.9)

	if _charging:
		var face_yaw := atan2(-to_player.x, -to_player.z)
		rotation.y = lerp_angle(rotation.y, face_yaw, clampf(delta * 4.0, 0.0, 1.0))
		_telegraph_left -= delta
		if _telegraph_left <= 0.0:
			_push(to_player)
			_charging = false
			set_telegraph(false)
			_cooldown = config.attack_cooldown


func _patrol(delta: float) -> void:
	if patrol_targets.is_empty():
		return
	var target: Vector3 = patrol_targets[_patrol_index]
	var to_target := target - global_position
	to_target.y = 0.0
	if to_target.length() < 0.8:
		_patrol_index = (_patrol_index + 1) % patrol_targets.size()
		return
	var dir := to_target.normalized()
	_facing = dir
	global_position += dir * scaled_speed(config.move_speed) * delta
	var yaw := atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, yaw, clampf(delta * 5.0, 0.0, 1.0))


func _push(dir: Vector3) -> void:
	if player == null or not is_instance_valid(player):
		return
	if global_position.distance_to(player.global_position) > config.push_range + 1.5:
		return
	var push := dir
	push.y = 0.0
	if push.length_squared() < 0.01:
		push = -global_basis.z
	push = push.normalized()
	player.velocity = push * config.push_force + Vector3.UP * 3.2
	AudioManager.play_sfx(&"dash", -3.0, 0.7)
	var burst := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	burst.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(config.accent_color.r, config.accent_color.g, config.accent_color.b, 0.3)
	mat.no_depth_test = true
	burst.material_override = mat
	var scene := get_tree().current_scene
	if scene == null:
		return
	scene.add_child(burst)
	burst.global_position = player.global_position
	var tw := burst.create_tween()
	tw.set_parallel(true)
	tw.tween_property(burst, "scale", Vector3(4.0, 1.4, 4.0), 0.3)
	tw.tween_property(burst, "transparency", 1.0, 0.3)
	tw.chain().tween_callback(burst.queue_free)
