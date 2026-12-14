extends RefCounted
## The Level bucket of the hints (src/autoload/hints.gd, "# Level") on the real level screen: O8's combo line
## while the ball waits, the pierce and catch lines, and the Summary's score bar (O1), its line (O2, O10, O9), the key
## a first clear pays (O9) and Upgrades first while a node can be bought (O2). The pictures are in
## tests/shots/hints_level.gd.

const COMBO := "Keep hitting bricks to hold the combo. It multiplies every point."
const KEEP := "You keep the coins. Spend them in Upgrades."
const LOST := "Everything you hit still pays. Spend the coins in Upgrades."
const KEY := "Spend keys on a node marked KEY in Upgrades"
const PIERCE := "The ball goes through bricks with Pierce. It refills at the paddle."
const HOLD := "Hold right click or Shift to catch balls. Click to fire them."

var t: Node
var level: Control


func run(p_t: Node) -> void:
	t = p_t
	Settings.crt = false
	var main: Main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await t.tree().process_frame
	await _o8()
	await _pierce()
	await _catch()
	await _o1_o2_o10()
	await _o9()
	main.free()


## O8: the first round with Combo owned, while the ball waits; after O5's launch line if both are due.
func _o8() -> void:
	Progress.reset()
	Progress.ranks[&"combo"] = 1
	Progress.hints[&"target"] = 1
	Progress.save()
	await _open(1)
	var hud: LevelHud = level.get_node("Hud")
	t.check(Hints.showing(&"hud") == &"launch" and Hints.seen(&"combo") == 0, "O5's launch line comes first; the combo line waits")
	Progress.hints[&"launch"] = 3
	level._retry()
	t.check(hud._lead.visible and hud._lead.text == COMBO, "O8: the first round after Combo is bought says the combo window (%s)" % hud._lead.text)
	var font := hud._lead.get_theme_font(&"font")
	var width := font.get_string_size(COMBO, HORIZONTAL_ALIGNMENT_LEFT, -1, hud._lead.get_theme_font_size(&"font_size")).x
	t.check(width <= hud._lead.size.x and hud._lead.get_line_count() == 1, "it fits the hint line on one line (%d of %d px)" % [width, hud._lead.size.x])
	_key(KEY_SPACE)
	await t.tree().process_frame
	t.check(not hud._lead.visible, "it goes with the ball, where the combo counter shows")
	level._retry()
	t.check(not hud._lead.visible and Hints.seen(&"combo") == 1, "and shows once")



## The pierce line: the first round after Pierce is bought, after the combo line, once.
func _pierce() -> void:
	Progress.reset()
	Progress.ranks[&"combo"] = 1
	Progress.ranks[&"pierce"] = 1
	Progress.hints[&"launch"] = 3
	Progress.hints[&"target"] = 1
	Progress.save()
	await _open(1)
	var hud: LevelHud = level.get_node("Hud")
	t.check(Hints.showing(&"hud") == &"combo" and Hints.seen(&"pierce") == 0, "the combo line comes before the pierce line")
	level._retry()
	var font := hud._lead.get_theme_font(&"font")
	var width := font.get_string_size(PIERCE, HORIZONTAL_ALIGNMENT_LEFT, -1, hud._lead.get_theme_font_size(&"font_size")).x
	t.check(hud._lead.visible and hud._lead.text == PIERCE and width <= hud._lead.size.x, "the next round says the pierce, on one line (%s, %d of %d px)" % [hud._lead.text, width, hud._lead.size.x])
	level._retry()
	t.check(not hud._lead.visible and Hints.seen(&"pierce") == 1, "and shows once")


## The catch: the hold is told while the first ball waits, once; the release in the arena at the first catch, until
## a click or Space fires the caught balls.
func _catch() -> void:
	Progress.reset()
	Progress.ranks[&"catch"] = 1
	Progress.hints[&"launch"] = 3
	Progress.hints[&"target"] = 1
	Progress.save()
	await _open(1)
	var hud: LevelHud = level.get_node("Hud")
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
	t.check(not hud._lead.visible and Hints.seen(&"hold") == 1, "the hold shows once")


## O1, O2 and O10 on short Summaries.
func _o1_o2_o10() -> void:
	Progress.reset()
	Progress.save()
	await _open(1)
	var summary := await _end(Round.End.LINE)
	var hp := Levels.read(1).board.boss_hp
	t.check(_text(summary, "BOSS") and _text(summary, "%d / %d" % [hp, hp]) and summary.find_child("Bar", true, false) != null,
			"a short Summary shows the boss's HP left, with a bar")
	t.check(_line(summary) == KEEP, "O2: the first short Summary says the coins are kept (%s)" % _line(summary))
	t.check(_buttons(summary) == ["Retry", "Upgrades"] and (summary.find_child("Retry", true, false) as Button).has_focus(),
			"with no node to buy, Retry is still first and focused")
	var bar: ColorRect = summary.find_child("Bar", true, false)
	t.check(bar.color == Palette.WALL and (bar.get_child(0) as ColorRect).color == Palette.TEXT, "the bar is in the neutrals: no hue means HP left")

	Progress.coins = 1000
	summary = await _end(Round.End.BALL_LOST)
	t.check(_line(summary) == LOST, "O10: the first BALL LOST says everything hit still pays (%s)" % _line(summary))
	t.check(_buttons(summary) == ["Upgrades"] and (summary.find_child("Upgrades", true, false) as Button).has_focus()
			and summary.find_child("Back", true, false) != null, "until the first purchase, a Summary that can buy a node offers only Upgrades (and Back)")
	Progress.owned.append(&"PaddleSpeed")
	summary = await _end(Round.End.LINE)
	t.check(_buttons(summary) == ["Upgrades", "Retry"] and (summary.find_child("Upgrades", true, false) as Button).has_focus(),
			"O2: once a node is bought, while one can be bought Upgrades is first and focused, so Space or Enter goes there")
	Progress.owned.clear()
	summary = await _end(Round.End.LINE)
	t.check(_line(summary) == "" and _text(summary, "BOSS"), "each line shows once; the boss's HP stays")

	# Both due on one Summary: the first short one lost the ball. One line says both, and O2 has no more to say.
	Progress.reset()
	Progress.save()
	await _open(1)
	summary = await _end(Round.End.BALL_LOST)
	t.check(_line(summary) == LOST, "O10 and O2 on one Summary share the line")
	summary = await _end(Round.End.LINE)
	t.check(_line(summary) == "" and Hints.seen(&"keep_coins") == 0, "and the keep-the-coins line does not come after it")


## O9: a first clear shows the keys it paid (+1 KEY), with where to spend them the first time only; a later clear shows neither.
func _o9() -> void:
	Progress.reset()
	Progress.save()
	await _open(1)
	var summary := await _end(Round.End.CLEARED)
	t.check(_key_text(summary) == "+1 KEY" and _line(summary) == KEY, "O9: the first clear shows the key and where to spend it")
	t.check(not _text(summary, "BOSS") and summary.find_child("Bar", true, false) == null, "a clear has no boss bar")
	t.check(_buttons(summary) == ["Upgrades"], "a first clear, which pays keys, offers only Upgrades")
	Progress.owned.append(&"PaddleSpeed")  # a node bought, so the Upgrades-only rule of the first purchase is out of it
	summary = await _end(Round.End.CLEARED)
	t.check(_key_text(summary) == "" and _buttons(summary)[0] == "Next", "a level cleared before pays no key, shows none, and keeps Next first")
	Progress.unlocked = 2
	await _open(2)
	summary = await _end(Round.End.CLEARED)
	t.check(_buttons(summary) == ["Upgrades"], "every first clear offers only Upgrades, not only the save's first")
	Progress.unlocked = Progress.level_count
	await _open(Progress.level_count)
	summary = await _end(Round.End.CLEARED)
	t.check(_key_text(summary) == "+5 KEYS" and _line(summary) == "" and _buttons(summary) == ["Upgrades"],
			"the last level's first clear (level 3) shows its 5 keys and only Upgrades, and the line has shown already")


## Starts the round and ends it at once with `how`; returns the Summary once its buttons are focused.
func _end(how: Round.End) -> Control:
	level.start()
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
