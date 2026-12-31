extends RefCounted
## The upgrade screen, through the real Main and real clicks: which nodes are open and hidden, the card,
## buying by click and by Enter (coins, keys, copies, sounds), undo (the rule, the refund, a key back, right click
## against right drag, Backspace), the key counter (Frag's node, whose 3 keys level 1's one is short of), the arrows,
## pan and zoom, the level dialog and Esc. The card's value row against the docs' examples. The web scene's own shape
## is checked in contracts.gd.

var _heard: Array[StringName] = []


func run(t: Node) -> void:
	Settings.crt = false  # clicks land where they are pushed
	_values(t)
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
	for pair: Array in [[&"Damage", KEY_LEFT, &"Multiball"], [&"Damage", KEY_RIGHT, &"BossDamage"], [&"Cannon", KEY_DOWN, &"BlackHole"],
			[&"Payload", KEY_UP, &"LightningDamage2"], [&"Rebirth", KEY_UP, &"SplitterSplit"], [&"Gilded", KEY_LEFT, &"BoosterSpeed2"],
			[&"Shove", KEY_RIGHT, &"Shield"], [&"Overkill", KEY_UP, &"BossDamage4"]]:
		(at.call(pair[0]) as Control).grab_focus()
		_key(t, pair[1])
		t.check(focus.call() == at.call(pair[2]), "%s from %s goes to %s (went to %s)" % [OS.get_keycode_string(pair[1]), pair[0], pair[2], focus.call().name])
	# A node is a 72 px tile on a 52 px step (2 steps apart in a group), with no text: no name, no price, no count.
	for n in web.nodes():
		t.check(n.size == Vector2(72, 72) and n.get_child_count() == 0, "%s is a 72 px tile with nothing on it but its drawing" % n.name)
	# The web runs 22 steps below the seed and the view about 6 at zoom 1: a drag reaches the far row, and the
	# arrows reach every shown node and bring each into view. Then the same walk part of the way through the web, where
	# some nodes are hidden.
	var far: HubNode = at.call(&"Payload")
	(at.call(&"PaddleSpeed") as Control).grab_focus()
	web.move(-web.pan)  # the pairs above scrolled the view
	var rows := func() -> bool: return far.global_position.y >= web.global_position.y and far.get_global_rect().end.y <= web.get_global_rect().end.y
	t.check(not rows.call(), "at first the far row (Payload) is below the view")
	web.move(Vector2(0, -99999))
	t.check(rows.call(), "a drag up brings the far row (Payload) into the view's rows")
	_walk(t, web, "every node owned")
	for count in [5, 12, 20]:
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
	# The opening fit: centred on every node shown, zoomed out as far as it takes for them all to fit, if it takes any.
	web.fit()
	t.check(web.zoom <= 1.0 and web.zoom >= HubWeb.ZOOM_MIN and (web.pan + bounds.get_center() * web.zoom).is_equal_approx(web.size / 2)
			and web.nodes().all(func(n: HubNode) -> bool: return web.get_global_rect().encloses(n.get_global_rect())),
			"with every node shown, fit() fits the web, centred on it (zoom %.2f)" % web.zoom)
	Progress.ranks.clear()
	Main.show_menu()
	Main.show_hub()
	await t.tree().process_frame
	hub = main.screen.get_child(0).get_node("Hub")
	web = hub.get_node("Web")
	at = func(name: StringName) -> HubNode: return web.get_node(String(name))
	t.check(focus.call() == hub.selected, "the hub takes the focus every time it opens")

	t.check(web.seed_node() == at.call(&"Damage"), "Damage is the seed")
	t.check(web.seed_node().get_global_rect().get_center().is_equal_approx(web.get_global_rect().get_center()),
			"the seed sits at the centre of the view")
	t.check(web.zoom == 1.0, "a fresh save opens at zoom 1: the seed alone fits with room to spare")

	# A fresh save: only the seed shows; its neighbours too are hidden until it is bought.
	for n in web.nodes():
		var want := HubNode.State.AVAILABLE if n.is_seed else HubNode.State.LOCKED
		t.check(web.state(n) == want and n.visible == (want != HubNode.State.LOCKED),
				"on a fresh save %s is %s (is %s, %s)" % [n.name, HubNode.State.keys()[want], HubNode.State.keys()[web.state(n)], "shown" if n.visible else "hidden"])
	t.check((hub.get_node("Bar/Keys") as UiPrice).amount == 0 and (hub.get_node("Bar/Keys") as UiPrice).dim, "the top bar shows no keys, dim")
	t.check(not hub.get_node("Bar/Gold").visible, "and no gold counter while there is no Vault and no gold")

	# The card: nothing shows until the pointer is on a node. On the seed it gives its name and its price, gold when
	# the coins cover it, and the effect.
	var card: HubCard = hub.get_node("Card")
	var card_price: UiPrice = card.get_node("%Price")
	var seed: HubNode = at.call(&"Damage")
	t.check(hub.selected == seed and not card.visible, "the seed is selected at first, and no card shows")
	Progress.coins = 15
	_point(t, seed)
	t.check(card.visible and (card.get_node("%Name") as Label).text == seed.upgrade.title and (card.get_node("%Text") as Label).text == seed.upgrade.text
			and card_price.visible and card_price.amount == Progress.cost(seed.upgrade) and not card_price.dim and not card_price.key,
			"pointing at the seed shows its card: its name, its price in gold and its effect")
	var view := web.get_global_rect()
	t.check(card.get_global_rect().position.x >= seed.get_global_rect().end.x and view.grow(-HubCard.INSET + 0.5).encloses(card.get_global_rect()),
			"the card sits right of the node, inside the view (%s)" % card.get_global_rect())
	t.check(not card.get_global_rect().has_point(seed.get_global_rect().get_center()), "and leaves the node itself clear")

	# A click buys it: coins go, the rank comes, BUY plays and no CLICK. The card stays, asking the next copy's price.
	await t.tree().create_timer(0.15).timeout  # Sfx spaces voices in real time: let earlier cues go first
	var price := Progress.cost(seed.upgrade)
	_heard.clear()
	await _click(t, seed)
	await t.tree().create_timer(0.15).timeout
	t.check(Progress.rank(seed.upgrade) == 1 and Progress.coins == 15 - price and Progress.copies() == [&"Damage"], "a click takes the price, adds a copy and owns the node")
	t.check(Sfx.BUY in _heard and not Sfx.CLICK in _heard, "it plays the buy cue and no click (heard %s)" % [_heard])
	t.check(card.visible and card_price.visible and card_price.amount == seed.upgrade.cost(1) and card_price.dim,
			"a part-owned node's card asks the next copy's price, %d, grey while the coins are short" % seed.upgrade.cost(1))
	var opened := web.nodes().filter(func(n: HubNode) -> bool: return web.state(n) == HubNode.State.AVAILABLE).map(func(n: HubNode) -> String: return n.name)
	opened.sort()
	t.check(opened == ["BossDamage", "Combo", "Frag", "Multiball"],
			"buying the seed opens its four neighbours, a branch's head each, and nothing else (open: %s)" % [opened])
	t.check(web.state(seed) == HubNode.State.OWNED and web.state(at.call(&"DamagePercent")) == HubNode.State.LOCKED
			and not web.nodes().any(func(n: HubNode) -> bool: return web.state(n) == HubNode.State.PREVIEW), "the seed is owned, and the next ring stays locked: nothing is previewed")
	t.check(web.nodes().all(func(n: HubNode) -> bool: return n.visible == (web.state(n) != HubNode.State.LOCKED)), "every open node is shown and every locked one hidden")
	# The pointer leaves: the card goes.
	_point_at(t, web.get_global_rect().position + Vector2(4, 4))
	t.check(not card.visible, "the pointer off the nodes: no card")
	# A click leaves the focus on the node. A second click asks for the next copy, which the coins don't cover; with
	# them Space buys it, and once it is maxed a click or Enter on it does nothing.
	_heard.clear()
	await _click(t, seed)
	await t.tree().create_timer(0.15).timeout
	t.check(focus.call() == seed and Progress.rank(seed.upgrade) == 1 and _heard == [Sfx.CANT_AFFORD],
			"the focus is on the clicked node, and a click on it again, short of the second copy, plays can't afford (heard %s)" % [_heard])
	Progress.coins += seed.upgrade.cost(1)
	_key(t, KEY_SPACE)
	t.check(Progress.rank(seed.upgrade) == 2, "with the coins, Space buys the second copy")
	Progress.ranks[seed.upgrade.id] = seed.upgrade.max_rank
	Progress.rank_changed.emit(seed.upgrade)
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _click(t, seed)
	_key(t, KEY_ENTER)
	await t.tree().create_timer(0.15).timeout
	t.check(Progress.maxed(seed.upgrade) and _heard.is_empty() and not card_price.visible,
			"a click or Enter on the maxed node does nothing, and its card shows no price (heard %s)" % [_heard])

	# By keyboard: the arrows move the selection and the card follows it; Enter buys the selected node (Multiball) and
	# leaves the focus there, in view; Tab goes on to PLAY.
	seed.grab_focus()
	_key(t, KEY_LEFT)
	var left: HubNode = at.call(&"Multiball")
	Progress.coins += Progress.cost(left.upgrade)
	t.check(focus.call() == left and hub.selected == left and card.visible and (card.get_node("%Name") as Label).text == "Multiball",
			"Left from the seed selects Multiball, and the card shows it (%s, %s, %s)" % [focus.call().name, card.visible, (card.get_node("%Name") as Label).text])
	_key(t, KEY_ENTER)
	t.check(Progress.rank(left.upgrade) == 1 and focus.call() == left and web.get_global_rect().encloses(left.get_global_rect()),
			"Enter buys the selected node and leaves the focus on it, in view")
	_key(t, KEY_TAB)
	t.check(focus.call() == hub.get_node("Bar/PlayLevel"), "Tab from a node goes to PLAY")
	left.grab_focus()

	# Under the Admin panel's Show all a locked node shows as a preview, which can be pointed at and read, not bought:
	# its price is grey, and a click buys nothing and plays can't afford.
	var preview: HubNode = at.call(&"PaddleSize")  # locked: only the Paddle Speed it hangs off is on offer
	t.check(not preview.visible, "a node next to one on offer stays hidden")
	HubWeb.reveal = true
	Progress.coins_changed.emit(Progress.coins)
	_point(t, preview)
	t.check(card.visible and (card.get_node("%Name") as Label).text == preview.upgrade.title and card_price.dim, "a preview's card shows its price in grey")
	var before_coins := Progress.coins
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _click(t, preview)
	await t.tree().create_timer(0.15).timeout
	t.check(hub.selected == preview and Progress.rank(preview.upgrade) == 0 and Progress.coins == before_coins and not web.owns(preview)
			and Sfx.CANT_AFFORD in _heard, "a click on a preview selects it, buys nothing and plays can't afford (heard %s)" % [_heard])
	HubWeb.reveal = false
	Progress.coins_changed.emit(Progress.coins)

	# Too poor: a click buys nothing and plays can't afford; with the coins, a click buys it.
	var spare: HubNode = at.call(&"PaddleSpeed")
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
	var window: HubNode = at.call(&"Regen")
	await _drag(t, window, MOUSE_BUTTON_LEFT, Vector2(30, 0), true)
	t.check(not web.owns(window), "a left drag that comes back to where it began buys nothing")

	# The level dialog: PLAY opens it with the focus on its PLAY, level 1 picked; level 2, locked, has no card;
	# Esc closes it and goes no further.
	var levels: LevelDialog = hub.get_node("Levels")
	var play: Button = hub.get_node("Bar/PlayLevel")
	var go: Button = levels.find_child("Go", true, false)
	t.check(play.text == "PLAY" and play.icon == null, "the top bar's PLAY says just PLAY")
	await _click(t, play)
	t.check(levels.visible and levels.level == 1 and focus.call() == go and go.text == "PLAY" and go.icon == null and not card.visible,
			"PLAY opens the level dialog, level 1 picked, the focus on its PLAY, and no card")
	var second: Button = levels.find_child("Level2", true, false)
	var shown := func() -> int: return levels.find_children("Level*", "Button", true, false).filter(func(b: Button) -> bool: return b.visible).size()
	t.check(not second.visible and shown.call() == 1, "level 2, locked, has no card: level 1's alone shows (%d)" % shown.call())
	levels.pick(2)
	t.check(levels.level == 1, "picking it picks nothing")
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
	# hidden, even with the coin node next to the key node owned.
	var near: Array[StringName] = [&"Damage", &"Frag", &"Cannon"]
	web.own(near)
	Progress.rank_changed.emit(seed.upgrade)
	var key_shown := web.nodes().filter(func(n: HubNode) -> bool: return n.keyed and n.visible)
	t.check(not hub.get_node("Bar/Keys").visible and key_shown.is_empty(), "no level cleared: no key counter or key node (%s)" % [key_shown])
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
	t.check(second.visible and shown.call() == 2, "the first clear shows one more card, level 2's (%d)" % shown.call())
	t.check(focus.call() == hub.selected, "back from a level, the selected node has the focus again")
	await _click(t, play)
	await _click(t, levels.find_child("Level1", true, false))
	t.check(levels.level == 1, "a click on an unlocked level picks it")
	_key(t, KEY_ESCAPE)

	# Keys: level 1 is cleared, so one is held. With the coin node next to it, its gate, owned, the key node is on offer.
	var keys: UiPrice = hub.get_node("Bar/Keys")
	t.check(Progress.keys() == 1 and keys.amount == 1 and not keys.dim and keys.key, "the top bar shows the key level 1 paid")
	web.own(near)
	Progress.coins = 0
	Progress.rank_changed.emit(seed.upgrade)
	for pair: Array in [[&"SplitterChance", HubNode.State.AVAILABLE], [&"ChainLightning", HubNode.State.AVAILABLE], [&"SplitterHits", HubNode.State.LOCKED],
			[&"Capacitor", HubNode.State.LOCKED], [&"ArenaSize", HubNode.State.LOCKED], [&"Shove", HubNode.State.LOCKED]]:
		var n: HubNode = at.call(pair[0])
		t.check(web.state(n) == pair[1] and n.visible == (pair[1] != HubNode.State.LOCKED),
				"with the node next to the key node owned, %s is %s (is %s)" % [pair[0], HubNode.State.keys()[pair[1]], HubNode.State.keys()[web.state(n)]])
	# Chain Lightning, the key node before it on the Procs line, takes level 1's key.
	var lightning: Array[StringName] = [&"Damage", &"Frag", &"ChainLightning"]
	web.own(near + lightning)
	Progress.rank_changed.emit(seed.upgrade)
	var hole: HubNode = at.call(&"SplitterChance")
	_point(t, hole)
	t.check(card_price.key and card_price.text == "1 KEY" and card_price.dim, "the key node's card asks 1 KEY, grey while no key is left")
	t.check(card.get_global_rect().position.x - hole.get_global_rect().end.x >= HubCard.GAP + HubNode.KEY_FRAME * web.zoom
			or card.get_global_rect().end.x <= hole.get_global_rect().position.x - HubCard.GAP - HubNode.KEY_FRAME * web.zoom,
			"a key node's card keeps clear of its frame")
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _click(t, hole)
	await t.tree().create_timer(0.15).timeout
	t.check(not web.owns(hole) and Sfx.CANT_AFFORD in _heard, "a click a key short buys nothing and plays can't afford (heard %s)" % [_heard])
	Progress.finish_round(2, 0, true)  # level 2's first clear pays 1 more
	hub.select(hole)
	t.check(Progress.keys() == 1 and keys.amount == 1 and not card_price.dim, "with level 2's key, the key node's price is gold")
	_heard.clear()
	await _click(t, hole)
	await t.tree().create_timer(0.15).timeout
	t.check(web.owns(hole) and Progress.coins == 0 and Progress.keys() == 0 and keys.amount == 0 and Sfx.BUY in _heard,
			"a click owns the key node, spends 1 key and no coins (heard %s)" % [_heard])

	# Gold: with the Vault owned the top bar counts it beside the Stack, and Arcs' card asks its price in gold.
	var gold: UiPrice = hub.get_node("Bar/Gold")
	web.own([&"Combo", &"Bounty", &"Vault", &"LightningDamage"] + lightning)
	Progress.gold = 2
	Progress.rank_changed.emit(seed.upgrade)
	var arena: HubNode = at.call(&"Arcs")
	_point(t, arena)
	t.check(gold.visible and gold.gold and gold.amount == 2 and card_price.gold and card_price.amount == 3 and card_price.dim,
			"the top bar shows 2 gold, and Arcs' card asks 3 gold, grey while the gold is short")
	Progress.gold = 3
	Progress.rank_changed.emit(seed.upgrade)
	await _drag(t, arena, MOUSE_BUTTON_LEFT)
	t.check(web.owns(arena) and Progress.gold == 0 and gold.amount == 0 and gold.dim and Progress.coins == 0,
			"a click buys Arcs for 3 gold and no coins, and the gold counter dims at 0")
	await _drag(t, arena, MOUSE_BUTTON_RIGHT)
	t.check(not web.owns(arena) and Progress.gold == 3 and gold.amount == 3 and Progress.coins == 0, "a right click undoes it and gives the 3 gold back")

	# Undo. The rule: a node's other copies can always be undone; its last only when every other owned node still
	# reaches the seed through owned nodes without it. With one copy of each of the first 11 nodes owned, the leaves
	# can and the nodes others hang off can't.
	var first: Array = web.nodes().slice(0, 11).map(func(n: HubNode) -> StringName: return n.name)
	web.own(first)
	Progress.unlocked = 1
	Progress.coins = 0
	Progress.rank_changed.emit(seed.upgrade)
	for pair: Array in [[&"PaddleSize", true], [&"Guide", true], [&"Recovery", true], [&"BossSlow", true], [&"BossDamage", true],
			[&"Regen", false], [&"PaddleSpeed", false], [&"Frag", false], [&"Multiball", false], [&"Damage", false]]:
		t.check(web.can_undo(at.call(pair[0])) == pair[1], "with the first 11 nodes owned, %s %s be undone" % [pair[0], "can" if pair[1] else "can't"])
	web.own([&"Damage", &"Multiball", &"Multiball", &"Regen"])
	t.check(web.can_undo(at.call(&"Multiball")), "with a second copy, Multiball can be undone though Regen hangs off it")
	web.own([&"Damage"])
	t.check(web.can_undo(seed), "the seed can be undone when it is the only node owned")
	web.own([&"Damage", &"Multiball"])
	t.check(not web.can_undo(seed), "but not with a node hanging off it")
	HubWeb.own_first(0)
	t.check(not web.can_undo(seed), "and nothing can be undone with nothing owned")


	# A right click undoes a copy: Multiball's third of three gives back the last price paid, the node stays owned
	# and selected, and asks that price again. Then its last copy, which Regen hangs off, can't be undone.
	var held: Array[StringName] = [&"Damage", &"Multiball", &"Multiball", &"Multiball", &"Regen", &"PaddleSpeed", &"Guide", &"BossDamage",
			&"Combo", &"ComboWindow", &"Frag", &"Cannon", &"SplitterChance"]  # the key node among them, with the keys of levels 1 and 2
	web.own(held)
	Progress.unlocked = 3
	Progress.rank_changed.emit(seed.upgrade)
	var size: HubNode = at.call(&"Multiball")
	var size_u := size.upgrade
	hub.select(size)
	t.check(Progress.rank(size_u) == 3, "Multiball holds three copies")
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _drag(t, size, MOUSE_BUTTON_RIGHT)
	await t.tree().create_timer(0.15).timeout
	t.check(web.owns(size) and Progress.rank(size_u) == 2 and Progress.coins == size_u.cost(2) and hub.selected == size,
			"a right click undoes its last copy: two copies, %d coins back, still owned and selected" % size_u.cost(2))
	t.check(Sfx.PLACE_ITEM in _heard and not Sfx.CLICK in _heard, "an undo plays place item and no click (heard %s)" % [_heard])
	t.check(card.visible and card_price.visible and card_price.amount == size_u.cost(2), "its card asks %d again" % size_u.cost(2))
	await _drag(t, size, MOUSE_BUTTON_RIGHT)
	t.check(Progress.rank(size_u) == 1, "a second right click undoes the second copy")
	# A node in use: a right click on its last copy only selects it and plays can't afford.
	await t.tree().create_timer(0.15).timeout
	_heard.clear()
	await _drag(t, size, MOUSE_BUTTON_RIGHT)
	await t.tree().create_timer(0.15).timeout
	t.check(web.owns(size) and Progress.rank(size_u) == 1 and hub.selected == size and Sfx.CANT_AFFORD in _heard,
			"a right click on the last copy of a node in use selects it, undoes nothing and plays can't afford (heard %s)" % [_heard])
	# A right press that turns into a drag pans and undoes nothing, wherever it is let go.
	var ladder := at.call(&"ComboWindow") as HubNode
	var pan := web.pan
	await _drag(t, ladder, MOUSE_BUTTON_RIGHT, Vector2(30, 0), true)
	t.check(web.owns(ladder), "a right drag that comes back to where it began undoes nothing")
	await _drag(t, ladder, MOUSE_BUTTON_RIGHT, Vector2(30, 0))
	t.check(web.owns(ladder) and web.pan != pan, "nor does one let go elsewhere, which pans the web")
	# A node not owned: a right click selects it, silently. And a double click on a maxed node does nothing.
	var coins_now := Progress.coins
	var damage: HubNode = at.call(&"DamagePercent")
	_heard.clear()
	await _drag(t, damage, MOUSE_BUTTON_RIGHT)
	await t.tree().create_timer(0.15).timeout
	t.check(hub.selected == damage and not web.owns(damage) and Progress.coins == coins_now and _heard.is_empty(),
			"a right click on a node on offer selects it and does nothing else (heard %s)" % [_heard])
	var combo_maxed: HubNode = at.call(&"Combo")
	hub.select(combo_maxed)  # in view
	await _click(t, combo_maxed, true)
	t.check(web.owns(combo_maxed) and Progress.rank(combo_maxed.upgrade) == 1, "a double click on a maxed node buys and undoes nothing")
	# Keys come back: the key node bought with 1 of the 2 keys of levels 1 and 2, then undone by keyboard, Backspace.
	web.own(held)
	Progress.rank_changed.emit(seed.upgrade)
	var keyed: HubNode = at.call(&"SplitterChance")
	var coins_before := Progress.coins
	t.check(Progress.keys() == 1, "the key node owned: 1 of the 2 keys left")
	keyed.grab_focus()
	_key(t, KEY_BACKSPACE)
	t.check(not web.owns(keyed) and Progress.keys() == 2 and keys.amount == 2 and Progress.coins == coins_before and hub.selected == keyed
			and web.state(keyed) == HubNode.State.AVAILABLE, "Backspace undoes the key node: its keys are back in the top bar, no coins")


	# Esc goes to the main menu and is handled there.
	var viewport := hub.get_viewport()
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	t.get_viewport().push_input(esc, true)
	t.check(main.screen.get_child(0).scene_file_path == Main.MENU and viewport.is_input_handled(), "Esc goes back to the menu and goes no further")

	Sfx.played.disconnect(_listen)
	main.free()


## The card's value row, against the docs' examples (docs/art.md, "Card"): each upgrade's total now and with the next
## copy, as a stat, a share, a multiplier or seconds, and the Return Lane's cap, none with no copy.
func _values(t: Node) -> void:
	Progress.reset()
	for row: Array in [[&"damage", 4, "3", "3.5"], [&"explosion", 0, "0%", "10%"], [&"capacitor", 0, "10%", "20%"],
			[&"return_lane", 1, "×1", "×0.75"], [&"return_lane", 0, "–", "×1"], [&"shield", 0, "0", "1"], [&"combo_window", 2, "3.4 s", "3.9 s"],
			[&"crit_damage", 0, "×2", "×2.25"], [&"ball_speed", 0, "×1", "×1.1"], [&"explosion_size", 0, "4", "6"], [&"recovery", 0, "3 s", "2.5 s"]]:
		var u := Progress.upgrade(row[0])
		Progress.ranks[u.id] = row[1]
		var got := [HubCard.value(u, row[1]), HubCard.value(u, row[1] + 1) if row[3] else ""]
		t.check(got == row.slice(2), "%s with %d copies reads %s, then %s (reads %s)" % [u.id, row[1], row[2], row[3], got])
	Progress.reset()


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
