extends SceneTree
## CI check: compiles every GDScript under res://Scripts and res://Scenes after the
## autoloads are up. Exits with 1 if any script fails to load or compile.
## Usage: godot --headless --path . -s tools/ci/check_scripts.gd

func _init() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)

func _run() -> void:
	var bad := 0
	var files: Array[String] = []
	_collect("res://Scripts", files)
	_collect("res://Scenes", files)
	for f in files:
		var s = ResourceLoader.load(f, "", ResourceLoader.CACHE_MODE_IGNORE)
		if s == null or not (s is GDScript) or not s.can_instantiate():
			print("BAD: ", f)
			bad += 1
	print("CHECKED %d scripts, %d failed" % [files.size(), bad])
	quit(1 if bad > 0 else 0)

func _collect(dir: String, out: Array[String]) -> void:
	for d in DirAccess.get_directories_at(dir):
		_collect(dir.path_join(d), out)
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
