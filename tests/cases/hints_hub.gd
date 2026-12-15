extends RefCounted
## The hub's hints (src/hub, the Hub rows in src/autoload/hints.gd), through the real Main: O3 (the seed's pulse,
## then PLAY's after the first purchase) and O9's hub part (the key nodes on offer pulse, the previewed ones don't).
## The hub shows no text hints. The pictures are in tests/shots/hints_hub.gd.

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
	t.check(seed.name == &"PaddleSpeed" and _swelling() == [seed], "O3: the seed pulses, and nothing else in the tree (%s)" % [_swelling()])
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
	t.check(seed.has_meta(&"swell") and Hints.seen(&"seed") == 1, "a redraw keeps the pulse and the hint")

	_click(seed)
	await t.tree().process_frame
	t.check(web.owns(seed), "a click buys under a pulse")
	await _frames(20)  # the seed's own one-off pulse for a purchase
	t.check(not seed.has_meta(&"swell") and is_equal_approx(seed.scale.x, web.zoom), "bought: the seed stops, at rest (at the zoom, %.3f)" % seed.scale.x)
	var play: Button = hub.get_node("Bar/PlayLevel")
	t.check(_swelling() == [play], "and PLAY pulses, and nothing else in the tree (%s)" % [_swelling()])
	_click(play)
	_click(hub.get_node("Levels").find_child("Go", true, false))
	await _frames(2)
	t.check(Hints.seen(&"play") == 1 and Hints.showing(&"hub_play") == &"", "a round (WAITING) retires PLAY's pulse")
	await _open_hub()
	t.check(not play.has_meta(&"swell") and _swelling().is_empty() and play.scale == Vector2.ONE, "the next visit pulses nothing")
	Progress.coins = 999
	hub.buy(web.get_node("Combo"))
	t.check(web.owns(web.get_node("Combo")) and _swelling().is_empty(), "the second purchase shows nothing")
	# Undo works with hints about, and an undo back to nothing owned does not show O3 again.
	Progress.undo(web.get_node("Combo").upgrade, &"Combo")
	Progress.undo(seed.upgrade, &"PaddleSpeed")
	await _open_hub()
	t.check(Progress.owned.is_empty() and _swelling().is_empty(), "O3 shows once in a save's life")


## ponytail: no upgrade costs keys and the keys hint pulses nothing since the Black Hole went (ticket 081), so Pierce
## is made a key upgrade of 2 keys and the hint is pointed at its key node while this runs. Chain Lightning's (086)
## replaces both.
func _o9() -> void:
	var key := Progress.upgrade(&"pierce")
	key.keys = 2
	var row: Dictionary = Hints.rows.filter(func(r: Dictionary) -> bool: return r.id == &"keys")[0]
	var pulse: Array = row.pulse
	row.pulse = ["Pierce"]
	# The coin node next to the key node owned: Paddle Size 4, by Pierce.
	var near: Array[StringName] = [&"PaddleSpeed", &"Combo", &"SpareBall", &"PaddleSize4"]
	Progress.reset()
	Progress.unlocked = 2  # before the first key, every key node is hidden
	_own(near)
	await _open_hub()
	var web: HubWeb = _hub().get_node("Web")
	var cheap := web.nodes().filter(func(n: HubNode) -> bool: return n.keyed and web.buyable(n))
	t.check(Progress.keys() == 1 and cheap.is_empty() and _swelling().is_empty(),
			"O9: with level 1's key alone the key node, at 2 keys, does not pulse (%s)" % [_swelling()])
	# With level 2's keys too, the key node on offer pulses: the visit after level 2's first clear.
	Progress.reset()
	Progress.unlocked = 3
	Progress.hints[&"keys"] = 1  # as if level 1's first clear had its pulse
	_own(near)
	await _open_hub()
	web = _hub().get_node("Web")
	var on_offer := web.nodes().filter(func(n: HubNode) -> bool: return n.keyed and web.buyable(n))
	var hole: HubNode = web.get_node("Pierce")
	t.check(Progress.keys() == 4 and on_offer == [hole] and _swelling() == on_offer, "O9: with 4 keys, the key node on offer pulses (%s)" % [on_offer])
	_hub().buy(hole)
	await t.tree().process_frame
	t.check(web.owns(hole) and _swelling().filter(func(c: Control) -> bool: return c is HubNode).is_empty(),
			"the key node bought, the pulse stops (%s)" % [_swelling()])
	await _open_hub()
	t.check(Hints.seen(&"keys") == 2 and _swelling().is_empty(), "and the next visit pulses none")
	# Level 3's first clear, with the key node undone: the next visit pulses the key nodes its keys can buy, once more.
	Progress.undo(hole.upgrade, &"Pierce")
	Progress.unlocked = Progress.level_count + 1
	await _open_hub()
	web = _hub().get_node("Web")
	on_offer = web.nodes().filter(func(n: HubNode) -> bool: return n.keyed and web.buyable(n))
	t.check(Hints.seen(&"keys") == 3 and not on_offer.is_empty() and _swelling() == on_offer, "O9: each first clear's next visit pulses the key nodes (%s)" % [_swelling()])
	await _open_hub()
	t.check(_swelling().is_empty(), "and once only")
	row.pulse = pulse
	key.keys = 0


## Owns exactly the nodes named, with no coins, and saves.
func _own(names: Array) -> void:
	HubWeb.own_named(names)
	Progress.coins = 0
	Progress.save()


## Opens the hub as a player does, from a level, and lets the deferred visit report.
func _open_hub() -> void:
	Main.show_level(1)
	await t.tree().process_frame
	Main.show_hub()
	await _frames(2)


func _hub() -> Control:
	return main.screen.get_child(0).get_node("Hub")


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
