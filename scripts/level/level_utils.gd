class_name LevelUtils
extends RefCounted
## مساعدات مشتركة لسكربتات المستوى وفحص الإعدادات، تعمل في المحرر واللعبة.

## يبحث عن LevelConfig في جذر المشهد (سكربت LevelRoot أو LevelConfig).
static func find_level_config(node: Node) -> LevelConfig:
	var root := node
	while root.get_parent() != null:
		root = root.get_parent()
	if root.get("config") is LevelConfig:
		return root.get("config") as LevelConfig
	return null


## عدد نقاط النوى في المشهد.
static func count_cores(node: Node) -> int:
	var root := node
	while root.get_parent() != null:
		root = root.get_parent()
	return _count_cores_recursive(root)


static func _count_cores_recursive(node: Node) -> int:
	var total := 0
	for child in node.get_children():
		if child is CoreSpawn:
			total += 1
		total += _count_cores_recursive(child)
	return total


## هل يوجد Goal (Area3D بسكربت goal_gate) في المشهد؟
static func has_goal(node: Node) -> bool:
	var root := node
	while root.get_parent() != null:
		root = root.get_parent()
	return _has_goal_recursive(root)


static func _has_goal_recursive(node: Node) -> bool:
	for child in node.get_children():
		if child is GoalGate:
			return true
		if _has_goal_recursive(child):
			return true
	return false


## عدد النقاط من نفس النوع بنفس المعرّف بين أبناء الأب.
static func duplicate_id_count(node: Node, id: StringName) -> int:
	var parent := node.get_parent()
	if parent == null:
		return 1
	var total := 0
	var script_res: Script = node.get_script() as Script
	for child in parent.get_children():
		if child == node:
			total += 1
			continue
		if child.get_script() != script_res:
			continue
		if child.get("id") == id:
			total += 1
	return total
