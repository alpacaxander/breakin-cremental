class_name LevelHud
extends Control
## The level screen's HUD: the top bar over the arena, 84 px tall like the upgrade screen's
## (plan/mockups/r/047-4-play-screen-pause.html). The combo's ×N is centred on the screen with its count beside it
## and its window bar under both, and the coins are on the right (the balance, plus the round's coins as they come).
## The pause button on the left is the level screen's own (level.gd). There are no labels and no footer. It only
## reads the round. A number swells for a moment when it goes up (UiTheme.pulse): the coins. The combo's two numbers
## punch on their own (docs/art.md, "HUD numbers"): the ×N is the big one and slams on a step, the count beside it
## kicks on every hit and trembles once the combo is hot.
## With the Combo upgrade the coin counter leaves out the running combo's coins and shows them arriving when it ends
## (the cash-out, docs/art.md, "HUD numbers"): its ×N and count grow, smash together into one number, its coins, and
## that number flies to the counter, which takes it. The smash's ring and squares and the landing's squares are the
## HUD's own (_effects, over everything in it, not shaken); the smash's bloom and shake are Fx's, through `smashed`.
## The gold in hand is left of the keys once a Vault can turn up or there is gold, and counts each core's as it breaks.
## The keys in hand are always left of the coins. The boss's kill drops what it pays (plan/063, mockup 059 round 1's
## A): its keys pop out of it, hang and fly one by one to the key counter, which counts each as it lands, and its
## lump sum is slammed in gold where it stood and flies to the coins once the cash-out has landed. Nothing travels
## when coins or keys are spent.
##
## The pixel fonts are taller than their digits (Jersey 10 at 75 is an 82 px line around 40 px digits), so every
## piece is placed by hand against the sizes theme.gd gives, not stacked in a container.

const BAR := UiTopBar.RECT.size.y  ## The top bar's height
const RIGHT := UiTopBar.RECT.end.x  ## The top bar's right edge
const COLUMN := 280.0  ## The width of the coin column
const CENTRE := 640.0
const TIMES_Y := 1.0  ## The ×N's label's top: its digits sit at y 16 to 46
const COUNT_Y := 30.0  ## The count's label's top, so its digits end on the ×N's line
const BAR_Y := 63.0  ## The window bar's top
const COMBO_BAR := 120.0
const COUNT_GAP := 8.0  ## From the big ×N's right edge to the count
## The counter punch (docs/art.md, "HUD numbers"), first values
const KICK := 1.3  ## How far the count swells on every hit
const KICK_SETTLE := 7.0  ## and how fast it settles: the whole swell in 1/7 s
const SLAM := 1.7  ## How far the ×N swells when the multiplier steps up
const SLAM_SETTLE := 4.0  ## and how fast it settles, easing out (a cube)
const TREMBLE_FROM := 0.45  ## The heat above which the count trembles
const TREMBLE := 8.0  ## px of tremble per unit of heat past TREMBLE_FROM: 4.4 at full heat
const TREMBLE_CALM := 0.5  ## With reduce flashing on, as Fx's shake
const BLINK_UNDER := 0.3  ## The window bar blinks once less than this share of the window is left
const BLINK := 0.16  ## s from one blink to the next; the fill is off for half of each
## The cash-out (docs/art.md, "HUD numbers"), first values. Seconds from the combo's end: its two numbers grow until
## CASH_SMASH, rush together until CASH_NUMBER, are one number until CASH_FLY, and it lands on the coins at CASH_LAND.
const CASH_SMASH := 0.3
const CASH_NUMBER := 0.45
const CASH_FLY := 0.85
const CASH_LAND := 1.45
const CASH_FROM := 2  ## A combo that never reached this multiplier lands its coins at once, with no cash-out
## A round that ends on a cash-out (a combo still running at its end that reached CASH_FROM) holds the Summary's
## panel back until this long after its end: the landing, and a beat to see it (the audio demo's 0.2 s).
const CASH_END := CASH_LAND + 0.2
const GROW_TIMES := 1.3  ## The ×N grows to this
const GROW_COUNT := 2.6  ## and the count to this, so they end up much the same size
const GROW_TREMBLE := 3.0  ## px, as they grow and rush
const SMASH_BLOOM := 0.7  ## As they meet the bloom goes to at least this (Fx.kick, a flash)
const SMASH_SHAKE := 0.3  ## and the shake to at least this
const SMASH_RING := Vector2(40, 220)  ## A square ring of fire, from and to, in px
const SMASH_RING_WIDTH := 4.0
const SMASH_RING_TIME := 0.3
const SMASH_SQUARES := 20
const NUMBER_SLAM := 2.2  ## The one number is slammed in at this
const NUMBER_REST := 1.5  ## and settles to this
const NUMBER_TREMBLE := 6.0  ## px as it is slammed in, steadying
const FLY_ARC := 36.0  ## px: how far its flight dips, down toward the arena (arced up, its top leaves the frame); it shrinks to 1 and cools to gold on the way
const LAND_SQUARES := 14  ## Gold, where it lands
const FAINT := 0.21  ## A combo that starts during a cash-out shows this share of its unlit colour until the number flies
## The HUD's squares: side, speed and life, least and most, and how fast they slow, a second. The smash's are
## thrown SMASH_THROW times as fast, the landing's LAND_THROW.
const SQUARE_SIDE := Vector2(3, 5)
const SQUARE_SPEED := Vector2(80, 300)
const SQUARE_LIFE := Vector2(0.3, 0.55)
const SQUARE_DRAG := 2.5
const SMASH_THROW := 1.3
const LAND_THROW := 0.9
## The boss's drop (plan/063), first values. Seconds from its kill: it explodes at DROP, and its keys pop out over
## KEY_POP, hang KEY_HANG and leave KEY_STAGGER after one another, each flying KEY_FLIGHT. Its lump sum is
## slammed in at DROP, settles over LUMP_SLAM, leaves at LUMP_FLY, after the cash-out has landed, and lands at LUMP_LAND.
const DROP := Fx.KILL_SLOW
const KEY_POP := 0.35
const KEY_HANG := 0.4
const KEY_STAGGER := 0.15
const KEY_FLIGHT := 0.55
const KEY_SPREAD := 70.0  ## px from one hanging key to the next,
const KEY_RISE := Vector2(84, 112)  ## and how high above the boss's centre they hang: the outer ones, the middle one
const KEY_SIZE := Vector2(0.4, 1.8)  ## Their size as they pop out and as they hang, over the counter's glyph
const KEY_BOB := 3.0  ## px they bob as they hang
const KEY_LAND_SQUARES := 6  ## Violet, where each lands
const KEY_GAP := 28.0  ## px from the key counter to the coins
const LUMP_SLAM := 0.4
const LUMP_FLY := CASH_LAND + 0.25
const LUMP_LAND := LUMP_FLY + 0.6
const DROP_BEAT := 0.2  ## The Summary's panel waits this long once the drop has landed

const LAUNCH_HINT := "Click, or press Space, to launch the ball\nThe mouse, W / S or the arrow keys move the paddle"

## The cash-out's two numbers have met: the level screen hands this to Fx.kick, which owns the bloom and shake.
signal smashed(bloom: float, shake: float)
## A cash-out starts, once for each, the round's last too: `count` is what its combo ended at (for the payoff's sound).
signal cashed(count: int)

var _round: Round
var _combos := false
var _count_was := 0  ## What the combo and multiplier were a frame ago
var _times_was := 1
var _kick := 0.0  ## 1 on a hit, settling to 0: how far into its kick the count is
var _slam := 0.0  ## 1 on a step, settling to 0
## The cash-out. The tally's combos before _banked have ended and been shown; _cash is the one cashing out.
var _banked := 0
var _cash: Tally.Run = null
var _cash_coins := 0  ## What it pays
var _cash_heat := 0.0
var _cash_age := 0.0  ## Seconds since it ended
var _cash_from: Array[Vector2] = []  ## Where the centres of its ×N and count were as it ended
var _bits: Array[Array] = []  ## The HUD's squares: [centre, velocity, side, life, age, palette colour]
var _ring_at := Vector2.ZERO
var _ring_age := INF
var _ring_colour: Color
var _land_scale := 1.0  ## The cash-out number's scale as it lands: the counter's font size over its own (_ready)

var _coins := UiPrice.new()
## The balance as the round began: the counter shows it plus the round's coins. Read when a new round is shown, so
## the round's own pay at its end adds nothing twice, and a Retry from the pause panel
## (which pays nothing) falls back to it.
var _base := 0
## The key counter, and the keys in hand as the round began: it shows them plus those of the drop that have landed.
## It and the coins sit right-aligned in the coin column, in _purse.
var _keys := UiPrice.new()
var _purse := HBoxContainer.new()
var _key_base := 0
## The gold counter, left of the keys, and the gold in hand as the round began: it shows it plus the round's.
var _gold := UiPrice.new()
var _gold_base := 0
var _kill_age := INF  ## Seconds since the boss died; INF while it lives
var _kill_at := Vector2.ZERO  ## Where the centre of its part in view was, in the HUD's pixels
## The big ×N, centred, and the count to its right. _process sets their text, position and scale, nowhere else.
var _times := _label(&"Title", Rect2(CENTRE - 200, TIMES_Y, 400, 64), HORIZONTAL_ALIGNMENT_CENTER)
var _count := _label(&"SmallNumber", Rect2(CENTRE, COUNT_Y, 120, 24), HORIZONTAL_ALIGNMENT_LEFT)
var _combo_bar := UiBar.new()
## The hint line, in the combo's place in the bar while the ball waits.
var _hint := _label(&"Hint", Rect2(CENTRE - 264, 22, 528, 40), HORIZONTAL_ALIGNMENT_CENTER)
## The hint that owns the hint line (Hints, place &"hud"), in primary text over one line of _hint. _hint keeps the
## screen's own text whole.
var _lead := _label(&"Lead", Rect2(CENTRE - 264, 20, 528, 22), HORIZONTAL_ALIGNMENT_CENTER)
## The cash-out's pieces, made last in _ready so they draw over the rest of the HUD: copies of the ×N and the count
## that grow and rush together, the one number they make, and a layer for the squares and the ring.
var _cash_times: Label
var _cash_count: Label
var _cash_number: Label
var _lump: Label  ## The boss's lump sum
var _effects := Control.new()


func _ready() -> void:
	Hints.changed.connect(_on_hints)
	_combo_bar.meaning = &"coins"
	_times.pivot_offset = _times.size * 0.5
	_count.pivot_offset = Vector2(0.0, _count.size.y * 0.5)
	_place(_combo_bar, Rect2(CENTRE - COMBO_BAR * 0.5, BAR_Y, COMBO_BAR, UiBar.HEIGHT))
	_coins.style = &"Number"
	_keys.style = _coins.style
	_keys.key = true
	_gold.style = _coins.style
	_gold.gold = true
	_purse.alignment = BoxContainer.ALIGNMENT_END
	_purse.add_theme_constant_override(&"separation", int(KEY_GAP))
	_purse.grow_horizontal = GROW_DIRECTION_BEGIN  # a wide purse grows left, toward the combo
	_purse.add_child(_gold)
	_purse.add_child(_keys)
	_purse.add_child(_coins)
	_place(_purse, Rect2(RIGHT - COLUMN, 0, COLUMN, 0))
	_purse.size.y = _purse.get_combined_minimum_size().y
	_purse.position.y = (BAR - _purse.size.y) * 0.5
	var theme := UiTheme.build()
	_land_scale = float(theme.get_font_size(&"font_size", _coins.style)) / theme.get_font_size(&"font_size", &"HudNumber")

	_cash_times = _label(_times.theme_type_variation, _times.get_rect(), HORIZONTAL_ALIGNMENT_CENTER)
	_cash_count = _label(_count.theme_type_variation, Rect2(0, 0, 200, 40), HORIZONTAL_ALIGNMENT_CENTER)
	_cash_number = _label(&"HudNumber", Rect2(0, 0, 400, 82), HORIZONTAL_ALIGNMENT_CENTER)
	_lump = _label(&"HudNumber", Rect2(0, 0, 400, 82), HORIZONTAL_ALIGNMENT_CENTER)
	for c: Control in [_cash_times, _cash_count, _cash_number, _lump]:
		c.pivot_offset = c.size * 0.5
		c.visible = false
	_place(_effects, Rect2(0, 0, 1280, 720))
	_effects.draw.connect(_draw_effects)


## Shows `round`. The Summary keeps the same HUD, and the same round's cash-out plays on into it
## (docs/art.md, "HUD numbers", "The round's end").
func show_round(round: Round) -> void:
	if round != _round:
		_banked = round.tally.combos.size()
		_cash = null
		_bits.clear()
		_ring_age = INF
		_base = Progress.coins
		_coins.amount = _base + round.coins
		_key_base = Progress.keys()
		_gold_base = Progress.gold
		_gold.visible = round.stats.vault > 0.0 or _gold_base > 0
		_kill_age = INF
	_round = round
	_count_was = 0
	_times_was = 1
	_kick = 0.0
	_slam = 0.0
	_combos = round.stats.combo_rank >= 1.0
	_hint.text = LAUNCH_HINT
	_show_hint()


## The hint line: the screen's own two lines in secondary text, or, while a hint owns it, the hint in primary
## over the own line it does not promote. "{line}" in the hint is the own first line, so promoting it keeps line 2.
func _show_hint() -> void:
	var first := _hint.text.get_slice("\n", 0)
	_lead.text = Hints.text(&"hud").format({"line": first})
	_hint.lines_skipped = int(_lead.text == first)
	_hint.max_lines_visible = 1 if _lead.text else -1
	_hint.position.y = 42.0 if _lead.text else 22.0
	_waiting()


func _on_hints(place: StringName) -> void:
	if place == &"hud" and _round:
		_show_hint()


## The launch hint in the combo's place while the ball waits on the paddle.
func _waiting() -> void:
	var waiting := _round.held and not _round.over
	_hint.visible = waiting
	_lead.visible = _hint.visible and _lead.text != ""
	for c: Control in [_times, _combo_bar, _count]:
		c.visible = _combos and not waiting


## How far, in px, the count trembles at `heat`: 0 up to TREMBLE_FROM. Halved under reduce flashing, as the shake is.
static func tremble(heat: float) -> float:
	return maxf(heat - TREMBLE_FROM, 0.0) * TREMBLE * (TREMBLE_CALM if Settings.reduce_flashing else 1.0)


func _process(delta: float) -> void:
	if _round == null:
		return
	if _hint.visible:
		_waiting()
	_cash_out(delta)
	_drop(delta)
	var coins := _base + _round.coins - held()
	if coins > _coins.amount:
		UiTheme.pulse(_coins, 1.0)
	_coins.amount = coins
	var keys := _key_base + range(_dropped()).filter(func(k: int) -> bool: return _kill_age >= _key_lands(k)).size()
	if keys > _keys.amount:
		UiTheme.pulse(_keys)
	_keys.amount = keys
	_keys.dim = keys <= 0
	var gold := _gold_base + _round.tally.gold
	if gold > _gold.amount:
		UiTheme.pulse(_gold)
	_gold.amount = gold
	_gold.dim = gold <= 0
	if _times.visible:
		var combo := _round.combo if not _round.over else Combo.new()  # the round's end ends its combo
		# The combo's fire (Palette.fire): the bar runs the whole ramp, the numbers run behind it and stop between amber and orange (fire_text).
		var heat := Fx.heat_of(combo.count)
		var fire := Palette.fire_text(heat)
		_times.text = "×%d" % combo.multiplier
		_times.add_theme_color_override(&"font_color", Palette.lit(fire) if combo.count else Palette.COINS_DIM)
		_count.text = str(combo.count)
		_count.visible = combo.count > 0
		UiTheme.light(_count, fire)
		_combo_bar.colour = Palette.fire(heat)
		var left := combo.time_left / combo.window if combo.window > 0.0 else 0.0
		# Running out: the fill blinks, timed by the window itself, so a paused round holds it still. It is a flash.
		var blink := left < BLINK_UNDER and fmod(combo.time_left, BLINK) < BLINK * 0.5 and not Settings.reduce_flashing
		_combo_bar.value = 0.0 if blink else left
		_kick = 1.0 if combo.count > _count_was else maxf(_kick - KICK_SETTLE * delta, 0.0)
		_slam = 1.0 if combo.multiplier > _times_was else maxf(_slam - SLAM_SETTLE * delta, 0.0)
		_count_was = combo.count
		_times_was = combo.multiplier
		# Where the two numbers are and how big: the ×N swells from its centre, the count from its left end, kept
		# clear of the ×N as that swells, and trembling.
		_times.scale = Vector2.ONE * (1.0 + (SLAM - 1.0) * (1.0 - pow(1.0 - _slam, 3.0)))
		_count.scale = Vector2.ONE * (1.0 + (KICK - 1.0) * _kick)
		var width := _times.get_theme_font(&"font").get_string_size(_times.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
				_times.get_theme_font_size(&"font_size")).x * _times.scale.x
		var shake := tremble(heat)
		_count.position = Vector2(CENTRE + width * 0.5 + COUNT_GAP + randf_range(-shake, shake), COUNT_Y + randf_range(-shake, shake))
		# A combo that starts while one cashes out is faint until that one's number flies to the coins: showing FAINT
		# of the way to its unlit colour (an alpha of FAINT to Fx.SCREEN_GAMMA), so it does not glow through the number.
		var back := _ease(clampf((_cash_age - CASH_FLY) / (CASH_LAND - CASH_FLY), 0.0, 1.0)) if _cash else 1.0
		var dim := lerpf(1.0 / Palette.LIT, 1.0, back)  # linear, as Palette.lit scales it
		var faint := Color(dim, dim, dim).linear_to_srgb()
		faint.a = pow(lerpf(FAINT, 1.0, back), Fx.SCREEN_GAMMA)
		for c: Control in [_times, _count, _combo_bar]:
			c.modulate = faint
	_show_cash()
	_show_lump()
	_effects.queue_redraw()  # ponytail: an empty draw on most frames; keep a flag if it ever shows in a profile


## What the coin counter leaves out of round.coins now: the boss's lump sum until it lands, and with the Combo
## upgrade the running combo's coins and those of the one cashing out.
## ponytail: each part is floored on its own, so with a coins_per_brick that is not whole the counter can dip by 1
## as a combo grows; it is 1.0. Hold back points rather than coins if that changes.
func held() -> int:
	var lump := _lump_coins() if _kill_age < LUMP_LAND else 0
	if not _combos:
		return lump
	return lump + (_cash_coins if _cash else 0) + (pay(_round.tally.combos.back(), _round.stats) if _running() else 0)


func _lump_coins() -> int:
	return Coins.pay(_round.tally.boss, _round.stats)


## The keys the boss's kill pays: those the round's end has added to the keys in hand (a first kill's).
func _dropped() -> int:
	return maxi(Progress.keys() - _key_base, 0)


## When key `k` of the drop lands on the key counter, in seconds from the kill.
static func _key_lands(k: int) -> float:
	return DROP + KEY_POP + KEY_HANG + KEY_STAGGER * k + KEY_FLIGHT


## Seconds from the boss's kill until its drop has landed and been seen, and its explosion is over (Fx.KILL_END):
## the level screen holds the Summary back for it.
func boss_end() -> float:
	var end := Fx.KILL_END
	if _round.tally.boss:
		end = maxf(end, LUMP_LAND + DROP_BEAT)
	if _dropped():
		end = maxf(end, _key_lands(_dropped() - 1) + DROP_BEAT)
	return end


## Starts the drop on the boss's kill, and bursts squares where each key and the lump sum land.
func _drop(delta: float) -> void:
	if _kill_age == INF:
		if _round.boss and _round.boss.hp <= 0:
			_kill_age = 0.0
			var seen := _round.boss_rect().intersection(_round.board.grid())
			_kill_at = LevelArena.ORIGIN + seen.get_center() * _round.board.zoom()
		return
	var was := _kill_age
	_kill_age += delta
	for k in _dropped():
		if was < _key_lands(k) and _kill_age >= _key_lands(k):
			_burst(key_landing(), KEY_LAND_SQUARES, Palette.KEYS, LAND_THROW)
	if was < LUMP_LAND and _kill_age >= LUMP_LAND and _lump_coins():
		_burst(landing(), LAND_SQUARES, Palette.COINS, LAND_THROW)


## Where a key lands: the centre of the key counter's glyph, in the HUD's pixels.
func key_landing() -> Vector2:
	var glyph := _keys.get_child(0) as Control
	return _purse.position + _keys.position + glyph.position + glyph.size * 0.5


## A point `t` of the way along a curve from `from` to `to` that sets off straight up or down: the drop's flights.
static func _arc(from: Vector2, to: Vector2, t: float) -> Vector2:
	var bend := Vector2(from.x, to.y)
	return from.lerp(bend, t).lerp(bend.lerp(to, t), t)


## Places the lump sum for this moment of the drop: slammed in at the boss, settling and steadying, then flying to
## the coins and shrinking to the counter's size. Hidden when it is not showing.
func _show_lump() -> void:
	_lump.visible = _kill_age >= DROP and _kill_age < LUMP_LAND and _lump_coins() > 0
	if not _lump.visible:
		return
	var at := _kill_at
	var scale := NUMBER_REST
	if _kill_age < LUMP_FLY:
		var u := minf((_kill_age - DROP) / LUMP_SLAM, 1.0)
		var shake := NUMBER_TREMBLE * (1.0 - u) * (TREMBLE_CALM if Settings.reduce_flashing else 1.0)
		scale = lerpf(NUMBER_SLAM, NUMBER_REST, _ease(u))
		at += Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	else:
		var t := (_kill_age - LUMP_FLY) / (LUMP_LAND - LUMP_FLY)
		at = _arc(_kill_at, landing(), t * t)
		scale = lerpf(NUMBER_REST, _land_scale, t)
	_lump.text = str(_lump_coins())
	_lump.scale = Vector2.ONE * scale
	_lump.position = at - _lump.size * 0.5
	UiTheme.light(_lump, Palette.COINS)


## What a combo pays in all: its points (Tally.Run.worth) at the multiplier it reached. The cash-out's number.
static func pay(run: Tally.Run, stats: Balance) -> int:
	return Coins.pay(run.worth * run.multiplier, stats)


## Whether the tally's last combo is still running: never once the round is over, which ends it. A count set by
## hand (the tests' and shots') matches no combo.
func _running() -> bool:
	var runs := _round.tally.combos
	return not _round.over and _round.combo.count > 0 and not runs.is_empty() and runs.back().count == _round.combo.count


static func _ease(t: float) -> float:
	return 1.0 - pow(1.0 - t, 3.0)


## Whether the round, which has just ended, ends on a cash-out: its last combo, not yet shown (it ran to the end),
## reached CASH_FROM. The level screen holds the Summary back for it (CASH_END).
func cashes_at_end() -> bool:
	var runs := _round.tally.combos
	return _combos and _banked < runs.size() and runs.back().multiplier >= CASH_FROM


## Starts a cash-out for each combo that has ended since the last frame, the round's end ending the last; one
## still playing lands at once, and so does a combo that never reached CASH_FROM. Then plays the one there is: the
## smash, and the landing.
## ponytail: the HUD is not paused with the arena, so a cash-out plays on under the pause panel and a smash's kick
## waits in Fx until the game goes on. Pause the HUD too if that is ever seen.
func _cash_out(delta: float) -> void:
	for bit in _bits:
		bit[4] += delta
		bit[0] += bit[1] * delta
		bit[1] *= exp(-SQUARE_DRAG * delta)
	_bits = _bits.filter(func(bit: Array) -> bool: return bit[4] < bit[3])
	_ring_age += delta
	if not _combos:
		return
	var runs := _round.tally.combos
	while _banked < runs.size() - int(_running()):
		var run := runs[_banked]
		_banked += 1
		_cash = null
		if run.multiplier < CASH_FROM:
			continue
		_cash = run
		_cash_coins = pay(run, _round.stats)
		_cash_heat = Fx.heat_of(run.count)
		_cash_age = 0.0
		# Where its numbers were as it ended: the ×N's centre, and the count's, which swells from its left end.
		_cash_from = [_times.get_rect().get_center(),
				_count.position + Vector2(_count.get_minimum_size().x * _count.scale.x * 0.5, _count.size.y * 0.5)]
		cashed.emit(run.count)
		return  # it starts this frame
	if _cash == null:
		return
	var was := _cash_age
	_cash_age += delta
	if was < CASH_NUMBER and _cash_age >= CASH_NUMBER:
		_ring_at = _meet()
		_ring_age = 0.0
		_ring_colour = Palette.fire(_cash_heat)
		_burst(_ring_at, SMASH_SQUARES, _ring_colour, SMASH_THROW)
		smashed.emit(SMASH_BLOOM, SMASH_SHAKE)
	if _cash_age >= CASH_LAND:
		_cash = null
		_burst(landing(), LAND_SQUARES, Palette.COINS, LAND_THROW)


## Where the cash-out's two numbers meet: midway between them.
func _meet() -> Vector2:
	return (_cash_from[0] + _cash_from[1]) * 0.5


## Where the cash-out's number lands: the centre of the coin counter's digits, in the HUD's pixels.
func landing() -> Vector2:
	var digits := _coins.get_child(-1) as Control  # UiPrice's label, after its glyph
	return _purse.position + _coins.position + digits.position + digits.size * 0.5


func _burst(at: Vector2, n: int, colour: Color, throw: float) -> void:
	for i in n:
		_bits.append([at, Vector2.from_angle(randf() * TAU) * randf_range(SQUARE_SPEED.x, SQUARE_SPEED.y) * throw,
				randf_range(SQUARE_SIDE.x, SQUARE_SIDE.y), randf_range(SQUARE_LIFE.x, SQUARE_LIFE.y), 0.0, colour])


## Places, sizes and colours the cash-out's numbers for this moment of it, and hides those it is not showing.
func _show_cash() -> void:
	var age := _cash_age if _cash else -1.0
	var pair := age >= 0.0 and age < CASH_NUMBER
	_cash_times.visible = pair
	_cash_count.visible = pair
	_cash_number.visible = age >= CASH_NUMBER
	if age < 0.0:
		return
	var calm := TREMBLE_CALM if Settings.reduce_flashing else 1.0
	var fire := Palette.fire_text(_cash_heat)
	var meet := _meet()
	if pair:  # they grow, then rush together, easing in
		var grow := _ease(minf(age / CASH_SMASH, 1.0))
		var rush := pow(clampf((age - CASH_SMASH) / (CASH_NUMBER - CASH_SMASH), 0.0, 1.0), 3.0)
		var shake := GROW_TREMBLE * grow * calm
		_cash_times.text = "×%d" % _cash.multiplier
		_cash_count.text = str(_cash.count)
		for i in 2:
			var label: Label = [_cash_times, _cash_count][i]
			label.scale = Vector2.ONE * lerpf(1.0, [GROW_TIMES, GROW_COUNT][i], grow)
			label.position = _cash_from[i].lerp(meet, rush) - label.size * 0.5 \
					+ Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
			UiTheme.light(label, fire)
		return
	var at := meet
	var scale := NUMBER_REST
	if age < CASH_FLY:  # slammed in, settling and steadying
		var u := (age - CASH_NUMBER) / (CASH_FLY - CASH_NUMBER)
		var shake := NUMBER_TREMBLE * (1.0 - u) * calm
		scale = lerpf(NUMBER_SLAM, NUMBER_REST, _ease(u))
		at += Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	else:  # it flies to the coins in an arc, shrinking and cooling to gold, landing at the counter's size
		var t := _ease(minf((age - CASH_FLY) / (CASH_LAND - CASH_FLY), 1.0))
		at = meet.lerp(landing(), t) + Vector2(0.0, sin(t * PI) * FLY_ARC)
		scale = lerpf(NUMBER_REST, _land_scale, t)
		fire = Palette.fire_text(_cash_heat * (1.0 - t))
	_cash_number.text = str(_cash_coins)
	_cash_number.scale = Vector2.ONE * scale
	_cash_number.position = at - _cash_number.size * 0.5
	UiTheme.light(_cash_number, fire)


## The HUD's effects: the smash's ring and the squares, fading as Fx's do (Fx._lit).
func _draw_effects() -> void:
	if _ring_age < SMASH_RING_TIME:
		var t := _ring_age / SMASH_RING_TIME
		var side := Vector2.ONE * lerpf(SMASH_RING.x, SMASH_RING.y, _ease(t))
		_effects.draw_rect(Rect2(_ring_at - side * 0.5, side),
				Fx._lit(_ring_colour, Fx.RING_BOOST * pow(1.0 - t, Fx.FADE)), false, SMASH_RING_WIDTH)
	for bit in _bits:
		var side := Vector2.ONE * float(bit[2])
		_effects.draw_rect(Rect2(bit[0] - side * 0.5, side), Fx._lit(bit[5], Palette.LIT * pow(1.0 - bit[4] / bit[3], Fx.FADE)))
	_draw_keys()


## The drop's keys: popping out of the boss and hanging in an arch above it, bobbing, then each flying to the key
## counter, shrinking to its glyph's size.
func _draw_keys() -> void:
	if _kill_age < DROP:
		return
	var n := _dropped()
	var mid := (n - 1) * 0.5
	var unit := (_keys.get_child(0) as UiCoin).unit()
	var pop := _ease(minf((_kill_age - DROP) / KEY_POP, 1.0))
	for k in n:
		var t := (_kill_age - _key_lands(k) + KEY_FLIGHT) / KEY_FLIGHT
		if t >= 1.0:
			continue
		var home := _kill_at + Vector2((k - mid) * KEY_SPREAD,
				-lerpf(KEY_RISE.y, KEY_RISE.x, absf(k - mid) / maxf(mid, 1.0)))
		if t < 0.0:  # popping out, then hanging
			var at := _kill_at.lerp(home, pop) + Vector2(0.0, sin(_kill_age * 8.0 + k) * KEY_BOB)
			UiCoin.draw_key(_effects, at, unit * lerpf(KEY_SIZE.x, KEY_SIZE.y, pop), Palette.lit(Palette.KEYS))
		else:
			UiCoin.draw_key(_effects, _arc(home, key_landing(), t * t), unit * lerpf(KEY_SIZE.y, 1.0, t), Palette.lit(Palette.KEYS))


func _label(variation: StringName, rect: Rect2, align: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.theme_type_variation = variation
	label.horizontal_alignment = align
	_place(label, rect)
	return label


func _place(control: Control, rect: Rect2) -> void:
	control.position = rect.position
	control.size = rect.size
	control.mouse_filter = MOUSE_FILTER_IGNORE
	if control.get_parent() == null:
		add_child(control)
