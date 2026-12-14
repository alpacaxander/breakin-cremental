extends RefCounted
## The hub's hints (src/hub, the Hub rows in src/autoload/hints.gd), through the real Main: O3 (the seed and Buy
## pulse, the bar's line after the first purchase, Play Level's pulse), O9's hub part (the key nodes on offer pulse,
## the previewed ones don't) and O12 (the bar says how to pan and zoom while the web overflows the view, until the
## player has). The pictures are in tests/shots/hints_hub.gd.

const OPENS := "BUYING A NODE OPENS THE ONES NEXT TO IT"
const PAN := "DRAG TO PAN · WHEEL TO ZOOM"

var t: Node
var main: Main


func run(p_t: Node) -> void:
	t = p_t
	Settings.crt = false  # events land where they are pushed
	main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await t.tree().process_frame
	await _o3()
	await _o9()
	await _o12()
	main.free()


func _o3() -> void:
	# Made on the way to a level, the hub is hidden at once: that is no visit.
	Main.show_level(1)
	await _frames(2)
	t.check(Hints.seen(&"seed") == 0 and _swelling().is_empty(), "the hub made on the way to a level reports no visit")
	# With no coins the seed can't be bought: no pulse, and the visit that can buy it still has its hint.
	await _open_hub()
	t.check(Hints.seen(&"seed") == 0 and _swelling().is_empty(), "O3 waits for a visit that can buy the seed")

	Progress.coins = 8
	await _open_hub()
	var hub := _hub()
	var web: HubWeb = hub.get_node("Web")
	var seed := web.seed_node()
	var buy: Button = hub.get_node("Detail/%Buy")
	t.check(seed.name == &"PaddleSpeed" and _swelling() == [seed, buy], "O3: the seed and Buy pulse, and nothing else in the tree (%s)" % [_swelling()])
	t.check(_bar().text == hub._own_hint and not _bar().has_theme_color_override(&"font_color"), "the fresh web fits the view: the bar keeps its own line")
	# The swell rests at the view's zoom, through a zoom and a pan.
	web.zoom_at(web.size / 2, 1.2)
	web.move(Vector2(30, 0))
	var top := 0.0
	for i in 90:
		await t.tree().process_frame
		top = maxf(top, seed.scale.x / web.zoom)
	t.check(seed.has_meta(&"swell") and top > 1.1 and top < UiTheme.PULSE + 0.01, "after a zoom the seed swells from the new zoom (%.3f of it at most)" % top)
	# A redraw neither stops it nor counts a new showing.
	Progress.coins = 9
	Progress.coins_changed.emit(Progress.coins)
	t.check(seed.has_meta(&"swell") and buy.has_meta(&"swell") and Hints.seen(&"seed") == 1, "a redraw keeps the pulses and the hint")
	# Buy pulses only while it is the seed's.
	hub.select(web.get_node("Combo"))
	t.check(seed.has_meta(&"swell") and not buy.has_meta(&"swell") and buy.scale == Vector2.ONE, "another node selected: Buy is not the seed's and stops")
	hub.select(seed)
	t.check(buy.has_meta(&"swell"), "the seed selected again: Buy pulses again")

	_click(buy)
	await t.tree().process_frame
	t.check(web.owns(seed), "Buy works under a pulse")
	await _frames(20)  # the seed's own one-off pulse for a purchase
	t.check(not seed.has_meta(&"swell") and not buy.has_meta(&"swell") and is_equal_approx(seed.scale.x, web.zoom) and buy.scale == Vector2.ONE,
			"bought: the seed and Buy stop, at rest (the seed at the zoom, %.3f)" % seed.scale.x)
	t.check(_bar().text == OPENS and _bar().get_theme_color(&"font_color") == Palette.TEXT, "the bar's line says what buying does, in primary text")
	var play: Button = hub.get_node("Levels/%PlayLevel")
	t.check(_swelling() == [play], "and Play Level pulses, and nothing else in the tree (%s)" % [_swelling()])
	_click(hub.get_node("Levels/%Next"))
	t.check(play.disabled and not play.has_meta(&"swell") and play.scale == Vector2.ONE, "a locked level: its Play Level can't be pressed and stops")
	_click(hub.get_node("Levels/%Prev"))
	t.check(not play.disabled and play.has_meta(&"swell"), "back to level 1: Play Level pulses again")
	_click(play)
	await _frames(2)
	t.check(Hints.seen(&"play") == 1 and Hints.showing(&"hub_play") == &"", "a round (WAITING) retires Play Level's pulse")
	await _open_hub()
	t.check(not play.has_meta(&"swell") and _swelling().is_empty() and play.scale == Vector2.ONE, "the next visit pulses nothing")
	# The seed has four neighbours, and what they preview overflows the view that was fitted to the seed alone.
	t.check(_bar().text == PAN, "and the bar moves on to how to look round (%s)" % _bar().text)
	hub.select(web.get_node("Combo"))
	Progress.coins = 999
	_click(buy)
	await t.tree().process_frame
	t.check(web.owns(web.get_node("Combo")) and _bar().text == hub._own_hint and _swelling().is_empty(), "the second purchase shows nothing")
	# Undo works with hints about, and an undo back to nothing owned does not show O3 again.
	Progress.undo(web.get_node("Combo").upgrade, &"Combo")
	Progress.undo(seed.upgrade, &"PaddleSpeed")
	await _open_hub()
	t.check(Progress.owned.is_empty() and _swelling().is_empty() and _bar().text == hub._own_hint, "O3 shows once in a save's life")


func _o9() -> void:
	# The coin nodes next to all four key nodes owned: Spare Ball (the Black Hole and the Valve) and the
	# second Power Brick (Zap and Blast).
	var near: Array[StringName] = [&"PaddleSpeed", &"Combo", &"SpareBall", &"PowerBrick", &"PowerBrick2"]
	Progress.reset()
	Progress.unlocked = 2  # before the first key, every key node is hidden
	_own(near)
	await _open_hub()
	var web: HubWeb = _hub().get_node("Web")
	var cheap := web.nodes().filter(func(n: HubNode) -> bool: return n.keyed and web.buyable(n))
	t.check(Progress.keys() == 1 and cheap == [web.get_node("BlackHole"), web.get_node("Valve")] and _swelling() == cheap,
			"O9: with level 1's key the Valve and the Black Hole, at 1 key, pulse, and Zap and Blast, at 2, don't (%s)" % [_swelling()])
	# With level 2's keys too, every key node on offer pulses: the visit after level 2's first clear pulses again.
	Progress.reset()
	Progress.unlocked = 3
	Progress.hints[&"keys"] = 1  # level 1's first clear had its pulse
	_own(near)
	await _open_hub()
	web = _hub().get_node("Web")
	var on_offer := web.nodes().filter(func(n: HubNode) -> bool: return n.keyed and web.buyable(n))
	var zap: HubNode = web.get_node("Zap")
	t.check(Progress.keys() == 4 and on_offer.size() == 4 and _swelling() == on_offer, "O9: with 4 keys, the four key nodes on offer pulse (%s)" % [on_offer])
	_hub().select(zap)
	_click(_hub().get_node("Detail/%Buy"))
	await t.tree().process_frame
	t.check(web.owns(zap) and _swelling().filter(func(c: Control) -> bool: return c is HubNode) == [web.get_node("BlackHole"), web.get_node("Valve"), web.get_node("Blast")],
			"Zap bought, 2 keys left: the Valve, the Black Hole and Blast still pulse (%s)" % [_swelling()])
	await _open_hub()
	t.check(Hints.seen(&"keys") == 2 and _swelling().is_empty(), "and the next visit pulses none")
	# Level 3's first clear: the next visit pulses the key nodes its keys can buy, once more.
	Progress.unlocked = Progress.level_count + 1
	await _open_hub()
	web = _hub().get_node("Web")
	on_offer = web.nodes().filter(func(n: HubNode) -> bool: return n.keyed and web.buyable(n))
	t.check(Hints.seen(&"keys") == 3 and not on_offer.is_empty() and _swelling() == on_offer, "O9: each first clear's next visit pulses the key nodes (%s)" % [_swelling()])
	await _open_hub()
	t.check(_swelling().is_empty(), "and once only")


## Owns exactly the nodes named, with no coins, and saves.
func _own(names: Array) -> void:
	var probe: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	probe.own(names)
	probe.free()
	Progress.coins = 0
	Progress.save()


func _o12() -> void:
	Progress.reset()
	HubWeb.own_first(65)
	Progress.save()
	Main.show_menu()  # a new Play, so the opening view is fitted to the whole web
	await _open_hub()
	var hub := _hub()
	var web: HubWeb = hub.get_node("Web")
	t.check(not web.shows_all() and _bar().text == PAN and _bar().get_theme_color(&"font_color") == Palette.TEXT,
			"O12: the whole web overflows the opening view, and the bar says how to look round (%s)" % _bar().text)
	await _open_hub()
	t.check(_bar().text == PAN and Hints.seen(&"pan") == 2, "on every visit until the player has")
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	wheel.position = web.get_global_rect().get_center()
	wheel.global_position = wheel.position
	var zoom := web.zoom
	t.get_viewport().push_input(wheel, true)
	t.check(web.zoom < zoom and _bar().text == hub._own_hint and not _bar().has_theme_color_override(&"font_color"), "a wheel notch zooms, and the bar's own line is back")
	await _open_hub()
	t.check(_bar().text == hub._own_hint, "and it does not come back")
	# ponytail: O3's line (the seed's purchase) can't meet the pan line any more: a fresh save shows the seed alone,
	# which never overflows the view. Test the two together again if a first purchase can come with a bigger web.


## Opens the hub as a player does, from a level, and lets the deferred visit report.
func _open_hub() -> void:
	Main.show_level(1)
	await t.tree().process_frame
	Main.show_hub()
	await _frames(2)


func _hub() -> Control:
	return main.screen.get_child(0).get_node("Hub")


func _bar() -> Label:
	return _hub().get_node("Bar/Hint")


## Every control in the tree a hint is swelling.
func _swelling() -> Array:
	return t.tree().root.find_children("*", "Control", true, false).filter(func(c: Control) -> bool: return c.has_meta(&"swell"))


func _frames(n: int) -> void:
	for i in n:
		await t.tree().process_frame


func _click(c: Control) -> void:
	for down: bool in [true, false]:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = down
		b.position = c.get_global_rect().get_center()
		b.global_position = b.position
		t.get_viewport().push_input(b, true)
