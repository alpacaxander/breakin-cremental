extends Node
## The store page's clip (docs/demo-release.md, item 17): level 3 with every upgrade owned and every item placed,
## played by the balance bot's good player through the mouse (tests/shots/store.gd) for LONGEST seconds, or until
## the round ends and AFTER seconds more, for its last cash-out and the Summary. Record it with Godot's movie maker
## under the virtual display:
##   nix develop -c xvfb-run -a tests/run.sh --display-driver x11 res://tests/clip.tscn \
##       --write-movie "$PWD/tests/out/store/clip.avi" --fixed-fps 60
## It uses its own save and settings under tests/out/store/, never user://.

const OUT := "res://tests/out/store"
const LONGEST := 13.0
const AFTER := 2.5

var _store: RefCounted = (load("res://tests/shots/store.gd") as GDScript).new()


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for file: String in ["save.json", "settings.cfg"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(OUT.path_join(file)))
	Progress.use(OUT.path_join("save.json"))
	Settings.use(OUT.path_join("settings.cfg"))
	Settings.crt = true
	Progress.coins = 99999
	Progress.unlocked = Levels.count() + 1
	HubWeb.own_first(1 << 16)  # every node
	get_window().size = Vector2i(1280, 720)
	var main: Main = (load("res://src/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().process_frame
	Progress.layouts[3] = _store.PLACED_3
	var level := Main.show_level(3)
	level.call("start", 7)
	var round: Round = level.get("round")
	round.launch()
	_store.play(main, level, round)
	var steps := 0
	while not round.over and steps < LONGEST * Engine.physics_ticks_per_second:
		await get_tree().physics_frame
		steps += 1
	print("played %.2f s, round over: %s" % [steps / float(Engine.physics_ticks_per_second), round.over])
	if round.over:
		await get_tree().create_timer(AFTER).timeout
	get_tree().quit()
