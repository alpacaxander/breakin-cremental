extends Control
## The main menu (docs/design/overview.md, "Flow"): the logo, Play (Setup of the highest level unlocked; Esc there
## leads to the upgrades), Settings and Exit, a row with Wishlist and Feedback (Links; each hidden while its URL is
## empty), in front of an empty arena
## drawn like the game's: walls, a paddle on the left with the ball resting by it, bricks at the back. It is the one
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
## brick already broken.
const BRICK_HP: Array[int] = [1, 2, 3]
const MISSING: Array[int] = [2, 3, 7]
const PADDLE := Rect2(40, 364, 12, 96)  ## level with Play
const STRIPE := 4
const BALL := 12
const BALL_GAP := 48  ## from the paddle's stripe, as in Setup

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


func _draw() -> void:
	var bottom := size.y - WALL_TOP
	draw_rect(Rect2(0, WALL_TOP, BACK_WALL + WALL, WALL), Palette.WALL)
	draw_rect(Rect2(0, bottom - WALL, BACK_WALL + WALL, WALL), Palette.WALL)
	draw_rect(Rect2(BACK_WALL, WALL_TOP, WALL, bottom - WALL_TOP), Palette.WALL)
	var count := floori((bottom - WALL_TOP - 2 * WALL) / BRICK.y)
	var top := WALL_TOP + WALL + (bottom - WALL_TOP - 2 * WALL - count * BRICK.y) / 2
	for c in BRICK_HP.size():
		var x := BACK_WALL - (BRICK_HP.size() - c) * BRICK.x
		for r in count:
			if c == 0 and r in MISSING:
				continue
			draw_rect(Rect2(Vector2(x, top + r * BRICK.y) + Vector2.ONE, BRICK - Vector2(2, 2)),
					Palette.lit(Palette.hp(BRICK_HP[c])))

	draw_rect(PADDLE, Palette.PADDLE)
	draw_rect(Rect2(PADDLE.end.x - STRIPE, PADDLE.position.y, STRIPE, PADDLE.size.y), Palette.lit(Palette.PLAYER))
	var centre := PADDLE.get_center().y
	draw_rect(Rect2(PADDLE.end.x + BALL_GAP, centre - BALL / 2.0, BALL, BALL), Palette.lit(Palette.BALL, Palette.LIT_BALL))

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
