extends SceneTree
## Writes the licence text of the Godot that runs it, with its third-party notices, to the file named after `--`:
## `godot --headless -s res://licences/godot.gd -- build/linux/licences/godot.txt`. `tests/run.sh export` runs it, so
## the text always matches the engine the build was made with. The export leaves this folder out.


func _init() -> void:
	var lines: PackedStringArray = [Engine.get_license_text(), "", "Third-party components", ""]
	for part: Dictionary in Engine.get_copyright_info():
		lines.append(part.name)
		for p: Dictionary in part.parts:
			lines.append("  (c) " + "\n  (c) ".join(p.copyright))
			lines.append("  License: " + p.license)
		lines.append("")
	var info := Engine.get_license_info()
	for name: String in info:
		lines.append_array(["License: " + name, "", info[name], ""])
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_string("\n".join(lines))
	quit()
