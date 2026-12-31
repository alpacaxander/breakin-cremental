extends Node
## The release check. `tests/run.sh export linux` runs a copy of the exported build for 5 seconds with an override.cfg
## beside it that adds this script, from outside the pack, as the last autoload (a release build ignores `-s`). Its
## argument is how many upgrades the source has. In the export the .tres files are binary behind .remap
## files and src/debug/ is left out. Prints "ok", or FAIL lines.


func _ready() -> void:
	var want := OS.get_cmdline_user_args()
	var fails: PackedStringArray = []
	if OS.is_debug_build():
		fails.append("a debug build, which adds the Admin panel")
	if ResourceLoader.exists("res://src/debug/admin.gd"):
		fails.append("src/debug/ was exported")
	if "unfold" not in Levels.read(1).look:  # 436: Columns' look, Drill, read from its pattern scene
		fails.append("level 1 opens on today's look, not its own")
	if Progress.upgrades().size() != int(want[0]):
		fails.append("%d upgrades load, the source has %s" % [Progress.upgrades().size(), want[0]])
	print("ok" if fails.is_empty() else "FAIL " + "\nFAIL ".join(fails))
