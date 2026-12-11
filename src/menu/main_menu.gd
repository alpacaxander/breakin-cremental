extends Control
## The main menu (docs/design/overview.md, "Flow"): the logo, Play (Setup of the highest level unlocked; Esc there
## leads to the upgrades), Settings and Exit, a row with Wishlist and Feedback (Links; each hidden while its URL is
## empty), in front of an arena
## drawn like the game's that plays itself forever: walls, a paddle on the left that never misses, the ball and
## bricks at the back. When the front column is broken the others slide toward the paddle and a new one comes in
## from the back wall. Only the ball, the paddle and the bricks, with the game's effects for a brick hit or broken
## and the paddle's return, set off on Fx's own pieces (no sim, no sound, no combo, shake, freeze or bloom
## flash). It is the one screen with no way back, so Esc does nothing here. The version (application/config/version) sits small in the
## bottom-left corner, so a report can be placed. Focus starts on Play; the arrow keys, the mouse and Enter
## work it, and the focused button is the filled one (UiTheme.selection).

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
const THROWS: Array[Array] = [[4, -0.4 * PI, 1.2, Vector2(2.6, 5.5), Vector2(0.45, 0.62), [Palette.HP[0]]],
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

const WALL_TOP := 24  ## the arena's top wall; the bottom one mirrors it
const WALL := 6
const BACK_WALL := 1250
const BRICK := Vector2(16, 64)  ## a grid cell, as in the game. Drawn 1 px smaller on every side
## The columns of bricks in front of the back wall, front first, by HP. A row listed in MISSING is a front
## brick already broken at the start. A new column takes the HP of the one that left, so they cycle 1, 2, 3.
const BRICK_HP: Array[int] = [1, 2, 3]
const MISSING: Array[int] = [2, 3, 7]
const PADDLE := Rect2(40, 364, 12, 96)  ## where it starts, level with Play; then it moves along y
const STRIPE := 4
const BALL := 12
const BALL_GAP := 48  ## from the paddle's stripe, as in Setup, where the ball starts
const SPEED := 400.0  ## px/s, the ball's: a little under the game's 500, for a calm background
const PADDLE_SPEED := 600.0  ## px/s, the game's, at most. It heads for where the ball will meet its line
const PADDLE_ACCEL := 1500.0  ## px/s², speeding up and slowing down: no jolt, and still there seconds early
const PADDLE_EASE := 8.0  ## /s: near its stop it goes this many times the distance left a second
const MAX_ANGLE := 45.0  ## degrees from horizontal off the paddle's very end, as in the game
const SLIDE := 0.4  ## seconds for the columns to slide one column toward the paddle
const STEP := 4.0  ## px: the ball moves at most this far between collision checks, well under a brick's 16

var _cols: Array[Array] = []  ## each column's HP by row, front first; 0 is broken
var _hp := BRICK_HP.duplicate()  ## each column's HP when it came in
var _shift := 0.0  ## px the columns still have to slide toward the paddle
var _ball := Vector2(PADDLE.end.x + BALL_GAP + BALL / 2.0, PADDLE.get_center().y)
var _vel := Vector2.from_angle(deg_to_rad(-30)) * SPEED
var _paddle := PADDLE.position.y  ## the paddle's top
var _paddle_speed := 0.0  ## px/s along y, down positive
var _aim := 0.0  ## px from the paddle's centre it means to meet the ball at, picked anew on each return
var _fx := Fx.new()
var _board := Node2D.new()  ## the walls, the bricks and the paddle, under Fx's squares as the game's are
var _time := 0.0  ## s into the logo's loop

@onready var _play: Button = %Play


func _ready() -> void:
	(%Version as Label).text = "v" + str(ProjectSettings.get_setting("application/config/version"))
	_play.pressed.connect(func() -> void: Main.show_level(mini(Progress.unlocked, Progress.level_count)))
	(%Settings as Button).pressed.connect(Main.show_settings)
	(%Exit as Button).pressed.connect(Main.quit)
	Links.wire(%Wishlist, Links.WISHLIST_URL)
	Links.wire(%Feedback, Links.FEEDBACK_URL)
	UiTheme.selection($Buttons.get_children() + $Links.get_children())
	_play.grab_focus()
	for hp in BRICK_HP:
		_cols.append(_column(hp))
	for r in MISSING:
		_cols[0][r] = 0
	# The game's layers (fx.gd, "THE SEAM"): the board at 10 and Fx's about it, all over Main's backdrop (0). The
	# menu itself draws the ball and the logo at 20, as the game's balls, with its buttons over them.
	z_index = 20
	_fx.z_index = -20
	_board.z_index = -10
	_board.draw.connect(_draw_board)
	add_child(_fx)
	add_child(_board)
	_fx.alone(Rect2(0, WALL_TOP + WALL, BACK_WALL, size.y - 2 * (WALL_TOP + WALL)))


func _process(delta: float) -> void:
	_time = fmod(_time + delta, LOOP)
	_shift = move_toward(_shift, 0, BRICK.x / SLIDE * delta)
	if _shift == 0 and not _cols[0].any(func(hp: int) -> bool: return hp > 0):
		_cols.pop_front()
		_hp.push_back(_hp.pop_front())
		_cols.append(_column(_hp[-1]))
		_shift = BRICK.x
	# The paddle heads for where the ball will meet its line, speeding up and slowing down to stop there (as fast
	# as it can still brake, easing in over the last few px). It jolted when it copied the ball's y: turning at once
	# as the ball bounced off a wall, and leaping at full speed to each new aim.
	var to := clampf(_meet() - _aim - PADDLE.size.y / 2, WALL_TOP + WALL, size.y - WALL_TOP - WALL - PADDLE.size.y) - _paddle
	var want: float = signf(to) * min(sqrt(2 * PADDLE_ACCEL * absf(to)), PADDLE_EASE * absf(to), PADDLE_SPEED)
	_paddle_speed = move_toward(_paddle_speed, want, PADDLE_ACCEL * delta)
	_paddle += _paddle_speed * delta
	var steps := ceili(SPEED * delta / STEP)
	for i in steps:
		_move(_vel * delta / steps)
	queue_redraw()
	_board.queue_redraw()


## The y the ball's centre will be at when it next reaches the paddle's line, with only the walls in its way:
## heading out, it goes to the back wall and back. Recomputed each frame, so a brick that turns it is caught up.
func _meet() -> float:
	var half := BALL / 2.0
	var line := PADDLE.end.x + half
	var way := _ball.x - line if _vel.x < 0 else 2 * (BACK_WALL - half) - _ball.x - line
	var low := WALL_TOP + WALL + half
	return low + pingpong(_ball.y - low + _vel.y * way / absf(_vel.x), size.y - 2 * low)


## Moves the ball one axis at a time and bounces it off what it meets. A brick counts only while the ball heads
## into it, so a ball that a sliding brick catches up with goes on out of it.
func _move(by: Vector2) -> void:
	var half := BALL / 2.0
	_ball.x += by.x
	if _ball.x - half <= PADDLE.end.x and _vel.x < 0:  # ponytail: the paddle's whole line returns the ball, so it can't miss
		_ball.x = PADDLE.end.x + half
		var off := clampf((_ball.y - _paddle - PADDLE.size.y / 2) / (PADDLE.size.y / 2 + half), -1, 1)
		_vel = Vector2.from_angle(deg_to_rad(off * MAX_ANGLE)) * SPEED
		_aim = randf_range(-0.8, 0.8) * PADDLE.size.y / 2
		_fx._paddle_hit(_ball - Vector2(half, 0), _vel.normalized())
	elif _ball.x + half >= BACK_WALL and _vel.x > 0:
		_ball.x = BACK_WALL - half
		_vel.x = -_vel.x
	else:
		_hit(0)
	_ball.y += by.y
	if (_ball.y - half <= WALL_TOP + WALL and _vel.y < 0) or (_ball.y + half >= size.y - WALL_TOP - WALL and _vel.y > 0):
		_ball.y = clampf(_ball.y, WALL_TOP + WALL + half, size.y - WALL_TOP - WALL - half)
		_vel.y = -_vel.y
	else:
		_hit(1)


## Bounces the ball along `axis` (0 x, 1 y) off the first brick it heads into, which loses 1 HP.
func _hit(axis: int) -> void:
	var ball := Rect2(_ball - Vector2.ONE * BALL / 2.0, Vector2.ONE * BALL)
	for c in _cols.size():
		for r in _cols[c].size():
			var cell := _cell(c, r)
			if _cols[c][r] > 0 and cell.intersects(ball) and signf(cell.get_center()[axis] - _ball[axis]) == signf(_vel[axis]):
				var was := _vel.normalized()
				_cols[c][r] -= 1
				_vel[axis] = -_vel[axis]
				# The game's pictures, as Fx._on_brick_hit and _on_brick_broken draw a plain brick a ball hit with
				# no combo running.
				var rect := cell.grow(-1)
				var colour := Palette.hp(_cols[c][r])
				if _cols[c][r] > 0:  # chips off the face it hit, and the brick's flash
					var at := _ball.clamp(rect.position, rect.end)
					_fx._ask(Rect2(at, Vector2.ZERO), colour, at.direction_to(_ball), Fx.HIT_SPARKS, Fx.HIT_THROW)
					_fx._pulse(rect, colour, Fx.HIT_POP, Fx.HIT_POP_TIME)
				else:  # squares thrown back out with the ball, and the brick filled once more as it goes
					_fx._ask(rect, colour, -was, Fx.BREAK_SPARKS, Fx.BREAK_THROW)
					_fx._pulse(rect, colour, Fx.BREAK_POP, Fx.BREAK_POP_TIME)
				return


func _column(hp: int) -> Array[int]:
	var col: Array[int] = []
	col.resize(_rows())
	col.fill(hp)
	return col


func _rows() -> int:
	return floori((size.y - 2 * WALL_TOP - 2 * WALL) / BRICK.y)


func _cell(c: int, r: int) -> Rect2:
	var top := WALL_TOP + WALL + (size.y - 2 * WALL_TOP - 2 * WALL - _rows() * BRICK.y) / 2
	return Rect2(BACK_WALL - (_cols.size() - c) * BRICK.x + _shift, top + r * BRICK.y, BRICK.x, BRICK.y)


func _draw_board() -> void:
	var bottom := size.y - WALL_TOP
	_board.draw_rect(Rect2(0, WALL_TOP, BACK_WALL + WALL, WALL), Palette.WALL)
	_board.draw_rect(Rect2(0, bottom - WALL, BACK_WALL + WALL, WALL), Palette.WALL)
	_board.draw_rect(Rect2(BACK_WALL, WALL_TOP, WALL, bottom - WALL_TOP), Palette.WALL)
	for c in _cols.size():
		for r in _cols[c].size():
			if _cols[c][r] > 0:  # a column coming in shows only in front of the back wall
				_board.draw_rect(_cell(c, r).grow(-1).intersection(Rect2(0, 0, BACK_WALL, size.y)),
						Palette.lit(Palette.hp(_cols[c][r])))
	var paddle := Rect2(PADDLE.position.x, _paddle, PADDLE.size.x, PADDLE.size.y)
	_board.draw_rect(paddle, Palette.PADDLE)
	_board.draw_rect(Rect2(paddle.end.x - STRIPE, paddle.position.y, STRIPE, paddle.size.y), Palette.lit(Palette.PLAYER))


func _draw() -> void:
	draw_rect(Rect2(_ball - Vector2.ONE * BALL / 2.0, Vector2.ONE * BALL), Palette.lit(Palette.BALL, Palette.LIT_BALL))
	_draw_logo()


func _draw_logo() -> void:
	var font := UiTheme.numbers()
	var px := UiTheme.number_size(LOGO_SIZE)
	var u := 2 * px / UiTheme.JERSEY_PIXEL
	var first := "BUST THE "
	var first_wide := font.get_string_size(first, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var wide := font.get_string_size(first + "BRIC", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var left := roundf((size.x - wide - K_WIDE * u) / 2)
	# The logo's frame: y 0 is the middle of the capitals, and it leans ITALIC degrees about that line.
	var lean := Transform2D(Vector2.RIGHT, Vector2(-tan(deg_to_rad(ITALIC)), 1), Vector2(0, LOGO_MID))
	var k := Vector2(left + wide, -2.5 * u)  ## the K's top left, in the logo's frame
	var face := lean * (k + Vector2(u, 2.5 * u))  ## the middle of the stem's right face, on screen

	var m := motion(_time)
	var breath: float = m[0]
	var pulse := Transform2D(0, Vector2.ONE * breath, 0, Vector2(size.x / 2, LOGO_MID) * (1 - breath))
	draw_set_transform_matrix(pulse)
	for p: float in m[1]:
		var side := lerpf(WAVE_SIDE.x, WAVE_SIDE.y, 1 - (1 - p) * (1 - p)) * u
		draw_rect(Rect2(face - Vector2.ONE * side / 2, Vector2.ONE * side),
				_faded(Palette.HEAT[1].lerp(Palette.HEAT[2], p), Palette.LIT * (1 - p)), false,
				lerpf(WAVE_LINE.x, WAVE_LINE.y, p) * u)

	draw_set_transform_matrix(pulse * lean)
	draw_string(font, Vector2(left, 2.5 * u), first, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Palette.lit(Palette.PLAYER))
	draw_string(font, Vector2(left + first_wide, 2.5 * u), "BRIC", HORIZONTAL_ALIGNMENT_LEFT, -1, px,
			Palette.lit(Palette.hp(1)))
	draw_rect(Rect2(k, Vector2(1, 5) * u), Palette.lit(Palette.hp(1), FLARE))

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
