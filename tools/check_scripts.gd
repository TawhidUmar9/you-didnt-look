extends SceneTree
## Loads every script and scene, so parse errors show up at once.
##   godot --headless --path . -s tools/check_scripts.gd

func _init() -> void:
	_check.call_deferred()


func _check() -> void:
	var bad := 0
	var count := 0
	var dirs := ["res://scripts", "res://scenes", "res://shaders"]
	while not dirs.is_empty():
		var d: String = dirs.pop_back()
		for sub in DirAccess.get_directories_at(d):
			dirs.append(d.path_join(sub))
		for f in DirAccess.get_files_at(d):
			if f.get_extension() in ["gd", "tscn", "gdshader"]:
				count += 1
				var r := load(d.path_join(f))
				if r == null or (r is GDScript and not (r as GDScript).can_instantiate()):
					bad += 1
					printerr("BAD: ", d.path_join(f))
	print("%d files checked, %d bad" % [count, bad])
	quit(1 if bad else 0)
