extends SceneTree
## يبني المستويات الثلاثة عبر المحرك: منصات، مراسي خطّاف، نوى، أعداء، أدوات، checkpoints، بوابة.

const MAT := "res://assets/materials/"
const ENV_PATH := "res://assets/env/storm_env.tres"
const ANCHOR_SCENE := "res://scenes/grapple_anchor.tscn"
const LEVEL_SCRIPT := "res://scripts/level/level_root.gd"

var _ok: int = 0
var _fail: int = 0


func _initialize() -> void:
	_build(1, [
		{"pos": Vector3(0, 0, 0), "size": Vector2(18, 16)},
		{"pos": Vector3(2, 1.5, 26), "size": Vector2(14, 12)},
		{"pos": Vector3(10, 4, 54), "size": Vector2(12, 12)},
		{"pos": Vector3(-4, 7, 82), "size": Vector2(12, 12)},
		{"pos": Vector3(0, 10, 108), "size": Vector2(18, 18)},
	], [
		Vector3(0, 8, 14), Vector3(6, 10, 40), Vector3(4, 14, 68), Vector3(-2, 17, 96),
	], [
		Vector3(2, 1.5, 26), Vector3(10, 4, 54), Vector3(-4, 7, 82),
	], [
		[Vector3(11, 4, 52), "res://data/items/shield_cell.tres"],
	], [
		[Vector3(2, 1.5, 30), "res://data/enemies/sentry.tres", []],
		[Vector3(10, 4, 58), "res://data/enemies/sentry.tres", []],
	], [
		[Vector3(0, 0.2, 0), 1], [Vector3(8, 4.2, 50), 2], [Vector3(0, 10.2, 102), 3],
	], Vector3(0, 11.8, 111), "الأبراج المهدّمة")

	_build(2, [
		{"pos": Vector3(0, 0, 0), "size": Vector2(16, 14)},
		{"pos": Vector3(24, 2, 24), "size": Vector2(10, 10)},
		{"pos": Vector3(0, 5, 48), "size": Vector2(10, 10)},
		{"pos": Vector3(-26, 8, 70), "size": Vector2(10, 10)},
		{"pos": Vector3(0, 11, 94), "size": Vector2(12, 12)},
		{"pos": Vector3(26, 14, 118), "size": Vector2(16, 16)},
	], [
		Vector3(0, 10, 16), Vector3(18, 12, 38), Vector3(-8, 14, 62),
		Vector3(-20, 16, 88), Vector3(8, 18, 110),
	], [
		Vector3(24, 2, 24), Vector3(-26, 8, 70), Vector3(26, 14, 118),
	], [
		[Vector3(-1, 5, 46), "res://data/items/time_shard.tres"],
		[Vector3(1, 5, 50), "res://data/items/wind_cell.tres"],
		[Vector3(28, 14, 114), "res://data/items/shield_cell.tres"],
	], [
		[Vector3(24, 2, 24), "res://data/enemies/wisp.tres", []],
		[Vector3(0, 5, 48), "res://data/enemies/wisp.tres", []],
		[Vector3(-26, 8, 70), "res://data/enemies/wisp.tres", []],
		[Vector3(0, 11, 98), "res://data/enemies/sentry.tres", []],
	], [
		[Vector3(0, 0.2, 0), 1], [Vector3(0, 5.2, 48), 2],
		[Vector3(-26, 8.2, 70), 3], [Vector3(26, 14.2, 112), 4],
	], Vector3(26, 15.8, 122), "حقول العواصف")

	_build(3, [
		{"pos": Vector3(0, 0, 0), "size": Vector2(16, 16)},
		{"pos": Vector3(20, 3, 26), "size": Vector2(10, 10)},
		{"pos": Vector3(-4, 6, 52), "size": Vector2(10, 10)},
		{"pos": Vector3(-28, 9, 76), "size": Vector2(12, 12)},
		{"pos": Vector3(6, 12, 100), "size": Vector2(12, 12)},
		{"pos": Vector3(30, 15, 124), "size": Vector2(14, 14)},
		{"pos": Vector3(6, 18, 150), "size": Vector2(18, 18)},
	], [
		Vector3(0, 9, 18), Vector3(14, 13, 44), Vector3(-14, 16, 68),
		Vector3(-18, 18, 94), Vector3(16, 20, 116), Vector3(24, 24, 142),
	], [
		Vector3(20, 3, 26), Vector3(-28, 9, 76), Vector3(30, 15, 124),
	], [
		[Vector3(22, 3, 30), "res://data/items/shield_cell.tres"],
		[Vector3(-31, 9, 80), "res://data/items/wind_cell.tres"],
		[Vector3(33, 15, 120), "res://data/items/time_shard.tres"],
	], [
		[Vector3(-28, 9, 76), "res://data/enemies/warden.tres", [Vector3(-24, 9, 72), Vector3(-32, 9, 80)]],
		[Vector3(6, 12, 104), "res://data/enemies/sentry.tres", []],
		[Vector3(30, 15, 124), "res://data/enemies/warden.tres", [Vector3(26, 15, 120), Vector3(34, 15, 128)]],
		[Vector3(6, 18, 146), "res://data/enemies/wisp.tres", []],
	], [
		[Vector3(0, 0.2, 0), 1], [Vector3(-4, 6.2, 52), 2],
		[Vector3(6, 12.2, 100), 3], [Vector3(6, 18.2, 144), 4],
	], Vector3(6, 19.8, 156), "قلب الإعصار")

	print("build_levels: saved=%d failed=%d" % [_ok, _fail])
	quit(0 if _fail == 0 else 1)


func _build(index: int, platforms: Array, anchors: Array, cores: Array, items: Array, enemies: Array, checkpoints: Array, goal_center: Vector3, level_name: String) -> void:
	var root := Node3D.new()
	root.name = "Level%02d" % index
	root.set_script(load(LEVEL_SCRIPT))
	root.set("config", load("res://levels/configs/level_0%d.tres" % index))

	_add_world(root)
	var geometry := Node3D.new()
	geometry.name = "Geometry"
	root.add_child(geometry)
	for i in platforms.size():
		var spec := platforms[i] as Dictionary
		_platform(geometry, "Platform_%02d" % (i + 1), spec["pos"] as Vector3, spec["size"] as Vector2)

	var anchor_root := Node3D.new()
	anchor_root.name = "GrappleAnchors"
	root.add_child(anchor_root)
	var anchor_scene := load(ANCHOR_SCENE) as PackedScene
	for i in anchors.size():
		var pos := anchors[i] as Vector3
		var anchor := anchor_scene.instantiate() as Node3D
		anchor.name = "Anchor_%02d" % (i + 1)
		anchor.position = pos
		anchor_root.add_child(anchor)

	var core_root := Node3D.new()
	core_root.name = "Cores"
	root.add_child(core_root)
	for i in cores.size():
		var marker := Marker3D.new()
		marker.name = "Core_%02d" % (i + 1)
		marker.set_script(load("res://scripts/level/core_spawn.gd"))
		marker.position = cores[i] as Vector3
		marker.set("id", StringName("core_%d" % (i + 1)))
		marker.set("float_height", 1.4)
		marker.set("pickup_radius", 1.7)
		core_root.add_child(marker)

	var item_root := Node3D.new()
	item_root.name = "ItemSpawns"
	root.add_child(item_root)
	for i in items.size():
		var spec := items[i] as Array
		var marker := Marker3D.new()
		marker.name = "Item_%02d" % (i + 1)
		marker.set_script(load("res://scripts/level/item_spawn.gd"))
		marker.position = spec[0] as Vector3
		marker.set("id", StringName("item_%d" % (i + 1)))
		marker.set("config", load(spec[1] as String))
		marker.set("float_height", 1.1)
		item_root.add_child(marker)

	var enemy_root := Node3D.new()
	enemy_root.name = "EnemySpawns"
	root.add_child(enemy_root)
	for i in enemies.size():
		var spec := enemies[i] as Array
		var marker := Marker3D.new()
		marker.name = "Enemy_%02d" % (i + 1)
		marker.set_script(load("res://scripts/level/enemy_spawn.gd"))
		marker.position = spec[0] as Vector3
		marker.set("id", StringName("enemy_%d" % (i + 1)))
		marker.set("config", load(spec[1] as String))
		marker.set("spawn_height", 0.0)
		enemy_root.add_child(marker)
		var patrol: Array = spec[2] as Array
		for p in patrol.size():
			var point := Marker3D.new()
			point.name = "Patrol%d" % (p + 1)
			point.position = (patrol[p] as Vector3) - (spec[0] as Vector3)
			marker.add_child(point)

	var cp_root := Node3D.new()
	cp_root.name = "Checkpoints"
	root.add_child(cp_root)
	for i in checkpoints.size():
		var spec := checkpoints[i] as Array
		var cp := Marker3D.new()
		cp.name = "Checkpoint_%02d" % int(spec[1])
		cp.set_script(load("res://scripts/level/checkpoint.gd"))
		cp.position = spec[0] as Vector3
		cp.set("order", int(spec[1]))
		cp.set("radius", 3.0)
		cp_root.add_child(cp)

	_goal(root, goal_center)
	var spawn := Marker3D.new()
	spawn.name = "Spawn"
	spawn.position = (checkpoints[0] as Array)[0] as Vector3
	root.add_child(spawn)

	_set_owner(root, root)
	var packed := PackedScene.new()
	if packed.pack(root) != OK:
		push_error("pack فشل للمستوى %d" % index)
		_fail += 1
		root.free()
		return
	var path := "res://levels/level_0%d.tscn" % index
	var err := ResourceSaver.save(packed, path)
	if err != OK:
		push_error("حفظ فشل %s: %s" % [path, error_string(err)])
		_fail += 1
	else:
		_ok += 1
		print("  ✓ %s (%s) platforms=%d anchors=%d cores=%d" % [path, level_name, platforms.size(), anchors.size(), cores.size()])
	root.free()


func _add_world(root: Node3D) -> void:
	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = load(ENV_PATH) as Environment
	root.add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-52, 34, 0)
	sun.light_energy = 1.15
	sun.light_color = Color(1.0, 0.96, 0.9)
	sun.light_angular_distance = 0.6
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 160.0
	root.add_child(sun)


func _platform(parent: Node3D, node_name: String, top: Vector3, platform_size: Vector2, depth: float = 2.4) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = Vector3(top.x, top.y - depth * 0.5, top.z)
	parent.add_child(body)

	var shape := BoxShape3D.new()
	shape.size = Vector3(platform_size.x, depth, platform_size.y)
	var collision := CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	collision.shape = shape
	body.add_child(collision)

	var mesh := BoxMesh.new()
	mesh.size = shape.size
	var mi := MeshInstance3D.new()
	mi.name = "Rock"
	mi.mesh = mesh
	mi.material_override = _mat("stone_platform")
	body.add_child(mi)

	var trim_mesh := BoxMesh.new()
	trim_mesh.size = Vector3(platform_size.x + 0.25, 0.18, platform_size.y + 0.25)
	var trim := MeshInstance3D.new()
	trim.name = "Trim"
	trim.mesh = trim_mesh
	trim.position = Vector3(0, depth * 0.5, 0)
	trim.material_override = _mat("accent_cyan")
	trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(trim)

	var root_mesh := CylinderMesh.new()
	root_mesh.top_radius = minf(platform_size.x, platform_size.y) * 0.42
	root_mesh.bottom_radius = 0.35
	root_mesh.height = 12.0
	root_mesh.radial_segments = 7
	var root_cone := MeshInstance3D.new()
	root_cone.name = "Root"
	root_cone.mesh = root_mesh
	root_cone.position = Vector3(0, -depth * 0.5 - 6.0, 0)
	root_cone.material_override = _mat("stone_dark")
	body.add_child(root_cone)


func _goal(root: Node3D, center: Vector3) -> void:
	var area := Area3D.new()
	area.name = "Goal"
	area.set_script(load("res://scripts/level/goal_gate.gd"))
	area.position = center
	area.collision_layer = 8
	area.collision_mask = 2
	area.monitorable = true
	root.add_child(area)

	var shape := SphereShape3D.new()
	shape.radius = 2.6
	var collision := CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	collision.shape = shape
	area.add_child(collision)

	var torus := TorusMesh.new()
	torus.inner_radius = 1.5
	torus.outer_radius = 2.15
	torus.rings = 28
	torus.ring_segments = 10
	var ring := MeshInstance3D.new()
	ring.name = "Ring"
	ring.mesh = torus
	ring.rotation_degrees = Vector3(90, 0, 0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	area.add_child(ring)

	var pillar_mesh := BoxMesh.new()
	pillar_mesh.size = Vector3(0.45, 4.2, 0.45)
	for side in [-1.0, 1.0]:
		var pillar := MeshInstance3D.new()
		pillar.name = "PillarL" if side < 0.0 else "PillarR"
		pillar.mesh = pillar_mesh
		pillar.position = Vector3(2.6 * side, -1.0, 0.0)
		pillar.material_override = _mat("stone_warm")
		area.add_child(pillar)


func _mat(file: String) -> Material:
	return load(MAT + file + ".tres") as Material


func _set_owner(node: Node, owner_root: Node) -> void:
	for child in node.get_children():
		child.owner = owner_root
		# مشهد مُضمَّن (مثل GrappleAnchor): لا نتملّك أبناءه حتى لا تتضاعف عُقده.
		if not child.scene_file_path.is_empty():
			continue
		_set_owner(child, owner_root)
