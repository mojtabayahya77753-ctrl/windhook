class_name DataDB
extends RefCounted
## نقطة وصول واحدة لكل ملفات data/ مع تخزين مؤقت. تعيد قيمًا افتراضية إن غاب ملف.

const PLAYER_PATH := "res://data/player/player.tres"
const BALANCE_PATH := "res://data/game/balance.tres"
const MEDALS_PATH := "res://data/effects/medals.tres"
const LEVEL_PATHS: Array[String] = [
	"res://levels/configs/level_01.tres",
	"res://levels/configs/level_02.tres",
	"res://levels/configs/level_03.tres",
]

static var _cache: Dictionary = {}


static func _load_resource(path: String) -> Resource:
	if _cache.has(path):
		return _cache[path] as Resource
	var res: Resource = null
	if ResourceLoader.exists(path):
		res = load(path) as Resource
	_cache[path] = res
	return res


static func clear_cache() -> void:
	_cache.clear()


## إعدادات اللاعب.
static func player() -> PlayerConfig:
	var res := _load_resource(PLAYER_PATH) as PlayerConfig
	return res if res != null else PlayerConfig.new()


## مضاعفات التوازن.
static func balance() -> BalanceConfig:
	var res := _load_resource(BALANCE_PATH) as BalanceConfig
	return res if res != null else BalanceConfig.new()


## جدول الميداليات.
static func medals() -> MedalTable:
	var res := _load_resource(MEDALS_PATH) as MedalTable
	return res if res != null else MedalTable.new()


## كل إعدادات المستويات المتاحة (1..3).
static func levels() -> Array[LevelConfig]:
	var out: Array[LevelConfig] = []
	for path in LEVEL_PATHS:
		var cfg := _load_resource(path) as LevelConfig
		if cfg != null:
			out.append(cfg)
	return out


## إعداد مستوى برقمه.
static func level(index: int) -> LevelConfig:
	var all := levels()
	if index >= 1 and index <= all.size():
		return all[index - 1]
	return null
