extends RefCounted
## The end of the game (src/menu/end.gd, Level._ending) and the links (src/ui/links.gd): the end screen comes once,
## after the Summary of the round that won the game (the full game's outside the demo build), in place of where the
## player was going; never again on that save, even read back from the file; again after a reset. Its link buttons,
## and the main menu's, hide while their URLs are empty, and Keep Playing goes to the upgrade screen.


func run(t: Node) -> void:
	t.check(not EndScreen.take(), "no end screen before the demo is won")
	Progress.unlocked = Progress.level_count
	Progress.finish_round(Progress.level_count, 0, true)  # the last level's first clear: how the save knows it is won
	t.check(EndScreen.take(), "the end screen is due once the last level is cleared")
	t.check(not EndScreen.take(), "and only once")
	Progress.use(Progress.path)
	t.check(Progress.unlocked > Progress.level_count and not EndScreen.take(), "the save remembers it was shown")
	Progress.reset()
	Progress.unlocked = Progress.level_count + 1
	t.check(EndScreen.take(), "a reset brings it back")
	Progress.reset()
	Progress.save()

	var main: Main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await t.tree().process_frame
	var menu := main.screen.get_child(0)
	t.check((menu.get_node(^"%Wishlist") as Control).visible == (Links.WISHLIST_URL != "")
			and (menu.get_node(^"%Feedback") as Control).visible == (Links.FEEDBACK_URL != ""),
			"the main menu shows a link button only when its URL is set")

	# A round of the last level that wins the game, then Upgrades (a first clear's only button): the end screen comes in its place,
	# the full game's, as this run is no demo build.
	Progress.unlocked = Progress.level_count
	var level := await _round(t, Progress.level_count)
	Progress.finish_round(Progress.level_count, 0, true)  # as if the round just played had cleared it
	(level.get_node(^"Summary") as LevelSummary).back_pressed.emit()
	var end := main.screen.get_child(0)
	t.check(end.scene_file_path == Main.END, "leaving the Summary that won the game opens the end screen")
	await t.tree().process_frame
	t.check(not EndScreen.DEMO and (end.get_node(^"%Tag") as Label).text == "GAME COMPLETE"
			and not (end.get_node(^"%Wishlist") as Control).visible, "outside the demo build it is the full game's, with no wishlist")
	t.check((end.get_node(^"%Feedback") as Control).visible == (Links.FEEDBACK_URL != ""), "its Feedback shows only when its URL is set")
	var keep: Button = end.get_node(^"%Keep")
	var first: Control = end.get_node(^"%Feedback") if Links.FEEDBACK_URL else keep
	t.check(keep.visible and first.has_focus(), "focus starts on the first link shown, or on Keep Playing")
	keep.pressed.emit()
	t.check(main.screen.get_child(0).scene_file_path == Main.PLAY and main.screen.get_child(0).get_node(^"Hub").visible,
			"Keep Playing goes to the upgrade screen")

	# Another Summary on the won save: Esc goes back to the hub, as it always did.
	level = await _round(t, 1)
	var key := InputEventKey.new()
	key.keycode = KEY_ESCAPE
	key.pressed = true
	t.get_viewport().push_input(key, true)
	await t.tree().process_frame
	t.check(main.screen.get_child(0).scene_file_path == Main.PLAY and main.screen.get_child(0).get_node(^"Hub").visible,
			"the end screen shows once: the next Summary's way out is where it was")

	# The Admin panel's End of game and End of demo open it whenever asked, each with its text, leave the save as it is,
	# and Esc still goes to the hub.
	var admin: Admin = main.get_children().filter(func(c: Node) -> bool: return c is Admin)[0]
	admin._build()
	var seen: int = Progress.hints.get(EndScreen.SEEN, 0)
	var unlocked := Progress.unlocked
	for jump: Array in [["End of game", "GAME COMPLETE", false], ["End of demo", "DEMO COMPLETE", true]]:
		var button: Button = admin._win.find_children("*", "Button", true, false).filter(
				func(b: Button) -> bool: return b.text == jump[0])[0]
		button.pressed.emit()
		end = main.screen.get_child(0)
		t.check(end.scene_file_path == Main.END and (end.get_node(^"%Tag") as Label).text == jump[1]
				and (end.get_node(^"%Wishlist") as Control).visible == (jump[2] and Links.WISHLIST_URL != "")
				and Progress.hints.get(EndScreen.SEEN, 0) == seen and Progress.unlocked == unlocked,
				"the Admin panel's %s opens its end screen and leaves the save as it was" % jump[0])
	await t.tree().process_frame
	t.get_viewport().push_input(key, true)
	await t.tree().process_frame
	t.check(main.screen.get_child(0).scene_file_path == Main.PLAY and main.screen.get_child(0).get_node(^"Hub").visible,
			"and Esc goes from it to the upgrade screen")
	main.free()


## Opens `number`, plays a round that ends at once and returns the level screen in its Summary.
func _round(t: Node, number: int) -> Control:
	var level := Main.show_level(number)
	await t.tree().process_frame
	level.start()
	level.round.launch()
	level.round._end(Round.End.LINE)
	for i in 60:
		if level.phase == level.Phase.SUMMARY:
			break
		await t.tree().physics_frame
	t.check(level.phase == level.Phase.SUMMARY, "a round of level %d ends" % number)
	return level
