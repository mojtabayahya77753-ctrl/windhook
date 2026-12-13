class_name Sentry
extends EnemyBase
## المرصد: ثابت/يدور، يرى على مدى 20 م، يلمّع تحذيرًا 0.35 ث ثم يرمي مقذوفًا.

var _cooldown: float = 0.0
var _telegraph_left: float = 0.0
var _charging: bool = false
var _aim: Vector3 = Vector3.FORWARD
var _projectile_scene: PackedScene


func _ready() -> void:
	super._ready()
	if Engine.is_editor_hint():
		return
	if ResourceLoader.exists("res://scenes/enemies/sentry_projectile.tscn"):
		_projectile_scene = load("res://scenes/enemies/sentry_projectile.tscn") as PackedScene


func _behaviour(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if config.move_mode == EnemyConfig.MoveMode.ROTATE and not _charging:
		rotation.y += deg_to_rad(config.rotate_speed_deg) * delta

	var dist := player_distance()
	var sees := dist <= sight_range() and has_los()
	if sees:
		var dir := player_direction()
		_aim = dir
		var target_yaw := atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * 3.5, 0.0, 1.0))
		if not _charging and _cooldown <= 0.0:
			_charging = true
			_telegraph_left = config.telegraph_time
			set_telegraph(true)
			AudioManager.play_sfx(&"click", -5.0, 0.65)

	if _charging:
		_telegraph_left -= delta
		if _telegraph_left <= 0.0:
			_fire()
			_charging = false
			set_telegraph(false)
			_cooldown = config.attack_cooldown


func _fire() -> void:
	if _projectile_scene == null:
		# بديل بلا مشهد: ضرر مباشر إن كان اللاعب في المدى والرؤية نظيفة.
		if player_distance() <= config.sight_range and has_los():
			var dmg := damage_amount()
			if dmg > 0:
				player.take_damage(dmg, global_position)
		return
	var proj := _projectile_scene.instantiate() as SentryProjectile
	if proj == null:
		return
	var scene := get_tree().current_scene
	if scene == null:
		scene = get_parent()
	scene.add_child(proj)
	proj.global_position = global_position + Vector3.UP * 1.3 + _aim * 0.6
	proj.setup(_aim, config.projectile_speed, damage_amount(), config.projectile_lifetime)
	AudioManager.play_sfx(&"grapple_release", -8.0, 1.4)
