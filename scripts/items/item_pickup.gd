class_name ItemPickup
extends Area3D
## أداة قابلة للالتقاط (درع/وقت/ريح). يعالج التأثير LevelRoot، ويعود العنصر بعد respawn_time.

signal picked(item: ItemPickup)

## إعدادات الأداة.
@export var config: ItemConfig

var _taken: bool = false
var _base_position: Vector3
var _phase: float = 0.0
var _mesh: MeshInstance3D


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)
	_base_position = global_position
	_phase = randf() * TAU
	_mesh = get_node_or_null("Mesh") as MeshInstance3D
	_apply_config()


func _apply_config() -> void:
	if config == null:
		return
	var shape := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if shape != null and shape.shape is SphereShape3D:
		var sphere := shape.shape as SphereShape3D
		sphere = sphere.duplicate() as SphereShape3D
		sphere.radius = config.pickup_radius
		shape.shape = sphere
	if _mesh != null:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = config.accent_color
		mat.emission_enabled = true
		mat.emission = config.accent_color
		mat.emission_energy_multiplier = 1.6
		_mesh.material_override = mat


func _process(delta: float) -> void:
	if _taken or config == null:
		return
	_phase += delta
	global_position.y = _base_position.y + sin(_phase * 2.0) * config.float_height
	rotate_y(deg_to_rad(config.spin_speed) * delta)


func _on_body_entered(body: Node3D) -> void:
	if _taken or not (body is Player):
		return
	_taken = true
	picked.emit(self)
	if config != null and not config.permanent:
		_respawn_after_delay()
	else:
		queue_free()


func _respawn_after_delay() -> void:
	visible = false
	monitoring = false
	var delay := 20.0
	if config != null:
		delay = config.respawn_time
	var timer := get_tree().create_timer(delay)
	await timer.timeout
	if not is_inside_tree():
		return
	visible = true
	monitoring = true
	_taken = false
