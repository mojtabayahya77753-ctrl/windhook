@tool
class_name Checkpoint
extends Marker3D
## نقطة بداية آمنة. ترتيب 1 هو البداية، والأرقام تصاعدية.

## ترتيب النقطة (1 = البداية).
@export_range(1, 99, 1) var order: int = 1
## نصف قطر التسجيل حول النقطة (م).
@export_range(0.5, 6.0, 0.1) var radius: float = 2.4


func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	if order < 1:
		warnings.append("ترتيب checkpoint يجب أن يكون 1 أو أكثر.")
	var parent := get_parent()
	if parent != null:
		for child in parent.get_children():
			if child == self or not (child is Checkpoint):
				continue
			if (child as Checkpoint).order == order:
				warnings.append("ترتيب checkpoint %d مكرر." % order)
				break
	return warnings
