extends RefCounted
## A verb at real speed (docs/business/demo-release.md, item 27): the upgrade web filling in from a fresh save to the end of
## the phase table, one node after another in its buying order (src/debug/phases.gd), each bought with a double
## click. Before each level's band the coins it costs come in through Progress.finish_round, as a round pays them,
## clearing the level before (so its key comes too, and the level panel moves on). When the next node is outside
## the view the hand zooms out a wheel notch at a time, as a player would.

const Hand := preload("res://tests/clips/hand.gd")

var seconds := 90.0
var size := Vector2i(1920, 1080)
var levels := 3  # the phase table's levels bought, from 1
var move := 0.45  # s from one node to the next
var pause := 0.25  # s on a node after its buy
var pointer := 1


func record(main: Main) -> void:
	Hand.quiet()
	var bands := _bands()
	Main.show_hub()
	var hub: Control = main.screen.get_child(0).get_node("Hub")
	var web: HubWeb = hub.get_node("Web")
	var by_name := {}
	for n in web.nodes():
		by_name[n.name] = n
	Hand.pointer(main, web.get_global_rect().get_center(), pointer)
	await Hand.wait(main, 0.5)
	var bought := 0
	for level in bands.size():
		Progress.finish_round(maxi(level, 1), bands[level].coins, level > 0)  # level 1's band before its clear
		# ponytail: finish_round pays before it unlocks, so the hub's refresh on the coins misses the new key; the
		# hub refreshes when it is shown again after a real round, which this has none of.
		Progress.coins = Progress.coins
		await Hand.wait(main, 0.4)
		for name: StringName in bands[level].names:
			var node: HubNode = by_name[name]
			var view := web.get_global_rect().grow(-12)
			while not view.encloses(node.get_global_rect()) and web.zoom > HubWeb.ZOOM_MIN + 0.001:
				Hand.button(main, true, MOUSE_BUTTON_WHEEL_DOWN)
				Hand.button(main, false, MOUSE_BUTTON_WHEEL_DOWN)
				await Hand.wait(main, 0.06)
			var r := node.get_global_rect()
			var shift := (view.position - r.position).max(Vector2.ZERO) + (view.end - r.end).min(Vector2.ZERO)
			if shift:  # still out at the widest zoom: drag the web
				Hand.button(main, true)
				await Hand.glide(main, Hand.at + shift, 0.4, MOUSE_BUTTON_MASK_LEFT)
				Hand.button(main, false)
			await Hand.glide(main, node.get_global_rect().get_center(), move)
			await Hand.click(main)
			Hand.button(main, true, MOUSE_BUTTON_LEFT, true)
			Hand.button(main, false, MOUSE_BUTTON_LEFT)
			bought += int(web.owns(node))
			if not web.owns(node):
				print("missed %s: buyable %s, at %s in %s, zoom %.2f" % [name, web.buyable(node), node.get_global_rect(), web.get_global_rect(), web.zoom])
			await Hand.wait(main, pause)
	print("bought %d of %d, %d coins left" % [bought, Phases.owned(levels, 3).size(), Progress.coins])
	await Hand.wait(main, 1.5)


## Each level's band of the phase table: its nodes in order and the coins they cost, found by buying them all on
## the save and then putting it back to fresh.
func _bands() -> Array[Dictionary]:
	var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	var nodes := {}
	for n in web.nodes():
		nodes[n.name] = n
	var out: Array[Dictionary] = []
	var start := 0  # the copies of the bands before
	for level in range(1, levels + 1):
		Progress.unlocked = level
		var band := {names = [], coins = 0}
		var names := Phases.owned(level, 3)  # to its clear: that round's buys follow the unlock, in the next band
		for name: StringName in names.slice(start):
			var u: Upgrade = (nodes[name] as HubNode).upgrade
			Progress.coins = 1 << 40
			band.coins += Progress.cost(u) if not (nodes[name] as HubNode).keyed else 0
			Progress.buy(u)
			band.names.append(name)
		start = names.size()
		out.append(band)
	web.own([])
	web.free()
	Progress.unlocked = 1
	Progress.coins = 0
	return out
