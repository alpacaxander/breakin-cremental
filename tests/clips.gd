extends Node
## The clip harness. It records a clip of the real game, bloom and CRT on, with Godot's movie maker in a window on
## a virtual display, at a fixed 60 frames a second, and encodes it to an mp4. Run it with:
##   tests/run.sh clip <name>                          tests/clips/<name>.gd, at its own knobs
##   tests/run.sh clip <name> seconds=8 size=1080x1920 knobs set for this run
## The mp4 (1920 x 1080 by default, H.264 CRF 16, AAC) goes to $MEDIA/<name>.mp4; MEDIA defaults to this
## checkout's docs/business/media/raw/, which git ignores. Point it at the main checkout's from a worktree.
## It cannot run with --headless: that renders nothing.
##
## ADDING A CLIP. Each clip is one file, tests/clips/<name>.gd, and never edits this one or another clip. A clip is
## a script with one function, record(main), that drives the game and returns when the clip is over:
##
##     extends RefCounted
##     var seconds := 12.0                # the recording stops here at the latest, even if record() goes on
##     var size := Vector2i(1920, 1080)   # the window, so the video's size
##     var count := 150                   # any other var is a knob of the clip's own
##
##     func record(main: Main) -> void:
##         Progress.coins = 99999                     # the save and the owned nodes first
##         var level := Main.show_level(3)            # then off the menu, before the first await
##         level.call("start", 7)
##         ...                                        # play: tests/shots/store.gd play() is the bot at the mouse
##         await main.get_tree().create_timer(2.0).timeout
##
## Knobs are the clip's vars; `name=value` on the command line sets one (a number, or WxH for a Vector2i). seconds
## and size are read by the harness, with the defaults below when a clip has no such var.
## record() starts from a fresh save and settings (CRT on, reduce flashing off) under tests/out/clips/, never
## user://, with Main showing its menu. Leave the menu before the first await: it shows the game's title, which is
## not final, and nothing is drawn until record() first waits. Every frame after that is in the clip.

const CLIPS := "res://tests/clips"
const OUT := "res://tests/out/clips"
const SECONDS := 15.0
const SIZE := Vector2i(1920, 1080)
const FPS := 60  # --fixed-fps in tests/run.sh

var _done := false


func _ready() -> void:
	# A failed assert would stop _ready and leave the movie running, so bad arguments quit.
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not FileAccess.file_exists(CLIPS.path_join(args[0] + ".gd")):
		_fail("no clip: tests/run.sh clip <name> [knob=value...], with tests/clips/<name>.gd")
		return
	var script := load(CLIPS.path_join(args[0] + ".gd")) as GDScript
	if script == null or not script.can_instantiate():  # a parse error loads a script that can't make a clip
		_fail("tests/clips/%s.gd does not load" % args[0])
		return
	var clip: RefCounted = script.new()
	for arg in args.slice(1):
		var kv := arg.split("=", true, 1)
		if kv.size() != 2 or not kv[0] in clip:
			_fail("%s has no knob \"%s\"" % [args[0], arg])
			return
		var was: Variant = clip.get(kv[0])
		if was is Vector2i:
			var wh := kv[1].split("x")
			clip.set(kv[0], Vector2i(wh[0].to_int(), wh[1].to_int()))
		else:
			clip.set(kv[0], type_convert(kv[1], typeof(was)))  # ponytail: numbers and strings; parse more types when a knob needs one
	var seconds: float = clip.get("seconds") if "seconds" in clip else SECONDS
	var size: Vector2i = clip.get("size") if "size" in clip else SIZE
	# The movie maker takes its size as Godot starts, so tests/run.sh sets it (from the size= knob or the clip's
	# `var size := Vector2i(w, h)` line, read as text) and this only checks.
	if get_window().size != size:
		_fail("the window is %s, not %s: tests/run.sh did not read the clip's size" % [get_window().size, size])
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for file: String in ["save.json", "settings.cfg"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(OUT.path_join(file)))
	Progress.use(OUT.path_join("save.json"))
	Settings.use(OUT.path_join("settings.cfg"))
	Settings.crt = true
	Settings.reduce_flashing = false
	var main: Main = (load("res://src/main.tscn") as PackedScene).instantiate()
	add_child(main)
	_record(clip, main)  # not awaited: it runs to its first await now, so the menu is never drawn
	var frames := 0
	while not _done and frames < seconds * FPS:
		await get_tree().process_frame
		frames += 1
	print("recorded %.2f s at %s" % [frames / float(FPS), get_window().size])
	get_tree().quit()


func _fail(why: String) -> void:
	push_error(why)
	get_tree().quit(1)


func _record(clip: RefCounted, main: Main) -> void:
	@warning_ignore("redundant_await")
	await clip.record(main)
	_done = true
