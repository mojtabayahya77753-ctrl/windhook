extends SceneTree
## يحمّل كل مشهد وكل مورد في اللعبة ويُنشئه للتأكد أنه يُبنى فعلًا. يطبع failed=0.

const SCENES: Array[String] = [
	"res://scenes/main_menu.tscn",
	"res://scenes/level_select.tscn",
	"res://scenes/settings.tscn",
	"res://scenes/ui/hud.tscn",
	"res://scenes/ui/pause.tscn",
	"res://scenes/ui/result.tscn",
	"res://scenes/player/player.tscn",
	"res://scenes/grapple_anchor.tscn",
	"res://scenes/core/core.tscn",
	"res://scenes/items/item_pickup.tscn",
	"res://scenes/enemies/sentry.tscn",
	"res://scenes/enemies/wisp.tscn",
	"res://scenes/enemies/warden.tscn",
	"res://scenes/enemies/sentry_projectile.tscn",
	"res://levels/level_01.tscn",
	"res://levels/level_02.tscn",
	"res://levels/level_03.tscn",
]

const RESOURCES: Array[String] = [
	"res://ui/theme/main_theme.tres",
	"res://assets/env/storm_env.tres",
	"res://assets/materials/stone_platform.tres",
	"res://assets/materials/accent_cyan.tres",
	"res://data/player/player.tres",
	"res://data/game/balance.tres",
	"res://data/effects/medals.tres",
	"res://data/enemies/sentry.tres",
	"res://data/enemies/wisp.tres",
	"res://data/enemies/warden.tres",
	"res://data/items/shield_cell.tres",
	"res://data/items/time_shard.tres",
	"res://data/items/wind_cell.tres",
	"res://levels/configs/level_01.tres",
	"res://levels/configs/level_02.tres",
	"res://levels/configs/level_03.tres",
]

var _failed: int = 0
var _nodes: int = 0


func _initialize() -> void:
	for path in SCENES:
		_test_scene(path)
	for path in RESOURCES:
		_test_resource(path)
	print("scenes=%d resources=%d nodes=%d failed=%d" % [SCENES.size(), RESOURCES.size(), _nodes, _failed])
	quit(0 if _failed == 0 else 1)


func _test_scene(path: String) -> void:
	if not ResourceLoader.exists(path):
		_fail("غير موجود: %s" % path)
		return
	var packed := ResourceLoader.load(path) as PackedScene
	if packed == null:
		_fail("لا يُحمَّل كمشهد: %s" % path)
		return
	var root := packed.instantiate()
	if root == null:
		_fail("لا يُنشأ: %s" % path)
		return
	var count := _count_nodes(root)
	_nodes += count
	if count < 2:
		_fail("مشهد شبه فارغ (%d عقدة): %s" % [count, path])
	if root.get_script() == null:
		_fail("بلا سكربت جذر: %s" % path)
	root.free()
	print("  ✓ ", path, " nodes=", count)


func _test_resource(path: String) -> void:
	if not ResourceLoader.exists(path):
		_fail("غير موجود: %s" % path)
		return
	var res := ResourceLoader.load(path)
	if res == null:
		_fail("لا يُحمَّل: %s" % path)
		return
	print("  ✓ ", path, " (", res.get_class(), ")")


func _count_nodes(node: Node) -> int:
	var total := 1
	for child in node.get_children():
		total += _count_nodes(child)
	return total


func _fail(message: String) -> void:
	_failed += 1
	print("  ✗ ", message)
