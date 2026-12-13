class_name GrappleHook
extends Node3D
## خطّاف الريح: شعاع من الكاميرا، حبل لا يدفع اللاعب، وتأرجح بالجاذبية.

signal attached(anchor: Area3D)
signal released(speed: float)
signal blocked()
signal target_changed(valid: bool)

const WORLD_MASK: int = 1
const ROPE_COLOR: Color = Color(0.42, 0.9, 1.0, 1.0)

## إعدادات اللاعب (تحوي كل أرقام الخطاف).
@export var config: PlayerConfig
## مادة الحبل (سماوية بلا إضاءة).
@export var rope_material: Material

var _player: CharacterBody3D
var _camera: Camera3D
var _anchor: Area3D = null
var _rope_length: float = 0.0
var _blocked_timer: float = 0.0
var _hover: Area3D = null
var _hover_valid: bool = false
var _rope_mesh: ImmediateMesh
var _rope_instance: MeshInstance3D
var _head: MeshInstance3D
var _space: PhysicsDirectSpaceState3D


func setup(player: CharacterBody3D, camera: Camera3D) -> void:
	_player = player
	_camera = camera
	if config == null:
		config = DataDB.player()
	_space = get_world_3d().direct_space_state


func _ready() -> void:
	if config == null:
		config = DataDB.player()
	_build_visuals()
	set_physics_process(true)


func _build_visuals() -> void:
	_rope_mesh = ImmediateMesh.new()
	_rope_instance = MeshInstance3D.new()
	_rope_instance.name = "RopeMesh"
	_rope_instance.mesh = _rope_mesh
	_rope_instance.top_level = true
	_rope_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if rope_material != null:
		_rope_instance.material_override = rope_material
	else:
		_rope_instance.material_override = _default_rope_material()
	add_child(_rope_instance)
	_rope_instance.visible = false

	_head = MeshInstance3D.new()
	_head.name = "HookHead"
	var sphere := SphereMesh.new()
	sphere.radius = 0.18
	sphere.height = 0.36
	_head.mesh = sphere
	_head.top_level = true
	_head.material_override = _rope_instance.material_override
	add_child(_head)
	_head.visible = false


func _default_rope_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = ROPE_COLOR
	mat.vertex_color_use_as_albedo = true
	return mat


func is_attached() -> bool:
	return _anchor != null


func get_anchor() -> Area3D:
	return _anchor


func get_rope_length() -> float:
	return _rope_length


func get_hover_target() -> Area3D:
	return _hover


func has_valid_target() -> bool:
	return _hover_valid


func anchor_point(area: Area3D) -> Vector3:
	if area == null or not is_instance_valid(area):
		return Vector3.ZERO
	if area.has_method("get_anchor_point"):
		return area.get_anchor_point() as Vector3
	return area.global_position


## يبحث عن أفضل هدف تصويب صالح (مدى + زاوية + خط رؤية). يحدّث التوهج والمؤشر.
func update_hover() -> void:
	if _anchor != null or _camera == null or _player == null:
		_set_hover(null)
		return
	var origin := _camera.global_position
	var forward := -_camera.global_basis.z
	var assist := config.grapple_aim_assist_deg if config != null else 14.0
	var reach := config.grapple_range if config != null else 55.0
	var best: Area3D = null
	var best_angle := 180.0
	var best_dist := INF
	for node in get_tree().get_nodes_in_group("grappleable"):
		var area := node as Area3D
		if area == null or not is_instance_valid(area):
			continue
		var point := anchor_point(area)
		var dist := _player.global_position.distance_to(point)
		if dist > reach:
			continue
		var to_point := point - origin
		if to_point.length_squared() < 0.0001:
			continue
		var angle := rad_to_deg(acos(clampf(forward.dot(to_point.normalized()), -1.0, 1.0)))
		if angle > assist:
			continue
		if not _has_los(origin, point):
			continue
		if angle < best_angle - 0.001 or (absf(angle - best_angle) <= 0.001 and dist < best_dist):
			best_angle = angle
			best_dist = dist
			best = area
	_set_hover(best)


func _set_hover(area: Area3D) -> void:
	# المرساة قد تُحذف من المشهد أثناء اللعب: ننظّف المرجع قبل أي مقارنة.
	if area != null and not is_instance_valid(area):
		area = null
	if _hover != null and not is_instance_valid(_hover):
		_hover = null
	if _hover == area and _hover_valid == (area != null):
		return
	if _hover != null and _hover.has_method("set_hovered"):
		_hover.set_hovered(false)
	_hover = area
	_hover_valid = area != null
	if _hover != null and _hover.has_method("set_hovered"):
		_hover.set_hovered(true)
	target_changed.emit(_hover_valid)


## يحاول الالتقاط. يرجع true عند النجاح.
func try_attach() -> bool:
	if _anchor != null or _player == null:
		return false
	update_hover()
	if _hover == null:
		return false
	var point := anchor_point(_hover)
	_anchor = _hover
	_rope_length = maxf(1.0, _player.global_position.distance_to(point))
	_blocked_timer = 0.0
	_rope_instance.visible = true
	_head.visible = true
	AudioManager.play_sfx(&"grapple_attach")
	attached.emit(_anchor)
	return true


## يحرر الحبل مع دفعة +6% (أو بلا دفعة عند الفك التلقائي).
func release(apply_boost: bool = true) -> void:
	if _anchor == null or _player == null:
		return
	if apply_boost and config != null:
		_player.velocity = GrappleMath.release_boost(_player.velocity, config.grapple_release_boost)
	var speed := _player.velocity.length()
	_anchor = null
	_blocked_timer = 0.0
	_rope_instance.visible = false
	_head.visible = false
	AudioManager.play_sfx(&"grapple_release")
	released.emit(speed)


## يفك الحبل بلا صوت ( rebirth / سقوط ).
func detach_silent() -> void:
	if _anchor == null:
		return
	_anchor = null
	_blocked_timer = 0.0
	if _rope_instance != null:
		_rope_instance.visible = false
	if _head != null:
		_head.visible = false


## خطوة فيزيائية قبل move_and_slide: تحكم مماسي + تخميد + لف/إرخاء.
func physics_step(dt: float, wish_dir: Vector3) -> void:
	if _anchor == null or _player == null or config == null:
		return
	if not is_instance_valid(_anchor):
		release(false)
		return
	var point := anchor_point(_anchor)
	var reel := 0.0
	if Input.is_action_pressed(&"reel_in"):
		reel -= config.grapple_reel_in * dt
	if Input.is_action_pressed(&"reel_out"):
		reel += config.grapple_reel_out * dt
	_rope_length = clampf(_rope_length + reel, 2.0, config.grapple_max_rope)
	_player.velocity = GrappleMath.tangential_input(_player.velocity, _player.global_position, point, wish_dir, config.grapple_tangent_accel, dt)
	_player.velocity = GrappleMath.damp(_player.velocity, config.grapple_damping, dt)
	if not GrappleMath.is_finite_vec(_player.velocity):
		_player.velocity = Vector3.ZERO
		release(false)
		return
	if GrappleMath.rope_exceeded(_player.global_position, point, config.grapple_max_rope):
		release(false)
		return
	var blocked_now := not _has_los(_player.global_position + Vector3.UP, point)
	if blocked_now:
		_blocked_timer += dt
		if _blocked_timer >= config.grapple_blocked_timeout:
			blocked.emit()
			release(false)
	else:
		_blocked_timer = 0.0


## بعد move_and_slide: يقيد الموضع على سطح الكرة ويحذف السرعة الشعاعية للخارج.
func post_move(dt: float) -> void:
	if _anchor == null or _player == null or config == null:
		return
	if not is_instance_valid(_anchor):
		release(false)
		return
	var point := anchor_point(_anchor)
	var result := GrappleMath.constrain(_player.global_position, point, _rope_length, _player.velocity)
	_player.global_position = result["position"] as Vector3
	_player.velocity = result["velocity"] as Vector3
	if not GrappleMath.is_finite_vec(_player.global_position) or not GrappleMath.is_finite_vec(_player.velocity):
		_player.velocity = Vector3.ZERO
		release(false)
		return
	_player.velocity = GrappleMath.clamp_speed(_player.velocity, config.max_speed)
	if _player.is_on_floor() and _player.velocity.y < -0.2:
		release(false)
		return
	if GrappleMath.rope_exceeded(_player.global_position, point, config.grapple_max_rope):
		release(false)
		return
	# لا يترك الحبل يمر عبر الجدار: اختبار إضافي بعد الحركة.
	if not _has_los(_player.global_position + Vector3.UP, point):
		_blocked_timer += dt
		if _blocked_timer >= config.grapple_blocked_timeout:
			blocked.emit()
			release(false)


## خط رؤية نظيف بين نقطتين مع تجاهل اللاعب.
func _has_los(from: Vector3, to: Vector3) -> bool:
	if _space == null:
		_space = get_world_3d().direct_space_state
	if _space == null:
		return true
	var exclude: Array[RID] = []
	if _player != null:
		exclude.append(_player.get_rid())
	var query := PhysicsRayQueryParameters3D.create(from, to, WORLD_MASK, exclude)
	var hit := _space.intersect_ray(query)
	return hit.is_empty()


func _process(_delta: float) -> void:
	if _anchor != null and is_instance_valid(_anchor) and _player != null:
		var point := anchor_point(_anchor)
		_draw_rope(_player.global_position + Vector3(0.0, 0.6, 0.0), point)
		_head.global_position = point
		_rope_instance.visible = true
	else:
		_rope_instance.visible = false
		_head.visible = false


func _draw_rope(from: Vector3, to: Vector3) -> void:
	if _rope_mesh == null:
		return
	var segments := 12
	if config != null:
		segments = maxi(2, config.grapple_rope_segments)
	_rope_mesh.clear_surfaces()
	_rope_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	var dist := from.distance_to(to)
	var sag := minf(0.8, dist * 0.02)
	for i in segments + 1:
		var t := float(i) / float(segments)
		var p := from.lerp(to, t)
		p.y -= sin(t * PI) * sag
		_rope_mesh.surface_set_color(ROPE_COLOR)
		_rope_mesh.surface_add_vertex(p)
	_rope_mesh.surface_end()
