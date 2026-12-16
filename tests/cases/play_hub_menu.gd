extends RefCounted
## A first player's pass over the hub, the main menu, Settings and the joins between the screens, through the real
## Main with real input events only. The CRT is on, as it is for a new player, so every click lands where the
## curved picture shows the control (_at, as in loop.gd).
##
## The hub: every node's card read on fresh, mid and maxed saves against TABLE and DRAWN below,
## every path out from the seed to a leaf bought and the open set compared with the drawn links, a node owned and
## its copy's price, then undone by a right click (a right drag only pans) and by Backspace, a click with too few coins,
## the level dialog with a locked level tried, and the hub after a real round on level 1 that clears it.
## The menu and Settings by mouse and by keyboard, each setting at once and after a restart.
## The joins: Esc twice from every screen and state, back buttons, double clicks, and how many times each UI cue
## plays.
##
## A double click here is what the OS reports: a second press marked `double_click` (_double_click_at).

## The demo's upgrades before the ball build, less what tickets 080 to 082 cut, by upgrade id: name, category, ranks (its nodes on the web), "Each rank", first
## cost, growth. Every upgrade's ranks and prices are first values, set with the balance bot.
const TABLE := {
	&"paddle_speed": ["Paddle Speed", Upgrade.Category.ARENA, 2, "+100% paddle speed", 5, 30.0],
	&"paddle_size": ["Paddle Size", Upgrade.Category.ARENA, 5, "+40% paddle length", 20, 3.8],
	&"combo": ["Combo", Upgrade.Category.ARENA, 1, "Turns combos on", 4, 1.0],
	&"combo_window": ["Combo Window", Upgrade.Category.ARENA, 2, "Combos last longer", 40, 15.0],
	&"multiball": ["Multiball", Upgrade.Category.ARENA, 3, "One more ball", 450, 2.5],
	&"spare_ball": ["Spare Ball", Upgrade.Category.ARENA, 3, "One more ball when the last is lost", 40, 10.0],
	&"damage": ["Damage", Upgrade.Category.BRICKS, 10, "+1 damage a hit", 8, 2.2],
	&"damage_percent": ["Damage %", Upgrade.Category.BRICKS, 7, "+25% damage", 400, 2.8],
	&"crit": ["Crit", Upgrade.Category.BRICKS, 6, "+5% chance a hit crits, for double damage", 60, 3.0],
	&"crit_damage": ["Crit Damage", Upgrade.Category.BRICKS, 4, "A crit does +50% damage more", 2500, 4.0],
	&"combo_damage": ["Combo Damage", Upgrade.Category.BRICKS, 2, "Damage grows by 10% of the combo's multiplier above ×1", 100000, 3.0],
	&"explosion": ["Explosion", Upgrade.Category.POWERS, 3, "+0.75% chance a brick is explosive: it blasts the bricks around it when it breaks", 80, 3.4],
	&"explosion_size": ["Explosion Size", Upgrade.Category.POWERS, 2, "Blasts reach 2 grid squares further", 30000, 5.0],
	&"explosion_damage": ["Explosion Damage", Upgrade.Category.POWERS, 4, "Blasts do +25% of the hit's damage", 500, 4.0],
	&"chain_lightning": ["Chain Lightning", Upgrade.Category.POWERS, 3, "+2% chance a ball's hit arcs to 3 more bricks; away from the paddle, its static charge raises the chance", 1000, 3.2],
	&"static": ["Static", Upgrade.Category.POWERS, 3, "Static charge grows 2% a second faster", 2000, 4.0],
	&"capacitor": ["Capacitor", Upgrade.Category.POWERS, 3, "Static charge holds 10% more", 3000, 4.0],
	&"lightning_damage": ["Lightning Damage", Upgrade.Category.POWERS, 4, "Lightning does +25% of the hit's damage", 2000, 4.0],
	&"arcs": ["Arcs", Upgrade.Category.POWERS, 2, "Lightning jumps 2 bricks further", 40000, 5.0],
	&"frag": ["Frag", Upgrade.Category.POWERS, 1, "The paddle loads the ball with a charge: its next brick hit throws 3 shards", 30000, 1.8],
	&"magazine": ["Magazine", Upgrade.Category.POWERS, 3, "The paddle loads one charge more", 30000, 3.0],
	&"shards": ["Shards", Upgrade.Category.POWERS, 2, "A frag throws 2 shards more", 40000, 4.0],
	&"frag_damage": ["Frag Damage", Upgrade.Category.POWERS, 3, "Shards do +25% of the hit's damage", 20000, 4.0],
	&"burn": ["Burn", Upgrade.Category.POWERS, 1, "While the combo runs high, a ball's hit sets the brick burning; a burning brick that breaks spreads it", 60000, 1.8],
	&"kindling": ["Kindling", Upgrade.Category.POWERS, 2, "Burn starts 2 combo steps sooner", 50000, 3.0],
	&"burn_damage": ["Burn Damage", Upgrade.Category.POWERS, 3, "Burns do +25% of the hit's damage", 40000, 3.0],
	&"ball_speed": ["Ball Speed", Upgrade.Category.ARENA, 8, "+10% ball speed", 20, 2.4],
	&"return_lane": ["Return Lane", Upgrade.Category.ARENA, 3, "A ball coming back by the paddle slows to ×1, ×0.75 or ×0.5 of base speed", 500, 8.0],
	&"boss_rush": ["Boss Rush", Upgrade.Category.ARENA, 3, "Each boss hit speeds the ball up 2% for the round, to ×1.5", 1500, 4.0],
	&"shove": ["Shove", Upgrade.Category.ARENA, 3, "+2% chance a break pushes the field back a column", 2000, 5.0],
	&"shield": ["Shield", Upgrade.Category.ARENA, 3, "One more layer behind the paddle that sends back a ball it missed, then grows back", 3000, 5.0],
	&"splitter_chance": ["Splitter", Upgrade.Category.ARENA, 3, "+2% chance a brick is a splitter: a ball that hits it splits in two", 25000, 4.0],
	&"splitter_hits": ["Splitter Health", Upgrade.Category.ARENA, 2, "A splitter takes 1 more hit to break", 30000, 4.0],
	&"splitter_split": ["Splitter Split", Upgrade.Category.ARENA, 1, "A broken splitter leaves 2 small ones in its place", 60000, 1.8],
	&"regen": ["Regen", Upgrade.Category.ARENA, 2, "A shrunk paddle grows back 2% of its length a second faster", 300, 4.0],
	&"recovery": ["Recovery", Upgrade.Category.ARENA, 2, "A shrunk paddle starts growing back 1 s sooner", 800, 5.0],
}
## The demo's web before the ball build (upgrades.md draws the one to come), less what tickets 080 to 082 cut, by web node: its cell (column, row; the seed's is (0, 0)) and the nodes it hangs
## off, towards the seed. The scene lists the nodes in this order, which is one they can be bought in.
const DRAWN := {
	&"PaddleSpeed": [Vector2i(0, 0)], &"Combo": [Vector2i(3, 0), &"PaddleSpeed"],
	&"PaddleSize": [Vector2i(0, -3), &"PaddleSpeed"], &"ComboWindow": [Vector2i(3, -2), &"Combo"],
	&"ComboWindow2": [Vector2i(3, 2), &"Combo"], &"SpareBall": [Vector2i(5, 0), &"Combo"],
	&"PaddleSize3": [Vector2i(0, -5), &"PaddleSize"], &"SpareBall2": [Vector2i(5, -3), &"SpareBall"],
	&"PaddleSize2": [Vector2i(-2, -5), &"PaddleSize", &"PaddleSize3"], &"PaddleSpeed2": [Vector2i(-2, -3), &"PaddleSize"],
	&"Multiball": [Vector2i(5, 3), &"SpareBall"], &"PaddleSize4": [Vector2i(16, 0), &"SpareBall"],
	&"PaddleSize5": [Vector2i(3, -5), &"PaddleSize3"], &"Multiball2": [Vector2i(18, 0), &"PaddleSize4"],
	&"SpareBall3": [Vector2i(7, -3), &"SpareBall2"], &"Multiball3": [Vector2i(18, 2), &"Multiball2"],
	&"Damage": [Vector2i(0, 3), &"PaddleSpeed"], &"Damage2": [Vector2i(0, 5), &"Damage"],
	&"Damage3": [Vector2i(0, 7), &"Damage2"], &"Damage4": [Vector2i(0, 9), &"Damage3"],
	&"Damage5": [Vector2i(0, 11), &"Damage4"], &"Damage6": [Vector2i(-2, 11), &"Damage5"],
	&"Damage7": [Vector2i(-2, 9), &"Damage6"], &"Damage8": [Vector2i(-2, 7), &"Damage7"],
	&"Damage9": [Vector2i(-2, 5), &"Damage8"], &"Damage10": [Vector2i(-2, 3), &"Damage9"],
	&"DamagePercent": [Vector2i(2, 7), &"Damage3"], &"DamagePercent2": [Vector2i(2, 9), &"DamagePercent"],
	&"DamagePercent3": [Vector2i(2, 11), &"DamagePercent2"], &"DamagePercent4": [Vector2i(4, 11), &"DamagePercent3"],
	&"DamagePercent5": [Vector2i(4, 9), &"DamagePercent4"], &"DamagePercent6": [Vector2i(4, 7), &"DamagePercent5"],
	&"DamagePercent7": [Vector2i(4, 5), &"DamagePercent6"],
	&"Crit": [Vector2i(-4, 0), &"PaddleSpeed"], &"Crit2": [Vector2i(-6, 0), &"Crit"],
	&"Crit3": [Vector2i(-8, 0), &"Crit2"], &"Crit4": [Vector2i(-10, 0), &"Crit3"],
	&"Crit5": [Vector2i(-12, 0), &"Crit4"], &"Crit6": [Vector2i(-14, 0), &"Crit5"],
	&"CritDamage": [Vector2i(-4, -2), &"Crit"], &"CritDamage2": [Vector2i(-6, -2), &"CritDamage"],
	&"CritDamage3": [Vector2i(-8, -2), &"CritDamage2"], &"CritDamage4": [Vector2i(-10, -2), &"CritDamage3"],
	&"ComboDamage": [Vector2i(7, 5), &"Multiball"], &"ComboDamage2": [Vector2i(9, 5), &"ComboDamage"],
	&"Explosion": [Vector2i(-4, 2), &"Crit"], &"Explosion2": [Vector2i(-6, 2), &"Explosion"],
	&"Explosion3": [Vector2i(-8, 2), &"Explosion2"],
	&"ExplosionSize": [Vector2i(-4, 4), &"Explosion"], &"ExplosionSize2": [Vector2i(-4, 6), &"ExplosionSize"],
	&"ExplosionDamage": [Vector2i(-8, 4), &"Explosion3"], &"ExplosionDamage2": [Vector2i(-8, 6), &"ExplosionDamage"],
	&"ExplosionDamage3": [Vector2i(-8, 8), &"ExplosionDamage2"], &"ExplosionDamage4": [Vector2i(-8, 10), &"ExplosionDamage3"],
	&"ChainLightning": [Vector2i(-6, 4), &"Explosion2"], &"ChainLightning2": [Vector2i(-6, 6), &"ChainLightning"],
	&"ChainLightning3": [Vector2i(-6, 8), &"ChainLightning2"],
	&"Static": [Vector2i(-4, 8), &"ChainLightning3"], &"Static2": [Vector2i(-4, 10), &"Static"],
	&"Static3": [Vector2i(-4, 12), &"Static2"],
	&"LightningDamage": [Vector2i(-6, 10), &"ChainLightning3"], &"LightningDamage2": [Vector2i(-6, 12), &"LightningDamage"],
	&"LightningDamage3": [Vector2i(-6, 14), &"LightningDamage2"], &"LightningDamage4": [Vector2i(-6, 16), &"LightningDamage3"],
	&"Capacitor": [Vector2i(-8, 12), &"LightningDamage"], &"Capacitor2": [Vector2i(-8, 14), &"Capacitor"],
	&"Capacitor3": [Vector2i(-8, 16), &"Capacitor2"],
	&"Arcs": [Vector2i(-4, 14), &"LightningDamage2"], &"Arcs2": [Vector2i(-4, 16), &"Arcs"],
	&"Frag": [Vector2i(-10, 4), &"Explosion3"],
	&"FragDamage": [Vector2i(-12, 4), &"Frag"], &"FragDamage2": [Vector2i(-12, 6), &"FragDamage"],
	&"FragDamage3": [Vector2i(-12, 8), &"FragDamage2"], &"Magazine": [Vector2i(-10, 6), &"Frag"],
	&"Magazine2": [Vector2i(-10, 8), &"Magazine"], &"Magazine3": [Vector2i(-10, 10), &"Magazine2"],
	&"Shards": [Vector2i(-14, 4), &"FragDamage"], &"Shards2": [Vector2i(-14, 6), &"Shards"],
	&"Burn": [Vector2i(9, 3), &"Multiball"], &"Kindling": [Vector2i(11, 3), &"Burn"], &"Kindling2": [Vector2i(13, 3), &"Kindling"],
	&"BurnDamage": [Vector2i(11, 5), &"Burn"], &"BurnDamage2": [Vector2i(11, 7), &"BurnDamage"],
	&"BurnDamage3": [Vector2i(11, 9), &"BurnDamage2"],
	&"BallSpeed": [Vector2i(-4, -4), &"PaddleSpeed2"], &"BallSpeed2": [Vector2i(-6, -4), &"BallSpeed"],
	&"BallSpeed3": [Vector2i(-8, -4), &"BallSpeed2"], &"BallSpeed4": [Vector2i(-10, -4), &"BallSpeed3"],
	&"BallSpeed5": [Vector2i(-12, -4), &"BallSpeed4"], &"BallSpeed6": [Vector2i(-14, -4), &"BallSpeed5"],
	&"BallSpeed7": [Vector2i(-16, -4), &"BallSpeed6"], &"BallSpeed8": [Vector2i(-18, -4), &"BallSpeed7"],
	&"ReturnLane": [Vector2i(-12, -2), &"BallSpeed5"], &"ReturnLane2": [Vector2i(-14, -2), &"ReturnLane"],
	&"ReturnLane3": [Vector2i(-16, -2), &"ReturnLane2"],
	&"BossRush": [Vector2i(-8, -6), &"BallSpeed3"], &"BossRush2": [Vector2i(-10, -6), &"BossRush"],
	&"BossRush3": [Vector2i(-12, -6), &"BossRush2"],
	&"Shove": [Vector2i(9, -3), &"SpareBall3"], &"Shove2": [Vector2i(11, -3), &"Shove"], &"Shove3": [Vector2i(13, -3), &"Shove2"],
	&"Shield": [Vector2i(9, -5), &"Shove"], &"Shield2": [Vector2i(11, -5), &"Shield"], &"Shield3": [Vector2i(13, -5), &"Shield2"],
	&"SplitterChance": [Vector2i(18, 4), &"Multiball3"], &"SplitterChance2": [Vector2i(18, 6), &"SplitterChance"],
	&"SplitterChance3": [Vector2i(18, 8), &"SplitterChance2"], &"SplitterHits": [Vector2i(16, 6), &"SplitterChance"],
	&"SplitterHits2": [Vector2i(16, 8), &"SplitterHits"], &"SplitterSplit": [Vector2i(18, 10), &"SplitterChance3"],
	&"Regen": [Vector2i(5, -5), &"PaddleSize5"], &"Regen2": [Vector2i(7, -5), &"Regen"],
	&"Recovery": [Vector2i(-4, -6), &"PaddleSize2"], &"Recovery2": [Vector2i(-6, -6), &"Recovery"]
}
## The category colours (docs/palette.md), by Upgrade.Category: blue, magenta, blue.
const HUE := [Palette.PLAYER, Palette.BRICK, Palette.PLAYER]
const WEB := Rect2(24, 88, 1232, 608)  ## the web view: the whole width under the top bar (mockup 049, round 6)
const SPACE := 0.06  ## Sfx spaces plays of one cue 15 ms apart in real time; wait this long before counting them
const PLAY: int = preload("res://src/level/level.gd").Phase.PLAY
const SUMMARY: int = preload("res://src/level/level.gd").Phase.SUMMARY

var t: Node
var main: Main
var heard: Array[StringName] = []


func run(p_t: Node) -> void:
	t = p_t
	var on_played := func(cue: StringName, _p: AudioStreamPlayer) -> void: heard.append(cue)
	Sfx.played.connect(on_played)
	await _boot()
	await _menu_into_hub()
	for save: String in ["fresh", "mid", "maxed"]:
		await _details(save)
	await _paths()
	await _max_and_poor()
	await _levels()
	await _round_trip()
	await _esc_and_back()
	await _double_clicks()
	await _settings()
	await _restart()
	Engine.time_scale = 1.0
	Sfx.played.disconnect(on_played)
	main.free()


func _boot() -> void:
	if main:
		main.free()
	main = (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await t.tree().process_frame
	await t.tree().process_frame


## A fresh save, the menu, Play clicked: level 1's round, one click heard. Then Esc and the pause panel's Upgrades:
## the hub, the seed selected.
func _menu_into_hub() -> void:
	var menu := _screen()
	await _quiet()
	await _click(menu.get_node("%Play"))
	await _heard_settle()
	t.check(_screen().scene_file_path == Main.PLAY and _play().get_child(-1).get("level") == 1 and not _hub().visible,
			"clicking Play opens level 1's round on a fresh save")
	t.check(heard.count(Sfx.CLICK) == 1, "clicking Play clicks once (heard %s)" % [heard])
	_key(KEY_ESCAPE)
	await _frames(2)
	await _click(_play().get_child(-1).find_child("Upgrades", true, false))
	await _frames(2)
	t.check(_hub().is_visible_in_tree(), "Esc, then the pause panel's Upgrades, opens the hub")
	t.check(_hub().selected == _web().seed_node(), "the hub opens with the seed selected, the one thing a new player can buy")
	t.check(_hub().find_children("*", "Label", true, false).all(func(l: Label) -> bool: return not l.is_visible_in_tree() or l.text in ["UPGRADES", "0", "PLAY"]),
			"the hub shows no words but its title, the coins and PLAY: no hints, names or prices")
	for c: Control in _screen().find_children("*", "Control", true, false):
		t.check(c.tooltip_text == "", "%s has no tooltip (main.gd: a tooltip costs a key press)" % c.name)
	var bar := _hub().get_node("Bar") as Control
	t.check(_web().get_global_rect() == WEB, "the web view takes the whole width under the top bar, %s (is %s)" % [WEB, _web().get_global_rect()])
	Progress.coins = 250000  # what the balance bot ends level 3 with
	await _frames(1)
	var play := _hub().get_node("Bar/PlayLevel") as Control
	t.check(bar.get_global_rect().end.x <= 1256.5 and play.get_global_rect().end.x <= 1256.5 and play.get_global_rect().position.x > (_hub().get_node("Bar/Coins") as Control).get_global_rect().end.x,
			"with 250000 coins the top bar still ends at x 1256, PLAY last (PLAY ends at %d)" % play.get_global_rect().end.x)


## Every node pointed at on a save, through the CRT: its card and its face read against the docs.
func _details(save: String) -> void:
	_seed(save)
	await _fresh_hub()
	var web := _web()
	var card: HubCard = _hub().get_node("Card")
	var card_price: UiPrice = card.get_node("%Price")
	t.check(web.nodes().map(func(n: HubNode) -> StringName: return n.name) == DRAWN.keys(), "the web's nodes are DRAWN's, in its order")
	for n in web.nodes():
		var row: Array = TABLE[n.upgrade.id]
		var what := "%s on a %s save" % [n.name, save]
		var drawn: Array = DRAWN.get(StringName(n.name), [null])
		t.check(n.cell == drawn[0], "%s sits at upgrades.md's cell %s (is %s)" % [what, drawn[0], n.cell])
		if web.state(n) == HubNode.State.LOCKED:
			t.check(not n.visible, "%s is locked, so it is hidden" % what)
			continue
		_web().refresh(n)  # the web is taller than the view: bring n into it, as the arrow keys would
		_mouse(n.get_global_rect().get_center())
		await _frames(1)
		t.check(card.visible, "pointing at %s shows its card" % what)
		var u := n.upgrade
		var r := Progress.rank(u)
		t.check((card.get_node("%Name") as Label).text == row[0] and u.title == row[0], "%s: the name is upgrades.md's %s" % [what, row[0]])
		t.check(u.category == row[1] and u.max_rank == row[2], "%s: the category and the copies are the table's" % what)
		# The node, its lit lines and the card's top edge all take Palette.of(meaning()).
		var hue: Color = HUE[row[1]]
		t.check(Palette.of(u.meaning()) == hue and (web.state(n) != HubNode.State.OWNED or n.border() == Palette.lit(hue)),
				"%s: the node's border is in art.md's %s" % [what, hue.to_html(false)])
		t.check((card.get_node("%Text") as Label).text.begins_with(row[3]), "%s: the effect is the table's \"%s\" (reads \"%s\")" % [what, row[3], (card.get_node("%Text") as Label).text])
		var owned := StringName(n.name) in Progress.owned
		var open := web.state(n) == HubNode.State.AVAILABLE
		var later := 1 if u.keys else 0  # a key upgrade's coin ladder starts on its second copy
		var price: int = 0 if n.keyed else roundi(row[4] * pow(row[5], maxi(r - later, 0)))
		t.check(card_price.visible == not owned, "%s: the card shows a price until it is owned" % what)
		if not owned:
			t.check(card_price.amount == price and (not n.keyed or card_price.text == UiPrice.keys(u.keys)),
					"%s: the next copy costs %s" % [what, card_price.text])
		var can := open and Progress.keys() >= u.key_cost(r) and Progress.coins >= price
		t.check(card_price.dim == not can, "%s: the price is gold only when it can be bought now" % what)
		t.check(is_equal_approx(card.size.x, 304) and WEB.grow(-HubCard.INSET + 0.5).encloses(card.get_global_rect())
				and not card.get_global_rect().intersects(n.get_global_rect()),
				"%s: the card is 304 wide, inside the view and beside the node (%s)" % [what, card.get_global_rect()])


## Every path out from the seed to a leaf (a node nothing hangs off), bought node by node with clicks, each node
## by the first one it hangs off: after each buy the open nodes are exactly the unbought ones with a bought
## neighbour on the drawn web, and each copy costs what the table says for the copies owned before it.
func _paths() -> void:
	var hung := []
	for k: StringName in DRAWN:
		hung.append_array(DRAWN[k].slice(1))
	for leaf: StringName in DRAWN:
		if leaf in hung:
			continue
		var path: Array[StringName] = [leaf]
		while DRAWN[path[0]].size() > 1:
			path.push_front(DRAWN[path[0]][1])
		_seed("fresh")
		Progress.coins = 999999
		Progress.unlocked = Progress.level_count + 1  # every level cleared: 8 keys, enough for every key node
		await _fresh_hub()
		for step: StringName in path:
			var n: HubNode = _web().get_node(String(step))
			_web().refresh(n)
			var before := Progress.coins
			var r := Progress.rank(n.upgrade)
			var row: Array = TABLE[n.upgrade.id]
			var keyed := n.upgrade.keys > 0  # a key upgrade's first copy costs its keys, the rest climb from row[4]
			var price: int = 0 if keyed and r == 0 else roundi(row[4] * pow(row[5], r - 1 if keyed else r))
			await _click(n)
			t.check(Progress.rank(n.upgrade) == r + 1 and StringName(step) in Progress.owned and before - Progress.coins == price,
					"on the path to %s, a click on %s buys copy %d for %d" % [leaf, step, r + 1, price])
			var want: Array[String] = []
			for m in _web().nodes():
				var id := StringName(m.name)
				if id not in Progress.owned and _docs_neighbours(id).any(func(o: StringName) -> bool: return o in Progress.owned):
					want.append(m.name)
			var have: Array[String] = []
			for m in _web().nodes():
				if _web().state(m) == HubNode.State.AVAILABLE:
					have.append(m.name)
			want.sort()
			have.sort()
			t.check(have == want, "after buying %s on the path to %s, open are %s (open: %s)" % [step, leaf, want, have])


## The seed bought with clicks, a click with too few coins, undo by right click and by Backspace, and the cues of each.
func _max_and_poor() -> void:
	_seed("fresh")
	await _fresh_hub()
	var seed := _web().seed_node()
	var card: HubCard = _hub().get_node("Card")
	Progress.coins = 1
	await _quiet()
	await _click(seed)
	await _heard_settle()
	t.check(Progress.coins == 1 and Progress.rank(seed.upgrade) == 0, "a click with 1 coin on a 5-coin node buys nothing")
	t.check(heard == [Sfx.CANT_AFFORD], "it plays can't afford once and nothing else (heard %s)" % [heard])
	t.check(card.visible and (card.get_node("%Price") as UiPrice).dim, "the card under the pointer shows the price in grey")
	Progress.coins = 200
	await _quiet()
	await _click(seed)
	await _heard_settle()
	t.check(heard == [Sfx.BUY] and Progress.coins == 195, "buying the seed costs 5 and plays the buy cue once and nothing else (heard %s)" % [heard])
	t.check(_web().state(seed) == HubNode.State.OWNED and not (card.get_node("%Price") as Control).visible, "once bought it is owned, and its card shows no price")
	t.check(_web().get_node("PaddleSpeed2").cost() == 150, "Paddle Speed's other copy now costs 150, its second rank")
	# A right click on it undoes it, through the CRT as the player sees it; a right drag that ends there too only pans.
	var pan := _web().pan
	await _quiet()
	await _right_click_at(seed.get_global_rect().get_center(), Vector2(40, 0))
	await _heard_settle()
	t.check(_web().owns(seed) and heard.is_empty() and _web().pan != pan, "a right drag from the seed pans and undoes nothing (heard %s)" % [heard])
	await _quiet()
	await _right_click_at(seed.get_global_rect().get_center())
	await _heard_settle()
	t.check(not _web().owns(seed) and Progress.coins == 200 and heard == [Sfx.PLACE_ITEM] and _hub().selected == seed,
			"a right click on the seed undoes it: the 5 come back, place item plays once and nothing else (heard %s)" % [heard])
	t.check(_web().get_node("PaddleSpeed2").cost() == 5, "and the other copy's price falls back to 5")
	await _click(seed)
	await _quiet()
	_key(KEY_BACKSPACE)
	await _heard_settle()
	t.check(not _web().owns(seed) and Progress.coins == 200 and heard == [Sfx.PLACE_ITEM], "bought again, Backspace undoes it too (heard %s)" % [heard])
	await _quiet()
	await _click(seed)  # the seed again, so its neighbours show
	await _quiet()
	await _click(_web().get_node("Combo"))
	await _heard_settle()
	t.check(heard == [Sfx.BUY], "a click on a node on offer plays the buy cue once and no click (heard %s)" % [heard])


## The level dialog on a fresh save: PLAY opens it, level 1 alone can be picked, and Esc closes it.
func _levels() -> void:
	_seed("fresh")
	await _fresh_hub()
	var levels: LevelDialog = _hub().get_node("Levels")
	await _quiet()
	await _click(_hub().get_node("Bar/PlayLevel"))
	await _heard_settle()
	t.check(levels.visible and levels.level == 1 and heard == [Sfx.CLICK], "PLAY opens the dialog with level 1 picked, and clicks once (heard %s)" % [heard])
	t.check(levels.find_children("*", "Label", true, false).is_empty(), "the dialog has no title, names, key line or hints")
	for n in [2, 3]:
		await _quiet()
		await _click(levels.find_child("Level%d" % n, true, false))
		await _heard_settle()
		t.check(levels.visible and levels.level == 1 and heard.is_empty(), "level %d, locked, can't be picked and plays nothing (heard %s)" % [n, heard])
	_key(KEY_ESCAPE)
	await _frames(1)
	t.check(not levels.visible and _hub().is_visible_in_tree(), "Esc closes the dialog and stays on the hub")


## Level 1 played for real from the hub, every brick broken by the rules, the Summary, Upgrades: the hub then shows
## the round's coins, level 2 picked, level 1 cleared, and the seed affordable.
func _round_trip() -> void:
	_seed("fresh")
	await _fresh_hub()
	var hub := _hub()
	await _click(hub.get_node("Bar/PlayLevel"))
	await _click(hub.get_node("Levels").find_child("Go", true, false))
	var level := _play().get_child(-1) as Control
	t.check(level != hub and level.get("level") == 1 and level.get("phase") == PLAY, "Play Level starts level 1's round")
	var round: Round = level.round
	for cell: Vector2i in round.board.bricks.keys():
		while round.board.brick(cell):
			round.hit_brick(cell, Round.Cause.BALL, Vector2.RIGHT)
	await _summary_ready(level)
	t.check(round.reason == Round.End.CLEARED and Progress.unlocked == 2, "breaking every brick clears level 1 and unlocks level 2")
	var texts := _labels(level.get_node("Summary"))
	t.check(texts.has("LEVEL CLEARED"), "the Summary says LEVEL CLEARED")
	var earned := round.coins
	await _quiet()
	await _click(level.get_node("Summary").find_child("Upgrades", true, false))
	await _heard_settle()
	t.check(heard == [Sfx.CLICK], "Upgrades clicks once (heard %s)" % [heard])
	t.check(hub.is_visible_in_tree() and not is_instance_valid(level), "Upgrades goes back to the hub")
	var levels: LevelDialog = hub.get_node("Levels")
	t.check((hub.get_node("Bar/Coins") as UiPrice).amount == earned and Progress.coins == earned and earned >= 5, "the hub shows the %d coins the round paid" % earned)
	t.check(levels.level == 2 and Progress.is_unlocked(2) and Progress.is_cleared(1), "the new level 2 is picked and playable, and level 1 cleared")
	t.check(_web().buyable(_web().seed_node()), "the seed can be bought now")
	await _click(hub.get_node("Bar/PlayLevel"))
	await _click(levels.find_child("Level1", true, false))
	t.check(levels.level == 1, "a click on level 1 picks it")
	_key(KEY_ESCAPE)
	await _frames(1)


## Esc twice in one frame from every screen and state, and each back button.
func _esc_and_back() -> void:
	_seed("fresh")
	# Settings: one step to the menu, and the menu ignores the second.
	Main.show_settings()
	await _frames(2)
	_key(KEY_ESCAPE)
	_key(KEY_ESCAPE)
	await _frames(2)
	t.check(_screen().scene_file_path == Main.MENU, "Esc twice in Settings ends on the main menu")
	# The hub.
	Main.show_hub()
	await _frames(2)
	_key(KEY_ESCAPE)
	_key(KEY_ESCAPE)
	await _frames(2)
	t.check(_screen().scene_file_path == Main.MENU, "Esc twice in the hub ends on the main menu")
	# Play: Esc pauses and Esc resumes, so two leave it playing.
	var level := Main.show_level(1)
	await _frames(2)
	level.start(1)
	_key(KEY_ESCAPE)
	_key(KEY_ESCAPE)
	await _frames(2)
	t.check(is_instance_valid(level) and level.is_visible_in_tree() and level.get("phase") == PLAY and not level.paused, "Esc twice during Play pauses and resumes it, and goes nowhere")
	# The Summary, before and after its panel shows.
	level.round._end(Round.End.LINE)
	await _frames(3)
	t.check(level.get("phase") == SUMMARY, "the round ends on the line")
	_key(KEY_ESCAPE)
	await _frames(1)
	t.check(_hub().is_visible_in_tree(), "Esc in the Summary, before its panel shows, goes to the hub")
	level = Main.show_level(1)
	await _frames(2)
	level.start(1)
	level.round._end(Round.End.LINE)
	await _summary_ready(level)
	_key(KEY_ESCAPE)
	_key(KEY_ESCAPE)
	await _frames(2)
	t.check(_screen().scene_file_path == Main.MENU, "two Esc in the Summary go hub, then menu")
	# Back buttons, each double-clicked where it is. They share a spot on every screen, so the second press would
	# land on the next screen's back button if main.gd did not drop it; two separate clicks go back twice.
	for where: String in ["settings", "hub", "summary"]:
		var back: Control
		var to := Main.MENU
		match where:
			"settings":
				Main.show_settings()
				await _frames(2)
				back = _screen().get_node("Bar/Back")
			"hub":
				Main.show_hub()
				await _frames(2)
				back = _hub().get_node("Bar/Back")
			"summary":
				level = Main.show_level(1)
				await _frames(2)
				level.start(1)
				level.round._end(Round.End.LINE)
				await _summary_ready(level)
				back = level.get_node("Summary/Back")
				to = Main.PLAY
		t.check(back.get_global_rect().position.is_equal_approx(UiTopBar.BACK), "the back button in %s is where every screen has it (%s)" % [where, back.get_global_rect().position])
		var at := back.get_global_rect().get_center()
		await _quiet()
		await _double_click_at(at)
		await _heard_settle()
		t.check(_screen().scene_file_path == to and (to == Main.MENU or _hub().is_visible_in_tree()), "the back button in %s, double-clicked, goes one step back" % where)
		t.check(heard.count(Sfx.CLICK) == 1, "the back button in %s clicks once (heard %s)" % [where, heard])
		Main.show_menu()
		await _frames(1)


## A double click on a button that changes the screen must not press what the next screen has under the cursor.
func _double_clicks() -> void:
	_seed("fresh")
	# PLAY in the top bar, double-clicked: the dialog opens, and the second press, on the dim, leaves it open.
	await _fresh_hub()
	var levels: LevelDialog = _hub().get_node("Levels")
	await _double_click_at((_hub().get_node("Bar/PlayLevel") as Control).get_global_rect().get_center())
	t.check(levels.visible, "a double click on PLAY opens the level dialog and leaves it open")
	# The dialog's PLAY, double-clicked: the arena is under it, where a click launches the ball.
	var at := (levels.find_child("Go", true, false) as Control).get_global_rect().get_center()
	await _double_click_at(at)
	var level := _play().get_child(-1) as Control
	t.check(level != _hub() and level.get("phase") == PLAY and level.round.held,
			"a double click on the dialog's PLAY opens the level; the second click must not launch the ball")
	await _click_at(at)
	t.check(not level.round.held, "a click after that launches it")
	level.round._end(Round.End.LINE)
	await _summary_ready(level)
	# Upgrades on the Summary, double-clicked: the web is under it.
	var seed := _web().seed_node()
	await _double_click_at((level.get_node("Summary").find_child("Upgrades", true, false) as Control).get_global_rect().get_center())
	t.check(_hub().is_visible_in_tree() and _hub().selected == seed, "a double click on Upgrades opens the hub and selects nothing new")
	Main.show_menu()
	await _frames(2)
	# Play on the menu, double-clicked: the level, and the second click launches nothing there.
	at = (_screen().get_node("%Play") as Control).get_global_rect().get_center()
	await _double_click_at(at)
	level = _play().get_child(-1) as Control if _screen() is Play else null
	t.check(level != null and level != _hub() and level.get("phase") == PLAY and level.round.held,
			"a double click on Play opens the level, its ball still on the paddle")
	Main.show_hub()
	await _frames(2)
	t.check(_hub().selected == _web().seed_node(), "the hub still has the seed selected (selected %s)" % _hub().selected.name)
	HubWeb.own_first(DRAWN.size())  # every node owned, so whichever is under the pointer is shown
	Progress.rank_changed.emit(_web().seed_node().upgrade)
	var combo := _web().get_node("Combo") as HubNode
	_web().move(at - combo.get_global_rect().get_center())  # a node under the pointer, wherever the layout puts them
	await _double_click_at(at)
	t.check(_hub().selected == combo, "a double click that starts in the hub is not dropped: the node under it is selected")
	Progress.ranks.clear()
	Progress.owned.clear()
	Progress.rank_changed.emit(_web().seed_node().upgrade)


## Settings by keyboard and by mouse: focus can't leave the screen, each control applies at once and clicks once.
func _settings() -> void:
	Main.show_menu()
	await _frames(2)
	_key(KEY_DOWN)
	_key(KEY_ENTER)
	await _frames(2)
	var settings := _screen()
	t.check(settings.scene_file_path == Main.SETTINGS, "Down, Enter opens Settings")
	var cursor: Control = settings.get_node("Cursor")
	# Walk the focus with the arrows: it never lands where the cursor is off screen or hidden.
	for key: Key in [KEY_UP, KEY_UP, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN, KEY_DOWN]:
		_key(key)
		await _frames(1)
		var owner := settings.get_viewport().gui_get_focus_owner()
		t.check(owner != null and settings.is_ancestor_of(owner), "after %s focus is still on a Settings control" % OS.get_keycode_string(key))
		t.check(cursor.visible and cursor.get_global_rect().position.x >= 0.0,
				"after %s the focus cursor shows on screen beside %s (at x %d)" %[OS.get_keycode_string(key), owner.name if owner else "nothing", cursor.get_global_rect().position.x])
	var crt: CheckBox = settings.get_node("%Crt")
	var calm: CheckBox = settings.get_node("%Calm")
	var music: HSlider = settings.get_node("%Music")
	var shader := main.crt.material as ShaderMaterial
	await _quiet()
	await _click(crt)
	await _heard_settle()
	t.check(not Settings.crt and shader.get_shader_parameter("enabled") == false, "a click on the CRT toggle turns the picture flat at once")
	t.check(heard == [Sfx.CLICK], "the toggle clicks once (heard %s)" % [heard])
	await _click(calm)
	t.check(Settings.reduce_flashing and is_equal_approx(main.env.glow_intensity, Main.GLOW), "a click on Reduce flashing turns it on; the glow at rest is unchanged")
	var track := music.get_global_rect()
	await _click_at(Vector2(track.position.x + 2, track.get_center().y))
	t.check(Settings.music_volume <= 0.05 and AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(Settings.BUS_MUSIC)) <= 0.05,
			"a click at the left end of the music track turns the music down on its bus (%.2f)" % Settings.music_volume)
	t.check((music.get_parent().get_node("Value") as Label).text == "%d%%" % roundi(Settings.music_volume * 100), "the percentage follows")
	await _click_at(Vector2(track.end.x - 2, track.get_center().y))
	t.check(Settings.music_volume >= 0.95, "a click at the right end turns it full up")
	await _click_at(track.get_center())
	var sound: HSlider = settings.get_node("%Sound")
	sound.grab_focus()
	_key(KEY_LEFT)
	t.check(is_equal_approx(Settings.sound_volume, 0.45) and is_equal_approx(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(Settings.BUS_SOUND)), 0.45), "Left on Sound lowers the sound bus a step at once")


## A restart: a new Main on the same files keeps every setting, on the picture, the buses and the controls.
func _restart() -> void:
	var music := Settings.music_volume
	main.free()
	main = null
	Settings.use(Settings.path)
	await _boot()
	var shader := main.crt.material as ShaderMaterial
	t.check(not Settings.crt and shader.get_shader_parameter("enabled") == false, "after a restart the CRT is still off on the picture")
	t.check(is_equal_approx(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(Settings.BUS_MUSIC)), music)
			and is_equal_approx(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(Settings.BUS_SOUND)), 0.45), "and the buses keep their volumes")
	Main.show_settings()
	await _frames(2)
	var s := _screen()
	t.check(not (s.get_node("%Crt") as CheckBox).button_pressed and (s.get_node("%Calm") as CheckBox).button_pressed
			and is_equal_approx((s.get_node("%Music") as HSlider).value, music), "and Settings shows them")
	Settings.crt = true


# --- Helpers ---------------------------------------------------------------------------------------------------

func _seed(save: String) -> void:
	Progress.use(Progress.path)
	Progress.reset()
	if save == "fresh":
		Progress.save()
		return
	var top := save == "maxed"
	Progress.coins = 99999 if top else 250
	Progress.unlocked = Levels.count() + 1 if top else 2  # every level cleared, so the 8 keys pay for the key upgrades
	HubWeb.own_first(DRAWN.size() if top else ceili(DRAWN.size() / 2.0))
	Progress.save()


## A new hub on the save as it is: back to the menu, then Play.
func _fresh_hub() -> void:
	Main.show_menu()
	await _frames(1)
	Main.show_hub()
	await _frames(2)


## Waits, at ten times the speed, for the round to end, the Summary's buttons to show and its tally to stop
## ticking: a check that counts cues after this must not hear a tally tick among them.
func _summary_ready(level: Control) -> void:
	Engine.time_scale = 10.0
	var started := Time.get_ticks_msec()
	while level.get("phase") != SUMMARY and Time.get_ticks_msec() - started < 5000:
		await t.tree().physics_frame
	while Time.get_ticks_msec() - started < 8000:
		var b := level.get_node("Summary").find_child("Upgrades", true, false) as Control
		if b and b.is_visible_in_tree() and not (level.get_node("Summary")._tween as Tween).is_running():
			break
		await t.tree().process_frame
	Engine.time_scale = 1.0
	await _frames(1)


func _screen() -> Node:
	return main.screen.get_child(main.screen.get_child_count() - 1)


func _play() -> Play:
	return _screen() as Play


func _hub() -> Control:
	return _screen().get_node("Hub")


func _web() -> HubWeb:
	return _hub().get_node("Web")



func _labels(under: Node) -> Array:
	return under.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)


func _docs_neighbours(id: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for k: StringName in DRAWN:
		if k == id:
			out.append_array(DRAWN[k].slice(1))
		elif id in DRAWN[k].slice(1):
			out.append(k)
	return out


func _frames(n: int) -> void:
	for i in n:
		await t.tree().process_frame


## Lets cues already queued go out, then forgets them.
func _quiet() -> void:
	await t.tree().create_timer(SPACE).timeout
	heard.clear()


func _heard_settle() -> void:
	await t.tree().create_timer(SPACE).timeout


## The window point the CRT shows the game's point `target` under: the inverse of Main's warp.
func _at(target: Vector2) -> Vector2:
	var p := target
	for i in 8:
		p += target - main._warp(p)
	return p


func _click(control: Control) -> void:
	await _click_at(control.get_global_rect().get_center())


## A left click at the game's point `at`, as the player sees it: a move there, a press and a release a frame apart.
## `second` makes it the second click of a double click.
func _click_at(at: Vector2, second := false) -> void:
	_mouse(at)
	for pressed: bool in [true, false]:
		_mouse(at, MOUSE_BUTTON_LEFT, pressed, second and pressed)
		await t.tree().process_frame


## Two clicks at `at` as the OS reports a double click: it marks the second press `double_click`.
func _double_click_at(at: Vector2) -> void:
	await _click_at(at)
	await _click_at(at, true)


func _mouse(at: Vector2, button := MOUSE_BUTTON_NONE, pressed := false, double := false) -> void:
	var event: InputEventMouse
	if button == MOUSE_BUTTON_NONE:
		event = InputEventMouseMotion.new()
	else:
		var click := InputEventMouseButton.new()
		click.button_index = button
		click.pressed = pressed
		click.double_click = double
		event = click
	event.position = _at(at)
	event.global_position = event.position
	t.get_viewport().push_input(event, true)


func _key(key: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = down
		t.get_viewport().push_input(event, true)


## A right click at the game's point `at`: a move there and a press, then with `drag` a move by that much with the
## right button held, and the release where the pointer ends.
func _right_click_at(at: Vector2, drag := Vector2.ZERO) -> void:
	_mouse(at)
	_mouse(at, MOUSE_BUTTON_RIGHT, true)
	await t.tree().process_frame
	if drag:
		var move := InputEventMouseMotion.new()
		move.button_mask = MOUSE_BUTTON_MASK_RIGHT
		move.position = _at(at + drag)
		move.global_position = move.position
		move.relative = move.position - _at(at)
		t.get_viewport().push_input(move, true)
		await t.tree().process_frame
	_mouse(at + drag, MOUSE_BUTTON_RIGHT, false)
	await t.tree().process_frame
