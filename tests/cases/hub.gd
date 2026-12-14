extends RefCounted
## The upgrade screen, through the real Main and real clicks: which nodes are open, previewed and hidden, Buy
## (coins, keys, copies, sounds), undo (the rule, the refund, a key back, right click against right drag, the
## button's faces), the key counter, the arrows, pan and zoom, the level panel and Esc. The web
## scene's own shape is checked in contracts.gd.

var _heard: Array[StringName] = []


func run(t: Node) -> void:
	Settings.crt = false  # clicks land where they are pushed
	var main: Main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	Sfx.played.connect(_listen)
	await t.tree().process_frame

	# By keyboard from the menu: Enter on Play opens level 1, Esc pauses it, and Upgrades on the pause panel leaves
	# the focus on the hub's selected node, so Tab and the arrows work.
	_key(t, KEY_ENTER)
	await t.tree().process_frame
	_key(t, KEY_ESCAPE)
	await t.tree().process_frame
	_key(t, KEY_RIGHT)
	_key(t, KEY_RIGHT)
	_key(t, KEY_ENTER)
	await t.tree().process_frame
	var hub: Control = main.screen.get_child(0).get_node("Hub")
	var web: HubWeb = hub.get_node("Web")
	var at := func(name: StringName) -> HubNode: return web.get_node(String(name))
	var focus := func() -> Control: return main.view.gui_get_focus_owner()
	t.check(focus.call() == hub.selected and hub.selected == web.seed_node() and Progress.rank(web.seed_node().upgrade) == 0,
			"Enter on the menu's Play, Esc, then Upgrades on the pause panel puts the focus on the hub's selected node, and buys nothing")
	_key(t, KEY_TAB)
	t.check(focus.call() != null and focus.call() != web.seed_node() and hub.is_ancestor_of(focus.call()), "Tab moves the focus on from there")
	# The arrows go to the nearest node that way, across a gap between groups to a node off the line. Every node is
	# owned for this, so every node is shown; the hub opens again on a fresh save below.
	HubWeb.own_first(web.nodes().size())
	Progress.rank_changed.emit(web.seed_node().upgrade)
	for pair: Array in [[&"PaddleSpeed", KEY_UP, &"PaddleSize"], [&"ToughBrick3", KEY_RIGHT, &"BlastSize2"], [&"GoldBrick3", KEY_LEFT, &"Pierce2"],
			[&"Booster2", KEY_DOWN, &"PowerBrick"], [&"ComboWindow", KEY_UP, &"Guide3"], [&"Booster", KEY_RIGHT, &"ComboWindow2"], [&"CannonPierce2", KEY_DOWN, &"SplitterSpread3"],
			[&"Splitter4", KEY_UP, &"PowerBrick3"], [&"Zap", KEY_UP, &"Pierce"], [&"KnockbackBrick", KEY_DOWN, &"Multiball"]]:
		(at.call(pair[0]) as Control).grab_focus()
		_key(t, pair[1])
		t.check(focus.call() == at.call(pair[2]), "%s from %s goes to %s (went to %s)" % [OS.get_keycode_string(pair[1]), pair[0], pair[2], focus.call().name])
	# A node is a 96 px tile on a 68 px pitch (2 steps apart in a group) with its name in at most two lines between the icon and the price strip,
	# which reads OWNED on an owned node. Its copies are kin of the selected one.
	for n in web.nodes():
		var label := n.get_node("Name") as Label
		t.check(n.size == Vector2(96, 96), "%s is a 96 px tile" % n.name)
		t.check(label.text == n.upgrade.title and label.get_line_count() <= 2 and label.get_minimum_size().y <= label.size.y,
				"%s's name fits the tile in two lines (%d lines, %.0f px of %.0f)" % [n.name, label.get_line_count(), label.get_minimum_size().y, label.size.y])
		t.check((n.get_node("Owned") as Control).visible and not _tip(web, n).visible, "an owned node reads OWNED and shows no price")
	web.refresh(at.call(&"PaddleSpeed"))
	t.check(web.nodes().all(func(n: HubNode) -> bool: return n.kin == (n.upgrade == at.call(&"PaddleSpeed").upgrade and n.name != &"PaddleSpeed")),
			"the selected node's other copies, and only they, are its kin")
	t.check(UiPrice.short(9999) == "9999" and UiPrice.short(12500) == "12.5K" and UiPrice.short(107734) == "107K" and UiPrice.short(40000) == "40K",
			"short prices: 9999, 12.5K, 107K, 40K")
	Progress.rank_changed.emit(web.seed_node().upgrade)  # redraws the seed as it was
	# The web is 25 steps tall and the view shows about 9 at zoom 1: a drag reaches the bottom row, and the arrows reach every shown
	# node and bring each into view. Then the same walk part of the way through the web, where some nodes are hidden.
	var bottom: HubNode = at.call(&"SplitterSpread3")
	(at.call(&"PaddleSpeed") as Control).grab_focus()
	web.move(-web.pan)  # the pairs above scrolled the view
	var rows := func() -> bool: return bottom.global_position.y >= web.global_position.y and bottom.get_global_rect().end.y <= web.get_global_rect().end.y
	t.check(not rows.call(), "at first the bottom row (SplitterSpread3) is below the view")
	web.move(Vector2(0, -99999))
	t.check(rows.call(), "a drag up brings the bottom row (SplitterSpread3) into the view's rows")
	_walk(t, web, "every node owned")
	for count in [5, 20, 40]:
		HubWeb.own_first(count)
		Progress.rank_changed.emit(web.seed_node().upgrade)
		_walk(t, web, "the first %d nodes owned" % count)
	HubWeb.own_first(web.nodes().size())
	Progress.rank_changed.emit(web.seed_node().upgrade)
	# Pan and zoom: the wheel over a node zooms about the pointer, a drag on the background pans, and the view's
	# centre can't leave the web.
	var combo: HubNode = at.call(&"Combo")
	web.refresh(combo)  # the walks left the view anywhere: bring Combo into it
	var spot := combo.get_global_rect().get_center()
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	wheel.position = spot
	wheel.global_position = spot
	t.get_viewport().push_input(wheel, true)
	t.check(web.zoom > 1.0 and combo.get_global_rect().get_center().distance_to(spot) < 0.5,
			"the wheel over a node zooms in about the pointer (zoom %.2f)" % web.zoom)
	var before := combo.global_position
	var drag := InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.position = web.global_position + Vector2(4, 4)
	drag.global_position = drag.position
	drag.relative = Vector2(-30, 20)
	t.get_viewport().push_input(drag, true)
	t.check(combo.global_position.distance_to(before + drag.relative) < 0.5, "a drag pans the web with the pointer")
	web.move(Vector2(99999, 99999))
	var middle := web.get_global_rect().get_center()
	t.check(web.nodes().any(func(n: HubNode) -> bool: return n.get_global_rect().position.x <= middle.x + 1)
			and web.nodes().any(func(n: HubNode) -> bool: return n.get_global_rect().position.y <= middle.y + 1),
			"a long drag stops with the web still under the view's centre")
	web.zoom_at(Vector2.ZERO, 0.001)
	t.check(web.zoom == HubWeb.ZOOM_MIN, "zoom stops at its minimum")
	# Zoomed out, the whole web fits the view: centred, every node is inside it.
	var bounds: Rect2 = web.nodes()[0].home()
	for n in web.nodes():
		bounds = bounds.merge(n.home())
	web.move(web.size / 2 - bounds.get_center() * web.zoom - web.pan)
	for n in web.nodes():
		t.check(web.get_global_rect().encloses(n.get_global_rect()), "%s sits inside the view zoomed out" % n.name)
	# The opening fit: every node shown is wider than the view at FIT_MIN, so it stops there, centred on them.
	web.fit()
	t.check(web.zoom == HubWeb.FIT_MIN and (web.pan + bounds.get_center() * web.zoom).is_equal_approx(web.size / 2),
			"with every node shown, fit() zooms to %.1f centred on the web (zoom %.2f)" % [HubWeb.FIT_MIN, web.zoom])
	Progress.ranks.clear()
	Progress.owned.clear()
	Main.show_menu()
	Main.show_hub()
	await t.tree().process_frame
	hub = main.screen.get_child(0).get_node("Hub")
	web = hub.get_node("Web")
	at = func(name: StringName) -> HubNode: return web.get_node(String(name))
	t.check(focus.call() == hub.selected, "the hub takes the focus every time it opens")

	t.check(web.seed_node() == at.call(&"PaddleSpeed"), "Paddle Speed is the seed")
	t.check(web.seed_node().get_global_rect().get_center().is_equal_approx(web.get_global_rect().get_center()),
			"the seed sits at the centre of the view")
	t.check(web.zoom == 1.0, "a fresh save opens at zoom 1: the seed alone fits with room to spare")

	# A fresh save: only the seed shows; its neighbours too are hidden until it is bought.
	for n in web.nodes():
		var want := HubNode.State.AVAILABLE if n.is_seed else HubNode.State.LOCKED
		t.check(web.state(n) == want and n.visible == (want != HubNode.State.LOCKED),
				"on a fresh save %s is %s (is %s, %s)" % [n.name, HubNode.State.keys()[want], HubNode.State.keys()[web.state(n)], "shown" if n.visible else "hidden"])
	t.check((hub.get_node("Bar/Keys") as UiPrice).amount == 0 and (hub.get_node("Bar/Keys") as UiPrice).dim, "the top bar shows no keys, dim")

	# Buy the seed's first rank with a click: coins go, the rank comes, BUY plays and no CLICK.
	var buy: Button = hub.get_node("Detail/%Buy")
	var seed: HubNode = at.call(&"PaddleSpeed")
	t.check(hub.selected == seed, "the seed is selected at first")
	await _click(t, seed)
	await t.tree().create_timer(0.15).timeout  # Sfx spaces voices in real time: let this click's cue go first
	Progress.coins = 100
	var price := Progress.cost(seed.upgrade)
	_heard.clear()
	await _click(t, buy)
	await t.tree().create_timer(0.15).timeout
	t.check(Progress.rank(seed.upgrade) == 1 and Progress.coins == 100 - price and Progress.owned == [&"PaddleSpeed"], "Buy takes the price, adds a copy and owns the node")
	t.check(Sfx.BUY in _heard and not Sfx.CLICK in _heard, "Buy plays the buy cue and no click (heard %s)" % [_heard])
	var opened := web.nodes().filter(func(n: HubNode) -> bool: return web.state(n) == HubNode.State.AVAILABLE).map(func(n: HubNode) -> String: return n.name)
	opened.sort()
	t.check(opened == ["Booster", "Combo", "PaddleSize"],
			"buying the seed opens its three neighbours and nothing else (open: %s)" % [opened])
	t.check(web.state(seed) == HubNode.State.OWNED and web.state(at.call(&"ComboWindow")) == HubNode.State.PREVIEW
			and web.state(at.call(&"ToughBrick")) == HubNode.State.LOCKED, "the seed is owned, the next ring is previewed and the one after stays locked")
	t.check(web.nodes().all(func(n: HubNode) -> bool: return n.visible == (web.state(n) != HubNode.State.LOCKED)), "every open node is shown and every locked one hidden")
	# Copies share a price ladder and the pips: the other Paddle Speed node now asks the second rank's price, and
	# both show the one copy owned.
	var copy: HubNode = at.call(&"PaddleSpeed2")
	t.check(_tip(web, copy).amount == seed.upgrade.cost(1) and Progress.rank(copy.upgrade) == 1
			and Progress.rank(seed.upgrade) == 1 and not _tip(web, seed).visible,
			"the other copy asks %d, the next copy's price, every copy shows one pip, and the bought one no price" % seed.upgrade.cost(1))
	# A click leaves no focus on Buy: Space is the launch and Retry in a level, and here it would press Buy again.
	_key(t, KEY_SPACE)
	t.check(focus.call() == seed and Progress.rank(seed.upgrade) == 1, "after a click on Buy the focus is back on the selected node, and Space buys nothing")
	# By keyboard: Tab from a node goes to Buy, Enter buys the selected node (Combo, which opens Spare Ball) and
	# hands the focus back to the node, in view, so a second Enter does not undo it; Tab reaches Buy again, now UNDO,
	# and Shift+Tab goes back to the node.
	var combo_node: HubNode = at.call(&"Combo")
	combo_node.grab_focus()
	_key(t, KEY_TAB)
	t.check(focus.call() == buy, "Tab from a node goes to Buy")
	_key(t, KEY_ENTER)
	t.check(Progress.rank(combo_node.upgrade) == 1 and focus.call() == combo_node and web.get_global_rect().encloses(combo_node.get_global_rect()),
			"Enter on Buy buys the selected node and gives the focus back to it, in view")
	_key(t, KEY_ENTER)
	t.check(web.owns(combo_node), "a second Enter leaves it bought")
	_key(t, KEY_TAB)
	t.check(focus.call() == buy and buy.text == "UNDO", "Tab reaches the button again, now UNDO")
	_key(t, KEY_TAB, true)
	t.check(focus.call() == combo_node, "Shift+Tab goes back to the node")
	# A preview can be selected and read, not bought: Buy is disabled and reads LOCKED, and a double click buys nothing.
	var power: HubNode = at.call(&"Splitter")  # a preview: the Booster it hangs off is on offer
	web.refresh(power)  # the web is wider than the view: bring the node into it, as the arrow keys would
	await _click(t, power)
	t.check(hub.selected == power and buy.disabled and buy.text == "LOCKED" and (hub.get_node("Detail/%State") as Label).text == "PREVIEW"
			and (hub.get_node("Detail/%Note") as Label).text == "BUY A NODE NEXT TO IT FIRST", "a preview is selected, and the panel says it can't be bought yet")
	t.check(_tip(web, power).dim and (hub.get_node("Detail/%Price") as UiPrice).dim, "a preview's price is dim, on the node and the panel")
	var before_coins := Progress.coins
	await t.tree().create_timer(0.15).timeout
	await _click(t, power, true)
	t.check(Progress.rank(power.upgrade) == 0 and Progress.coins == before_coins and not web.owns(power), "a double click on a preview buys nothing")
	(hub.get_node("Detail") as Node).call(&"buy")
	t.check(Progress.rank(power.upgrade) == 0, "nor does the panel's buy()")

	# Too poor: Buy can still be pressed, buys nothing and plays can't afford.
	var splitter: HubNode = at.call(&"SpareBall")
	web.refresh(splitter)
	await _click(t, splitter)
	t.check(hub.selected == splitter and (hub.get_node("Detail/%Name") as Label).text == "Spare Ball", "clicking a node selects it and shows it in the detail panel")
	await t.tree().create_timer(0.15).timeout
	Progress.coins = Progress.cost(splitter.upgrade) - 1
	t.check(not buy.disabled and buy.theme_type_variation == &"CantAfford", "Buy stays pressable when the coins don't cover it, and looks it")
	_heard.clear()
	await _click(t, buy)
	await t.tree().create_timer(0.15).timeout
	t.check(Progress.rank(splitter.upgrade) == 0 and Progress.coins == Progress.cost(splitter.upgrade) - 1, "a Buy you can't afford buys nothing")
	t.check(Sfx.CANT_AFFORD in _heard and not Sfx.BUY in _heard and not Sfx.CLICK in _heard, "it plays can't afford (heard %s)" % [_heard])

	# A double click on a node buys it, as Buy does; a single click only selected it above.
	Progress.coins = 99999
	await _click(t, at.call(&"Combo"))
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _click(t, splitter, true)
	await t.tree().create_timer(0.15).timeout
	t.check(hub.selected == splitter and Progress.rank(splitter.upgrade) == 1 and Sfx.BUY in _heard, "a double click on a node selects it and buys it (heard %s)" % [_heard])

	# An owned node can't be bought again, though its upgrade has a copy left elsewhere.
	await _click(t, seed)
	t.check(buy.disabled and web.state(seed) == HubNode.State.OWNED and not Progress.maxed(seed.upgrade), "Buy is disabled on an owned node")
	var coins := Progress.coins
	await _click(t, seed, true)
	t.check(Progress.rank(seed.upgrade) == 1 and Progress.coins == coins, "a double click on an owned node buys nothing")

	# The level panel: a locked level can be looked at but not played; Play opens the level on show.
	var levels: Control = hub.get_node("Levels")
	var play: Button = levels.get_node("%PlayLevel")
	t.check(levels.level == 1, "a fresh save shows level 1")
	await _click(t, levels.get_node("%Next"))
	t.check(levels.level == 2 and play.disabled, "the next level is locked and its Play is disabled")
	await _click(t, play)
	t.check(main.screen.get_child(0).get_node("Hub").visible, "pressing a locked level's Play opens nothing")

	# Before the first clear nothing speaks of keys: the counter, the key line and every key node (and what lies
	# behind one) are hidden, even with the coin nodes next to all four key nodes owned.
	var near: Array[StringName] = [&"PaddleSpeed", &"Combo", &"Booster", &"SpareBall", &"PowerBrick", &"PowerBrick2"]
	web.own(near)
	Progress.rank_changed.emit(seed.upgrade)
	var key_shown := web.nodes().filter(func(n: HubNode) -> bool: return n.keyed and n.visible)
	t.check(not hub.get_node("Bar/Keys").visible and not levels.get_node("%KeyLine").visible and key_shown.is_empty()
			and web.state(at.call(&"ZapRange")) == HubNode.State.LOCKED, "no level cleared: no key counter, key line or key node (%s)" % [key_shown])
	Progress.owned.clear()
	Progress.ranks.clear()
	Progress.rank_changed.emit(seed.upgrade)

	# While a level is open the hub is hidden; it shows what changed when it comes back.
	await _click(t, levels.get_node("%Prev"))
	web.zoom_at(web.size / 2, 1.2)  # the player's zoom, which the way back keeps
	var zoom_before := web.zoom
	await _click(t, play)
	var open_level = main.screen.get_child(0).get_child(-1)
	t.check(not hub.visible and open_level.get("level") == 1, "Play opens the level on show (level %s)" % [open_level.get("level")])
	Progress.finish_round(1, 777, true)
	Main.show_hub()
	await t.tree().process_frame
	t.check(hub.visible and (hub.get_node("Bar/Coins") as UiPrice).amount == Progress.coins, "back on the hub, the coins are the new total")
	t.check(web.zoom == zoom_before, "back from a level the zoom is as the player left it, not fitted again")
	t.check(levels.level == 2 and not play.disabled, "a newly unlocked level is the one on show, and playable")
	var key_line: UiPrice = levels.get_node("%KeyLine")
	t.check(key_line.visible and key_line.text == "FIRST CLEAR PAYS 3 KEYS" and not key_line.dim, "level 2's key line says its first clear pays 3 keys (%s)" % key_line.text)
	levels.level = 1
	levels.refresh()
	t.check(key_line.text == "KEY PAID" and key_line.dim, "level 1's, cleared, says its key is paid (%s)" % key_line.text)
	levels.level = 2
	levels.refresh()
	t.check(focus.call() == hub.selected, "back from a level, the selected node has the focus again")

	# Keys: level 1 is cleared, so one is held. With the coin nodes next to them owned, all four key nodes are on
	# offer, and up to 3 links behind each of them is previewed; past that, and past another way in, is not.
	var keys: UiPrice = hub.get_node("Bar/Keys")
	t.check(Progress.keys() == 1 and keys.amount == 1 and not keys.dim and keys.key, "the top bar shows the key level 1 paid, in gold")
	web.own(near)
	Progress.coins = 0
	Progress.rank_changed.emit(seed.upgrade)
	for pair: Array in [[&"Zap", HubNode.State.AVAILABLE], [&"Blast", HubNode.State.AVAILABLE], [&"Valve", HubNode.State.AVAILABLE],
			[&"BlackHole", HubNode.State.AVAILABLE], [&"PaddleSize4", HubNode.State.AVAILABLE], [&"ZapRange", HubNode.State.PREVIEW],
			[&"ZapDamage", HubNode.State.PREVIEW], [&"ZapDamage2", HubNode.State.PREVIEW], [&"BlastSize", HubNode.State.PREVIEW],
			[&"Shockwave", HubNode.State.PREVIEW], [&"BlastSize2", HubNode.State.PREVIEW], [&"BlastDamage2", HubNode.State.LOCKED],
			[&"BlackHoleSpeed2", HubNode.State.LOCKED], [&"Splitter4", HubNode.State.LOCKED], [&"Catch", HubNode.State.LOCKED]]:
		var n: HubNode = at.call(pair[0])
		t.check(web.state(n) == pair[1] and n.visible == (pair[1] != HubNode.State.LOCKED),
				"with the nodes next to the key nodes owned, %s is %s (is %s)" % [pair[0], HubNode.State.keys()[pair[1]], HubNode.State.keys()[web.state(n)]])
	var hole: HubNode = at.call(&"BlackHole")
	var hole_price: UiPrice = _tip(web, hole)
	t.check(hole_price.key and hole_price.text == "2 KEYS" and hole_price.dim and Progress.rank(hole.upgrade) == 0,
			"a key node shows the key glyph and its price, 2 KEYS, dim while level 1's one key is short of it, and no pips")
	hub.select(hole)
	var panel_price: UiPrice = hub.get_node("Detail/%Price")
	t.check((hub.get_node("Detail/%Note") as Label).text == "COSTS 2 KEYS, NO COINS" and panel_price.key and panel_price.text == "2 KEYS"
			and panel_price.dim and buy.theme_type_variation == &"CantAfford" and not buy.disabled,
			"with 1 key, the Black Hole's panel asks 2 KEYS, the price is dim and Buy has the can't-afford look")
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _click(t, buy)
	await t.tree().create_timer(0.15).timeout
	t.check(not web.owns(hole) and Sfx.CANT_AFFORD in _heard, "Buy a key short buys nothing and plays can't afford (heard %s)" % [_heard])
	Progress.finish_round(2, 0, true)  # level 2's first clear pays 3 more
	hub.select(hole)
	t.check(Progress.keys() == 4 and keys.amount == 4 and not hole_price.dim and not panel_price.dim and buy.theme_type_variation == &"",
			"with level 2's 3 keys more, 4 in all, the Black Hole's price is gold and Buy is the primary button, with no coins")
	_heard.clear()
	await _click(t, buy)
	await t.tree().create_timer(0.15).timeout
	t.check(web.owns(hole) and Progress.coins == 0 and Progress.keys() == 2 and keys.amount == 2 and Sfx.BUY in _heard,
			"Buy owns the Black Hole, spends 2 keys and no coins (heard %s)" % [_heard])
	hub.select(at.call(&"Valve"))
	t.check(buy.theme_type_variation == &"" and not _tip(web, at.call(&"Valve")).dim, "then the Valve, the other 2-key node, can be afforded with the 2 left")

	# Undo. The rule: an owned node can be undone when every other owned node still reaches the seed through owned
	# nodes without it. With the first 11 nodes owned, the leaves can and the nodes others hang off can't.
	HubWeb.own_first(11)
	Progress.unlocked = 1
	Progress.coins = 0
	Progress.rank_changed.emit(seed.upgrade)
	for pair: Array in [[&"Guide", true], [&"SpareBall", true], [&"Splitter", true], [&"ComboWindow", true], [&"PaddleSize", false],
			[&"Booster", false], [&"PaddleSpeed", false], [&"Combo", false]]:
		t.check(web.can_undo(at.call(pair[0])) == pair[1], "with the first 11 nodes owned, %s %s be undone" % [pair[0], "can" if pair[1] else "can't"])
	# A loop: Knockback Freeze, Knockback Distance, Knockback Distance 2, Knockback Freeze 2.
	var loop: Array[StringName] = [&"PaddleSpeed", &"Booster", &"Splitter", &"KnockbackBrick", &"KnockbackFreeze", &"KnockbackDistance",
			&"KnockbackDistance2", &"KnockbackFreeze2"]
	web.own(loop)
	t.check(web.can_undo(at.call(&"KnockbackDistance")) and web.can_undo(at.call(&"KnockbackFreeze2")) and not web.can_undo(at.call(&"KnockbackFreeze")),
			"with the loop owned, Knockback Distance and Knockback Freeze 2 on it can be undone and Knockback Freeze, where it hangs, can't")
	web.own(loop.filter(func(s: StringName) -> bool: return s != &"KnockbackFreeze2"))
	t.check(not web.can_undo(at.call(&"KnockbackDistance")), "without Knockback Freeze 2 the loop is open, and Knockback Distance holds up Knockback Distance 2")
	HubWeb.own_first(1)
	t.check(web.can_undo(seed), "the seed can be undone when it is the only node owned")
	HubWeb.own_first(0)
	t.check(not web.can_undo(seed), "and nothing can be undone with nothing owned")

	# A right click undoes a leaf: Paddle Size 3, the second copy bought, gives back the last price paid; the copies'
	# prices fall back a step, the node is on offer again and stays selected, and what it alone opened is a preview.
	var held: Array[StringName] = [&"PaddleSpeed", &"Combo", &"Booster", &"PaddleSize", &"SpareBall", &"ComboWindow", &"PaddleSize3",
			&"PowerBrick", &"PowerBrick2", &"Zap"]  # Zap among them, with the keys of levels 1 and 2
	web.own(held)
	Progress.unlocked = 3
	Progress.rank_changed.emit(seed.upgrade)
	var size2: HubNode = at.call(&"PaddleSize3")
	var size_u := size2.upgrade
	hub.select(size2)
	t.check(Progress.rank(size_u) == 2 and web.state(at.call(&"PaddleSize2")) == HubNode.State.AVAILABLE, "Paddle Size 3 is owned, the second copy, and Paddle Size 2 hangs off it")
	t.check((hub.get_node("Detail/%Note") as Label).text == "UNDO REFUNDS THE LAST PRICE PAID" and (hub.get_node("Detail/%PriceTag") as Label).text == "REFUND"
			and panel_price.amount == size_u.cost(1) and not panel_price.dim and not panel_price.key and not buy.disabled and buy.text == "UNDO"
			and buy.theme_type_variation == &"SecondaryButton", "an owned leaf's panel: the refund of %d, gold, and UNDO in the secondary look" % size_u.cost(1))
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _right_click(t, size2)
	await t.tree().create_timer(0.15).timeout
	t.check(not web.owns(size2) and Progress.rank(size_u) == 1 and Progress.coins == size_u.cost(1) and hub.selected == size2
			and web.state(size2) == HubNode.State.AVAILABLE, "a right click undoes it: one copy, %d coins back, on offer again and selected" % size_u.cost(1))
	t.check(Sfx.PLACE_ITEM in _heard and not Sfx.CLICK in _heard, "an undo plays place item and no click (heard %s)" % [_heard])
	t.check(_tip(web, size2).amount == size_u.cost(1) and _tip(web, at.call(&"PaddleSize2")).amount == size_u.cost(1)
			and Progress.rank(at.call(&"PaddleSize").upgrade) == 1, "the copies ask %d again, and the one left shows one pip" % size_u.cost(1))
	t.check(web.state(at.call(&"PaddleSize2")) == HubNode.State.PREVIEW and web.state(at.call(&"PaddleSpeed2")) == HubNode.State.PREVIEW
			and web.state(at.call(&"Guide2")) == HubNode.State.LOCKED and not at.call(&"Guide2").visible,
			"what it alone opened is a preview again, and the ring past that hidden")
	t.check((hub.get_node("Detail/%Note") as Label).text == "YOU OWN 1. EACH ONE RAISES THE REST" and buy.text == "BUY",
			"the panel shows it on offer again")
	# A right press that turns into a drag pans and undoes nothing, wherever it is let go.
	var in_use: HubNode = at.call(&"Combo")
	var power2: HubNode = at.call(&"PowerBrick")
	var ladder := at.call(&"ComboWindow") as HubNode
	var pan := web.pan
	await _right_click(t, ladder, Vector2(30, 0), true)
	t.check(web.owns(ladder), "a right drag that comes back to where it began undoes nothing")
	await _right_click(t, ladder, Vector2(30, 0))
	t.check(web.owns(ladder) and web.pan != pan, "nor does one let go elsewhere, which pans the web")
	# A node in use: IN USE, disabled, and a right click only selects it and plays can't afford.
	hub.select(power2)
	t.check((hub.get_node("Detail/%Note") as Label).text == "UNDO WHAT HANGS OFF IT FIRST" and buy.disabled and buy.text == "IN USE",
			"a node others hang off: the panel says undo those first and the button is IN USE, disabled")
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _right_click(t, in_use)
	await t.tree().create_timer(0.15).timeout
	t.check(web.owns(in_use) and hub.selected == in_use and buy.text == "IN USE" and Sfx.CANT_AFFORD in _heard,
			"a right click on a node in use selects it, undoes nothing and plays can't afford (heard %s)" % [_heard])
	# A node not owned: a right click selects it, silently. And a double click on an owned node undoes nothing.
	_heard.clear()
	await _right_click(t, size2)
	await t.tree().create_timer(0.15).timeout
	t.check(hub.selected == size2 and not web.owns(size2) and Progress.coins == size_u.cost(1) and _heard.is_empty(),
			"a right click on a node on offer selects it and does nothing else (heard %s)" % [_heard])
	hub.select(ladder)  # in view
	await _click(t, ladder, true)
	t.check(web.owns(ladder) and Progress.rank(ladder.upgrade) == 1, "a double click on an owned leaf undoes nothing")
	# Keys come back: Zap bought with 1 of the 4 keys of levels 1 and 2, then undone by keyboard, Enter on UNDO.
	Progress.unlocked = 3
	web.own(held)
	Progress.rank_changed.emit(seed.upgrade)
	var zap: HubNode = at.call(&"Zap")
	hub.select(zap)
	t.check(Progress.keys() == 3 and (hub.get_node("Detail/%Note") as Label).text == "UNDO GIVES THE KEY BACK" and panel_price.key and panel_price.text == "1 KEY"
			and not buy.disabled and buy.text == "UNDO", "an owned key node: UNDO gives the key back, the refund is 1 KEY")
	var coins_before := Progress.coins
	buy.grab_focus()
	_key(t, KEY_ENTER)
	t.check(not web.owns(zap) and Progress.keys() == 4 and keys.amount == 4 and Progress.coins == coins_before and hub.selected == zap
			and web.state(zap) == HubNode.State.AVAILABLE, "Enter on UNDO undoes Zap: its key is back in the top bar, no coins")


	# Esc goes to the main menu and is handled there.
	var viewport := hub.get_viewport()
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	t.get_viewport().push_input(esc, true)
	t.check(main.screen.get_child(0).scene_file_path == Main.MENU and viewport.is_input_handled(), "Esc goes back to the menu and goes no further")

	Sfx.played.disconnect(_listen)
	main.free()


func _listen(cue: StringName, _player: AudioStreamPlayer) -> void:
	_heard.append(cue)


## From the seed, every arrow key from every node reached: the arrows reach each shown node, never a hidden one,
## and each node they land on is moved wholly into the view.
func _walk(t: Node, web: HubWeb, save: String) -> void:
	var view := web.get_global_rect()
	var reached: Array[HubNode] = [web.seed_node()]
	var i := 0
	while i < reached.size():
		for key: Key in [KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN]:
			reached[i].grab_focus()
			_key(t, key)
			var n := web.get_viewport().gui_get_focus_owner() as HubNode
			if n == null or n in reached:
				continue
			t.check(n.visible, "%s: %s from %s lands on a shown node (%s)" % [save, OS.get_keycode_string(key), reached[i].name, n.name])
			t.check(view.grow(0.5).encloses(n.get_global_rect()), "%s: %s from %s brings %s into the view" % [save, OS.get_keycode_string(key), reached[i].name, n.name])
			reached.append(n)
		i += 1
	var shown := web.nodes().filter(func(n: HubNode) -> bool: return n.visible)
	t.check(reached.size() == shown.size(), "%s: the arrows reach all %d shown nodes (reached %d)" % [save, shown.size(), reached.size()])


func _key(t: Node, key: Key, shift := false) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = key
		e.physical_keycode = key
		e.shift_pressed = shift
		e.pressed = down
		t.get_viewport().push_input(e)


## A left click at the middle of `control`, pushed into the viewport (headless, the window is 64 x 64). `double`
## adds a second click whose press is a double click, as Godot sends it.
func _click(t: Node, control: Control, double := false) -> void:
	var at := control.get_global_rect().get_center()
	for i in 4 if double else 2:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = i % 2 == 0
		click.double_click = i == 2
		click.position = at
		click.global_position = at
		t.get_viewport().push_input(click, true)
		await t.tree().process_frame


## A right click on a web node, as _click. With `drag`, the pointer moves that much with the button held before the
## release; with `back` too, it moves back to where it began first.
func _right_click(t: Node, control: Control, drag := Vector2.ZERO, back := false) -> void:
	(control.get_parent() as HubWeb).refresh(control)  # bring it into the view, as the arrow keys would
	var at := control.get_global_rect().get_center()
	var path: Array[Vector2] = [at]
	if drag:
		path.append(at + drag)
	if back:
		path.append(at)
	for i in path.size() + 1:
		var e: InputEventMouse
		if i in [0, path.size()]:
			e = InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_RIGHT
			e.pressed = i == 0
		else:
			e = InputEventMouseMotion.new()
			e.button_mask = MOUSE_BUTTON_MASK_RIGHT
			e.relative = path[i] - path[i - 1]
		e.position = path[mini(i, path.size() - 1)]
		e.global_position = e.position
		t.get_viewport().push_input(e, true)
		await t.tree().process_frame


## The price on n's price strip.
func _tip(_w: HubWeb, n: HubNode) -> UiPrice:
	return n.get_node("Price")
