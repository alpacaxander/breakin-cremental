extends RefCounted
## The Level bucket of the hints (src/autoload/hints.gd, "# Level") on the real level screen: O4's tray pulse in
## Setup, O8's combo line while the ball waits, and the Summary's score bar (O1), its line (O2, O10, O9), the key
## a first clear pays (O9) and Upgrades first while a node can be bought (O2). The pictures are in
## tests/shots/hints_level.gd.

const COMBO := "Keep hitting bricks to hold the combo. It multiplies every point."
const KEEP := "You keep the coins. Spend them in Upgrades."
const LOST := "Everything you hit still pays. Spend the coins in Upgrades."
const KEY := "Spend keys on a node marked KEY in Upgrades"
const PIERCE := "The ball goes through bricks with Pierce. It refills at the paddle."
const HOLD := "Hold right click or Shift to catch balls. Click to fire them."
const AIM := "Aim the Cannon: turn it with the wheel or Q / E"

var t: Node
var level: Control


func run(p_t: Node) -> void:
	t = p_t
	Settings.crt = false
	var main: Main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await t.tree().process_frame
	await _o4()
	await _o4_again()
	await _new_items()
	await _o8()
	await _pierce()
	await _catch()
	await _aim()
	await _o1_o2_o10()
	await _o9()
	main.free()


## O4: the slots swell from their centre until an item is dragged out, and drag while they do.
func _o4() -> void:
	Progress.reset()
	Progress.ranks[&"booster"] = 1
	Progress.save()
	await _open(1)
	var setup: LevelSetupUi = level.get_node("SetupUi")
	var slot: Control = setup._slots[0]
	t.check(slot.name == "Slot_booster" and slot.has_meta(&"swell"), "O4: the first Setup with an item in the tray swells its slot (%s)" % slot.name)
	var found: Array[Node] = t.tree().root.find_children("Slot_*", "Control", true, false)
	t.check(found.size() == 1 and found[0] == slot, "the pattern matches the tray's slots and nothing else")
	var biggest := 1.0
	for i in 30:
		await t.tree().process_frame
		biggest = maxf(biggest, slot.scale.x)
	t.check(biggest > 1.05 and slot.pivot_offset.is_equal_approx(slot.size * 0.5), "it swells about its centre (%.2f, pivot %s of %s)" % [biggest, slot.pivot_offset, slot.size])
	_drag(slot.get_global_rect().get_center(), Vector2(400, 420))
	await t.tree().process_frame
	t.check(level.round.layout.items.size() == 1, "a swelling slot still drags an item onto the board")
	t.check(not slot.has_meta(&"swell") and slot.scale == Vector2.ONE and Hints.seen(&"new_booster") == 2, "placing it stops the swell for good")
	level._retry()
	t.check(not slot.has_meta(&"swell"), "the next Setup has no pulse")


## Each item unlocked later swells its own slot in the next Setup, items unlocked together swell together, and
## placing one stops only its own.
func _new_items() -> void:
	Progress.reset()
	Progress.ranks[&"booster"] = 1
	Progress.ranks[&"valve"] = 1
	Progress.ranks[&"black_hole"] = 1
	Progress.hints[&"new_booster"] = 2
	Progress.save()
	await _open(1)
	var setup: LevelSetupUi = level.get_node("SetupUi")
	var booster: Control = setup.find_child("Slot_booster", true, false)
	var valve: Control = setup.find_child("Slot_valve", true, false)
	var hole: Control = setup.find_child("Slot_black_hole", true, false)
	t.check(not booster.has_meta(&"swell") and valve.has_meta(&"swell") and hole.has_meta(&"swell"), "the new items' slots swell, the known one's does not")
	_drag(valve.get_global_rect().get_center(), Vector2(400, 420))
	await t.tree().process_frame
	t.check(level.round.layout.items.size() == 1 and not valve.has_meta(&"swell") and hole.has_meta(&"swell"), "placing one stops only its own swell")
	level._retry()
	t.check(not valve.has_meta(&"swell") and hole.has_meta(&"swell") and Hints.seen(&"new_black_hole") == 2, "the next Setup swells the unplaced one once more")
	level._retry()
	t.check(not hole.has_meta(&"swell"), "and the one after does not")


## O4 again: Start with the tray full, and the next Setup pulses once more; the one after does not.
func _o4_again() -> void:
	Progress.reset()
	Progress.ranks[&"booster"] = 1
	Progress.save()
	await _open(1)
	var slot: Control = level.get_node("SetupUi")._slots[0]
	_key(KEY_SPACE)
	t.check(level.phase == 1 and Hints.seen(&"new_booster") == 1, "Start with the tray full")
	level._retry()
	t.check(slot.has_meta(&"swell") and Hints.seen(&"new_booster") == 2, "O4: the next Setup pulses the slot once more")
	level._retry()
	t.check(not slot.has_meta(&"swell") and slot.scale == Vector2.ONE, "and the one after does not")


## O8: the first round with Combo owned, while the ball waits; after O5's launch line if both are due.
func _o8() -> void:
	Progress.reset()
	Progress.ranks[&"combo"] = 1
	Progress.save()
	await _open(1)
	var hud: LevelHud = level.get_node("Hud")
	_key(KEY_SPACE)
	t.check(Hints.showing(&"hud") == &"launch" and Hints.seen(&"combo") == 0, "O5's launch line comes first; the combo line waits")
	Progress.hints[&"launch"] = 3
	level._retry()
	_key(KEY_SPACE)
	t.check(hud._lead.visible and hud._lead.text == COMBO, "O8: the first round after Combo is bought says the combo window (%s)" % hud._lead.text)
	var font := hud._lead.get_theme_font(&"font")
	var width := font.get_string_size(COMBO, HORIZONTAL_ALIGNMENT_LEFT, -1, hud._lead.get_theme_font_size(&"font_size")).x
	t.check(width <= hud._lead.size.x and hud._lead.get_line_count() == 1, "it fits the hint line on one line (%d of %d px)" % [width, hud._lead.size.x])
	_key(KEY_SPACE)
	await t.tree().process_frame
	t.check(not hud._lead.visible, "it goes with the ball, where the combo counter shows")
	level._retry()
	_key(KEY_SPACE)
	t.check(not hud._lead.visible and Hints.seen(&"combo") == 1, "and shows once")



## The pierce line: the first round after Pierce is bought, after the combo line, once.
func _pierce() -> void:
	Progress.reset()
	Progress.ranks[&"combo"] = 1
	Progress.ranks[&"pierce"] = 1
	Progress.hints[&"launch"] = 3
	Progress.save()
	await _open(1)
	var hud: LevelHud = level.get_node("Hud")
	_key(KEY_SPACE)
	t.check(Hints.showing(&"hud") == &"combo" and Hints.seen(&"pierce") == 0, "the combo line comes before the pierce line")
	level._retry()
	_key(KEY_SPACE)
	var font := hud._lead.get_theme_font(&"font")
	var width := font.get_string_size(PIERCE, HORIZONTAL_ALIGNMENT_LEFT, -1, hud._lead.get_theme_font_size(&"font_size")).x
	t.check(hud._lead.visible and hud._lead.text == PIERCE and width <= hud._lead.size.x, "the next round says the pierce, on one line (%s, %d of %d px)" % [hud._lead.text, width, hud._lead.size.x])
	level._retry()
	_key(KEY_SPACE)
	t.check(not hud._lead.visible and Hints.seen(&"pierce") == 1, "and shows once")


## The catch: the hold is told while the first ball waits, once; the release in the arena at the first catch, until
## a click or Space fires the caught balls.
func _catch() -> void:
	Progress.reset()
	Progress.ranks[&"catch"] = 1
	Progress.hints[&"launch"] = 3
	Progress.save()
	await _open(1)
	var hud: LevelHud = level.get_node("Hud")
	_key(KEY_SPACE)
	var font := hud._lead.get_theme_font(&"font")
	var width := font.get_string_size(HOLD, HORIZONTAL_ALIGNMENT_LEFT, -1, hud._lead.get_theme_font_size(&"font_size")).x
	t.check(hud._lead.visible and hud._lead.text == HOLD and width <= hud._lead.size.x, "the first round after Catch is bought says the hold, on one line (%s, %d of %d px)" % [hud._lead.text, width, hud._lead.size.x])
	_key(KEY_SPACE)
	var r: Round = level.round
	r._catch(r.balls[0])
	t.check(Hints.showing(&"arena") == &"release", "the first ball caught says how to fire it (%s)" % Hints.showing(&"arena"))
	_key(KEY_SPACE)
	t.check(Hints.showing(&"arena") == &"" and r.caught_balls.is_empty(), "Space fires it, and the line goes")
	r._catch(r.balls[0])
	t.check(Hints.showing(&"arena") == &"", "and it is not told again once done (%s)" % Hints.showing(&"arena"))
	level._retry()
	_key(KEY_SPACE)
	t.check(not hud._lead.visible and Hints.seen(&"hold") == 1, "the hold shows once")


## The aim: the first Setup with a Cannon to place says how to turn it, swells its slot, and shows once.
func _aim() -> void:
	Progress.reset()
	Progress.ranks[&"cannon"] = 1
	Progress.hints[&"target"] = 1
	Progress.hints[&"drag"] = 3
	Progress.save()
	await _open(1)
	var hud: LevelHud = level.get_node("Hud")
	var font := hud._lead.get_theme_font(&"font")
	var width := font.get_string_size(AIM, HORIZONTAL_ALIGNMENT_LEFT, -1, hud._lead.get_theme_font_size(&"font_size")).x
	t.check(Hints.showing(&"hud") == &"cannon" and hud._lead.visible and hud._lead.text == AIM and width <= hud._lead.size.x, "the first Setup with a Cannon says how to aim it, on one line (%s, %d of %d px)" % [hud._lead.text, width, hud._lead.size.x])
	t.check(level.get_node("SetupUi").find_child("Slot_cannon", true, false) != null, "the Cannon's slot is there to swell")
	level._retry()
	t.check(Hints.showing(&"hud") != &"cannon" and Hints.seen(&"cannon") == 1, "and shows once")

## O1, O2 and O10 on short Summaries.
func _o1_o2_o10() -> void:
	Progress.reset()
	Progress.save()
	await _open(1)
	var summary := await _end(Round.End.LINE, 10)
	t.check(_text(summary, "SCORE") and _text(summary, "0 / 10") and summary.find_child("Bar", true, false) != null,
			"O1: a short Summary shows the score against the target, with a bar")
	t.check(_line(summary) == KEEP, "O2: the first short Summary says the coins are kept (%s)" % _line(summary))
	t.check(_buttons(summary) == ["Retry", "Upgrades"] and (summary.find_child("Retry", true, false) as Button).has_focus(),
			"with no node to buy, Retry is still first and focused")
	var bar: ColorRect = summary.find_child("Bar", true, false)
	t.check(bar.color == Palette.WALL and (bar.get_child(0) as ColorRect).color == Palette.TEXT, "the bar is in the neutrals: no hue means score")

	level._retry()
	Progress.coins = 1000
	summary = await _end(Round.End.BALL_LOST, 10)
	t.check(_line(summary) == LOST, "O10: the first BALL LOST says everything hit still pays (%s)" % _line(summary))
	t.check(_buttons(summary) == ["Upgrades"] and (summary.find_child("Upgrades", true, false) as Button).has_focus()
			and summary.find_child("Back", true, false) != null, "until the first purchase, a Summary that can buy a node offers only Upgrades (and Back)")
	level._retry()
	Progress.owned.append(&"PaddleSpeed")
	summary = await _end(Round.End.LINE, 10)
	t.check(_buttons(summary) == ["Upgrades", "Retry"] and (summary.find_child("Upgrades", true, false) as Button).has_focus(),
			"O2: once a node is bought, while one can be bought Upgrades is first and focused, so Space or Enter goes there")
	Progress.owned.clear()
	level._retry()
	summary = await _end(Round.End.LINE, 10)
	t.check(_line(summary) == "" and _text(summary, "SCORE"), "each line shows once; the score stays")

	# Both due on one Summary: the first short one lost the ball. One line says both, and O2 has no more to say.
	Progress.reset()
	Progress.save()
	await _open(1)
	summary = await _end(Round.End.BALL_LOST, 10)
	t.check(_line(summary) == LOST, "O10 and O2 on one Summary share the line")
	level._retry()
	summary = await _end(Round.End.LINE, 10)
	t.check(_line(summary) == "" and Hints.seen(&"keep_coins") == 0, "and the keep-the-coins line does not come after it")


## O9: a first clear shows the keys it paid (+1 KEY), with where to spend them the first time only; a later clear shows neither.
func _o9() -> void:
	Progress.reset()
	Progress.save()
	await _open(1)
	var summary := await _end(Round.End.LINE, 0)
	t.check(_key_text(summary) == "+1 KEY" and _line(summary) == KEY, "O9: the first clear shows the key and where to spend it")
	t.check(not _text(summary, "SCORE") and summary.find_child("Bar", true, false) == null, "a clear has no score bar")
	t.check(_buttons(summary) == ["Upgrades"], "a first clear, which pays keys, offers only Upgrades")
	level._retry()
	Progress.owned.append(&"PaddleSpeed")  # a node bought, so the Upgrades-only rule of the first purchase is out of it
	summary = await _end(Round.End.LINE, 0)
	t.check(_key_text(summary) == "" and _buttons(summary)[0] == "Next", "a level cleared before pays no key, shows none, and keeps Next first")
	Progress.unlocked = 2
	await _open(2)
	summary = await _end(Round.End.LINE, 0)
	t.check(_buttons(summary) == ["Upgrades"], "every first clear offers only Upgrades, not only the save's first")
	Progress.unlocked = Progress.level_count
	await _open(Progress.level_count)
	summary = await _end(Round.End.LINE, 0)
	t.check(_key_text(summary) == "+5 KEYS" and _line(summary) == "" and _buttons(summary) == ["Upgrades"],
			"the last level's first clear (level 3) shows its 5 keys and only Upgrades, and the line has shown already")


## Starts the round and ends it at once with `how`, against `target`; returns the Summary once its buttons are focused.
func _end(how: Round.End, target: int) -> Control:
	level.start()
	level.round.target = target
	level.round._end(how)
	await t.tree().create_timer(LevelSummary.DELAY + 0.05).timeout
	return level.get_node("Summary")


## The Summary's hint line, or "".
func _line(summary: Control) -> String:
	var line := summary.find_child("Line", true, false) as Label
	return line.text if line else ""


func _key_text(summary: Control) -> String:
	var key := summary.find_child("Key", true, false) as UiPrice
	return key.text if key else ""


func _text(root: Node, text: String) -> bool:
	return root.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == text)


func _buttons(summary: Control) -> Array:
	return summary.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.name != "Back").map(func(b: Button) -> String: return b.name)


func _open(number: int) -> void:
	level = Main.show_level(number)
	await t.tree().process_frame
	await t.tree().process_frame


func _key(key: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = down
		t.get_viewport().push_input(event, true)


func _drag(from: Vector2, to: Vector2) -> void:
	_mouse(from)
	_mouse(from, MOUSE_BUTTON_LEFT, true)
	_mouse(from.lerp(to, 0.5))
	_mouse(to)
	_mouse(to, MOUSE_BUTTON_LEFT, false)


func _mouse(at: Vector2, button := MOUSE_BUTTON_NONE, pressed := false) -> void:
	var event: InputEventMouse
	if button == MOUSE_BUTTON_NONE:
		event = InputEventMouseMotion.new()
	else:
		var b := InputEventMouseButton.new()
		b.button_index = button
		b.pressed = pressed
		event = b
	event.position = at
	event.global_position = at
	t.get_viewport().push_input(event, true)
