class_name Player
extends CharacterBody3D
## لاعب Windhook: حركة نسبةً للكاميرا، اندفاع، قلوب/درع، وخطّاف ريح.

signal health_changed(hearts: int, shields: int)
signal died()
signal damaged(amount: int)
signal dash_changed(ready: bool, ratio: float)

## إعدادات اللاعب (data/player/player.tres).
@export var config: PlayerConfig
## قلوب ابتدائية (-1 = من الإعدادات).
@export var initial_hearts: int = -1

var hearts: int = 3
var shields: int = 0
var invulnerable_time: float = 0.0
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var air_dashes_left: int = 1
var wind_boost_timer: float = 0.0
var is_dead: bool = false

var _coyote_timer: float = 0.0
var _jump_buffer: float = 0.0
var _dash_dir: Vector3 = Vector3.ZERO
var _was_on_floor: bool = false
var _fall_speed: float = 0.0
var _shake_time: float = 0.0
var _shake_duration: float = 0.01
var _shake_strength: float = 0.0
var _base_fov: float = 75.0
var _fov_tween: Tween
var _spawn_transform: Transform3D
var _rng := RandomNumberGenerator.new()

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var grapple: GrappleHook = $GrappleHook
@onready var visual: Node3D = $Visual
@onready var shield_visual: MeshInstance3D = $Visual/ShieldMesh


func _ready() -> void:
	if config == null:
		config = DataDB.player()
	hearts = config.max_hearts if initial_hearts < 0 else initial_hearts
	shields = 0
	air_dashes_left = config.air_dashes
	add_to_group("player")
	_rng.randomize()
	camera_pivot.position = Vector3(0.0, config.camera_pivot_height, 0.0)
	spring_arm.spring_length = config.camera_distance
	spring_arm.collision_mask = 1
	spring_arm.add_excluded_object(get_rid())
	_base_fov = camera.fov
	grapple.setup(self, camera)
	grapple.attached.connect(_on_grapple_attached)
	_spawn_transform = global_transform
	_update_shield_visual()
	health_changed.emit(hearts, shields)
	dash_changed.emit(true, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion := event as InputEventMouseMotion
		var sens := config.mouse_sensitivity
		if Settings != null:
			sens *= Settings.sensitivity_scale
		camera_pivot.rotate_y(-motion.relative.x * sens)
		var invert := 1.0
		if Settings != null and Settings.invert_y:
			invert = -1.0
		var pitch := spring_arm.rotation.x - motion.relative.y * sens * invert
		spring_arm.rotation.x = clampf(pitch, deg_to_rad(config.pitch_min), deg_to_rad(config.pitch_max))


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_tick_timers(delta)
	grapple.update_hover()
	_handle_grapple_buttons()

	if Input.is_action_just_pressed(&"jump"):
		_jump_buffer = config.jump_buffer
	if Input.is_action_just_pressed(&"dash"):
		_try_dash()

	var wish := wish_direction()
	if grapple.is_attached():
		velocity.y -= 9.8 * config.gravity_multiplier * delta
		grapple.physics_step(delta, wish)
	else:
		_move_grounded(delta, wish)

	move_and_slide()

	if grapple.is_attached():
		grapple.post_move(delta)

	_clamp_horizontal_speed()
	_post_move(delta)


## اتجاه الرغبة نسبةً لكاميرا اللاعب، على المستوى الأفقي.
func wish_direction() -> Vector3:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var basis := camera_pivot.global_basis
	var forward := -basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := basis.x
	right.y = 0.0
	right = right.normalized()
	var wish := right * input.x + forward * -input.y
	if wish.length() > 1.0:
		wish = wish.normalized()
	return wish


func _handle_grapple_buttons() -> void:
	var held := Input.is_action_pressed(&"grapple")
	if held and not grapple.is_attached():
		grapple.try_attach()
	elif not held and grapple.is_attached():
		grapple.release()


func _move_grounded(delta: float, wish: Vector3) -> void:
	var grounded := is_on_floor()
	if grounded:
		_coyote_timer = config.coyote_time
		air_dashes_left = config.air_dashes
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
		velocity.y -= 9.8 * config.gravity_multiplier * delta
		velocity.y = maxf(velocity.y, -config.max_fall_speed)

	if dash_timer > 0.0:
		dash_timer -= delta
		velocity.x = _dash_dir.x * config.dash_speed
		velocity.z = _dash_dir.z * config.dash_speed
		velocity.y = move_toward(velocity.y, 0.0, 30.0 * delta)
		return

	if _jump_buffer > 0.0 and _coyote_timer > 0.0:
		velocity.y = config.jump_velocity
		_jump_buffer = 0.0
		_coyote_timer = 0.0
		AudioManager.play_sfx(&"jump", -3.0)

	var speed_cap := config.run_speed * _speed_multiplier()
	var target := wish * speed_cap
	var accel := config.ground_accel
	if not grounded:
		accel = config.air_control
	if wish.length_squared() < 0.01:
		accel = config.ground_decel if grounded else config.air_control * 0.5
		target = Vector3.ZERO
	velocity.x = move_toward(velocity.x, target.x, accel * delta)
	velocity.z = move_toward(velocity.z, target.z, accel * delta)


func _try_dash() -> void:
	if dash_timer > 0.0 or dash_cooldown_timer > 0.0 or is_dead:
		return
	var grounded := is_on_floor()
	if not grounded and air_dashes_left <= 0:
		return
	var dir := wish_direction()
	if dir.length_squared() < 0.01:
		dir = -camera_pivot.global_basis.z
		dir.y = 0.0
		dir = dir.normalized()
	if dir.length_squared() < 0.01:
		dir = Vector3.FORWARD
	_dash_dir = dir.normalized()
	velocity = _dash_dir * config.dash_speed
	dash_timer = config.dash_duration
	dash_cooldown_timer = config.dash_cooldown
	if not grounded:
		air_dashes_left -= 1
	AudioManager.play_sfx(&"dash", -2.0)
	dash_changed.emit(false, 0.0)


func _tick_timers(delta: float) -> void:
	_jump_buffer = maxf(0.0, _jump_buffer - delta)
	invulnerable_time = maxf(0.0, invulnerable_time - delta)
	wind_boost_timer = maxf(0.0, wind_boost_timer - delta)
	if dash_cooldown_timer > 0.0:
		var prev := dash_cooldown_timer
		dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - delta)
		var ratio := 1.0 - dash_cooldown_timer / maxf(0.001, config.dash_cooldown)
		dash_changed.emit(dash_cooldown_timer <= 0.0, ratio)
		if prev > 0.0 and dash_cooldown_timer <= 0.0:
			dash_changed.emit(true, 1.0)


func _post_move(delta: float) -> void:
	var grounded := is_on_floor()
	if grounded and not _was_on_floor and _fall_speed < -4.0:
		AudioManager.play_sfx(&"land", linear_to_db(clampf(absf(_fall_speed) / 30.0, 0.25, 1.0)))
		_shake(0.18)
	_was_on_floor = grounded
	_fall_speed = velocity.y
	_update_shake(delta)
	_update_facing(delta)
	_update_shield_visual()
	if invulnerable_time > 0.0 and visual != null:
		visual.visible = int(invulnerable_time * 14.0) % 2 == 0
	elif visual != null:
		visual.visible = true


func _clamp_horizontal_speed() -> void:
	var flat := Vector2(velocity.x, velocity.z)
	var limit := config.max_speed
	if flat.length() > limit:
		flat = flat.normalized() * limit
		velocity.x = flat.x
		velocity.z = flat.y
	if not GrappleMath.is_finite_vec(velocity):
		velocity = Vector3.ZERO
	if not GrappleMath.is_finite_vec(global_position):
		global_position = _spawn_transform.origin
		velocity = Vector3.ZERO


func _update_facing(delta: float) -> void:
	if visual == null:
		return
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	if flat.length_squared() < 0.5:
		return
	var target_yaw := atan2(-flat.x, -flat.z)
	visual.rotation.y = lerp_angle(visual.rotation.y, target_yaw, clampf(8.0 * delta, 0.0, 1.0))


func _update_shake(delta: float) -> void:
	if _shake_time > 0.0:
		_shake_time = maxf(0.0, _shake_time - delta)
		var weight := _shake_time / _shake_duration
		var amount := _shake_strength * weight
		camera.h_offset = _rng.randf_range(-amount, amount)
		camera.v_offset = _rng.randf_range(-amount, amount)
	elif camera != null:
		camera.h_offset = 0.0
		camera.v_offset = 0.0


func _shake(strength: float) -> void:
	_shake_strength = maxf(_shake_strength, strength)
	_shake_time = 0.3
	_shake_duration = 0.3


func _update_shield_visual() -> void:
	if shield_visual == null:
		return
	shield_visual.visible = shields > 0


func _speed_multiplier() -> float:
	return 1.15 if wind_boost_timer > 0.0 else 1.0


func _on_grapple_attached(_anchor: Area3D) -> void:
	air_dashes_left = config.air_dashes


## يستقبل إصابة. الدرع يمتص إصابة واحدة كاملة.
func take_damage(amount: int, source_pos: Vector3) -> void:
	if is_dead or invulnerable_time > 0.0 or amount <= 0:
		return
	if shields > 0:
		shields -= 1
		invulnerable_time = config.invulnerability_time
		AudioManager.play_sfx(&"shield_break", -1.0)
		_shake(0.3)
		_update_shield_visual()
		health_changed.emit(hearts, shields)
		return
	hearts = maxi(0, hearts - amount)
	invulnerable_time = config.invulnerability_time
	var away := global_position - source_pos
	away.y = 0.0
	if away.length_squared() < 0.01:
		away = global_basis.z
	away = away.normalized()
	velocity = away * config.knockback_force + Vector3.UP * 2.5
	AudioManager.play_sfx(&"hurt")
	_shake(config.hurt_shake)
	damaged.emit(amount)
	health_changed.emit(hearts, shields)
	if hearts <= 0:
		is_dead = true
		grapple.release(false)
		died.emit()


## يمنح دروعًا حتى الحد الأقصى.
func add_shields(amount: int, maximum: int) -> void:
	shields = mini(maximum, shields + amount)
	_update_shield_visual()
	health_changed.emit(hearts, shields)


## يفعّل مضاعف سرعة الريح.
func apply_wind_boost(duration: float) -> void:
	wind_boost_timer = maxf(wind_boost_timer, duration)


## يعيد الاندفاع فورًا.
func refill_dash() -> void:
	dash_cooldown_timer = 0.0
	air_dashes_left = config.air_dashes
	dash_changed.emit(true, 1.0)


## ركلة FOV قصيرة عند التحرير.
func fov_kick(amount: float, duration: float) -> void:
	if camera == null:
		return
	if _fov_tween != null and _fov_tween.is_valid():
		_fov_tween.kill()
	camera.fov = _base_fov + amount
	_fov_tween = create_tween()
	_fov_tween.tween_property(camera, "fov", _base_fov, maxf(0.05, duration))


## يعيد اللاعب لموضع (checkpoint) بلا لمس القلوب.
func teleport_to(where: Transform3D) -> void:
	grapple.detach_silent()
	global_position = where.origin
	velocity = Vector3.ZERO
	dash_timer = 0.0
	invulnerable_time = 0.8
	is_dead = false
	_update_shield_visual()


## يسجل نقطة البداية الأصلية للمستوى.
func set_spawn(where: Transform3D) -> void:
	_spawn_transform = where
	teleport_to(where)


## سرعة أفقية حالية (للعرض والاختبارات).
func horizontal_speed() -> float:
	return Vector2(velocity.x, velocity.z).length()
