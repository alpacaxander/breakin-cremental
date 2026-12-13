extends RefCounted
## Trailer beat 5, version b (jump cuts up the combo): one round of level 3 with every node owned and every item
## placed (as l3_chaos), joined early so the combo starts near x1 and climbs past x48 in one take. Every change of
## the multiplier prints with its time in the clip, so the jump cuts can be picked by the number
## (chapter 5 of tests/media/trailer/main.txt).

const Kit := preload("res://tests/clips/_kit.gd")
const Store := preload("res://tests/shots/store.gd")

var seconds := 13.0
var size := Vector2i(1920, 1080)
var start := 15  # the round's seed: one combo from x1 to x54 at 12.4 s, the slowest climb of seeds 1 to 30 (scan=30)
var skip := 0.5
## Over 0: no clip, but seeds 1 to `scan` played ahead headless, each printing every peak of its multiplier and
## when it came, to pick a seed whose combo climbs far without cashing out.
var scan := 0


func record(main: Main) -> void:
	Kit.maxed(3, Store.PLACED_3)
	Progress.coins = 0  # the HUD's corner shows no hoard: this round has not cashed out yet
	Kit.quiet()
	var kit := Kit.new()
	kit.open(main, 3, start)
	if scan:
		_scan(kit)
		return
	kit.skip(roundi(skip * 120))
	var last := 0
	for i in roundi(seconds * 120):
		if kit.round.combo.multiplier != last:
			last = kit.round.combo.multiplier
			print("%6.3f x%d" % [i / 120.0, last])
		await kit.play(1)
		if kit.round.over:
			return


func _scan(kit: Kit) -> void:
	for s in range(1, scan + 1):
		kit.level.set("_seed", s)
		var peaks := []
		var top := [0, 0.0, 0]  # peak, its time, ticks so far
		kit.find(16 * 120, func(r: Round) -> bool:
			top[2] += 1
			if r.combo.multiplier > top[0]:
				top[0] = r.combo.multiplier
				top[1] = top[2] / 120.0
			elif r.combo.multiplier == 1 and top[0] > 1:
				peaks.append("x%d@%.1f" % [top[0], top[1]])
				top[0] = 1
			return false)
		peaks.append("x%d@%.1f" % [top[0], top[1]])
		print("seed %d: %s" % [s, " ".join(peaks)])
