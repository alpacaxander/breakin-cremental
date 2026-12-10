extends Control
## The main menu (docs/design/overview.md, "Flow"): the logo, Play (Setup of the highest level unlocked; Esc there
## leads to the upgrades), Settings and Exit, a row with Wishlist and Feedback (Links; each hidden while its URL is
## empty), in front of an arena
## drawn like the game's that plays itself forever: walls, a paddle on the left that never misses, the ball and
## bricks at the back. When the front column is broken the others slide toward the paddle and a new one comes in
## from the back wall. Only the ball, the paddle and the bricks: no sim, no sound, no effects. It is the one
## screen with no way back, so Esc does nothing here. The version (application/config/version) sits small in the
## bottom-left corner, so a report can be placed. Focus starts on Play; the arrow keys, the mouse and Enter
## work it, and the focused button is the filled one (UiTheme.selection).

## The logo, "Bust the Brick": "BUST THE " in cyan and "BRIC" in brick pink, italic Jersey 10, then a drawn K. Its
## stem is a 1 HP brick the size of the font's I (2 x 10 font pixels: 1 u wide, 5 u tall), its arms the ball's path
## bouncing off the stem's right face and ending in the ball. Around the K, held still, option E of the owner's logo
## canvas, the milestone: two square shockwaves of fire behind the word, centred on the stem's face, the break's
## pink squares thrown back up the arm the ball came down, and fire squares thrown all round (plan/017-mockup).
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
## The shockwaves, outer first: side and line in u, the HEAT stop, and the share that shows.
const WAVES: Array[Array] = [[9.2, 0.24, 2, 0.6], [6.5, 0.32, 1, 0.85]]
## The thrown squares, each from the stem's face: count, angle and spread (radians, 0 right, up negative), distance
## and side in u (from, to), and colours. The break's pink back up the arm, then fire all round.
const THROWS: Array[Array] = [[8, -0.4 * PI, 1.2, Vector2(2.6, 5.5), Vector2(0.45, 0.62), [Palette.HP[0]]],
		[14, 0.0, 6.28, Vector2(3.6, 6), Vector2(0.4, 0.6), Palette.HEAT]]
const SEED := 7  ## the canvas's, so the squares land where the owner saw them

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
const PADDLE_SPEED := 600.0  ## px/s, the game's. Faster than the ball ever moves along y, so it never misses
const MAX_ANGLE := 45.0  ## degrees from horizontal off the paddle's very end, as in the game
const SLIDE := 0.4  ## seconds for the columns to slide one column toward the paddle
const STEP := 4.0  ## px: the ball moves at most this far between collision checks, well under a brick's 16

var _cols: Array[Array] = []  ## each column's HP by row, front first; 0 is broken
var _hp := BRICK_HP.duplicate()  ## each column's HP when it came in
var _shift := 0.0  ## px the columns still have to slide toward the paddle
var _ball := Vector2(PADDLE.end.x + BALL_GAP + BALL / 2.0, PADDLE.get_center().y)
var _vel := Vector2.from_angle(deg_to_rad(-30)) * SPEED
var _paddle := PADDLE.position.y  ## the paddle's top
var _aim := 0.0  ## px from the paddle's centre it means to meet the ball at, picked anew on each return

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


func _process(delta: float) -> void:
	_shift = move_toward(_shift, 0, BRICK.x / SLIDE * delta)
	if _shift == 0 and not _cols[0].any(func(hp: int) -> bool: return hp > 0):
		_cols.pop_front()
		_hp.push_back(_hp.pop_front())
		_cols.append(_column(_hp[-1]))
		_shift = BRICK.x
	var top := clampf(_ball.y - _aim - PADDLE.size.y / 2, WALL_TOP + WALL, size.y - WALL_TOP - WALL - PADDLE.size.y)
	_paddle = move_toward(_paddle, top, PADDLE_SPEED * delta)
	var steps := ceili(SPEED * delta / STEP)
	for i in steps:
		_move(_vel * delta / steps)
	queue_redraw()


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
				_cols[c][r] -= 1
				_vel[axis] = -_vel[axis]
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


func _draw() -> void:
	var bottom := size.y - WALL_TOP
	draw_rect(Rect2(0, WALL_TOP, BACK_WALL + WALL, WALL), Palette.WALL)
	draw_rect(Rect2(0, bottom - WALL, BACK_WALL + WALL, WALL), Palette.WALL)
	draw_rect(Rect2(BACK_WALL, WALL_TOP, WALL, bottom - WALL_TOP), Palette.WALL)
	for c in _cols.size():
		for r in _cols[c].size():
			if _cols[c][r] > 0:  # a column coming in shows only in front of the back wall
				draw_rect(_cell(c, r).grow(-1).intersection(Rect2(0, 0, BACK_WALL, size.y)),
						Palette.lit(Palette.hp(_cols[c][r])))

	var paddle := Rect2(PADDLE.position.x, _paddle, PADDLE.size.x, PADDLE.size.y)
	draw_rect(paddle, Palette.PADDLE)
	draw_rect(Rect2(paddle.end.x - STRIPE, paddle.position.y, STRIPE, paddle.size.y), Palette.lit(Palette.PLAYER))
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

	for wave in WAVES:
		var side: float = wave[0] * u
		draw_rect(Rect2(face - Vector2.ONE * side / 2, Vector2.ONE * side),
				Color(Palette.lit(Palette.HEAT[wave[2]]), pow(wave[3], Fx.SCREEN_GAMMA)), false, wave[1] * u)

	draw_set_transform_matrix(lean)
	draw_string(font, Vector2(left, 2.5 * u), first, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Palette.lit(Palette.PLAYER))
	draw_string(font, Vector2(left + first_wide, 2.5 * u), "BRIC", HORIZONTAL_ALIGNMENT_LEFT, -1, px,
			Palette.lit(Palette.hp(1)))
	draw_rect(Rect2(k, Vector2(1, 5) * u), Palette.lit(Palette.hp(1), FLARE))
	draw_set_transform_matrix(Transform2D.IDENTITY)

	var state := SEED
	for throw in THROWS:
		var colours: Array = throw[5]
		for i in throw[0]:
			var r: Array[float] = []  # Park-Miller, as the canvas draws them: the angle, the distance, then the side
			for _n in 3:
				state = state * 16807 % 2147483647
				r.append(state / 2147483647.0)
			var angle: float = throw[1] + (r[0] - 0.5) * throw[2]
			var at: Vector2 = face + Vector2.from_angle(angle) * lerpf(throw[3].x, throw[3].y, r[1]) * u
			var side := Vector2.ONE * lerpf(throw[4].x, throw[4].y, r[2]) * u
			var square := Rect2(at - side / 2, side)
			draw_rect(square.grow(Fx.RIM), Palette.BASE)
			draw_rect(square, Palette.lit(colours[i % colours.size()]))

	draw_set_transform_matrix(lean)  # the path last, so nothing covers the ball
	for i in range(PATH.size() - 1, -1, -1):
		var t := i / float(PATH.size() - 1)
		var side := (BALL_SIDE if i == 0 else lerpf(PATH_SIDE.x, PATH_SIDE.y, t)) * u
		var colour := Palette.lit(Palette.BALL, Palette.LIT_BALL) if i == 0 \
				else Color(Palette.BALL, pow(lerpf(PATH_SHOW.x, PATH_SHOW.y, t), Fx.SCREEN_GAMMA))
		draw_rect(Rect2(k + PATH[i] * u - Vector2.ONE * side / 2, Vector2.ONE * side), colour)
	draw_set_transform_matrix(Transform2D.IDENTITY)
