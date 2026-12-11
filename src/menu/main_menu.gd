extends Control
## The main menu (docs/design/overview.md, "Flow"): the logo, Play (Setup of the highest level unlocked; Esc there
## leads to the upgrades), Settings and Exit, a row with Wishlist and Feedback (Links; each hidden while its URL is
## empty), in front of an arena that plays itself forever: a real round of the game (see ORIGIN) with only the
## ball, the paddle and the bricks, and the game's effects for a brick hit or broken and the paddle's return, set
## off on Fx's own pieces (no sound, no combo, shake, freeze or bloom flash). It is the one screen with no way
## back, so Esc does nothing here. The version (application/config/version) sits small in the
## bottom-left corner, so a report can be placed. Focus starts on Play; the arrow keys, the mouse and Enter
## work it, and the focused button is the filled one (UiTheme.selection).

## The arena behind the logo is a real Round (src/sim/): the ball, the paddle and the bricks follow the game's own
## rules, on the base numbers of balance.tres with no upgrade (Progress.balance, never Progress.snapshot()). It sits
## where the level screen's arena does: the grid at ORIGIN, at zoom 1. Its board is a moving level: columns of
## bricks in front of the back wall, COLUMNS HP from the front, that step one column toward the paddle every
## STEP_EVERY s while the same columns keep coming in from behind the back wall (Board.repeat). The paddle chases
## a target of its own, as the game's chases the mouse, which heads for where the ball will meet its line. When the
## round ends (a ball lost) or no brick is left in view, a new one starts.
const ORIGIN := Vector2(154, 110)  ## the grid's top left on screen, as on the level screen (Board)
const ROWS := 16  ## zoom 1: a unit is a screen pixel
const COLUMNS: Array[int] = [1, 2, 3]  ## the HP of the columns in front of the back wall, front first
const STEP_EVERY := 30.0  ## s between the columns' steps toward the paddle: the ball keeps them in the back quarter or so
const SLIDE := 0.4  ## s the picture of a step takes to slide in
const WALL := 6  ## px, drawn outside the field
const STRIPE := 4
const TARGET_ACCEL := 1500.0  ## units/s²: the target speeds up and slows down, so the paddle following it never jolts
const TARGET_EASE := 8.0  ## /s: near its stop the target goes this many times the distance left a second

var round: Round
var _target := 0.0  ## the paddle's target along y, in units: what the mouse is in the game
var _target_speed := 0.0  ## units/s along y, down positive
var _aim := 0.0  ## units from the paddle's centre it means to meet the ball at, picked anew on each return
var _shift := 0.0  ## units the bricks' picture still has to slide toward the paddle
var _fx := Fx.new()
var _arena := Node2D.new()  ## at ORIGIN, drawing in units: the walls, the bricks and the paddle, under Fx's squares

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
	# The game's layers (fx.gd, "THE SEAM"): the arena at 10 and Fx's about it, all over Main's backdrop (0). The
	# menu itself draws the ball and the logo at 20, as the game's balls, with its buttons over them.
	z_index = 20
	_arena.z_index = -10
	_arena.position = ORIGIN
	_fx.z_index = -10  # inside the arena: 0
	_arena.draw.connect(_draw_arena)
	add_child(_arena)
	_arena.add_child(_fx)
	_new_round()
	_fx.alone(round.board.field())
	var logo := Logo.new()  # src/menu/logo.gd
	add_child(logo)
	move_child(logo, 0)  # under the buttons


## A fresh round on the menu's board, launched at once.
func _new_round() -> void:
	var board := Board.new(ROWS)
	var move := LevelMove.new()
	move.first = STEP_EVERY
	move.every = STEP_EVERY
	board.moves.append(move)
	board.repeat = COLUMNS.size()
	for c in COLUMNS.size():
		for r in ROWS / 2:
			var brick := Brick.new(COLUMNS[c])
			brick.group = 0
			board.bricks[Vector2i(board.cols - COLUMNS.size() + c, r)] = brick
	var stats := Progress.balance.copy()
	stats.round_time = INF  # ponytail: the timer never ends it; the round ends only as a ball is lost
	round = Round.new(board, null, stats, randi())
	round.brick_hit.connect(_on_brick_hit)
	round.brick_broken.connect(_on_brick_broken)
	round.ball_bounced.connect(_on_ball_bounced)
	round.shifted.connect(func(_cells: Array[Vector2i], _items: Array[Layout.Item], columns: int) -> void:
		_shift += columns * Board.BRICK.x)
	_target = round.paddle.y
	_target_speed = 0.0
	_shift = 0.0
	round.hold()
	round.launch()


func _physics_process(delta: float) -> void:
	# The target heads for where the ball will meet the paddle's line, speeding up and slowing down to stop there
	# (as fast as it can still brake, easing in over the last few units). The paddle follows it at the game's
	# paddle speed; the target is never faster, so the paddle is where it is.
	var half := round.paddle.length / 2
	var to := clampf(_meet() - _aim, half, round.board.size().y - half) - _target
	var want: float = signf(to) * min(sqrt(2 * TARGET_ACCEL * absf(to)), TARGET_EASE * absf(to), round.stats.paddle_speed)
	_target_speed = move_toward(_target_speed, want, TARGET_ACCEL * delta)
	_target += _target_speed * delta
	round.step(delta, _target)
	if round.over or not round.board.bricks.keys().any(round.board.has_cell):
		_new_round()


func _process(delta: float) -> void:
	_shift = move_toward(_shift, 0, Board.BRICK.x / SLIDE * delta)
	queue_redraw()
	_arena.queue_redraw()


## The y the ball's centre will be at when it next reaches the paddle's face, with only the walls in its way:
## heading out, it goes to the back wall and back. Recomputed each step, so a brick that turns it is caught up.
func _meet() -> float:
	if round.balls.is_empty():
		return _target
	var ball := round.balls[0]
	var half := ball.size / 2
	var line := round.paddle.x + half
	var back := round.board.size().x - half
	var way := ball.pos.x - line if ball.dir.x < 0 else 2 * back - ball.pos.x - line
	return half + pingpong(ball.pos.y - half + ball.dir.y * way / absf(ball.dir.x), round.board.size().y - 2 * half)


# The game's pictures, as Fx._on_brick_hit, _on_brick_broken and _on_ball_bounced draw a plain brick a ball hit and
# the paddle's return, with no combo running.
func _on_brick_hit(cell: Vector2i, _hp_left: int, _cause: Round.Cause) -> void:
	var rect := round.board.cell_rect(cell).grow(-1)
	var colour := Palette.brick(round.board.brick(cell))
	var at := round.balls[0].pos.clamp(rect.position, rect.end)  # chips off the face it hit, and the brick's flash
	_fx._ask(Rect2(at, Vector2.ZERO), colour, at.direction_to(round.balls[0].pos), Fx.HIT_SPARKS, Fx.HIT_THROW)
	_fx._pulse(rect, colour, Fx.HIT_POP, Fx.HIT_POP_TIME)


func _on_brick_broken(cell: Vector2i, brick: Brick, _cause: Round.Cause, dir: Vector2, _coins: int) -> void:
	var rect := round.board.cell_rect(cell).grow(-1)  # squares thrown back out with the ball, and the brick filled once more
	_fx._ask(rect, Palette.brick(brick), -dir, Fx.BREAK_SPARKS, Fx.BREAK_THROW)
	_fx._pulse(rect, Palette.brick(brick), Fx.BREAK_POP, Fx.BREAK_POP_TIME)


func _on_ball_bounced(ball: Ball, hit: Hit) -> void:
	if hit.surface == Hit.Surface.PADDLE:
		_fx._paddle_hit(hit.point - hit.normal * ball.size * 0.5, ball.dir)
		_aim = randf_range(-0.8, 0.8) * round.paddle.length / 2


func _draw_arena() -> void:
	var field := round.board.field()
	var back := field.end.x
	_arena.draw_rect(Rect2(field.position.x, -WALL, field.size.x + WALL, WALL), Palette.WALL)
	_arena.draw_rect(Rect2(field.position.x, field.end.y, field.size.x + WALL, WALL), Palette.WALL)
	_arena.draw_rect(Rect2(back, -WALL, WALL, field.size.y + 2 * WALL), Palette.WALL)
	for cell: Vector2i in round.board.bricks:  # a column coming in shows only in front of the back wall
		var rect := round.board.cell_rect(cell).grow(-1)
		rect.position.x += _shift
		rect = rect.intersection(Rect2(field.position, Vector2(back - field.position.x, field.size.y)))
		if rect.has_area():
			_arena.draw_rect(rect, Palette.lit(Palette.brick(round.board.bricks[cell])))
	var p := round.paddle
	var paddle := Rect2(p.x - p.thickness, p.y - p.length / 2, p.thickness, p.length)
	_arena.draw_rect(paddle, Palette.PADDLE)
	_arena.draw_rect(Rect2(p.x - STRIPE, paddle.position.y, STRIPE, paddle.size.y), Palette.lit(Palette.PLAYER))


func _draw() -> void:
	for ball in round.balls:
		draw_rect(Rect2(ORIGIN + ball.pos - Vector2.ONE * ball.size / 2, Vector2.ONE * ball.size),
				Palette.lit(Palette.BALL, Palette.LIT_BALL))


