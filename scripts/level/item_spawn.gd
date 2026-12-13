@tool
class_name ItemSpawn
extends Marker3D
## نقطة أداة قابلة للالتقاط. اختر ملف ItemConfig من الـ Inspector.

## معرّف فريد للأداة داخل المستوى.
@export var id: StringName = &"item_1"
## نوع الأداة وتأثيرها (data/items/*.tres).
@export var config: ItemConfig
## ارتفاع طفو الأداة فوق النقطة (م).
@export_range(0.0, 4.0, 0.1) var float_height: float = 0.9


func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	if config == null:
		warnings.append("لم يتم اختيار ItemConfig لهذه النقطة.")
	if id == &"":
		warnings.append("نقطة الأداة بلا معرّف id.")
	if LevelUtils.duplicate_id_count(self, id) > 1:
		warnings.append("المعرّف %s مكرر بين نقاط الأدوات." % id)
	return warnings
