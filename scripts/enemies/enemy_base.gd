class_name EnemyBase
extends Node3D
## أساس مشترك للأعداء الثلاثة: اللاعب، خط الرؤية، التلغراف المرئي/المسموع.

## إعدادات العدو (data/enemies/*.tres).
@export var config: EnemyConfig

var balance: BalanceConfig
var player: Player = null
var spawn_position: Vector3 = Vector3.ZERO
var patrol_targets: Array[Vector3] = []
var telegraph_mesh: MeshInstance3D
var telegraph_material: StandardMaterial3D

var _pulse: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if config == null:
		config = EnemyConfig.new()
	balance = DataDB.balance()
	spawn_position = global_position
	add_to_group("enemies")
	_build_telegraph()
	call_deferred(&"_acquire_player")


func _acquire_player() -> void:
	if player != null and is_instance_valid(player):
		return
	for node in get_tree().get_nodes_in_group("player"):
		if node is Player:
			player = node as Player
			return


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if player == null or not is_instance_valid(player):
		_acquire_player()
		return
	_behaviour(delta)
	_pulse += delta
	if telegraph_mesh != null and telegraph_mesh.visible and telegraph_material != null:
		telegraph_material.emission_energy_multiplier = 2.0 + sin(_pulse * 22.0) * 1.1


## سلوك النوع المحدد.
func _behaviour(_delta: float) -> void:
	pass


func player_distance() -> float:
	if player == null:
		return INF
	return global_position.distance_to(player.global_position)


func player_direction(flatten: bool = false) -> Vector3:
	if player == null:
		return Vector3.FORWARD
	var dir := player.global_position + Vector3.UP * 1.0 - (global_position + Vector3.UP * 1.2)
	if flatten:
		dir.y = 0.0
	if dir.length_squared() < 0.0001:
		return Vector3.FORWARD
	return dir.normalized()


## مدى الرؤية بعد مضاعف التوازن.
func sight_range() -> float:
	var mult := 1.0
	if balance != null:
		mult = balance.enemy_sight_multiplier
	return config.sight_range * mult


## خط رؤية نظيف نحو اللاعب (عالم فقط).
func has_los() -> bool:
	if player == null:
		return false
	var space := get_world_3d().direct_space_state
	if space == null:
		return true
	var from := global_position + Vector3.UP * 1.4
	var to := player.global_position + Vector3.UP * 1.0
	var exclude: Array[RID] = []
	for child in get_children():
		if child is CollisionObject3D:
			exclude.append((child as CollisionObject3D).get_rid())
	var query := PhysicsRayQueryParameters3D.create(from, to, 1, exclude)
	return space.intersect_ray(query).is_empty()


## سرعة حركة/مطاردة بعد مضاعف التوازن.
func scaled_speed(base_speed: float) -> float:
	var mult := 1.0
	if balance != null:
		mult = balance.enemy_speed_multiplier
	return base_speed * mult


## الضرر بعد مضاعف التوازن.
func damage_amount() -> int:
	if balance != null:
		return balance.scaled_damage(config.damage)
	return config.damage


## يشغّل/يطفئ التلغراف (كرة توهج + صوت يُشغّله المستدعي).
func set_telegraph(active: bool) -> void:
	if telegraph_mesh != null:
		telegraph_mesh.visible = active


func _build_telegraph() -> void:
	telegraph_material = StandardMaterial3D.new()
	telegraph_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	telegraph_material.albedo_color = config.accent_color
	telegraph_material.emission_enabled = true
	telegraph_material.emission = config.accent_color
	telegraph_material.emission_energy_multiplier = 2.0
	telegraph_mesh = MeshInstance3D.new()
	telegraph_mesh.name = "TelegraphGlow"
	var sphere := SphereMesh.new()
	sphere.radius = 0.3
	sphere.height = 0.6
	telegraph_mesh.mesh = sphere
	telegraph_mesh.material_override = telegraph_material
	telegraph_mesh.position = Vector3(0.0, 1.5, 0.0)
	telegraph_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(telegraph_mesh)
	telegraph_mesh.visible = false
