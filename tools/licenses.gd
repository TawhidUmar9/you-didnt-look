extends SceneTree
## Prints the licences that have to travel with every build: the fonts, and Godot
## with everything inside it.
##   godot --headless --path . --script tools/licenses.gd -- OUT.txt

func _init() -> void:
	var out := PackedStringArray(["YOU DIDN'T LOOK: LICENCES OF THE PARTS MADE BY OTHERS\n"])
	for f: String in ["OFL_Caveat.txt", "OFL_CourierPrime.txt"]:
		out.append("== Font: %s ==\n" % f.get_basename().trim_prefix("OFL_"))
		out.append(FileAccess.get_file_as_string("res://fonts/" + f))
	out.append("== Godot Engine (https://godotengine.org/license) ==\n")
	out.append(Engine.get_license_text())
	out.append("== Components of Godot Engine ==\n")
	for c: Dictionary in Engine.get_copyright_info():
		out.append(c["name"])
		for p: Dictionary in c["parts"]:
			for who: String in p["copyright"]:
				out.append("    (c) " + who)
			out.append("    Licence: " + p["license"])
	var all := Engine.get_license_info()
	for id: String in all:
		out.append("\n== %s ==\n" % id)
		out.append(all[id])
	var file := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()
	quit()
