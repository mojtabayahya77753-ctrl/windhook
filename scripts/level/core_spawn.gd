@tool
class_name CoreSpawn
extends Marker3D
## نقطة نواة عاصفة. اسحب المشهد أو انسخ النقطة وغيّر المعرّف.

## معرّف فريد للنواة داخل المستوى.
@export var id: StringName = &"core_1"
## نصف قطر الالتقاط حول النواة (م).
@export_range(0.5, 5.0, 0.1) var pickup_radius: float = 1.6
## ارتفاع طفو النواة فوق النقطة (م).
@export_range(0.0, 4.0, 0.1) var float_height: float = 0.6


func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	if id == &"":
		warnings.append("النواة بلا معرّف id.")
	if LevelUtils.duplicate_id_count(self, id) > 1:
		warnings.append("المعرّف %s مكرر بين النوى." % id)
	var cfg := LevelUtils.find_level_config(self)
	if cfg != null:
		var total := LevelUtils.count_cores(self)
		if total < cfg.required_cores:
			warnings.append("عدد النوى (%d) أقل من required_cores (%d)." % [total, cfg.required_cores])
	if not LevelUtils.has_goal(self):
		warnings.append("المستوى بلا بوابة Goal.")
	return warnings
