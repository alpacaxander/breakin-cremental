extends RefCounted
## Trailer 169, chapter 3 (plan/175): the upgrade spree on the built web, one real-time take, after the old b3c spree
## (tb_b3c_spree.gd). The hub opens on a fresh save at 0 coins, zoomed on the seed; a round's pay lands (through
## Progress.finish_round, as a round pays it: `coins`, chapter 1's last cash-out, and `gold`); the hand buys `slow`
## copies two beats apart (164 bpm), each a click after an eased glide; then it glides out of the frame and the buying
## goes on without it, each wait `ratio` times the one before, down to `per_frame` buys a frame, while the view pulls
## back to the whole web, until the pay is spent. The pointer leaves before the fast part because at that pace it
## could only jump. Every level is cleared, so every key the demo pays is in hand.
##   MEDIA=<main checkout>/docs/business/media/raw tests/run.sh clip tb2_ch3_spree

const Hand := preload("res://tests/clips/hand.gd")
const BEAT := 60.0 / 164.0

var seconds := 12.0
var size := Vector2i(1920, 1080)
var coins := 111825  # the pay spent
var gold := 0
var hold := 0.5  # s on 0 coins before the pay lands
var slow := 3  # buys by hand
var ratio := 0.7  # each fast wait, times the one before
var per_frame := 2  # buys a frame once the waits are down to one frame
var zoom := 1.3  # the opening view's zoom
var pull := 2.6  # s the view takes to pull back to the whole web, from the hand's last buy
var pointer := 1
var music := 0.0  # the trailer's bed carries the music; the game's sound stays

var _f0 := 0


func record(main: Main) -> void:
	Hand.quiet()
	Settings.music_volume = music
	Progress.unlocked = Levels.count() + 1  # every key paid, as every level cleared
	Main.show_hub()
	var hub: Control = main.screen.get_child(0).get_node("Hub")
	var web: HubWeb = hub.get_node("Web")
	var order := _order(web)
	_f0 = Engine.get_process_frames()
	# The opening view: on the seed and the hand's buys.
	var near: Rect2 = order[0].home()
	for i in slow:
		near = near.merge(order[i].home())
	web.zoom = zoom
	web.pan = web.size / 2 - near.get_center() * web.zoom
	web.call("_layout")
	var first: HubNode = order[0]
	Hand.pointer(main, first.get_global_rect().get_center() + Vector2(150, 110), pointer)
	await Hand.wait(main, hold)
	Progress.gold = gold  # ahead of finish_round, which adds the coins (and redraws the hub) before the gold
	Progress.finish_round(Levels.count(), coins, false)
	print("%6.2f paid" % _t())
	await Hand.wait(main, 2 * BEAT - 0.48)  # the first buy two beats after the pay (a glide, then the release 0.08 s into the click)
	# By hand: glide, click, rest, two beats a buy.
	for i in slow:
		var n: HubNode = order[i]
		await Hand.glide(main, n.get_global_rect().get_center(), 0.4)
		await Hand.click(main)
		print("%6.2f bought %s by hand: %s" % [_t(), n.name, web.owns(n)])
		if i < slow - 1:
			await Hand.wait(main, 2 * BEAT - 0.5)
	# The hand lets go: out past the frame's bottom edge, eased, while the first fast wait runs.
	Hand.glide(main, Vector2(Hand.at.x - 120, 780), 0.55)
	var z0 := web.zoom
	var p0 := web.pan
	var all: Rect2 = web.nodes()[0].home()
	for n in web.nodes():
		all = all.merge(n.home())
	var room := (web.size - Vector2.ONE * 2 * HubWeb.REVEAL) / all.size
	var z1 := minf(room.x, room.y)
	var p1 := web.size / 2 - all.get_center() * z1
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
					hub.buy(order[next])
					next += 1
			due += wait
			wait = maxf(wait * ratio, 1.0 / 60)
			if next == order.size():
				print("%6.2f all bought" % _t())
		# After the buys, so the hub's reveal of the selected node never shows for a frame.
		var t := ease(minf(1.0, frame / float(pull_frames)), -2.0)
		web.zoom = lerpf(z0, z1, t)
		web.pan = p0.lerp(p1, t)
		web.call("_layout")
	print("%6.2f owned %d of %d nodes, %d coins, %d gold left" % [_t(), Progress.owned_count(), web.nodes().size(), Progress.coins, Progress.gold])
	await Hand.wait(main, 2.0)


## The copies `coins` and `gold` buy, in order: each time the cheapest copy on offer (a key node's first is free),
## nearest the seed on a tie, so the web spreads before it deepens. Buys them on the save, then puts it back to fresh.
func _order(web: HubWeb) -> Array[HubNode]:
	Progress.coins = coins
	Progress.gold = gold
	var out: Array[HubNode] = []
	var centre := web.seed_node().home().get_center()
	var key := func(n: HubNode) -> Vector2:
		return Vector2(Progress.cost(n.upgrade), n.home().get_center().distance_to(centre))
	while true:
		var more := web.nodes().filter(func(n: HubNode) -> bool: return web.buyable(n))
		if more.is_empty():
			break
		more.sort_custom(func(a: HubNode, b: HubNode) -> bool:
			var ka: Vector2 = key.call(a)
			var kb: Vector2 = key.call(b)
			return ka.x < kb.x or (ka.x == kb.x and ka.y < kb.y))
		Progress.buy(more[0].upgrade)
		out.append(more[0])
	print("%d copies for %d coins and %d gold, %d coins and %d gold left" % [out.size(), coins - Progress.coins, gold - Progress.gold, Progress.coins, Progress.gold])
	Progress.ranks.clear()
	Progress.gold = 0  # before the coins, whose change redraws the hub
	Progress.coins = 0
	return out


func _t() -> float:
	return (Engine.get_process_frames() - _f0) / 60.0
