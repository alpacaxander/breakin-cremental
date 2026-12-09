extends Node
## Autoload `Hints`: the onboarding hints (docs/architecture.md, "Hints"). A hint is a line of text or a swelling
## control that shows at the moment it is about and goes when the player does the thing. It never pauses the round
## and never takes a click. What to say and when is the table `rows` below; screens only report MOMENTS and show what
## the hint at their PLACE says.
##
## A ROW is a Dictionary:
##   id     StringName, unique. Progress.hints counts its showings under it.
##   on     the moment it shows on
##   at     the place it shows in (see PLACES). One row at a time per place.
##   when   optional func(ctx: Dictionary) -> bool, read at the moment. ctx is what the moment passed.
##   text   optional. "{key}" takes ctx's value; a placeholder ctx lacks is left for the place to fill (the HUD
##          fills "{line}" with its own first line, so "{line}" promotes it to primary text).
##   pulse  optional Array of node name patterns (Node.find_children: "Slot*"). Every visible Control in the tree
##          that matches swells (UiTheme.swell) while the row shows.
##   until  optional moment that retires the row for good, if it comes while the row shows
##   times  how many times it may show, 1 if left out. Each showing counts, so it shows on its first `times`
##          moments that meet `when`, fewer if `until` comes.
##
## MOMENTS. A screen calls moment(m, ctx); connect_round and Progress.rank_changed send the rest by themselves.
##   SETUP     level.gd, each new Setup. ctx: level, target (the level's), stats (the round's Balance), tray
##             (items left to place), left (kind id -> items of it left to place). The stats and not the round: a
##             place keeps its ctx while its hint shows, and that outlasts the level screen when the player leaves.
##   WAITING   level.gd, Play has begun and the first ball waits on the paddle. ctx as SETUP
##   LAUNCHED  level.gd, a ball or charge left the paddle (click or Space)
##   CLICKED   level.gd, it left by a click (after LAUNCHED)
##   PLACED    level.gd, an item went from the tray onto the board; placed(kind) follows it, naming its kind
##   SUMMARY   level.gd, the round ended, just before the Summary opens (open() can read text). ctx: level, target, tray, cleared,
##             first_clear (it raised Progress.unlocked, so it paid its keys), reason (Round.End), which a row reads in place of the round: Retry starts a new round
##             while the Summary's hint still shows, and its text must not change under it
##   HUB       the hub, each time it comes on screen. ctx: fits (the web view shows every shown node whole), seed (the
##             seed can be bought now), keys (a key node can be bought now)
##   PANNED    the hub's web, each drag, swipe, wheel notch or pinch that pans or zooms it
##   BOUGHT    Progress.rank_changed: a node bought, or undone (read Progress.owned). ctx: upgrade
##   DROPPED   connect_round: a Power Brick made a drop. ctx: drop (the Drop)
##   CAUGHT    connect_round: the paddle caught one. ctx: drop
##   GRABBED   connect_round: the paddle caught a ball (Catch), while the arena shows no hint. ctx: ball
## On a moment, first every showing row whose `until` it is retires. Then each place that has a row `on` it is
## decided again: what showed there goes, and the first row in the table that is `on` it, meets `when` and has
## times to spare shows. A row that is due while another wins its place waits for its moment's next time.
## A round's start and its end (connect_round) clear the arena.
##
## PLACES, and who presents them:
##   &"hud"      the level HUD's hint line (hud.gd): the hint in primary over the screen's own text
##   &"summary"  a line on the Summary (summary.gd)
##   &"hub"      the hub bar's hint (src/hub)
##   &"arena"    a label in the arena (src/level/fx): it may travel with context(&"arena").drop
##   any other   no text, only a pulse (a row with `pulse` and no presenter)
## A presenter reads text(place) when it draws and again on `changed`. That is all hosting a hint takes:
##     Hints.changed.connect(_on_hints)  # a method, not a lambda: the connection goes when the screen is freed
##     func _on_hints(place: StringName) -> void:
##         if place == &"summary": _line.text = Hints.text(&"summary")
## Pulses need no presenter. A screen without hints needs nothing. The arena is the one place drawn every frame
## rather than on `changed`: Fx.hint() reads text(&"arena") and showing(&"arena") each frame, fills "{ability}" with
## the round's selected ability, and places the label by context(&"arena").drop or by the charge on the paddle.
## Each showing saves (Progress.save), so a moment that shows nothing writes nothing.
##
## SEEN COUNTS are Progress.hints (id -> times shown), saved with everything else, so Progress.reset() or a new
## save brings every hint back. Nothing in src/sim or src/kinds reads this.

## What shows at `place` changed: read text(place) again.
signal changed(place: StringName)

const SETUP := &"setup"
const WAITING := &"waiting"
const LAUNCHED := &"launched"
const CLICKED := &"clicked"
const PLACED := &"placed"
const SUMMARY := &"summary"
const HUB := &"hub"
const PANNED := &"panned"
const BOUGHT := &"bought"
const DROPPED := &"dropped"
const CAUGHT := &"caught"
const GRABBED := &"grabbed"

var rows: Array[Dictionary] = [
	# Core
	{"id": &"target", "on": SETUP, "at": &"hud", "text": "Score {target} to clear the level",
			"when": func(c: Dictionary) -> bool: return c.level == 1 and not Progress.is_cleared(1)},  # O1
	{"id": &"drag", "on": SETUP, "at": &"hud", "text": "{line}", "until": PLACED, "times": 3,
			"when": func(c: Dictionary) -> bool: return c.tray > 0},  # O5
	{"id": &"launch", "on": WAITING, "at": &"hud", "text": "{line}", "until": CLICKED, "times": 3},  # O5

	# Level
	# O4, and each item unlocked later: one row per placeable, &"new_<kind>", added by _ready(). The first Setup with
	# one of the kind to place swells its slot (setup_ui names it Slot_<kind>) until one of it is placed; a second
	# Setup if not. Each has a place of its own, so items unlocked together swell together. Pulse only: the HUD's
	# drag line says what to do with a slot.
	# The Cannon is the one placeable whose turn decides what it does: the first Setup that has one to place says how
	# to aim it, over the HUD's own line, and swells its slot.
	{"id": &"cannon", "on": SETUP, "at": &"hud", "text": "Aim the Cannon: turn it with the wheel or Q / E", "pulse": ["Slot_cannon"],
			"when": func(c: Dictionary) -> bool: return c.stats.count(&"cannon") >= 1},
	# O10, and O2 in the same line, so the first short Summary that lost the ball says both; keep_coins then has
	# nothing left to say. After keep_coins, the first BALL LOST still shows this whole line.
	{"id": &"lost", "on": SUMMARY, "at": &"summary", "text": "Everything you hit still pays. Spend the coins in Upgrades.",
			"when": func(c: Dictionary) -> bool: return not c.cleared and c.reason == Round.End.BALL_LOST},
	{"id": &"keep_coins", "on": SUMMARY, "at": &"summary", "text": "You keep the coins. Spend them in Upgrades.",
			"when": func(c: Dictionary) -> bool: return not c.cleared and seen(&"lost") == 0},  # O2
	{"id": &"key", "on": SUMMARY, "at": &"summary", "text": "Spend keys on a node marked KEY in Upgrades",
			"when": func(c: Dictionary) -> bool: return c.first_clear},  # O9
	# O8. After Core's launch line in the table, so a round that is due both shows the launch line, and this waits.
	{"id": &"combo", "on": WAITING, "at": &"hud", "text": "Keep hitting bricks to hold the combo. It multiplies every point.",
			"when": func(c: Dictionary) -> bool: return c.stats.combo_rank >= 1.0},
	# After the combo line, so a round due both says the combo first. The HUD's line shows only while a ball waits
	# on the paddle, so the pierce is told before the round, not at the first pierce, which no one would see.
	{"id": &"pierce", "on": WAITING, "at": &"hud", "text": "The ball goes through bricks with Pierce. It refills at the paddle.",
			"when": func(c: Dictionary) -> bool: return c.stats.pierce >= 1.0},
	# After the pierce line, and told before the round as it is. The release is told in the arena (below).
	{"id": &"hold", "on": WAITING, "at": &"hud", "text": "Hold right click or Shift to catch balls. Click to fire them.",
			"when": func(c: Dictionary) -> bool: return c.stats.catch >= 1.0},

	# Hub. Pulses are web node names (web.tscn) and the panels' buttons. hub.gd stills a pulse on a web node that
	# can't be bought now, and keeps Buy's only while Buy is the seed's.
	{"id": &"pan", "on": HUB, "at": &"hub", "text": "DRAG TO PAN · WHEEL TO ZOOM", "until": PANNED, "times": 999,
			"when": func(c: Dictionary) -> bool: return not c.fits},  # O12: each visit the web overflows the view, until then
	{"id": &"seed", "on": HUB, "at": &"hub_seed", "pulse": ["PaddleSpeed", "Buy"], "until": BOUGHT,
			"when": func(c: Dictionary) -> bool: return c.seed},  # O3: the first visit that can buy it
	{"id": &"opens", "on": BOUGHT, "at": &"hub", "text": "BUYING A NODE OPENS THE ONES NEXT TO IT",
			"when": func(_c: Dictionary) -> bool: return Progress.owned.size() == 1},  # O3
	{"id": &"play", "on": BOUGHT, "at": &"hub_play", "pulse": ["PlayLevel"], "until": SETUP,
			"when": func(_c: Dictionary) -> bool: return Progress.owned.size() == 1},  # O3: until the next purchase or Setup
	# O9: until bought, or the next visit. Once per first clear (each pays keys, and its Summary offers only
	# Upgrades): the first visit after it that can buy a key node.
	{"id": &"keys", "on": HUB, "at": &"hub_keys", "pulse": ["Valve", "BlackHole", "Zap", "Blast"], "times": 999,
			"when": func(c: Dictionary) -> bool: return c.keys and seen(&"keys") < Progress.unlocked - 1},

	# Arena
	# Fx draws both (_draw_hint). A drop missed, or a charge whose label a new drop took down, is not the thing
	# done: each shows again on its next moment, up to three times (as O5), until the player catches or fires one.
	{"id": &"catch", "on": DROPPED, "at": &"arena", "text": "CATCH IT", "until": CAUGHT, "times": 3},  # O6
	{"id": &"fire", "on": CAUGHT, "at": &"arena", "text": "CLICK TO FIRE {ability}", "until": LAUNCHED, "times": 3},  # O7: Fx fills {ability}
	# Caught balls (Catch) wait on the paddle until a click: up to three catches, until the player fires them.
	{"id": &"release", "on": GRABBED, "at": &"arena", "text": "CLICK TO FIRE", "until": LAUNCHED, "times": 3},
]

## Place -> the row showing there.
var _showing: Dictionary[StringName, Dictionary] = {}
## Place -> the ctx of the moment that showed it.
var _ctx: Dictionary[StringName, Dictionary] = {}
## Place -> the controls its row swelled.
var _swelled: Dictionary[StringName, Array] = {}


func _ready() -> void:
	for k in Kinds.placeables():
		var id := k.id
		rows.append({"id": StringName("new_%s" % id), "on": SETUP, "at": StringName("new_%s" % id), "pulse": ["Slot_%s" % id],
				"until": placed(id), "times": 2, "when": func(c: Dictionary) -> bool: return c.left.get(id, 0) > 0})
	Progress.rank_changed.connect(func(u: Upgrade) -> void: moment(BOUGHT, {upgrade = u}))


## Reports a moment (see MOMENTS). ctx is what the rows' `when` and `text` read.
func moment(m: StringName, ctx := {}) -> void:
	for place: StringName in _showing.keys():
		if _showing[place].get("until") == m:
			Progress.hints[_showing[place].id] = _times(_showing[place])
			Progress.save()
			_end(place)
	for row in rows:
		if row.on == m:
			_end(row.at)
	for row in rows:
		if row.on != m or _showing.has(row.at) or seen(row.id) >= _times(row) or (row.has("when") and not row.when.call(ctx)):
			continue
		var place: StringName = row.at
		_showing[place] = row
		_ctx[place] = ctx
		Progress.hints[row.id] = seen(row.id) + 1
		Progress.save()
		for pattern: String in row.get("pulse", []):
			for c: Control in get_tree().root.find_children(pattern, "Control", true, false):
				if c.is_visible_in_tree() and not (c is BaseButton and c.disabled):  # never pulse what can't be pressed
					UiTheme.swell(c)
					_swelled.get_or_add(place, []).append(c)
		changed.emit(place)


## The moment one item of the kind `kind_id` went onto the board (after PLACED).
static func placed(kind_id: StringName) -> StringName:
	return StringName("placed_%s" % kind_id)


## The text of the hint showing at `place`, with ctx filled in, or "" for none.
func text(place: StringName) -> String:
	return String(_showing[place].get("text", "")).format(_ctx[place]) if _showing.has(place) else ""


## The id of the row showing at `place`, or &"" for none.
func showing(place: StringName) -> StringName:
	return _showing[place].id if _showing.has(place) else &""


## The ctx of the moment that showed the hint at `place`: the arena's drop, say. Empty for none.
func context(place: StringName) -> Dictionary:
	return _ctx.get(place, {})


## How many times the row `id` has shown (Progress.hints).
func seen(id: StringName) -> int:
	return Progress.hints.get(id, 0)


## Sends a round's drops and catches as moments and clears the arena when it ends, as Sfx.connect_round does for
## its cues. Call it once per round that is played.
func connect_round(round: Round) -> void:
	_end(&"arena")  # a round left from the pause panel never ended: its label must not wait for this one's launch
	# Lambdas that capture no round: the round holds them, so one would hold the round in turn.
	round.dropped.connect(func(d: Drop) -> void: moment(DROPPED, {drop = d}))
	round.caught.connect(func(d: Drop) -> void: moment(CAUGHT, {drop = d}))
	# Only while the arena shows nothing: a moment takes down what shows there (a drop's CATCH IT) and counts a showing.
	round.ball_caught.connect(func(b: Ball) -> void: if showing(&"arena") == &"": moment(GRABBED, {ball = b}))
	round.ended.connect(func(_r: Round.End) -> void: _end(&"arena"))


## Takes down whatever shows at `place`, without retiring it.
func _end(place: StringName) -> void:
	for c: Variant in _swelled.get(place, []):  # untyped: one may have been freed
		if is_instance_valid(c):
			UiTheme.unswell(c)
	_swelled.erase(place)
	_ctx.erase(place)
	if _showing.erase(place):
		changed.emit(place)


static func _times(row: Dictionary) -> int:
	return row.get("times", 1)
