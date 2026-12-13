@tool
class_name GoalGate
extends Area3D
## بوابة الخروج. تفتح عند جمع كل النوى، وتُكمل المستوى عند دخول اللاعب.

signal player_entered(player: Player)

## لون البوابة وهي مقفلة.
@export var locked_color: Color = Color(1.0, 0.32, 0.28, 1.0)
## لون البوابة وهي مفتوحة.
@export var open_color: Color = Color(0.35, 1.0, 0.55, 1.0)
## هل البوابة مفتوحة الآن؟ (يغيّره LevelRoot)
@export var is_open: bool = false

var _ring: MeshInstance3D
var _material: StandardMaterial3D


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)
	_ring = get_node_or_null("Ring") as MeshInstance3D
	if _ring != null:
		_material = StandardMaterial3D.new()
		_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material.albedo_color = open_color if is_open else locked_color
		_material.emission_enabled = true
		_material.emission = open_color if is_open else locked_color
		_material.emission_energy_multiplier = 2.2 if is_open else 1.2
		_ring.material_override = _material
	_apply_visual()


## يفتح/يقفل البوابة ويحدّث لونها.
func set_open(value: bool) -> void:
	is_open = value
	_apply_visual()


func _apply_visual() -> void:
	if _material != null:
		var col := open_color if is_open else locked_color
		_material.albedo_color = col
		_material.emission = col
		_material.emission_energy_multiplier = 2.4 if is_open else 1.1
	if _ring != null:
		_ring.scale = Vector3.ONE * (1.08 if is_open else 0.92)


func _on_body_entered(body: Node3D) -> void:
	if is_open and body is Player:
		player_entered.emit(body as Player)
