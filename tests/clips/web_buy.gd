extends RefCounted
## A verb (docs/demo-release.md, item 27): in the upgrade web, the hand hovers a node on offer, clicks it so the
## detail panel shows its preview, then presses Buy: the coins drop by its price and the nodes linked past it come
## into view. The save owns the phase table's nodes through `level`'s `stage` (src/debug/phases.gd), and `node` is
## the next one it buys. The view is zoomed in by `zoom` about it, so the names read.

const Hand := preload("res://tests/clips/hand.gd")

var seconds := 6.0
var size := Vector2i(1920, 1080)
var level := 2
var stage := 1  # owned through this stage of `level`; `node` is the next stage's first buy
var node := "PowerBrick"
var spare := 0.6  # coins left after the buy, as a share of its price
var coins := 0  # more coins on top: a key node costs none
var zoom := 1.25  # the view, times the opening one
var pointer := 1


func record(main: Main) -> void:
	Hand.quiet()
	Progress.unlocked = level
	Hand.own(Phases.owned(level, stage))
	Main.show_hub()
	var web: HubWeb = main.screen.get_child(0).get_node("Hub/Web")
	var target: HubNode = web.nodes().filter(func(n: HubNode) -> bool: return n.name == node)[0]
	Progress.coins = roundi(Progress.cost(target.upgrade) * (1.0 + spare)) + coins
	web.zoom_at(target.position + target.size / 2, zoom)
	var buy: Control = main.screen.find_child("Buy", true, false)
	Hand.pointer(main, buy.get_global_rect().get_center() + Vector2(-260, -60), pointer)
	await Hand.wait(main, 0.4)
	await Hand.glide(main, target.get_global_rect().get_center(), 0.7)
	await Hand.wait(main, 0.5)
	await Hand.click(main)
	await Hand.wait(main, 1.0)
	await Hand.glide(main, buy.get_global_rect().get_center(), 0.7)
	await Hand.wait(main, 0.25)
	await Hand.click(main)
	print("bought: ", web.owns(target), " coins ", Progress.coins)
	await Hand.wait(main, 0.4)
	await Hand.glide(main, buy.get_global_rect().get_center() + Vector2(-330, 50), 0.6)  # off the panel, so Undo is not hovered
	await Hand.wait(main, 2.0)
