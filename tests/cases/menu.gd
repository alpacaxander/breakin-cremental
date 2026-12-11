extends RefCounted
## The main menu and Settings, driven through the real Main with the keyboard alone: focus starts on Play and
## shows, each button goes where it says, each setting reaches Settings, Main and the buses and survives a reload,
## a slider drag writes no more often than the slider steps, and Esc in Settings goes back one screen only. Then
## the release pieces: the version on the menu, Alt+Enter on every screen, the credits, and Reset save's question.


func run(t: Node) -> void:
	var main: Main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await t.tree().process_frame

	var menu := _screen(main)
	t.check(menu.scene_file_path == Main.MENU, "Main opens on the main menu")
	var play: Button = menu.get_node(^"%Play")
	t.check(play.has_focus(true), "focus starts on Play, and it shows")
	t.check(play.theme_type_variation == &"" and (menu.get_node(^"%Exit") as Button).theme_type_variation == &"SecondaryButton",
			"the focused button is the filled one")
	t.check(play.get_theme_stylebox(&"focus") is StyleBoxEmpty, "no outline: the fill shows the focus")
	(menu.get_node(^"%Settings") as Button).mouse_entered.emit()
	t.check((menu.get_node(^"%Settings") as Button).has_focus() and play.theme_type_variation == &"SecondaryButton",
			"the mouse moves the same selection as the arrows")
	play.grab_focus()
	t.check((menu.get_node(^"%Exit") as Button).pressed.is_connected(Main.quit), "Exit quits")
	t.check(not menu.find_children("*", "UiBackButton", true, false), "the main menu has no back button")

	# The background plays itself: ten minutes at 60 fps. The ball stays in the arena, and each time it comes back
	# the paddle is there to meet it.
	var arena := Rect2(52, 30, 1198, menu.size.y - 60)
	var start: Vector2 = menu.get(&"_ball")
	var inside := true
	var met := true
	var slides := 0
	var fx: Fx = menu.get(&"_fx")
	var shown := [0, 0]  # the brick squares and the paddle's rings that frames asked Fx for
	var jolt := 0.0  # the most the paddle's speed changed in a frame, px/s
	var was: float = menu.get(&"_paddle")
	var speed: float = menu.get(&"_paddle_speed")  # it may be moving already: the menu has had a frame
	for i in 36000:
		var shift: float = menu.get(&"_shift")
		var coming: bool = menu.get(&"_vel").x < 0
		menu.call(&"_process", 1 / 60.0)
		var asked: Array = fx.get(&"_asked")
		shown[0] += asked.filter(func(a: Array) -> bool: return a[1] != Palette.PLAYER).size()
		shown[1] += (fx.get(&"_shapes") as Array).size()
		fx.call(&"_process", 1 / 60.0)
		var now: float = menu.get(&"_paddle")
		jolt = maxf(jolt, absf((now - was) * 60 - speed))
		speed = (now - was) * 60
		was = now
		slides += int(menu.get(&"_shift") > shift)
		var ball := Rect2(menu.get(&"_ball") - Vector2(6, 6), Vector2(12, 12))
		inside = inside and arena.encloses(ball)
		if coming and menu.get(&"_vel").x > 0 and ball.position.x < 60:
			var top: float = menu.get(&"_paddle")
			met = met and ball.end.y >= top and ball.position.y <= top + 96
	t.check(menu.get(&"_ball") != start and inside, "the background's ball moves and never leaves the arena")
	t.check(met, "the background's paddle meets the ball every time")
	var accel: float = menu.get_script().get(&"PADDLE_ACCEL")
	t.check(jolt <= accel / 60 * 1.5, "the background's paddle speeds up and slows down, no jolt: %d px/s in a frame at most" % jolt)
	t.check(shown[0] > 30 and shown[1] > 30, "the background's bricks and paddle set off the game's effects: %s" % [shown])
	t.check(fx.heat == 0.0 and fx.shake == Vector2.ZERO and not fx.frozen and (fx.get(&"_pops") as Array).is_empty()
			and (fx.get(&"_chain") as PackedVector2Array).is_empty(), "and nothing else: no combo, shake, freeze or coins")
	t.check(slides >= 3 and (menu.get(&"_cols") as Array).size() == 3 and (menu.get(&"_cols")[0] as Array).size() == 10,
			"the background's columns slide in again and again, %d times, three of ten bricks each" % slides)

	# The logo loops: at any time its motion is the motion one loop later, so the loop's end runs into its start.
	var loop: float = menu.get_script().get(&"LOOP")
	var loops := true
	for i in 50:
		var at := i * 0.31 - 0.001
		loops = loops and _near(menu.call(&"motion", at), menu.call(&"motion", at + loop))
	t.check(loops and not _near(menu.call(&"motion", 0.0), menu.call(&"motion", 1.0)),
			"the logo moves, and its motion repeats exactly every %s s" % loop)

	_key(t, KEY_DOWN)
	_key(t, KEY_DOWN)
	t.check((menu.get_node(^"%Exit") as Control).has_focus(), "Down twice reaches Exit")
	_key(t, KEY_UP)
	t.check((menu.get_node(^"%Settings") as Control).has_focus(), "Up goes back to Settings")
	_key(t, KEY_ESCAPE)
	t.check(_screen(main) == menu, "Esc does nothing on the main menu")
	_key(t, KEY_ENTER)
	var settings := _screen(main)
	t.check(settings.scene_file_path == Main.SETTINGS, "Enter on Settings opens Settings")
	await t.tree().process_frame  # the containers lay out at the end of the frame, as before any player could press a key

	var crt: CheckBox = settings.get_node(^"%Crt")
	var calm: CheckBox = settings.get_node(^"%Calm")
	var music: HSlider = settings.get_node(^"%Music")
	var sound: HSlider = settings.get_node(^"%Sound")
	t.check(crt.button_pressed and not calm.button_pressed, "the toggles show the settings")
	t.check(is_equal_approx(music.value, 0.5) and is_equal_approx(sound.value, 0.5), "the sliders show the volumes")
	t.check(crt.has_focus(true), "focus starts on the CRT toggle")
	t.check([crt, calm, music, sound].all(func(c: Control) -> bool: return c.get_theme_stylebox(&"focus") is StyleBoxEmpty),
			"no outline in Settings: the cursor shows the selection")
	sound.mouse_entered.emit()
	t.check(sound.has_focus(), "the mouse moves Settings' selection, as on the main menu")
	crt.grab_focus()
	var shader := main.crt.material as ShaderMaterial
	t.check(shader.get_shader_parameter("enabled") == true, "the CRT is on by default")
	_key(t, KEY_ENTER)
	t.check(not Settings.crt, "Enter on the CRT toggle turns the CRT setting off")
	t.check(shader.get_shader_parameter("enabled") == false, "turning the CRT off switches Main's CRT pass off")
	_key(t, KEY_DOWN)
	_key(t, KEY_SPACE)
	t.check(Settings.reduce_flashing, "Space on Reduce flashing turns it on")
	_key(t, KEY_DOWN)
	t.check((settings.get_node(^"%Full") as Control).has_focus(), "Down reaches the fullscreen toggle")
	_key(t, KEY_DOWN)
	t.check(music.has_focus(), "Down reaches the music slider")
	_key(t, KEY_RIGHT)
	t.check(is_equal_approx(Settings.music_volume, 0.55), "Right raises the music volume a step")
	_key(t, KEY_DOWN)
	_key(t, KEY_LEFT)
	_key(t, KEY_LEFT)
	t.check(is_equal_approx(Settings.sound_volume, 0.4), "Left lowers the sound volume a step at a time")
	t.check(is_equal_approx(_bus(Settings.BUS_MUSIC), 0.55), "the music volume reaches its bus")
	t.check(is_equal_approx(_bus(Settings.BUS_SOUND), 0.4), "the sound volume reaches its bus")

	var writes := [0]
	var count := func() -> void: writes[0] += 1
	Settings.changed.connect(count)
	for i in 1001:  # a slow drag from left to right, a thousand mouse moves
		music.value = i / 1000.0
	Settings.changed.disconnect(count)
	t.check(writes[0] <= 21, "a full drag writes the settings once per 5%% step at most, not %d times" % writes[0])
	t.check(is_equal_approx(Settings.music_volume, 1.0), "the drag ends at full volume")
	music.value = 0.55

	Settings.use(Settings.path)
	t.check(not Settings.crt and Settings.reduce_flashing, "the toggles survive a reload from the file")
	t.check(is_equal_approx(Settings.music_volume, 0.55) and is_equal_approx(Settings.sound_volume, 0.4),
			"the volumes survive a reload from the file")

	_key(t, KEY_ESCAPE)
	menu = _screen(main)
	t.check(menu.scene_file_path == Main.MENU, "Esc in Settings returns to the main menu")
	await t.tree().process_frame
	t.check(_screen(main) == menu, "and goes no further")
	t.check((menu.get_node(^"%Play") as Control).has_focus(true), "back on the menu, focus is on Play again")

	_key(t, KEY_DOWN)
	_key(t, KEY_ENTER)
	settings = _screen(main)
	(settings.find_children("*", "UiBackButton", true, false)[0] as Button).pressed.emit()
	t.check(_screen(main).scene_file_path == Main.MENU, "the back button returns to the main menu")

	_key(t, KEY_ENTER)
	var scene := _screen(main)
	t.check(scene.scene_file_path == Main.PLAY and scene.get_child(-1).get("level") == 1, "Play opens the highest level unlocked, level 1 on a fresh save")

	# Alt+Enter anywhere, and nowhere else: a plain Enter on the level would start the round.
	var full := Settings.fullscreen
	_alt_enter(t)
	t.check(Settings.fullscreen != full and _screen(main) == scene, "Alt+Enter in a level turns fullscreen over and leaves the screen as it was")
	Settings.use(Settings.path)
	t.check(Settings.fullscreen != full, "fullscreen survives a reload from the file")
	_alt_enter(t)
	t.check(Settings.fullscreen == full, "a second Alt+Enter turns it back")

	Main.show_menu()
	menu = _screen(main)
	t.check((menu.get_node(^"%Version") as Label).text == "v" + str(ProjectSettings.get_setting("application/config/version")),
			"the main menu shows the version")
	_alt_enter(t)
	t.check(_screen(main) == menu and Settings.fullscreen != full, "Alt+Enter on the menu does not press Play")
	Main.show_settings()
	settings = _screen(main)
	var full_box: CheckBox = settings.get_node(^"%Full")
	t.check(full_box.button_pressed == Settings.fullscreen, "the fullscreen toggle shows the setting")
	_alt_enter(t)
	t.check(full_box.button_pressed == Settings.fullscreen and Settings.fullscreen == full, "and follows Alt+Enter on the Settings screen")
	full_box.button_pressed = true
	t.check(Settings.fullscreen, "the toggle turns fullscreen on")
	full_box.button_pressed = false

	# Credits, and back.
	(settings.get_node(^"%Credits") as Button).pressed.emit()
	var text: RichTextLabel = settings.get_node(^"%Text")
	t.check((settings.get_node(^"%CreditsPanel") as Control).visible and not (settings.get_node(^"Panel") as Control).visible and text.has_focus(),
			"Credits shows the credits, with the focus on them to scroll")
	t.check(text.get_parsed_text().contains(Engine.get_license_text().strip_edges().get_slice("\n", 0)) and text.get_parsed_text().contains("FreeType"),
			"the credits carry Godot's licence and the third-party notices")
	_key(t, KEY_ESCAPE)
	t.check(_screen(main) == settings and (settings.get_node(^"Panel") as Control).visible and (settings.get_node(^"%Credits") as Control).has_focus(),
			"Esc in the credits goes back to Settings, not further")

	# Reset save: a question first, KEEP keeps, ERASE erases.
	Progress.coins = 500
	Progress.unlocked = 3
	Progress.hints[&"goal"] = 2
	Progress.save()
	(settings.get_node(^"%Reset") as Button).pressed.emit()
	t.check((settings.get_node(^"%ConfirmRow") as Control).visible and (settings.get_node(^"%Keep") as Control).has_focus(),
			"Reset save asks first, with the focus on KEEP")
	_key(t, KEY_ENTER)
	t.check(Progress.coins == 500 and (settings.get_node(^"%Reset") as Control).has_focus(), "KEEP changes nothing and puts the row back")
	(settings.get_node(^"%Reset") as Button).pressed.emit()
	_key(t, KEY_ESCAPE)
	t.check(_screen(main) == settings and Progress.coins == 500, "Esc at the question only takes the question away")
	(settings.get_node(^"%Reset") as Button).pressed.emit()
	(settings.get_node(^"%Erase") as Button).pressed.emit()
	t.check(_screen(main).scene_file_path == Main.MENU, "ERASE goes to the main menu")
	Progress.use(Progress.path)
	t.check(Progress.coins == 0 and Progress.unlocked == 1 and Progress.owned.is_empty() and Progress.hints.is_empty(),
			"ERASE leaves a fresh save on disk, hints included")

	for file in ["main_menu.gd", "settings.gd", "cursor.gd"]:
		var code := FileAccess.get_file_as_string("res://src/menu/" + file)
		t.check(not code.contains("Sfx") and not code.contains("AudioServer"), "src/menu/%s plays no sound and sets no bus" % file)
	for file in ["main_menu.tscn", "settings.tscn"]:
		t.check(not FileAccess.get_file_as_string("res://src/menu/" + file).contains("theme_override_font"),
				"src/menu/%s overrides no font" % file)
	main.free()


func _screen(main: Main) -> Node:
	return main.screen.get_child(main.screen.get_child_count() - 1)


## Whether two of the logo's motions match: arrays item by item, the rest within float error.
func _near(a: Variant, b: Variant) -> bool:
	if a is Array:
		return a.size() == b.size() and range(a.size()).all(func(i: int) -> bool: return _near(a[i], b[i]))
	return is_equal_approx(a, b) if a is float else a.is_equal_approx(b)


func _bus(bus: StringName) -> float:
	return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(bus))


func _alt_enter(t: Node) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = KEY_ENTER
		e.physical_keycode = KEY_ENTER
		e.alt_pressed = true
		e.pressed = down
		t.get_viewport().push_input(e)


## Presses and releases `key`, through the window as a player would.
func _key(t: Node, key: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = key
		e.physical_keycode = key
		e.pressed = down
		t.get_viewport().push_input(e)
