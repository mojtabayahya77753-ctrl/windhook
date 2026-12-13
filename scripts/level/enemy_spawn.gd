@tool
class_name EnemySpawn
extends Marker3D
## نقطة ظهور عدو. اختر ملف EnemyConfig من الـ Inspector.
## نقاط الدورية: أضف Marker3D أبناء بأسماء Patrol1، Patrol2... للحارس.

## معرّف فريد للعدو داخل المستوى.
@export var id: StringName = &"enemy_1"
## نوع العدو وأرقامه (data/enemies/*.tres).
@export var config: EnemyConfig
## ارتفاع ظهور العدو فوق النقطة (م).
@export_range(0.0, 5.0, 0.1) var spawn_height: float = 1.2


func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	if config == null:
		warnings.append("لم يتم اختيار EnemyConfig لهذه النقطة.")
	if id == &"":
		warnings.append("نقطة العدو بلا معرّف id.")
	if LevelUtils.duplicate_id_count(self, id) > 1:
		warnings.append("المعرّف %s مكرر بين نقاط الأعداء." % id)
	if not LevelUtils.has_goal(self):
		warnings.append("المستوى بلا بوابة Goal.")
	return warnings


## نقاط الدورية الأبناء (مرتبة بالاسم).
func patrol_points() -> Array[Node3D]:
	var points: Array[Node3D] = []
	for child in get_children():
		if child is Node3D:
			points.append(child as Node3D)
	return points
