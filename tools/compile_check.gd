extends SceneTree
## فحص ترجمة سريع لكل ملفات GDScript في scripts/ وtools/.

var _bad: Array[String] = []
var _count: int = 0


func _initialize() -> void:
	var files: Array[String] = []
	_collect("res://scripts", files)
	_collect("res://tools", files)
	for path in files:
		_count += 1
		var res: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
		if res == null:
			_bad.append(path)
	print("compile_check: files=%d failed=%d" % [_count, _bad.size()])
	for path in _bad:
		print("  ✗ ", path)
	quit(0 if _bad.is_empty() else 1)


func _collect(dir_path: String, out: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if entry.begins_with("."):
			entry = dir.get_next()
			continue
		var full := dir_path.path_join(entry)
		if dir.current_is_dir():
			_collect(full, out)
		elif entry.ends_with(".gd") and entry != "compile_check.gd":
			out.append(full)
		entry = dir.get_next()
	dir.list_dir_end()
