extends SceneTree
## يبني مشاهد اللاعب والخطاف والنوى والأدوات والأعداء عبر المحرك.

const MAT := "res://assets/materials/"
const PLAYER_CFG := "res://data/player/player.tres"


func _initialize() -> void:
	var ok := 0
	var fail := 0
	for result in [
		_build_player(),
		_build_anchor(),
		_build_core(),
		_build_item(),
		_build_sentry(),
		_build_wisp(),
		_build_warden(),
		_build_projectile(),
	]:
		if bool(result):
			ok += 1
		else:
			fail += 1
	print("build_player_scenes: saved=%d failed=%d" % [ok, fail])
	quit(0 if fail == 0 else 1)


func _mat(file: String) -> Material:
	return load(MAT + file + ".tres") as Material


func _node(parent: Node, type: String, node_name: String) -> Node:
	var n := ClassDB.instantiate(type) as Node
	n.name = node_name
	parent.add_child(n)
	return n


func _mesh(parent: Node, node_name: String, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	if mat != null:
		mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _shape(parent: Node, node_name: String, shape: Shape3D, pos: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	cs.name = node_name
	cs.shape = shape
	cs.position = pos
	parent.add_child(cs)
	return cs


func _save_scene(root: Node, path: String) -> bool:
	_set_owner(root, root)
	var packed := PackedScene.new()
	var perr := packed.pack(root)
	if perr != OK:
		push_error("pack فشل %s: %s" % [path, error_string(perr)])
		root.queue_free()
		return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var err := ResourceSaver.save(packed, path)
	if err != OK:
		push_error("حفظ فشل %s: %s" % [path, error_string(err)])
	root.free()
	return err == OK


func _set_owner(node: Node, owner_root: Node) -> void:
	for child in node.get_children():
		child.owner = owner_root
		_set_owner(child, owner_root)


func _build_player() -> bool:
	var root := CharacterBody3D.new()
	root.name = "Player"
	root.set_script(load("res://scripts/player/player.gd"))
	root.set("config", load(PLAYER_CFG))
	root.collision_layer = 2
	root.collision_mask = 1
	root.floor_snap_length = 0.4
	root.floor_max_angle = deg_to_rad(50.0)

	_shape(root, "CollisionShape3D", _capsule(0.42, 1.8), Vector3(0.0, 0.9, 0.0))
	var visual := Node3D.new()
	visual.name = "Visual"
	root.add_child(visual)
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.42
	body_mesh.height = 1.8
	body_mesh.radial_segments = 10
	body_mesh.rings = 4
	_mesh(visual, "Body", body_mesh, _mat("player_body"), Vector3(0.0, 1.0, 0.0))
	var head := SphereMesh.new()
	head.radius = 0.3
	head.height = 0.6
	head.radial_segments = 10
	head.rings = 6
	_mesh(visual, "Head", head, _mat("player_body"), Vector3(0.0, 1.86, 0.02))
	var scarf := BoxMesh.new()
	scarf.size = Vector3(0.62, 0.16, 0.34)
	_mesh(visual, "Scarf", scarf, _mat("player_scarf"), Vector3(0.0, 1.52, 0.3))
	var shield_mesh := SphereMesh.new()
	shield_mesh.radius = 0.92
	shield_mesh.height = 1.84
	shield_mesh.radial_segments = 14
	shield_mesh.rings = 8
	var shield := MeshInstance3D.new()
	shield.name = "ShieldMesh"
	shield.mesh = shield_mesh
	shield.position = Vector3(0.0, 1.0, 0.0)
	var shield_mat := StandardMaterial3D.new()
	shield_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shield_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shield_mat.albedo_color = Color(0.36, 0.88, 1.0, 0.2)
	shield_mat.emission_enabled = true
	shield_mat.emission = Color(0.36, 0.88, 1.0)
	shield_mat.emission_energy_multiplier = 1.4
	shield_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	shield.material_override = shield_mat
	shield.visible = false
	visual.add_child(shield)

	var pivot := Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position = Vector3(0.0, 1.2, 0.0)
	root.add_child(pivot)
	var arm := SpringArm3D.new()
	arm.name = "SpringArm3D"
	arm.spring_length = 5.0
	arm.collision_mask = 1
	arm.margin = 0.25
	arm.rotation.x = deg_to_rad(-12.0)
	pivot.add_child(arm)
	var camera := Camera3D.new()
	camera.name = "Camera3D"
	camera.fov = 75.0
	camera.near = 0.05
	camera.far = 400.0
	camera.current = true
	arm.add_child(camera)

	var hook := Node3D.new()
	hook.name = "GrappleHook"
	hook.set_script(load("res://scripts/grapple/grapple_hook.gd"))
	hook.set("config", load(PLAYER_CFG))
	hook.set("rope_material", _mat("rope_cyan"))
	root.add_child(hook)
	return _save_scene(root, "res://scenes/player/player.tscn")


func _build_anchor() -> bool:
	var area := Area3D.new()
	area.name = "GrappleAnchor"
	area.set_script(load("res://scripts/grapple/grapple_anchor.gd"))
	area.collision_layer = 16
	area.collision_mask = 0
	area.monitoring = false
	_shape(area, "CollisionShape3D", _sphere(1.2), Vector3.ZERO)
	var torus := TorusMesh.new()
	torus.inner_radius = 0.7
	torus.outer_radius = 0.98
	torus.rings = 20
	torus.ring_segments = 8
	_mesh(area, "Ring", torus, _mat("accent_cyan"), Vector3.ZERO)
	return _save_scene(area, "res://scenes/grapple_anchor.tscn")


func _build_core() -> bool:
	var area := Area3D.new()
	area.name = "StormCore"
	area.set_script(load("res://scripts/level/core.gd"))
	area.collision_layer = 8
	area.collision_mask = 2
	_shape(area, "CollisionShape3D", _sphere(1.7), Vector3.ZERO)
	var visual := Node3D.new()
	visual.name = "Visual"
	area.add_child(visual)
	var core_mesh := SphereMesh.new()
	core_mesh.radius = 0.46
	core_mesh.height = 0.92
	core_mesh.radial_segments = 8
	core_mesh.rings = 5
	_mesh(visual, "Core", core_mesh, _mat("accent_amber"), Vector3.ZERO)
	var halo := TorusMesh.new()
	halo.inner_radius = 0.62
	halo.outer_radius = 0.78
	halo.rings = 18
	halo.ring_segments = 6
	var halo_node := _mesh(visual, "Halo", halo, _mat("accent_amber"), Vector3.ZERO)
	halo_node.rotation_degrees = Vector3(70.0, 0.0, 0.0)
	return _save_scene(area, "res://scenes/core/core.tscn")


func _build_item() -> bool:
	var area := Area3D.new()
	area.name = "ItemPickup"
	area.set_script(load("res://scripts/items/item_pickup.gd"))
	area.collision_layer = 8
	area.collision_mask = 2
	_shape(area, "CollisionShape3D", _sphere(1.6), Vector3.ZERO)
	var mesh := SphereMesh.new()
	mesh.radius = 0.42
	mesh.height = 0.84
	mesh.radial_segments = 6
	mesh.rings = 3
	_mesh(area, "Mesh", mesh, _mat("accent_cyan"), Vector3.ZERO)
	return _save_scene(area, "res://scenes/items/item_pickup.tscn")


func _build_sentry() -> bool:
	var root := Node3D.new()
	root.name = "Sentry"
	root.set_script(load("res://scripts/enemies/sentry.gd"))
	root.set("config", load("res://data/enemies/sentry.tres"))
	var base := CylinderMesh.new()
	base.top_radius = 0.7
	base.bottom_radius = 0.9
	base.height = 0.3
	base.radial_segments = 8
	_mesh(root, "Base", base, _mat("stone_dark"), Vector3(0.0, 0.15, 0.0))
	var column := CylinderMesh.new()
	column.top_radius = 0.42
	column.bottom_radius = 0.55
	column.height = 1.5
	column.radial_segments = 8
	_mesh(root, "Column", column, _mat("stone_warm"), Vector3(0.0, 1.05, 0.0))
	var eye := SphereMesh.new()
	eye.radius = 0.3
	eye.height = 0.6
	eye.radial_segments = 8
	eye.rings = 5
	_mesh(root, "Eye", eye, _mat("danger_red"), Vector3(0.0, 1.5, -0.32))
	return _save_scene(root, "res://scenes/enemies/sentry.tscn")


func _build_wisp() -> bool:
	var root := Node3D.new()
	root.name = "Wisp"
	root.set_script(load("res://scripts/enemies/wisp.gd"))
	root.set("config", load("res://data/enemies/wisp.tres"))
	var body := SphereMesh.new()
	body.radius = 0.5
	body.height = 1.0
	body.radial_segments = 8
	body.rings = 5
	_mesh(root, "Body", body, _mat("accent_cyan"), Vector3.ZERO)
	var tail := SphereMesh.new()
	tail.radius = 0.22
	tail.height = 0.5
	tail.radial_segments = 6
	tail.rings = 3
	_mesh(root, "Tail", tail, _mat("danger_red"), Vector3(0.0, -0.42, 0.0))
	return _save_scene(root, "res://scenes/enemies/wisp.tscn")


func _build_warden() -> bool:
	var root := Node3D.new()
	root.name = "Warden"
	root.set_script(load("res://scripts/enemies/warden.gd"))
	root.set("config", load("res://data/enemies/warden.tres"))
	var body := BoxMesh.new()
	body.size = Vector3(1.1, 1.6, 0.9)
	_mesh(root, "Body", body, _mat("stone_dark"), Vector3(0.0, 1.1, 0.0))
	var head := BoxMesh.new()
	head.size = Vector3(0.62, 0.5, 0.62)
	_mesh(root, "Head", head, _mat("accent_amber"), Vector3(0.0, 2.1, 0.0))
	var shoulder := BoxMesh.new()
	shoulder.size = Vector3(1.6, 0.24, 0.7)
	_mesh(root, "Shoulders", shoulder, _mat("stone_warm"), Vector3(0.0, 1.82, 0.0))
	return _save_scene(root, "res://scenes/enemies/warden.tscn")


func _build_projectile() -> bool:
	var area := Area3D.new()
	area.name = "SentryProjectile"
	area.set_script(load("res://scripts/enemies/sentry_projectile.gd"))
	area.collision_layer = 0
	area.collision_mask = 2
	_shape(area, "CollisionShape3D", _sphere(0.24), Vector3.ZERO)
	var mesh := SphereMesh.new()
	mesh.radius = 0.22
	mesh.height = 0.44
	mesh.radial_segments = 6
	mesh.rings = 3
	_mesh(area, "Mesh", mesh, _mat("danger_red"), Vector3.ZERO)
	return _save_scene(area, "res://scenes/enemies/sentry_projectile.tscn")


func _capsule(radius: float, height: float) -> CapsuleShape3D:
	var shape := CapsuleShape3D.new()
	shape.radius = radius
	shape.height = height
	return shape


func _sphere(radius: float) -> SphereShape3D:
	var shape := SphereShape3D.new()
	shape.radius = radius
	return shape
