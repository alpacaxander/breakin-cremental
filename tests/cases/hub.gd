extends RefCounted
## The upgrade screen, through the real Main and real clicks: which nodes are open, previewed and hidden, the card,
## buying by click and by Enter (coins, keys, copies, sounds), undo (the rule, the refund, a key back, right click
## against right drag, Backspace), the key counter, the arrows, pan and zoom, the level dialog and Esc. The web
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
	# A node is a 72 px tile on a 52 px step (2 steps apart in a group), with no text: no name and no price. Its copies
	# are kin of the selected one.
	for n in web.nodes():
		t.check(n.size == Vector2(72, 72) and n.get_child_count() == 0, "%s is a 72 px tile with nothing on it but its drawing" % n.name)
	web.refresh(at.call(&"PaddleSpeed"))
	t.check(web.nodes().all(func(n: HubNode) -> bool: return n.kin == (n.upgrade == at.call(&"PaddleSpeed").upgrade and n.name != &"PaddleSpeed")),
			"the selected node's other copies, and only they, are its kin")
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

	# The card: nothing shows until the pointer is on a node. On the seed it gives its name and its price, gold when
	# the coins cover it, and the effect.
	var card: HubCard = hub.get_node("Card")
	var card_price: UiPrice = card.get_node("%Price")
	var seed: HubNode = at.call(&"PaddleSpeed")
	t.check(hub.selected == seed and not card.visible, "the seed is selected at first, and no card shows")
	Progress.coins = 100
	_point(t, seed)
	t.check(card.visible and (card.get_node("%Name") as Label).text == seed.upgrade.title and (card.get_node("%Text") as Label).text == seed.upgrade.text
			and card_price.visible and card_price.amount == Progress.cost(seed.upgrade) and not card_price.dim and not card_price.key,
			"pointing at the seed shows its card: its name, its price in gold and its effect")
	var view := web.get_global_rect()
	t.check(card.get_global_rect().position.x >= seed.get_global_rect().end.x and view.grow(-HubCard.INSET + 0.5).encloses(card.get_global_rect()),
			"the card sits right of the node, inside the view (%s)" % card.get_global_rect())
	t.check(not card.get_global_rect().has_point(seed.get_global_rect().get_center()), "and leaves the node itself clear")

	# A click buys it: coins go, the rank comes, BUY plays and no CLICK. The card stays, with no price now.
	await t.tree().create_timer(0.15).timeout  # Sfx spaces voices in real time: let earlier cues go first
	var price := Progress.cost(seed.upgrade)
	_heard.clear()
	await _click(t, seed)
	await t.tree().create_timer(0.15).timeout
	t.check(Progress.rank(seed.upgrade) == 1 and Progress.coins == 100 - price and Progress.owned == [&"PaddleSpeed"], "a click takes the price, adds a copy and owns the node")
	t.check(Sfx.BUY in _heard and not Sfx.CLICK in _heard, "it plays the buy cue and no click (heard %s)" % [_heard])
	t.check(card.visible and not card_price.visible, "an owned node's card shows no price")
	var opened := web.nodes().filter(func(n: HubNode) -> bool: return web.state(n) == HubNode.State.AVAILABLE).map(func(n: HubNode) -> String: return n.name)
	opened.sort()
	t.check(opened == ["Booster", "Combo", "PaddleSize"],
			"buying the seed opens its three neighbours and nothing else (open: %s)" % [opened])
	t.check(web.state(seed) == HubNode.State.OWNED and web.state(at.call(&"ComboWindow")) == HubNode.State.PREVIEW
			and web.state(at.call(&"ToughBrick")) == HubNode.State.LOCKED, "the seed is owned, the next ring is previewed and the one after stays locked")
	t.check(web.nodes().all(func(n: HubNode) -> bool: return n.visible == (web.state(n) != HubNode.State.LOCKED)), "every open node is shown and every locked one hidden")
	# Copies share a price ladder: the other Paddle Speed node now asks the second rank's price.
	t.check(at.call(&"PaddleSpeed2").cost() == seed.upgrade.cost(1), "the other copy asks %d, the next copy's price" % seed.upgrade.cost(1))
	# The pointer leaves: the card goes.
	_point_at(t, web.get_global_rect().position + Vector2(4, 4))
	t.check(not card.visible, "the pointer off the nodes: no card")
	# A click leaves the focus on the node, and a second click, Enter or Space on an owned node does nothing.
	_heard.clear()
	await _click(t, seed)
	_key(t, KEY_SPACE)
	_key(t, KEY_ENTER)
	await t.tree().create_timer(0.15).timeout
	t.check(focus.call() == seed and Progress.rank(seed.upgrade) == 1 and _heard.is_empty(), "the focus is on the clicked node, and a click, Space or Enter on it again does nothing (heard %s)" % [_heard])

	# By keyboard: the arrows move the selection and the card follows it; Enter buys the selected node (Combo) and
	# leaves the focus there, in view; Tab goes on to PLAY.
	seed.grab_focus()
	_key(t, KEY_RIGHT)
	var combo_node: HubNode = at.call(&"Combo")
	t.check(focus.call() == combo_node and hub.selected == combo_node and card.visible and (card.get_node("%Name") as Label).text == "Combo",
			"Right from the seed selects Combo, and the card shows it (%s, %s, %s)" % [focus.call().name, card.visible, (card.get_node("%Name") as Label).text])
	_key(t, KEY_ENTER)
	t.check(Progress.rank(combo_node.upgrade) == 1 and focus.call() == combo_node and web.get_global_rect().encloses(combo_node.get_global_rect()),
			"Enter buys the selected node and leaves the focus on it, in view")
	_key(t, KEY_TAB)
	t.check(focus.call() == hub.get_node("Bar/PlayLevel"), "Tab from a node goes to PLAY")
	combo_node.grab_focus()

	# A preview can be pointed at and read, not bought: its price is grey, and a click buys nothing and plays can't afford.
	var power: HubNode = at.call(&"Splitter")  # a preview: the Booster it hangs off is on offer
	_point(t, power)
	t.check(card.visible and (card.get_node("%Name") as Label).text == power.upgrade.title and card_price.dim, "a preview's card shows its price in grey")
	var before_coins := Progress.coins
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _click(t, power)
	await t.tree().create_timer(0.15).timeout
	t.check(hub.selected == power and Progress.rank(power.upgrade) == 0 and Progress.coins == before_coins and not web.owns(power)
			and Sfx.CANT_AFFORD in _heard, "a click on a preview selects it, buys nothing and plays can't afford (heard %s)" % [_heard])

	# Too poor: a click buys nothing and plays can't afford; with the coins, a click buys it.
	var spare: HubNode = at.call(&"SpareBall")
	Progress.coins = Progress.cost(spare.upgrade) - 1
	_point(t, spare)
	t.check(card_price.dim and card_price.amount == Progress.cost(spare.upgrade), "a price the coins don't cover is grey")
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _click(t, spare)
	await t.tree().create_timer(0.15).timeout
	t.check(Progress.rank(spare.upgrade) == 0 and Progress.coins == Progress.cost(spare.upgrade) - 1, "a click you can't afford buys nothing")
	t.check(Sfx.CANT_AFFORD in _heard and not Sfx.BUY in _heard and not Sfx.CLICK in _heard, "it plays can't afford (heard %s)" % [_heard])
	Progress.coins = 99999
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _click(t, spare, true)
	await t.tree().create_timer(0.15).timeout
	t.check(Progress.rank(spare.upgrade) == 1 and Sfx.BUY in _heard and _heard.count(Sfx.BUY) == 1,
			"with the coins a click buys it, and the second click of a double click buys nothing more (heard %s)" % [_heard])
	# A left drag that ends on the node it began on pans, and buys nothing.
	var guide: HubNode = at.call(&"ComboWindow")
	await _drag(t, guide, MOUSE_BUTTON_LEFT, Vector2(30, 0), true)
	t.check(not web.owns(guide), "a left drag that comes back to where it began buys nothing")

	# The level dialog: PLAY opens it with the focus on its PLAY, level 1 picked; level 2 is locked and can't be picked;
	# Esc closes it and goes no further.
	var levels: LevelDialog = hub.get_node("Levels")
	var play: Button = hub.get_node("Bar/PlayLevel")
	var go: Button = levels.find_child("Go", true, false)
	t.check(play.text == "PLAY" and play.icon == null, "the top bar's PLAY says just PLAY")
	await _click(t, play)
	t.check(levels.visible and levels.level == 1 and focus.call() == go and go.text == "PLAY" and go.icon == null and not card.visible,
			"PLAY opens the level dialog, level 1 picked, the focus on its PLAY, and no card")
	var second: Button = levels.find_child("Level2", true, false)
	t.check(second.disabled and second.focus_mode == Control.FOCUS_NONE, "level 2, locked, can't be pressed or focused")
	await _click(t, second)
	t.check(levels.level == 1 and levels.visible, "a click on it picks nothing")
	for key: Key in [KEY_UP, KEY_LEFT, KEY_RIGHT, KEY_DOWN, KEY_TAB, KEY_TAB]:
		_key(t, key)
		t.check(levels.is_ancestor_of(focus.call()), "%s keeps the focus in the dialog (on %s)" % [OS.get_keycode_string(key), focus.call().name])
	_key(t, KEY_ESCAPE)
	t.check(not levels.visible and hub.visible and focus.call() == hub.selected, "Esc closes it, stays on the hub, and gives the focus back to the selected node")
	await _click(t, play)
	await _click(t, levels.find_child("Back", true, false))
	t.check(not levels.visible, "BACK closes it")
	await _click(t, play)
	await _click(t, play)  # the dim, under PLAY
	t.check(not levels.visible, "a click on the dim closes it")

	# Before the first clear nothing speaks of keys: the counter and every key node (and what lies behind one) are
	# hidden, even with the coin nodes next to all four key nodes owned.
	var near: Array[StringName] = [&"PaddleSpeed", &"Combo", &"Booster", &"SpareBall", &"PowerBrick", &"PowerBrick2"]
	web.own(near)
	Progress.rank_changed.emit(seed.upgrade)
	var key_shown := web.nodes().filter(func(n: HubNode) -> bool: return n.keyed and n.visible)
	t.check(not hub.get_node("Bar/Keys").visible and key_shown.is_empty()
			and web.state(at.call(&"ZapRange")) == HubNode.State.LOCKED, "no level cleared: no key counter or key node (%s)" % [key_shown])
	Progress.owned.clear()
	Progress.ranks.clear()
	Progress.rank_changed.emit(seed.upgrade)

	# While a level is open the hub is hidden; it shows what changed when it comes back.
	web.zoom_at(web.size / 2, 1.2)  # the player's zoom, which the way back keeps
	var zoom_before := web.zoom
	await _click(t, play)
	await _click(t, go)
	var open_level = main.screen.get_child(0).get_child(-1)
	t.check(not hub.visible and not levels.visible and open_level.get("level") == 1, "the dialog's PLAY opens the level picked (level %s)" % [open_level.get("level")])
	Progress.finish_round(1, 777, true)
	Main.show_hub()
	await t.tree().process_frame
	t.check(hub.visible and (hub.get_node("Bar/Coins") as UiPrice).amount == Progress.coins, "back on the hub, the coins are the new total")
	t.check(web.zoom == zoom_before, "back from a level the zoom is as the player left it, not fitted again")
	t.check(levels.level == 2 and not levels.visible, "a newly unlocked level is the one picked, and the dialog is closed")
	t.check(focus.call() == hub.selected, "back from a level, the selected node has the focus again")
	await _click(t, play)
	await _click(t, levels.find_child("Level1", true, false))
	t.check(levels.level == 1, "a click on an unlocked level picks it")
	_key(t, KEY_ESCAPE)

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
	_point(t, hole)
	t.check(card_price.key and card_price.text == "2 KEYS" and card_price.dim, "the Black Hole's card asks 2 KEYS, grey while level 1's one key is short of it")
	t.check(card.get_global_rect().position.x - hole.get_global_rect().end.x >= HubCard.GAP + HubNode.KEY_FRAME * web.zoom
			or card.get_global_rect().end.x <= hole.get_global_rect().position.x - HubCard.GAP - HubNode.KEY_FRAME * web.zoom,
			"a key node's card keeps clear of its frame")
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _click(t, hole)
	await t.tree().create_timer(0.15).timeout
	t.check(not web.owns(hole) and Sfx.CANT_AFFORD in _heard, "a click a key short buys nothing and plays can't afford (heard %s)" % [_heard])
	Progress.finish_round(2, 0, true)  # level 2's first clear pays 3 more
	hub.select(hole)
	t.check(Progress.keys() == 4 and keys.amount == 4 and not card_price.dim, "with level 2's 3 keys more, 4 in all, the Black Hole's price is gold")
	_heard.clear()
	await _click(t, hole)
	await t.tree().create_timer(0.15).timeout
	t.check(web.owns(hole) and Progress.coins == 0 and Progress.keys() == 2 and keys.amount == 2 and Sfx.BUY in _heard,
			"a click owns the Black Hole, spends 2 keys and no coins (heard %s)" % [_heard])
	_point(t, at.call(&"Valve"))
	t.check(not card_price.dim and card_price.text == "2 KEYS", "then the Valve, the other 2-key node, can be afforded with the 2 left")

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
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _drag(t, size2, MOUSE_BUTTON_RIGHT)
	await t.tree().create_timer(0.15).timeout
	t.check(not web.owns(size2) and Progress.rank(size_u) == 1 and Progress.coins == size_u.cost(1) and hub.selected == size2
			and web.state(size2) == HubNode.State.AVAILABLE, "a right click undoes it: one copy, %d coins back, on offer again and selected" % size_u.cost(1))
	t.check(Sfx.PLACE_ITEM in _heard and not Sfx.CLICK in _heard, "an undo plays place item and no click (heard %s)" % [_heard])
	t.check(size2.cost() == size_u.cost(1) and at.call(&"PaddleSize2").cost() == size_u.cost(1) and card.visible and card_price.visible
			and card_price.amount == size_u.cost(1), "the copies ask %d again, and its card shows the price again" % size_u.cost(1))
	t.check(web.state(at.call(&"PaddleSize2")) == HubNode.State.PREVIEW and web.state(at.call(&"PaddleSpeed2")) == HubNode.State.PREVIEW
			and web.state(at.call(&"Guide2")) == HubNode.State.LOCKED and not at.call(&"Guide2").visible,
			"what it alone opened is a preview again, and the ring past that hidden")
	# A right press that turns into a drag pans and undoes nothing, wherever it is let go.
	var in_use: HubNode = at.call(&"Combo")
	var ladder := at.call(&"ComboWindow") as HubNode
	var pan := web.pan
	await _drag(t, ladder, MOUSE_BUTTON_RIGHT, Vector2(30, 0), true)
	t.check(web.owns(ladder), "a right drag that comes back to where it began undoes nothing")
	await _drag(t, ladder, MOUSE_BUTTON_RIGHT, Vector2(30, 0))
	t.check(web.owns(ladder) and web.pan != pan, "nor does one let go elsewhere, which pans the web")
	# A node in use: a right click only selects it and plays can't afford.
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _drag(t, in_use, MOUSE_BUTTON_RIGHT)
	await t.tree().create_timer(0.15).timeout
	t.check(web.owns(in_use) and hub.selected == in_use and Sfx.CANT_AFFORD in _heard,
			"a right click on a node in use selects it, undoes nothing and plays can't afford (heard %s)" % [_heard])
	# A node not owned: a right click selects it, silently. And a click on an owned node undoes nothing.
	_heard.clear()
	await _drag(t, size2, MOUSE_BUTTON_RIGHT)
	await t.tree().create_timer(0.15).timeout
	t.check(hub.selected == size2 and not web.owns(size2) and Progress.coins == size_u.cost(1) and _heard.is_empty(),
			"a right click on a node on offer selects it and does nothing else (heard %s)" % [_heard])
	hub.select(ladder)  # in view
	await _click(t, ladder, true)
	t.check(web.owns(ladder) and Progress.rank(ladder.upgrade) == 1, "a double click on an owned leaf undoes nothing")
	# Keys come back: Zap bought with 1 of the 4 keys of levels 1 and 2, then undone by keyboard, Backspace.
	Progress.unlocked = 3
	web.own(held)
	Progress.rank_changed.emit(seed.upgrade)
	var zap: HubNode = at.call(&"Zap")
	var coins_before := Progress.coins
	t.check(Progress.keys() == 3, "Zap owned: 3 of the 4 keys left")
	zap.grab_focus()
	_key(t, KEY_BACKSPACE)
	t.check(not web.owns(zap) and Progress.keys() == 4 and keys.amount == 4 and Progress.coins == coins_before and hub.selected == zap
			and web.state(zap) == HubNode.State.AVAILABLE, "Backspace undoes Zap: its key is back in the top bar, no coins")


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


## A click with `button` on a web node, as _click. With `drag`, the pointer moves that much with the button held
## before the release; with `back` too, it moves back to where it began first.
func _drag(t: Node, control: Control, button: MouseButton, drag := Vector2.ZERO, back := false) -> void:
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
			e.button_index = button
			e.pressed = i == 0
		else:
			e = InputEventMouseMotion.new()
			e.button_mask = MOUSE_BUTTON_MASK_LEFT if button == MOUSE_BUTTON_LEFT else MOUSE_BUTTON_MASK_RIGHT
			e.relative = path[i] - path[i - 1]
		e.position = path[mini(i, path.size() - 1)]
		e.global_position = e.position
		t.get_viewport().push_input(e, true)
		await t.tree().process_frame


## The pointer over a web node, brought into the view first as the arrow keys would.
func _point(t: Node, node: HubNode) -> void:
	(node.get_parent() as HubWeb).refresh(node)
	_point_at(t, node.get_global_rect().get_center())


func _point_at(t: Node, at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	t.get_viewport().push_input(e, true)
