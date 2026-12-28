extends RefCounted
## The upgrade screen (plan/mockups/r/049-6-upgrade-web-back.html): fresh, mid (the first half of the web bought) and
## maxed saves, with and without the CRT, and small. The card at a node the pointer is on: maxed (no price, the total
## alone), part-owned (now and next), on offer and affordable, one the coins don't cover, a preview, a key node's, and
## at the right edge, where it flips left. The card after an arrow key,
## on the selection. The web zoomed fully out and in. The level dialog on a fresh save (level 1 alone open), a mid
## one (1 cleared, 2 picked, 3 locked) and a maxed one (all cleared), with and without the CRT.


func shots() -> Array[Dictionary]:
	return [
		{"name": "fresh", "setup": _hub},
		{"name": "fresh_flat", "crt": false, "setup": _hub},
		{"name": "mid", "save": "mid", "setup": _hub},
		{"name": "mid_flat", "save": "mid", "crt": false, "setup": _hub},
		{"name": "maxed", "save": "maxed", "setup": _hub},
		{"name": "small", "save": "mid", "size": Vector2i(960, 540), "setup": _hover.bind(&"Combo")},
		{"name": "card_owned", "save": "mid", "crt": false, "setup": _hover.bind(&"Combo")},
		{"name": "card_owned_crt", "save": "mid", "setup": _hover.bind(&"Combo")},
		{"name": "card_part", "save": "mid", "crt": false, "setup": _part},
		{"name": "card_open", "crt": false, "setup": _open},
		{"name": "card_key", "crt": false, "setup": _key},
		{"name": "card_poor", "save": "mid", "crt": false, "setup": _poor},
		{"name": "card_preview", "save": "mid", "crt": false, "setup": _preview},

		{"name": "card_edge", "save": "maxed", "crt": false, "setup": _edge},
		{"name": "card_keyboard", "save": "mid", "crt": false, "setup": _keyboard},
		{"name": "maxed_zoom_out", "save": "maxed", "crt": false, "setup": _zoom.bind(HubWeb.ZOOM_MIN)},
		{"name": "maxed_zoom_in", "save": "maxed", "crt": false, "setup": _zoom.bind(HubWeb.ZOOM_MAX)},
		{"name": "levels_fresh", "crt": false, "setup": _levels},
		{"name": "levels_mid", "save": "mid", "crt": false, "setup": _levels},
		{"name": "levels_mid_crt", "save": "mid", "setup": _levels},
		{"name": "levels_maxed", "save": "maxed", "crt": false, "setup": _levels},
	]


func _hub(_main: Main) -> void:
	Main.show_hub()


func _screen(main: Main) -> Control:
	return main.screen.get_child(0).get_node("Hub")


## The web zoomed to `z` about the view's centre, where the hub's fit() put the middle of the shown web, so at ZOOM_MIN it all shows.
func _zoom(main: Main, z: float) -> void:
	Main.show_hub()
	var web: HubWeb = _screen(main).get_node("Web")
	web.zoom_at(web.size / 2, z / web.zoom)


## The pointer over the web node with this name, brought into view first as the arrow keys would.
func _hover(main: Main, node: StringName) -> void:
	Main.show_hub()
	var hub := _screen(main)
	var n: Control = hub.get_node("Web").get_node(String(node))
	(hub.get_node("Web") as HubWeb).refresh(n)
	var event := InputEventMouseMotion.new()
	event.position = n.get_global_rect().get_center()
	event.global_position = event.position
	main.view.push_input(event, true)


## Damage with 4 of its 10 copies: the node part filled, the card's value row now and next.
func _part(main: Main) -> void:
	Progress.ranks[&"damage"] = 4
	_hover(main, &"Damage")


## Chain Lightning's key node on offer, level 1's key in hand: 1 KEY on the card.
func _key(main: Main) -> void:
	Progress.unlocked = 2
	HubWeb.own_named([&"Damage", &"Frag"])
	_hover(main, &"ChainLightning")


## The seed on offer with the coins for it.
func _open(main: Main) -> void:
	Progress.coins = 50
	_hover(main, &"Damage")


## A node on offer the coins don't cover.
func _poor(main: Main) -> void:
	Progress.coins = 5
	Main.show_hub()
	var web: HubWeb = _screen(main).get_node("Web")
	for n in web.nodes():
		if web.state(n) == HubNode.State.AVAILABLE:
			_hover(main, n.name)
			return


func _preview(main: Main) -> void:
	Main.show_hub()
	var web: HubWeb = _screen(main).get_node("Web")
	for n in web.nodes():
		if web.state(n) == HubNode.State.PREVIEW:
			_hover(main, n.name)
			return



## The rightmost shown node at zoom 1, against the view's right edge: the card flips to its left.
func _edge(main: Main) -> void:
	Main.show_hub()
	var web: HubWeb = _screen(main).get_node("Web")
	web.zoom_at(web.size / 2, 1.0 / web.zoom)
	var shown := web.nodes().filter(func(n: HubNode) -> bool: return n.visible)
	_hover(main, shown.reduce(func(a: HubNode, b: HubNode) -> HubNode: return b if b.cell.x > a.cell.x else a).name)


## The seed selected, then Right: the card follows the selection.
func _keyboard(main: Main) -> void:
	Main.show_hub()
	await main.get_tree().process_frame
	for down: bool in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_RIGHT
		key.physical_keycode = KEY_RIGHT
		key.pressed = down
		main.view.push_input(key, true)


func _levels(main: Main) -> void:
	Main.show_hub()
	(_screen(main).get_node("Levels") as LevelDialog).open()
