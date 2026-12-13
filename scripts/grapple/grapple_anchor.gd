@tool
class_name GrappleAnchor
extends Area3D
## نقطة التقاط للخطّاف. ضعها في أي مكان وستتوهج سماويًا عند التصويب عليها.

## قطر الحلقة المرئية (م).
@export_range(0.2, 3.0, 0.1) var ring_radius: float = 0.9
## هل يمكن الالتقاط بهذه النقطة؟
@export var enabled: bool = true

var _hovered: bool = false
var _mesh: MeshInstance3D
var _spin_speed: float = 0.6


func _ready() -> void:
	if not Engine.is_editor_hint() and enabled:
		add_to_group("grappleable")
	_mesh = get_node_or_null("Ring") as MeshInstance3D


## نقطة الالتقاط الفعلية (منتصف الحلقة).
func get_anchor_point() -> Vector3:
	return global_position


## يغيّر حالة التوهج عند التصويب.
func set_hovered(value: bool) -> void:
	_hovered = value


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _mesh == null:
		return
	var target := 1.22 if _hovered else 1.0
	_mesh.scale = _mesh.scale.lerp(Vector3.ONE * target, clampf(delta * 9.0, 0.0, 1.0))
	_mesh.rotate_y(_spin_speed * delta)
