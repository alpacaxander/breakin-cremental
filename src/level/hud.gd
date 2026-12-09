class_name LevelHud
extends Control
## The level screen's HUD (docs/art.md, "Level screen" and "HUD numbers"): time on the left, with the selected
## ability and the charges held at the far end of its column, the combo (Play) or SETUP (Setup) in the centre,
## coins on the right (the balance, plus the round's coins as they come), and under the arena Play's footer: the level's name, a legend of the bricks on this board
## and the score against the level's target. It only reads the round. A number swells for a moment when it goes
## up (UiTheme.pulse): the coins, the charges, and the time when an hourglass adds to it. The combo's two numbers
## punch on their own (docs/combo-effects.md, B): the ×N is the big one and slams on a step, the count beside it
## kicks on every hit and trembles once the combo is hot, and the label names the tier.
## With the Combo upgrade the coin counter leaves out the running combo's coins and shows them arriving when it ends
## (docs/combo-effects.md, G2, the cash-out): its ×N and count grow, smash together into one number, its coins, and
## that number flies to the counter, which takes it. The smash's ring and squares and the landing's squares are the
## HUD's own (_effects, over everything in it, not shaken); the smash's bloom and shake are Fx's, through `smashed`.
##
## The pixel fonts are taller than their digits (Jersey 10 at 75 is an 82 px line around 40 px digits), so every
## piece is placed by hand against the sizes theme.gd gives, not stacked in a container.

const LEFT := 96.0
const RIGHT := 1184.0
const COLUMN := 280.0  ## The width of the time and coin columns
const CENTRE := 640.0
const BAR_Y := 86.0
const TIME_BAR := 220.0
const COMBO_BAR := 160.0
const FOOTER := Rect2(96, 644, 1088, 56)
const SWATCH := Vector2(6, 22)  ## A legend swatch
const COUNT_GAP := 10.0  ## From the big ×N's right edge to the count
## The counter punch (docs/combo-effects.md, B), first values
const KICK := 1.3  ## How far the count swells on every hit
const KICK_SETTLE := 7.0  ## and how fast it settles: the whole swell in 1/7 s
const SLAM := 1.7  ## How far the ×N swells when the multiplier steps up
const SLAM_SETTLE := 4.0  ## and how fast it settles, easing out (a cube)
const TREMBLE_FROM := 0.45  ## The heat above which the count trembles
const TREMBLE := 8.0  ## px of tremble per unit of heat past TREMBLE_FROM: 4.4 at full heat
const TREMBLE_CALM := 0.5  ## With reduce flashing on, as Fx's shake
const BLINK_UNDER := 0.3  ## The window bar blinks once less than this share of the window is left
const BLINK := 0.16  ## s from one blink to the next; the fill is off for half of each
## The label's tier word from each combo count, hottest first.
const TIERS := [[120, "MELTDOWN"], [60, "BLAZING"], [25, "HOT"], [5, "WARM"]]
## The cash-out (docs/combo-effects.md, G2), first values. Seconds from the combo's end: its two numbers grow until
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

const LAUNCH_HINT := "Click, or press Space, to launch the ball\nThe mouse, W / S or the arrow keys move the paddle"
## Line 1 of the launch hint once an ability is unlocked: a click fires each charge as it launches the first ball.
const ABILITY_HINT := "Click or Space launches  ·  Q / E or the wheel picks the ability"

## The cash-out's two numbers have met (G2): the level screen hands this to Fx.kick, which owns the bloom and shake.
signal smashed(bloom: float, shake: float)
## A cash-out starts, once for each, the round's last too: `count` is what its combo ended at (for the payoff's sound).
signal cashed(count: int)

var _round: Round
var _playing := false
var _combos := false
var _time_was := 0.0  ## What the round's clock, combo and multiplier were a frame ago
var _count_was := 0
var _charges_was := 0
var _abilities := false  ## Whether an ability is unlocked
var _times_was := 1
var _kick := 0.0  ## 1 on a hit, settling to 0: how far into its kick the count is
var _slam := 0.0  ## 1 on a step, settling to 0
## The cash-out (G2). The tally's combos before _banked have ended and been shown; _cash is the one cashing out.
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

var _time_tag := _label(&"Tag", Rect2(LEFT, 3, COLUMN, 21), HORIZONTAL_ALIGNMENT_LEFT, "TIME")
var _time := _label(&"HudNumber", Rect2(LEFT, 11, COLUMN, 82), HORIZONTAL_ALIGNMENT_LEFT)
var _time_bar := UiBar.new()
var _coins := UiPrice.new()
## The balance as the round began: the counter shows it plus the round's coins. Read when a new round is shown, so
## Setup shows the balance, the round's own pay at its end adds nothing twice, and a Retry from the pause panel
## (which pays nothing) falls back to it.
var _base := 0
## "COMBO · HOT": the tag, and the tier word in the fire, centred together.
var _combo_tag := HBoxContainer.new()
var _tier := Label.new()
## The big ×N, centred, and the count to its right. _process sets their text, position and scale, nowhere else.
var _times := _label(&"ComboNumber", Rect2(CENTRE - 200, 1, 400, 100), HORIZONTAL_ALIGNMENT_CENTER)
var _count := _label(&"Number", Rect2(CENTRE, 36, 120, 40), HORIZONTAL_ALIGNMENT_LEFT)
## Right-aligned at the inner end of the time column: the time is four digits at most, so the column's far half
## is free, and it is clear of the launch hint and the combo in the centre.
var _ability_tag := _label(&"Tag", Rect2(LEFT, 3, COLUMN, 21), HORIZONTAL_ALIGNMENT_RIGHT, "ABILITY")
var _ability := _label(&"Number", Rect2(LEFT, 36, COLUMN, 40), HORIZONTAL_ALIGNMENT_RIGHT)
var _combo_bar := UiBar.new()
var _setup_title := _label(&"Title", Rect2(CENTRE - 264, -1, 528, 60), HORIZONTAL_ALIGNMENT_CENTER, "SETUP")
var _hint := _label(&"Hint", Rect2(CENTRE - 264, 52, 528, 40), HORIZONTAL_ALIGNMENT_CENTER)
## The hint that owns the hint line (Hints, place &"hud"), in primary text over one line of _hint. _hint keeps the
## screen's own text whole.
var _lead := _label(&"Lead", Rect2(CENTRE - 264, 50, 528, 22), HORIZONTAL_ALIGNMENT_CENTER)
var _footer := HBoxContainer.new()
var _level_tag := Label.new()
var _level_name := Label.new()
var _legend := HBoxContainer.new()
var _left := Label.new()
## The cash-out's pieces, made last in _ready so they draw over the rest of the HUD: copies of the ×N and the count
## that grow and rush together, the one number they make, and a layer for the squares and the ring.
var _cash_times: Label
var _cash_count: Label
var _cash_number: Label
var _effects := Control.new()


## A lit swatch in a legend: the kit has none, so this is a ColorRect in a Palette colour.
static func swatch(colour: Color, px := SWATCH) -> ColorRect:
	var s := ColorRect.new()
	s.color = Palette.lit(colour)
	s.custom_minimum_size = px
	s.size_flags_vertical = SIZE_SHRINK_CENTER
	s.mouse_filter = MOUSE_FILTER_IGNORE
	return s


## The charges a round holds: those in reserve and the one waiting on the paddle (the held first ball is none).
static func held_charges(round: Round) -> int:
	return round.charges + int(round.waiting != null and not round.held)


func _ready() -> void:
	UiTheme.light(_time, Palette.TIME)
	UiTheme.light(_setup_title, Palette.PLAYER)
	Hints.changed.connect(_on_hints)
	_place(_time_bar, Rect2(LEFT, BAR_Y, TIME_BAR, UiBar.HEIGHT))
	_combo_bar.meaning = &"coins"
	_place(_combo_tag, Rect2(CENTRE - 200, 3, 400, 21))
	_combo_tag.alignment = BoxContainer.ALIGNMENT_CENTER
	_combo_tag.add_theme_constant_override(&"separation", 0)
	var tag := Label.new()
	tag.theme_type_variation = &"Tag"
	tag.text = "COMBO"
	_combo_tag.add_child(tag)
	_tier.theme_type_variation = &"Tag"
	_combo_tag.add_child(_tier)
	_times.pivot_offset = _times.size * 0.5
	_count.pivot_offset = Vector2(0.0, _count.size.y * 0.5)
	_place(_combo_bar, Rect2(CENTRE - COMBO_BAR * 0.5, BAR_Y, COMBO_BAR, UiBar.HEIGHT))
	_place(_coins, Rect2(RIGHT - COLUMN, 11, COLUMN, 82))
	_label(&"Tag", Rect2(RIGHT - COLUMN, 3, COLUMN, 21), HORIZONTAL_ALIGNMENT_RIGHT, "COINS")

	_place(_footer, FOOTER)
	_footer.mouse_filter = MOUSE_FILTER_IGNORE
	var level := _column(BoxContainer.ALIGNMENT_BEGIN)
	_level_tag.theme_type_variation = &"Tag"
	_level_name.theme_type_variation = &"Name"
	level.add_child(_level_tag)
	level.add_child(_level_name)
	_legend.alignment = BoxContainer.ALIGNMENT_CENTER
	_legend.size_flags_horizontal = SIZE_EXPAND_FILL
	_legend.add_theme_constant_override(&"separation", 18)
	_footer.add_child(_legend)
	var left := _column(BoxContainer.ALIGNMENT_END)
	var left_tag := Label.new()
	left_tag.theme_type_variation = &"Tag"
	left_tag.text = "SCORE"
	left_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_left.theme_type_variation = &"Number"
	_left.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	left.add_theme_constant_override(&"separation", -8)
	left.add_child(left_tag)
	left.add_child(_left)

	_cash_times = _label(&"ComboNumber", _times.get_rect(), HORIZONTAL_ALIGNMENT_CENTER)
	_cash_count = _label(&"Number", Rect2(0, 0, 200, 40), HORIZONTAL_ALIGNMENT_CENTER)
	_cash_number = _label(&"HudNumber", Rect2(0, 0, 400, 82), HORIZONTAL_ALIGNMENT_CENTER)
	for c: Control in [_cash_times, _cash_count, _cash_number]:
		c.pivot_offset = c.size * 0.5
		c.visible = false
	_place(_effects, Rect2(0, 0, 1280, 720))
	_effects.draw.connect(_draw_effects)


## Shows `round`, in Setup's dress or in Play's. The Summary keeps Play's HUD, without the footer, and the same
## round's cash-out plays on into it (G2, the round's end).
func show_round(round: Round, data: LevelData, setup: bool, footer: bool) -> void:
	if round != _round:
		_banked = round.tally.combos.size()
		_cash = null
		_bits.clear()
		_ring_age = INF
		_base = Progress.coins
		_coins.amount = _base + round.coins
	_round = round
	_playing = not setup
	_time_was = round.time_left
	_count_was = 0
	_times_was = 1
	_kick = 0.0
	_slam = 0.0
	_combos = round.stats.combo_rank >= 1.0
	_abilities = not round.abilities().is_empty()
	_charges_was = 0
	_setup_title.visible = setup
	_footer.visible = footer
	# The hint names only what this tray can do: turning waits for an item that turns (the Booster).
	var tray := Kinds.placeables().filter(func(k: PlaceableKind) -> bool: return round.stats.count(k.id) > 0)
	var turns := tray.any(func(k: PlaceableKind) -> bool: return k.rotatable)
	var launch := LAUNCH_HINT if not _abilities else ABILITY_HINT + LAUNCH_HINT.substr(LAUNCH_HINT.find("\n"))
	_hint.text = launch if not setup else "Press Start, or Space, to begin\nW / S or the arrow keys move the paddle" if tray.is_empty() \
			else "Drag items onto the board, then press Start\n" + ("Q / E or the wheel turns one  ·  right-click removes one" if turns else "Right-click removes one")
	_show_hint()
	if setup or not footer:
		return
	_level_tag.text = "LEVEL %d" % data.number
	_level_name.text = data.title
	for old in _legend.get_children():
		old.free()
	# What is on this board: every HP step up to its toughest plain brick (a brick shows each step on its way
	# down, so a level that starts at 1 and 4 HP shows 2 and 3 too), then its special bricks. A tough brick is
	# drawn in the HP steps, so it is one of those and has no entry of its own.
	# ponytail: one row. Four HP steps and the demo's three coloured special bricks come to about 660 px of the 708
	# between the two columns; a fourth coloured one needs shorter names or swatches alone.
	var top := 0
	var kinds := {}
	for brick: Brick in round.board.bricks.values():
		var kind := Kinds.of(brick.kind)
		if kind == null or not kind.colour:
			top = maxi(top, mini(brick.hp, Palette.HP.size()))
		elif not brick.placed:
			kinds[brick.kind] = true
	for hp in range(1, top + 1):
		_entry(Palette.hp(hp), "%d%s HP" % [hp, "+" if hp == Palette.HP.size() else ""])
	for kind in Kinds.bricks():
		if kinds.has(kind.id):
			_entry(Palette.of(kind.colour), kind.title.trim_suffix(" Brick").to_upper())


## The hint line: the screen's own two lines in secondary text, or, while a hint owns it, the hint in primary
## over the own line it does not promote. "{line}" in the hint is the own first line, so promoting it keeps line 2.
func _show_hint() -> void:
	var first := _hint.text.get_slice("\n", 0)
	_lead.text = Hints.text(&"hud").format({"line": first})
	_hint.lines_skipped = int(_lead.text == first)
	_hint.max_lines_visible = 1 if _lead.text else -1
	_hint.position.y = 72.0 if _lead.text else 52.0
	_waiting()


func _on_hints(place: StringName) -> void:
	if place == &"hud" and _round:
		_show_hint()


## Setup's hint, or Play's launch hint in the combo's place while the ball waits on the paddle.
func _waiting() -> void:
	var waiting := _playing and _round.held and not _round.over
	_hint.visible = not _playing or waiting
	_lead.visible = _hint.visible and _lead.text != ""
	for c: Control in [_combo_tag, _times, _combo_bar, _count]:
		c.visible = _playing and _combos and not waiting


## The label's tier word at a combo of `count`: "" under the first tier.
static func tier(count: int) -> String:
	for t: Array in TIERS:
		if count >= t[0]:
			return t[1]
	return ""


## How far, in px, the count trembles at `heat`: 0 up to TREMBLE_FROM. Halved under reduce flashing, as the shake is.
static func tremble(heat: float) -> float:
	return maxf(heat - TREMBLE_FROM, 0.0) * TREMBLE * (TREMBLE_CALM if Settings.reduce_flashing else 1.0)


func _process(delta: float) -> void:
	if _round == null:
		return
	if _hint.visible and _playing:
		_waiting()
	_time.text = "%.1f" % _round.time_left
	_time_bar.value = _round.time_left / _round.stats.round_time
	# The warning is the bar turning red; the number stays green, because red is never a number (palette.md).
	_time_bar.meaning = &"danger" if _playing and _round.time_left <= _round.stats.low_time else &"time"
	if _round.time_left > _time_was:
		UiTheme.pulse(_time, 0.0)
	_time_was = _round.time_left
	# The ability readout: the selected one and the charges held, the one on the paddle included.
	var charges := held_charges(_round)
	_ability.visible = _playing and (_abilities or charges > 0)
	_ability_tag.visible = _ability.visible
	if _ability.visible:
		var kind := Kinds.of(_round.ability)
		_ability.text = ("%s ×%d" % [kind.title.to_upper(), charges]) if kind else "×%d" % charges
		# Lit while a charge is held; dim at none, as the combo's 0 is.
		_ability.add_theme_color_override(&"font_color", Palette.lit(Palette.ABILITY) if charges else Palette.ABILITY_DIM)
		if charges > _charges_was:
			UiTheme.pulse(_ability, 1.0)
	_charges_was = charges
	_cash_out(delta)
	var coins := _base + _round.coins - held()
	if coins > _coins.amount:
		UiTheme.pulse(_coins, 1.0)
	_coins.amount = coins
	if _times.visible:
		var combo := _round.combo if not _round.over else Combo.new()  # the round's end ends its combo
		# The combo's fire (Palette.fire): the bar runs the whole ramp, the numbers and the tier word run behind it and stop short of orange (fire_text).
		var heat := Fx.heat_of(combo.count)
		var fire := Palette.fire_text(heat)
		_times.text = "×%d" % combo.multiplier
		_times.add_theme_color_override(&"font_color", Palette.lit(fire) if combo.count else Palette.COINS_DIM)
		_count.text = str(combo.count)
		_count.visible = combo.count > 0
		UiTheme.light(_count, fire)
		var word := tier(combo.count)
		_tier.text = " · " + word if word else ""
		UiTheme.light(_tier, fire)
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
		_count.position = Vector2(CENTRE + width * 0.5 + COUNT_GAP + randf_range(-shake, shake), 36.0 + randf_range(-shake, shake))
		# A combo that starts while one cashes out is faint until that one's number flies to the coins: showing FAINT
		# of the way to its unlit colour (an alpha of FAINT to Fx.SCREEN_GAMMA), so it does not glow through the number.
		var back := _ease(clampf((_cash_age - CASH_FLY) / (CASH_LAND - CASH_FLY), 0.0, 1.0)) if _cash else 1.0
		var dim := lerpf(1.0 / Palette.LIT, 1.0, back)  # linear, as Palette.lit scales it
		var faint := Color(dim, dim, dim).linear_to_srgb()
		faint.a = pow(lerpf(FAINT, 1.0, back), Fx.SCREEN_GAMMA)
		for c: Control in [_times, _count, _combo_bar]:
			c.modulate = faint
	_show_cash()
	_effects.queue_redraw()  # ponytail: an empty draw on most frames; keep a flag if it ever shows in a profile
	if _footer.visible:
		_left.text = "%d / %d" % [Coins.points(_round.tally, _round.stats), _round.target]


## What the coin counter leaves out of round.coins now (G2): the running combo's coins and those of the one cashing
## out. 0 without the Combo upgrade.
## ponytail: each part is floored on its own, so with a coins_per_brick that is not whole the counter can dip by 1
## as a combo grows; it is 1.0. Hold back points rather than coins if that changes.
func held() -> int:
	if not _combos:
		return 0
	return (_cash_coins if _cash else 0) + (pay(_round.tally.combos.back(), _round.stats) if _running() else 0)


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
	return _coins.position + digits.position + digits.size * 0.5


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
	else:  # it flies to the coins in an arc, shrinking and cooling to gold
		var t := _ease(minf((age - CASH_FLY) / (CASH_LAND - CASH_FLY), 1.0))
		at = meet.lerp(landing(), t) + Vector2(0.0, sin(t * PI) * FLY_ARC)
		scale = lerpf(NUMBER_REST, 1.0, t)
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


func _entry(colour: Color, text: String) -> void:
	var entry := HBoxContainer.new()
	entry.add_theme_constant_override(&"separation", 8)
	entry.add_child(swatch(colour))
	var label := Label.new()
	label.theme_type_variation = &"SmallTag"
	label.text = text
	entry.add_child(label)
	_legend.add_child(entry)


func _column(alignment: BoxContainer.AlignmentMode) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.custom_minimum_size.x = 190
	column.add_theme_constant_override(&"separation", 0)
	column.size_flags_horizontal = SIZE_SHRINK_BEGIN if alignment == BoxContainer.ALIGNMENT_BEGIN else SIZE_SHRINK_END
	_footer.add_child(column)
	return column


func _label(variation: StringName, rect: Rect2, align: HorizontalAlignment, text := "") -> Label:
	var label := Label.new()
	label.theme_type_variation = variation
	label.horizontal_alignment = align
	label.text = text
	_place(label, rect)
	return label


func _place(control: Control, rect: Rect2) -> void:
	control.position = rect.position
	control.size = rect.size
	control.mouse_filter = MOUSE_FILTER_IGNORE
	if control.get_parent() == null:
		add_child(control)
