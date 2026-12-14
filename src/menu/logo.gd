class_name Logo
extends Control
## The logo, "Bust the Brick": "BUST THE " in cyan and "BRIC" in brick pink, italic Jersey 10, then a drawn K. Its
## stem is a 1 HP brick the size of the font's I (2 x 10 font pixels: 1 u wide, 5 u tall), its arms the ball's path
## bouncing off the stem's right face and ending in the ball. Around the K, option E of the owner's logo canvas, the
## milestone (plan/017-mockup), set moving (plan/019): square shockwaves of fire behind the word keep coming small
## out of the stem's face and growing as they fade, the break's pink squares keep flying back up the arm the ball
## came down and fire squares all round, and the whole logo slowly grows and shrinks. The K's path stays still.
## Every period divides LOOP, so the motion repeats exactly and its last frame runs into its first (motion()).
const LOGO_SIZE := 150  ## Jersey 10, through UiTheme.number_size: 149, so a font pixel is 8 px and u is 16
const LOGO_MID := 216  ## the y of the middle of the capitals
const ITALIC := 10.0  ## degrees of lean. The text and the K lean; the shockwaves and the thrown squares stay square
const FLARE := 8.0  ## the stem is lit this much, twice a brick: the break's flare
## The ball's path in u from the K's top left, the ball first. After the ball each square is a little smaller and
## dimmer than the one before (PATH_SIDE, PATH_SHOW, from the ball to the last); the ball is BALL_SIDE u and lit.
const PATH: Array[Vector2] = [Vector2(3.42, 4.42), Vector2(3, 4), Vector2(2.5, 3.5), Vector2(2, 3), Vector2(1.5, 2.5),
		Vector2(2, 2), Vector2(2.5, 1.5), Vector2(3, 1), Vector2(3.5, 0.5)]
const BALL_SIDE := 1.15
const PATH_SIDE := Vector2(1.06, 0.9)  ## u
const PATH_SHOW := Vector2(0.95, 0.65)  ## the share of white that shows
const K_WIDE := 4.1  ## u: the K's box, from the stem to the ball's far side
## The thrown squares, each from the stem's face: count, angle and spread (radians, 0 right, up negative), distance
## and side in u (from, to), and colours. The break's pink back up the arm, then fire all round.
const THROWS: Array[Array] = [[4, -0.4 * PI, 1.2, Vector2(2.6, 5.5), Vector2(0.45, 0.62), [Palette.BRICK]],
		[7, 0.0, 6.28, Vector2(3.6, 6), Vector2(0.4, 0.6), Palette.HEAT]]
const SEED := 7  ## the canvas's. Each square's flight is picked by a random seeded by it, its slot and its flight
const LOOP := 24.0  ## s: the whole motion repeats this often; each period below divides it
const PULSE_TIME := 12.0  ## s: the whole logo grows and shrinks once, about the middle of its line
const PULSE := 0.03  ## the share it grows and shrinks by
## The shockwaves: a new one every WAVE_EVERY s at the stem's face, growing over WAVE_LIFE s from WAVE_SIDE.x to .y u
## (slowing as it goes), its line thinning from WAVE_LINE.x to .y u and its fire going from the 2nd heat stop to the
## 3rd. Each fades, dimming first and then turning see-through (docs/art.md, "Fading").
const WAVE_EVERY := 4.0
const WAVE_LIFE := 12.0
const WAVE_SIDE := Vector2(2, 11)
const WAVE_LINE := Vector2(0.36, 0.2)
## Each thrown square flies for THROW_LIFE s, from THROW_FROM of its distance out to all of it (slowing as it goes),
## fading as a shockwave does, and then its slot throws a new one. The slots of a kind start evenly through a flight.
const THROW_LIFE := 8.0
const THROW_FROM := 0.3

const STACK := 7.0  ## u: stacked, how far "BUST THE" sits above "BRIC" (capitals are 5 u, so a 2 u gap)

## It fills its parent. The main menu plays it; the brand renders (tests/renders/logo.gd) hold it still at a time,
## and may draw the mark alone (the K and its effect without the words) or the words on two lines, for tall formats.

var time := 0.0  ## s into the loop
var playing := true  ## time runs; off, the logo holds still at `time`
var words := true  ## off, the K alone
var stacked := false  ## "BUST THE" over "BRIC" and the K, each line centred


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)  # offsets too: added to a parent already sized, it would stay 0 x 0
	mouse_filter = MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if playing:
		time = fmod(time + delta, LOOP)
		queue_redraw()


func _draw() -> void:
	var font := UiTheme.numbers()
	var px := UiTheme.number_size(LOGO_SIZE)
	var u := 2 * px / UiTheme.JERSEY_PIXEL
	var stack := STACK * u if stacked and words else 0.0
	var first := ("BUST THE" if stack > 0 else "BUST THE ") if words else ""
	var first_wide := font.get_string_size(first, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var wide := font.get_string_size("BRIC" if stack > 0 else first + "BRIC", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x \
			if words else 0.0
	var left := roundf((size.x - wide - K_WIDE * u) / 2)
	# The logo's frame: y 0 is the middle of the capitals (of the lower line), and it leans ITALIC degrees about that
	# line. A line `stack` above it leans that much further right, so it starts that much further left to centre.
	var lean := Transform2D(Vector2.RIGHT, Vector2(-tan(deg_to_rad(ITALIC)), 1), Vector2(0, LOGO_MID))
	var first_left := roundf((size.x - first_wide) / 2 - tan(deg_to_rad(ITALIC)) * stack) if stack > 0 else left
	var k := Vector2(left + wide, -2.5 * u)  ## the K's top left, in the logo's frame
	var face := lean * (k + Vector2(u, 2.5 * u))  ## the middle of the stem's right face, on screen

	var m := motion(time)
	var breath: float = m[0]
	var pulse := Transform2D(0, Vector2.ONE * breath, 0, Vector2(size.x / 2, LOGO_MID - stack / 2) * (1 - breath))
	draw_set_transform_matrix(pulse)
	for p: float in m[1]:
		var side := lerpf(WAVE_SIDE.x, WAVE_SIDE.y, 1 - (1 - p) * (1 - p)) * u
		draw_rect(Rect2(face - Vector2.ONE * side / 2, Vector2.ONE * side),
				_faded(Palette.HEAT[1].lerp(Palette.HEAT[2], p), Palette.LIT * (1 - p)), false,
				lerpf(WAVE_LINE.x, WAVE_LINE.y, p) * u)

	draw_set_transform_matrix(pulse * lean)
	draw_string(font, Vector2(first_left, 2.5 * u - stack), first, HORIZONTAL_ALIGNMENT_LEFT, -1, px,
			Palette.lit(Palette.PLAYER))
	draw_string(font, Vector2(left if stack > 0 else left + first_wide, 2.5 * u), "BRIC" if words else "",
			HORIZONTAL_ALIGNMENT_LEFT, -1, px, Palette.lit(Palette.BRICK))
	draw_rect(Rect2(k, Vector2(1, 5) * u), Palette.lit(Palette.BRICK, FLARE))

	draw_set_transform_matrix(pulse)
	for square: Array in m[2]:
		var side: Vector2 = Vector2.ONE * square[1] * u
		var rect := Rect2(face + square[0] * u - side / 2, side)
		draw_rect(rect.grow(Fx.RIM), _faded(Palette.BASE, minf(square[3], 1)))
		draw_rect(rect, _faded(square[2], square[3]))

	draw_set_transform_matrix(pulse * lean)  # the path last, so nothing covers the ball
	for i in range(PATH.size() - 1, -1, -1):
		var t := i / float(PATH.size() - 1)
		var side := (BALL_SIDE if i == 0 else lerpf(PATH_SIDE.x, PATH_SIDE.y, t)) * u
		var colour := Palette.lit(Palette.BALL, Palette.LIT_BALL) if i == 0 \
				else Color(Palette.BALL, pow(lerpf(PATH_SHOW.x, PATH_SHOW.y, t), Fx.SCREEN_GAMMA))
		draw_rect(Rect2(k + PATH[i] * u - Vector2.ONE * side / 2, Vector2.ONE * side), colour)
	draw_set_transform_matrix(Transform2D.IDENTITY)


## The logo's motion `t` s into its loop: the pulse's scale, each shockwave's age (0 new, 1 gone), and each thrown
## square as [its centre from the stem's face in u, its side in u, its colour, its strength]. It depends on `t` alone,
## and motion(t + LOOP) is motion(t).
static func motion(t: float) -> Array:
	var waves: Array[float] = []
	for i in int(WAVE_LIFE / WAVE_EVERY):
		waves.append(fposmod(t - i * WAVE_EVERY, WAVE_LIFE) / WAVE_LIFE)
	var squares: Array[Array] = []
	var rng := RandomNumberGenerator.new()
	for j in THROWS.size():
		var throw: Array = THROWS[j]
		var colours: Array = throw[5]
		for i in throw[0]:
			var flights: float = t / THROW_LIFE + float(i) / throw[0]
			var p := flights - floorf(flights)
			rng.seed = hash([SEED, j, i, posmod(floori(flights), int(LOOP / THROW_LIFE))])
			var angle: float = throw[1] + (rng.randf() - 0.5) * throw[2]
			var far: float = lerpf(throw[3].x, throw[3].y, rng.randf()) * lerpf(THROW_FROM, 1, 1 - (1 - p) * (1 - p))
			squares.append([Vector2.from_angle(angle) * far, lerpf(throw[4].x, throw[4].y, rng.randf()),
					colours[i % colours.size()], Palette.LIT * (1 - p)])
	return [1 + PULSE * sin(TAU * t / PULSE_TIME), waves, squares]


## `colour` lit at `strength`: over 1 it glows less, under 1 it turns see-through, showing that share on screen
## (docs/art.md, "Fading").
static func _faded(colour: Color, strength: float) -> Color:
	return Color(Palette.lit(colour, maxf(strength, 1)), pow(minf(strength, 1), Fx.SCREEN_GAMMA))
