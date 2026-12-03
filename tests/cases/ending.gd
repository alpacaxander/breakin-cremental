extends RefCounted
## The end of the demo (src/menu/end.gd, Level._ending) and the links (src/ui/links.gd): the end screen comes once,
## after the Summary of the round that won the demo, in place of where the player was going; never again on that
## save, even read back from the file; again after a reset. Its link buttons, and the main menu's, hide while their
## URLs are empty, and Keep Playing goes to the upgrade screen.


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

	# A round of level 3 that wins the demo, then Retry: the end screen comes in its place.
	Progress.unlocked = Progress.level_count
	var level := await _round(t, Progress.level_count)
	Progress.finish_round(Progress.level_count, 0, true)  # as if the round just played had cleared it
	(level.get_node(^"Summary") as LevelSummary).retry_pressed.emit()
	var end := main.screen.get_child(0)
	t.check(end.scene_file_path == Main.END, "leaving the Summary that won the demo opens the end screen")
	await t.tree().process_frame
	for b: StringName in [&"Wishlist", &"Feedback"]:
		var url: String = Links.WISHLIST_URL if b == &"Wishlist" else Links.FEEDBACK_URL
		t.check((end.get_node("%" + b) as Control).visible == (url != ""), "the end screen's %s shows only when its URL is set" % b)
	var keep: Button = end.get_node(^"%Keep")
	var first: Control = end.get_node(^"%Wishlist") if Links.WISHLIST_URL else end.get_node(^"%Feedback") if Links.FEEDBACK_URL else keep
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
	main.free()


## Opens `number`, plays a round that times out at once and returns the level screen in its Summary.
func _round(t: Node, number: int) -> Control:
	var level := Main.show_level(number)
	await t.tree().process_frame
	level.start()
	level.round.launch()
	level.round.time_left = 0.01
	for i in 60:
		if level.phase == level.Phase.SUMMARY:
			break
		await t.tree().physics_frame
	t.check(level.phase == level.Phase.SUMMARY, "a round of level %d ends" % number)
	return level
