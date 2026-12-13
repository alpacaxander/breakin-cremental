extends RefCounted
## Trailer beat 3, version b3c: BUY, BUY, BUY-BUY-BUY. One real-time take of the upgrade web. The hand buys `slow`
## nodes two beats apart (164 bpm), each a double click after an eased glide; then it glides out of the frame and the
## buying goes on without it, each wait `ratio` times the one before, down to a buy every frame, while the view pulls
## back to the whole web. It ends on all 92 nodes owned and the coins at `spare`. The pointer leaves before the fast
## part because at that pace it could only jump.
##
## The save starts with level 1's band and the Black Hole owned (Phases), every level cleared (the keys for every key
## node) and exactly the coins the rest costs. The order is the phase table's, then each node left as it comes on offer.

const Hand := preload("res://tests/clips/hand.gd")
const BEAT := 60.0 / 164.0

var seconds := 8.5
var size := Vector2i(1920, 1080)
var slow := 3  # buys by hand
var ratio := 0.86  # each fast wait, times the one before
var per_frame := 1  # buys a frame once the waits are down to one frame
var zoom := 1.15  # the opening view, times fit()'s
var pull := 2.6  # s the view takes to pull back to the whole web
var spare := 0
var pointer := 1
var music := 0.0  # the hub plays level 3's music, which the trailer's bed already is, out of step with it


func record(main: Main) -> void:
	Hand.quiet()
	Settings.music_volume = music
	Progress.unlocked = Levels.count() + 1
	var start := Phases.owned(2, 1)
	Hand.own(start)
	Main.show_hub()
	var hub: Control = main.screen.get_child(0).get_node("Hub")
	var web: HubWeb = hub.get_node("Web")
	var order := _order(web, start)
	print("%d to buy for %d coins" % [order.size(), Progress.coins])
	# The opening view: centred on the buys by hand, so all of them are in it.
	var near: Rect2 = order[0].home()
	for i in slow:
		near = near.merge(order[i].home())
	web.zoom *= zoom
	web.pan = web.size / 2 - near.get_center() * web.zoom
	web.call("_layout")
	var first: HubNode = order[0]
	Hand.pointer(main, first.get_global_rect().get_center() + Vector2(150, 110), pointer)
	await Hand.wait(main, 0.15)
	# By hand: glide, double click, rest, two beats a buy.
	for i in slow:
		var n: HubNode = order[i]
		await Hand.glide(main, n.get_global_rect().get_center(), 0.4)
		await Hand.click(main)
		Hand.button(main, true, MOUSE_BUTTON_LEFT, true)
		Hand.button(main, false, MOUSE_BUTTON_LEFT)
		print("bought %s by hand: %s" % [n.name, web.owns(n)])
		if i < slow - 1:
			await Hand.wait(main, 2 * BEAT - 0.4 - 0.1)
	# The hand lets go: out past the frame's bottom edge, eased, while the first fast wait runs.
	Hand.glide(main, Vector2(Hand.at.x - 120, 780), 0.55)
	var z0 := web.zoom
	var p0 := web.pan
	var all: Rect2 = web.nodes()[0].home()
	for n in web.nodes():
		all = all.merge(n.home())
	var p1 := web.size / 2 - all.get_center() * HubWeb.ZOOM_MIN
	var due := 2 * BEAT  # s after the last buy by hand
	var wait := BEAT
	var frame := 0
	var next := slow
	var pull_frames := roundi(pull * 60)
	while next < order.size() or frame < pull_frames:
		await main.get_tree().process_frame
		frame += 1
		while next < order.size() and frame >= roundi(due * 60):
			for k in (per_frame if wait <= 1.0 / 60 else 1):
				if next < order.size():
					hub.select(order[next])
					hub.get("_detail").buy()
					next += 1
			due += wait
			wait = maxf(wait * ratio, 1.0 / 60)
		# After the buy, so the hub's reveal of the selected node never shows for a frame.
		var t := ease(minf(1.0, frame / float(pull_frames)), -2.0)
		web.zoom = lerpf(z0, HubWeb.ZOOM_MIN, t)
		web.pan = p0.lerp(p1, t)
		web.call("_layout")
	print("owned %d of %d, %d coins left" % [Progress.owned.size(), web.nodes().size(), Progress.coins])
	await Hand.wait(main, 2.0)


## The nodes left to buy in order (the phase table's, then each on offer as it comes), found by buying them on the
## save and putting it back to `start`; leaves the coins at their price plus `spare`.
func _order(web: HubWeb, start: Array) -> Array[HubNode]:
	var by_name := {}
	for n in web.nodes():
		by_name[n.name] = n
	var out: Array[HubNode] = []
	var total := 0
	Progress.coins = 1 << 40
	var names: Array = Phases.owned(3, 3).filter(func(s: StringName) -> bool: return s not in start)
	for s: StringName in names:
		out.append(by_name[s])
	var i := 0
	while true:
		if i < out.size():
			var n := out[i]
			total += 0 if n.keyed else Progress.cost(n.upgrade)
			if not Progress.buy(n.upgrade, n.name):
				push_error("can't buy %s" % n.name)
			i += 1
			continue
		var more := web.nodes().filter(func(n: HubNode) -> bool: return not web.owns(n) and web.buyable(n))
		if more.is_empty():
			break
		out.append(more[0])
	Hand.own(start)
	Progress.coins = total + spare
	return out
