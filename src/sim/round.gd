class_name Round
extends RefCounted
## One attempt at a level: the board, the balls, the paddle, the combo, the advance and the tally.
## It has no nodes, draws nothing and plays nothing. Screens read its state every frame and connect to its
## signals; effects and sound are built from those two things alone.
##
## The names, types, units, signal payloads and the order of events below are the contract the screens, the
## effects, the sound and the bot are written against.
##
## INPUTS. A round is built from three things and reads nothing else, so the same three inputs and the same
## paddle targets always give the same round:
##   board   the level's bricks (Levels.read(n).board). The round copies it; the caller's board is not changed.
##   stats   a Balance snapshot (Progress.snapshot()). Every number the rules use comes from it.
##   seed    for the round's own random numbers. The level screen picks a new one for every attempt.
##
## BUILDING, in this order:
##   1. The board is copied, and phase 2 brings in the boss (THE BOSS).
##   2. The paddle is centred (paddle.y = board.size().y / 2). One ball is at rest: its centre is at
##      x = paddle.x + stats.launch_gap + stats.ball_size / 2, y = paddle.y, its dir is LEFT, its boost is 1.
## Nothing moves until step() is called. The first step sends the ball straight left into the paddle.
## A round counts its bricks as it is built: after that, change the board only through hit_brick.
##
## ONE STEP, in this order:
##   1. The paddle takes the length the combo gives it (_reach) and moves toward paddle_target at stats.paddle_speed.
##   2. Each ball, in `balls` order, moves speed_of(ball) * delta along its dir. Movement is swept, so nothing is
##      passed through (a brick a ball pierces is gone through on purpose: see PIERCE). Every contact is resolved where it happens and its signals are emitted then. A ball made
##      during this step starts moving on the next one. The `waiting` ball rides the paddle instead.
##      Then, while the opening volley has balls to come (launch), its countdown runs and a ball
##      that is due is made at the launch point and ball_added is emitted. Then the release (CATCH) runs the same way: a caught ball that is due
##      leaves and `released` is emitted.
##   3. The combo's window counts down. If it runs out the combo resets (the paddle is back to its size in the next
##      step's 1) and combo_changed(0, 1) is emitted.
##      Less than TIME_SLOP left has run out (TIME_SLOP).
##   4. `clock` goes up by delta. Then a knockback due is done (KNOCKBACK). Then, on a moving level, the level moves if its time has come (see
##      MOVING LEVELS).
##   5. If the level moved in 4 and a level brick now stands past the loss line (THE LOSS LINE), the line is crossed.
##   6. The round ends if the boss died or every level brick is broken (CLEARED), else if the line was crossed in 5 (LINE), else if no ball is left, none is caught and no ball
##      of the opening volley is still to come (BALL_LOST). But while a Spare Ball
##      is left (int(stats.spare_ball), less those used) one is used instead: a new ball is held on the paddle as at
##      the start of the round (hold()), and its launch brings the opening volley again. It is cleared only if it ended CLEARED. The
##      tally notes the score and whether it cleared, then `ended` is emitted, once; after it step() does nothing. A board with no level bricks ends on its first step.
##
## MOVING LEVELS. A board with `moves` moves in groups: each LevelMove's bricks (Brick.group is its index) step
## `by` columns toward the paddle (cell + by x LEFT) at `first` s of `clock` and every `every` s after, keeping
## their hp; bricks waiting right of the grid come into view that way. Then `shifted` is emitted.
## While a ball overlaps the way of anything that would move or a brick of the group would land on another group's
## level brick, the group waits for the next step, and its step after keeps its time. Once it has waited ADVANCE_WAIT s, balls no longer hold it: it
## goes, carrying the balls in its way its step, as a move back does (KNOCKBACK). Once a brick
## of the group would leave the grid on the paddle side, that group stops. Groups move in
## Board.moves order when due in the same step.
## With Board.repeat, the pattern goes on: the level bricks in the last `repeat` columns of the board as
## given are copied every `repeat` columns further right, each in its brick's
## group, so a group always has bricks waiting at least its widest step off screen (they are made at build and
## after each of its steps, and counted). With Board.length, no copy is made at or past that column as painted (its
## cell plus the columns its group has moved), so the pattern ends and the board can be wiped; with 0 it goes on for
## ever. A copy is a level brick like any.
## The rules move it at once; only the picture slides (LevelArena). next_shift() says when the next move is due.
##
## THE LOSS LINE. A vertical line on the first column boundary at least LOSS_LINE units right of the paddle's face
## (loss_line()), so a level, moving whole columns, brings a brick's paddle-side face onto it: that brick touches the
## line and the round goes on. A level brick whose face is left of it has crossed it, and a level only gets there by
## moving (ONE STEP, 5), so the round ends on the step that would carry a brick past the line. line_gap() says how far
## the nearest level brick is from it.
##
## KNOCKBACK. knock_back() puts each group's next move off by the pause at once (from now if it was already due), and
## pushes the field back at the end of the step, before the moves (ONE STEP, 4): each group makes a move of -columns,
## as MOVING LEVELS has it, the boss with group 0, so `moved` drops by as many and the pattern's copies keep their
## places. A move back carries a ball in its way the same distance, stopping short of the back wall, where a move
## forward waits for it.
## Knockbacks in the same step add up, and so does each pause. `shifted` is emitted with -columns.
##
## THE BOSS. A board with boss_hp > 0 has a boss: one level Brick with that hp, `boss`, put in
## Board.boss_size() cells as it is built, from column Board.length (phase 1's end) across every brick row; every one
## of its cells holds the same Brick. It moves with group 0 and can be hit wherever a ball reaches it. Each kind of
## damage hurts it as it hurts a brick, once per hit, however many of its cells a blast covers. The pattern stops Board.MOAT columns short of it (Board.pattern_end), so nothing stands
## beside or behind it. The back wall (back_wall) stays at the grid's edge until the boss's back face is nearer, then
## rides on it, the knockback included; an advance that would move the wall over a ball waits for it, as for a
## brick.
## When it breaks, all its cells go, its hit scores 1 point as a dent, it pays Board.boss_pay as a lump sum
## (tally.boss), and the round ends CLEARED at the end of the step.
##
## PIERCE. A ball has pierce left (Ball.pierce): int(stats.pierce) when it is made (_spawn: the first ball, the
## volley's, add_ball's) and again each time it touches the paddle. A ball that meets a brick whose hp is no more than its pierce left goes through it: `pierced` is emitted, its pierce drops by
## that hp, and the brick takes that many hits (ONE BRICK HIT, Cause.BALL, the ball's dir), so it breaks. The ball
## does not turn: it carries on along its line in the same step, as if the brick had not been there, and the contact
## does not count toward being wedged. Any other brick it bounces off as usual, with one hit, keeping its pierce.
##
## CATCH. With Catch (stats.catch >= 1), a ball that touches the paddle while `catching` is true (the player's
## hold: the level screen sets it each step, as it passes the paddle's target) does not bounce: it leaves `balls`
## for `caught_balls`, its boost goes back to 1 and its pierce fills, as at a bounce, and ball_caught is emitted
## in place of ball_bounced. There is no cap. Caught balls keep the round alive (6) while the clock and the combo
## run on. The face of the paddle holds `waiting` if a ball waits, else the first caught ball, which rides and sways
## as a waiting ball does (face()); the others wait behind it. launch() then fires every caught ball from the face
## along launch_dir(), the first now and the rest stats.multiball_gap s apart, from the same point and the same way
## (the release, as the opening volley); each is announced by `released`. A ball
## caught while the release runs waits for the next launch. While a release runs, launch() does nothing.
##
## ONE BRICK HIT (hit_brick), in this order:
##   The brick loses 1 hp.
##   If combos are on (stats.combo_rank >= 1), the combo grows (and the paddle with it, from the next step's 1) and
##   combo_changed is emitted. Every point in the combo is paid at the multiplier it has now reached, so a hit
##   that raises it pays the rise on the earlier ones too (Coins.total).
##   If it has hp left: it scores 1 point (Tally.dent, into the running combo's worth too) and `coins` is updated.
##   Then brick_hit is emitted.
##   If not: it is erased from the board. The tally and `coins` are updated. brick_broken is emitted.
##   Hits a blast gives go through hit_brick too.
##
## ONE BOUNCE. The ball is put exactly on the surface and given its new direction:
##   wall, brick   mirrored in the surface (Hit.normal)
##   paddle        RIGHT turned by stats.paddle_max_angle times where it landed, from -1 at the top end to
##                 1 at the bottom end. The angle it came in at does not matter. Its boost goes back to 1 (the
##                 Rear Paddle's is the only one), and its pierce fills again.
## Then the minimum angles apply (see _legal): a direction closer than stats.min_angle_horizontal to level or
## than stats.min_angle_vertical to upright is turned to that angle, on the side the surface faces. So the dead
## centre of the paddle sends the ball back min_angle_horizontal below level, not along the line it came on.
## Turned like that, a ball can leave straight back along the line it came on. Once is harmless. Twice, with
## whatever it touched in between, can be a ball passed back and forth for ever. So every second time a ball is turned straight back (Ball.back) it gets the same angle on
## the other side of the axis instead. That still leaves the surface.
## # ponytail: only straight back is caught, not a loop through three surfaces. Catch repeats in general (the same
## # contacts again with no brick between) if players meet one.
## A bounce never changes the speed.
## One exception to the angles: a ball wedged (WEDGED contacts in a row, each under WEDGE_TRAVEL from the one
## before) leaves along the line between the two surfaces it is caught by. If no legal angle fits in that gap it
## keeps the line's angle until its next bounce. Two ways to get there:
##   - where two surfaces close to a gap narrower than itself. On a board under 12 rows the paddle's face is less
##     than a ball away from the grid, and the paddle, which does not mirror, can send a ball back into the gap
##     between itself and a brick every time.
##   - in a slot between two facing surfaces barely wider than itself, where it zigzags a hair at a time. The
##     paddle's end makes one with a wall: it can stop anywhere, so a ball can be caught beside it with a
##     hundredth of a unit to spare. The line between two facing surfaces is the slot's own, the way the ball
##     was going along it, and no legal angle fits, so it slides out flat.
##
## TICK RATE. A ball's line is measured from where it last turned (Ball.from), so its bounces fall in the same
## places whatever the step size: a round with one ball and a paddle that stays put breaks the same bricks in the
## same order at 60, 120 and 240 steps a second. Two things are still tied to the step: the paddle is where step()
## last put it when a ball lands on it, and with several balls each one finishes its whole step before the next starts, so which of two balls
## reaches a brick first can differ within one step.
##   # ponytail: one ball at a time. To make several balls exact, move them all to the next contact in time order.

## What hit a brick.
enum Cause {
	BALL,
	BLAST,  ## An explosion
}

## Why the round ended.
enum End {
	LINE,  ## A level brick crossed the loss line (THE LOSS LINE)
	BALL_LOST,  ## The last ball left through the open side
	CLEARED,  ## The boss died, or on a board with no boss, every brick that counts is broken: the level is cleared
}

## The most contacts one ball resolves in one step, so that no step can run for ever.
# ponytail: a ball in a slot just too wide to count as wedged (WEDGE_TRAVEL) can need more at a huge step (the
# bot at 10 steps a second with a 3x boost) and then loses the rest of that step. Raise it, or shorten the step,
# if that shows up.
const MAX_CONTACTS := 256
## This many contacts in a row that barely move a ball mean it is wedged (see ONE BOUNCE and _move). A corner
## between two bricks takes 2.
const WEDGED := 8
## Units. A contact closer than this to the one before barely moved the ball (WEDGED). A slot wide enough that
## its bounces are further apart lets a ball out in at most a few dozen contacts a step.
const WEDGE_TRAVEL := 0.5
## Seconds left on a countdown (the combo window, the volley, the release) that count as none: a step such as 1/120 s
## is not an exact number, so counting down by it ends a hair off 0, and a hair above 0 would be one more whole step
## at some rates and not at others. Far above what rounding leaves behind (3e-9 after
## two minutes at 10000 steps a second, 1e-11 in a real round) and far below any step.
const TIME_SLOP := 1e-6
## Units from the paddle's face to the loss line at least (THE LOSS LINE): 4 brick widths, the same on every level.
const LOSS_LINE := 64.0
## Without the Guide the launch sways at most this many degrees above or below level: a 90 degree spread. With
## it, the sway goes as steep as the minimum angles allow (see launch_dir).
const LAUNCH_ANGLE := 45.0
## Seconds a moving level's step waits for balls in its way before it carries them instead (MOVING LEVELS).
const ADVANCE_WAIT := 2.0

## A brick took a hit and is still there. `hp_left` is its hp after the hit; board.brick(cell) is the brick.
## A level brick's hit has already scored its point: `coins` includes it.
signal brick_hit(cell: Vector2i, hp_left: int, cause: Cause)

## A brick broke. It is already off the board.
##   brick  the brick that broke, with hp 0.
##   dir    a unit vector for the debris: the ball's direction of travel as it hit (BALL), away from the
##          blast's centre (BLAST).
##   coins  what this break added to `coins`.
## combo.count and combo.multiplier already include this break. For a BALL the ball has already bounced: it
## is on the brick's face (ball.pos) with its new dir. A ball that pierced it is on the face it went in by, its dir
## unchanged.
signal brick_broken(cell: Vector2i, brick: Brick, cause: Cause, dir: Vector2, coins: int)

## A ball goes through the level brick at `cell` on its pierce (PIERCE). Emitted before the brick's hits land, so it
## is still on the board with the hp the ball is about to deal; ball.pierce is already spent.
signal pierced(ball: Ball, cell: Vector2i)

## A ball bounced off a wall or the paddle. Not emitted for bricks: those give brick_hit or brick_broken. ball.dir
## is the new direction.
signal ball_bounced(ball: Ball, hit: Hit)

## The paddle caught a ball (CATCH) where it touched: ball.pos is there. It is already out of `balls` and last in
## `caught_balls`. Emitted in place of ball_bounced.
signal ball_caught(ball: Ball)

## A ball left the paddle: a caught ball in a release (CATCH). It is in `balls`,
## on the face with its launch dir.
signal released(ball: Ball)

## A ball was made during play: the opening volley's, or add_ball's. It is already in `balls`. The ball a round
## starts with is not announced.
signal ball_added(ball: Ball)

## A ball left through the open side. It is already out of `balls`; ball.pos is where it left.
signal ball_lost(ball: Ball)

## An explosion went off. Emitted before its hits land, so every brick in `cells` is still on the board.
##   pos    the centre of the blast's brick cell (blast()), in units
##   reach  how far the blast reaches out from that cell's edges, in units
##   cells  every brick cell the blast is about to hit, by column from the paddle side and then down
signal exploded(pos: Vector2, reach: float, cells: Array[Vector2i])

## A group of a moving level moved `columns` columns toward the paddle (see MOVING LEVELS). `cells`: where every
## brick that moved now is, off-grid ones too. The arena slides them in from `columns` back (LevelArena,
## Fx.SHIFT_SLIDE). Bricks a repeating pattern makes are not in it: they are made off screen.
signal shifted(cells: Array[Vector2i], columns: int)

## The combo grew, or it reset (count 0, multiplier 1). Not emitted while combos are off.
signal combo_changed(count: int, multiplier: int)

## The round is over. Emitted once.
signal ended(reason: End)

var board: Board
var stats: Balance
var rng := RandomNumberGenerator.new()
## Every ball in play, and the one `waiting` on the paddle. Empty once the last ball is lost.
var balls: Array[Ball] = []
## The ball riding the paddle until launch(): the first one while `held`. Null for none. It is
## in `balls`, but it does not move on its own, bounce or get thrown.
var waiting: Ball
## Balls the paddle caught (CATCH), first caught first. They are not in `balls`.
var caught_balls: Array[Ball] = []
## The player is holding the catch (CATCH): the level screen and the bot set it before each step.
var catching := false
var paddle := Paddle.new()
var combo := Combo.new()
var tally := Tally.new()
## Seconds of play. 0 until the first step of play.
var clock := 0.0
## What the tally pays so far: Coins.total(tally, stats). The HUD shows this during Play, and it is what the
## round pays when it ends, however it ends.
var coins := 0
## True once `ended` has been emitted.
var over := false
## Why it ended. Only meaningful when `over` is true.
var reason: End
## True while the first ball sits on the paddle waiting for launch() (see hold()): play has not started. The same as
## `waiting` being set, the one ball that waits there.
var held: bool:
	get: return waiting != null
## The boss (THE BOSS): null on a board with no boss. It stays set once it has broken, with hp 0.
var boss: Brick
## A moving level: how many columns each group (Board.moves) has stepped so far. The backdrop's motif follows it.
var moved: Array[int] = []
## Seconds a ball has waited on the paddle, from a random start: launch_dir() sways with it.
var sway := 0.0

# Level bricks still to break: board.remaining(), kept as a count because walking 512 bricks every step makes a
# round ten times slower.
# ponytail: so a brick put on or taken off round.board by hand is not seen. Count again there if that is needed.
var _left := 0
var _next_id := 0
# The opening volley (launch): balls still to come, seconds to the next, and the line they all start on.
var _volley := 0
var _volley_wait := 0.0
var _volley_from: Vector2
var _volley_dir: Vector2
var _spared := 0  # Spare Balls used (ONE STEP, 6)
# The release (CATCH): caught balls still to go, seconds to the next, and the line
var _release := 0
var _release_wait := 0.0
var _release_from: Vector2
var _release_dir: Vector2
# A moving level: for each group (Board.moves), the clock its next move is due at (INF for never).
var _shift_at: Array[float] = []
# Columns of knockback due at the end of the step (KNOCKBACK).
var _knock := 0
# A repeating pattern (Board.repeat): for each brick it copies, [the cell its next copy goes to, the brick].
var _seeds: Array[Array] = []


func _init(p_board: Board, p_stats: Balance, p_seed: int) -> void:
	board = p_board.copy()
	stats = p_stats
	rng.seed = p_seed
	for move in board.moves:
		_shift_at.append(move.first)
		moved.append(0)
	if board.repeat > 0:
		var last := -1  # the rightmost level brick's column
		for cell in board.bricks:
			last = maxi(last, cell.x)
		for cell in board.bricks:
			if cell.x > last - board.repeat:
				_seeds.append([cell + Vector2i(board.repeat, 0), board.bricks[cell].copy()])
		_repeat(-1)  # as if painted: _left is counted again below
	if board.boss_hp > 0:
		boss = Brick.new(board.boss_hp)
		boss.boss = true
		boss.group = 0 if board.moves else -1
		var size := board.boss_size()
		for x in size.x:
			for y in size.y:
				board.bricks[Vector2i(board.length + x, y)] = boss
	_left = board.remaining()
	paddle.length = stats.paddle_size
	paddle.thickness = stats.paddle_thickness
	paddle.x = paddle_face(board, stats)
	paddle.y = board.size().y * 0.5
	_spawn(ball_start(board, stats), Vector2.LEFT, 1.0)


## The x of the paddle's face on a board. Round places things from it.
static func paddle_face(p_board: Board, p_stats: Balance) -> float:
	return -p_board.lane() + p_stats.paddle_inset + p_stats.paddle_thickness


## The x of the loss line on a board (THE LOSS LINE): the column boundary LOSS_LINE to LOSS_LINE + 16 units right of
## the paddle's face.
static func loss_line(p_board: Board, p_stats: Balance) -> float:
	return ceilf((paddle_face(p_board, p_stats) + LOSS_LINE) / Board.BRICK.x) * Board.BRICK.x


## Units from the loss line to the paddle-side face of the nearest level brick, below 0 once one has crossed it;
## INF with none. The arena glows the line from it.
func line_gap() -> float:
	var x := INF
	for cell in board.bricks:
		x = minf(x, board.cell_rect(cell).position.x)
	return x - loss_line(board, stats)


## The back wall's x (THE BOSS): the grid's edge, or the boss's back face moved `by` units along x, if that is nearer.
## A broken boss keeps its place, so the wall stays.
func back_wall(by := 0.0) -> float:
	if not boss:
		return board.size().x
	return minf(board.size().x, boss_rect().end.x + by)


## The boss's rectangle in units, off the grid too: where it stands, or stood when it broke (Fx draws its kill there).
func boss_rect() -> Rect2:
	var corner := Vector2i(board.length - (moved[0] if moved else 0), 0)
	return Rect2(board.cell_rect(corner).position, Vector2(board.boss_size()) * Board.BRICK)


## The centre of the ball at rest, before the first step.
static func ball_start(p_board: Board, p_stats: Balance) -> Vector2:
	return Vector2(paddle_face(p_board, p_stats) + p_stats.launch_gap + p_stats.ball_size * 0.5, p_board.size().y * 0.5)


## Everything the first ball covers before it touches the paddle: its square at rest and the strip that square
## crosses on its way straight left to the paddle's face. A level keeps its bricks out of it, so the launch always
## reaches the paddle (docs/design/physics.md, "Start position").
static func launch_path(p_board: Board, p_stats: Balance) -> Rect2:
	return Rect2(paddle_face(p_board, p_stats), (p_board.size().y - p_stats.ball_size) * 0.5, p_stats.launch_gap + p_stats.ball_size, p_stats.ball_size)


## Puts the first ball on the paddle's face, where it rides with the paddle until launch(). While it is held,
## step() moves the paddle and nothing else: no clock, no combo. The level screen holds every round it builds;
## the bot holds and launches at once.
# ponytail: opt-in, so the rules tests' ball at rest (launch_gap, launch_path) still works. Once nothing
# builds an unheld round, make it the constructor's default and drop launch_gap and launch_path.
## The sway starts at a random point (rng), so the bot, which launches at once, still launches every way.
func hold() -> void:
	if balls.is_empty():
		return
	waiting = balls[0]
	sway = rng.randf() * stats.launch_sway
	_glue()


## Sends the ball on the paddle's face (face()) off along launch_dir(). The held ball starts the opening volley:
## int(stats.multiball) more balls, the first stats.multiball_gap s later and then one every multiball_gap s,
## each from where it left and the same way, announced by ball_added (ONE STEP, 2). Caught balls start a release
## (CATCH). Does nothing with no ball on the face.
func launch() -> void:
	var ball := face()
	if ball == null:
		return
	var dir := launch_dir()
	var was_held := held
	if was_held:
		_volley = int(stats.multiball)
		_volley_wait = stats.multiball_gap
		_volley_from = ball.pos
		_volley_dir = dir
	else:
		caught_balls.pop_front()
		balls.append(ball)
		_release = caught_balls.size()
	_release_wait = stats.multiball_gap
	_release_from = ball.pos
	_release_dir = dir
	waiting = null
	ball.put(ball.pos, dir)
	if not was_held:  # a caught ball
		released.emit(ball)


## The ball launch() would send now: `waiting`, else the first caught ball (CATCH). Null for none, and while a
## release runs.
func face() -> Ball:
	if _release > 0:
		return null
	if waiting:
		return waiting
	return caught_balls[0] if caught_balls else null


## Whether launch() would do something now: a ball on the face.
func can_launch() -> bool:
	return face() != null


## Where the waiting ball would leave if launched now. It sways from the highest angle to the lowest and back once
## every stats.launch_sway seconds, slowing at each end. The highest is LAUNCH_ANGLE, or with the Guide
## (stats.guide > 0) as steep as the minimum angles allow. Without the Guide the minimum angles then apply, so the
## aim skips the few degrees around level; with it the line shows a flat launch, so every angle between is allowed.
func launch_dir() -> Vector2:
	var top := 90.0 - stats.min_angle_vertical if stats.guide > 0.0 else LAUNCH_ANGLE
	var dir := Vector2.RIGHT.rotated(deg_to_rad(top * sin(TAU * sway / stats.launch_sway)))
	return dir if stats.guide > 0.0 else _legal(dir, Vector2.RIGHT)


## The Guide: the waiting ball's way if launched now, as the ball's centre where it starts, at each bounce and
## where the line ends. The line is stats.guide units long, bounces included. Without stats.guide_bounces it ends
## at the first thing the ball would touch; with it, it ends at the paddle or the open side, where the way depends
## on the player. Empty with no Guide or no ball on the face (face()).
## It is the way with nothing else changing: no blast or pierce is foreseen.
func guide() -> PackedVector2Array:
	var points := PackedVector2Array()
	var ball := face()
	if ball == null or stats.guide <= 0.0:
		return points
	var ghost := Ball.new()
	ghost.size = ball.size
	ghost.put(ball.pos, launch_dir())
	points.append(ghost.pos)
	var left := stats.guide
	for i in MAX_CONTACTS:
		var hit := Collide.sweep(self, ghost, left)
		var go := hit.travel if hit else left
		if ghost.dir.x < 0.0:  # the open side, as in _move
			go = minf(go, maxf((-board.lane() - ghost.size * 0.5 - ghost.from.x) / ghost.dir.x - ghost.gone, 0.0))
		points.append(ghost.from + ghost.dir * (ghost.gone + go))
		left -= go
		if hit == null or go < hit.travel or left <= 0.0 or stats.guide_bounces < 1.0 or hit.surface == Hit.Surface.PADDLE:
			break
		ghost.pos = hit.point
		_turn(ghost, hit)
	return points


# Puts the ball on the face (`waiting`, else the first caught one) on the paddle. The next ball of a release waits
# where the release leaves from.
# ponytail: so it stays there if the paddle moves in the multiball_gap before it goes, which is the line it goes on.
func _glue() -> void:
	var ball := waiting if waiting else (caught_balls[0] if caught_balls else null)
	if ball == null:
		return
	if waiting == null and _release > 0:
		ball.put(_release_from, Vector2.RIGHT)
		return
	ball.put(_face_point(ball.size), Vector2.RIGHT)


# Where a ball of `size` sits on the paddle's face: the paddle's centre can reach a wall; the ball stays clear of it.
func _face_point(size: float) -> Vector2:
	var half := size * 0.5
	return Vector2(paddle.x + half, clampf(paddle.y, half, board.size().y - half))


## Advances the round by `delta` seconds. The level screen calls this from _physics_process; to freeze the game
## it skips the call. `paddle_target` is where the paddle's centre should go along y, in units: the mouse's y, or
## -INF / INF while a key is held, or paddle.y to stay.
func step(delta: float, paddle_target: float) -> void:
	if over:
		return
	move_paddle(delta, paddle_target)
	sway += delta
	var shifted := false
	if not held:
		for ball in balls.duplicate():  # a copy: a lost ball leaves `balls`
			if ball != waiting:
				_move(ball, delta)
		if _volley > 0:
			_volley_wait -= delta
			if _volley_wait < TIME_SLOP:
				_volley -= 1
				_volley_wait += stats.multiball_gap
				# ponytail: not add_ball, whose _legal would bend a flat Guide launch; the first ball was not bent.
				ball_added.emit(_spawn(_volley_from, _volley_dir, 1.0))
		if _release > 0:
			_release_wait -= delta
			if _release_wait < TIME_SLOP:
				_release -= 1
				_release_wait += stats.multiball_gap
				var ball: Ball = caught_balls.pop_front()
				balls.append(ball)
				ball.put(_release_from, _release_dir)
				released.emit(ball)
		if combo.tick(delta):
			combo_changed.emit(0, 1)
		clock += delta
		if _knock > 0:
			for g in _shift_at.size():
				_shift(g, -_knock)
			_knock = 0
		for g in _shift_at.size():
			if _shift_at[g] <= clock + TIME_SLOP and _shift(g, board.moves[g].by):
				_shift_at[g] += board.moves[g].every
				shifted = true
	if _left == 0 or (boss and boss.hp <= 0):
		_end(End.CLEARED)
	elif shifted and line_gap() < 0.0:
		_end(End.LINE)
	elif balls.is_empty() and caught_balls.is_empty() and _volley == 0:
		if _spared < int(stats.spare_ball):
			_spared += 1
			_spawn(Vector2.ZERO, Vector2.RIGHT, 1.0)
			hold()
		else:
			_end(End.BALL_LOST)


## Step 1 of step() alone: the paddle takes its length (_reach) and moves toward `paddle_target` at stats.paddle_speed,
## and nothing else moves.
func move_paddle(delta: float, paddle_target: float) -> void:
	_reach()
	# Only the centre stays on the board: half the paddle can go past a wall, so the edges are easy to aim at.
	paddle.y = clampf(move_toward(paddle.y, paddle_target, stats.paddle_speed * delta), 0.0, board.size().y)
	_glue()


## Sets paddle.length from the combo (Combo Reach): stats.paddle_size, Paddle Size included, plus
## stats.combo_reach of it for every point of the running combo. It counts on paddle_size, so it does not compound.
## The upgrade has no ceiling, but the arena does: past twice the board's height the paddle covers the lane wherever
## its centre is, so it stops there. It runs in step 1 with the move, never mid-step, so where the grown ends land on a
## ball it is the paddle moving onto it (Collide) and the ball is let out.
func _reach() -> void:
	paddle.length = minf(stats.paddle_size * (1.0 + stats.combo_reach * combo.count), board.size().y * 2.0)


## True if the Rear Paddle is on (stats.rear_paddle > 0) and `y` is within it. It is not a solid of its own: it is
## the stretch of back wall facing the paddle, so it follows paddle.y and has paddle.length.
# ponytail: a wall stretch, not a body; give it its own collision if it ever moves on its own or sticks out.
func on_rear_paddle(y: float) -> bool:
	return stats.rear_paddle > 0.0 and absf(y - paddle.y) <= paddle.length * 0.5


## A ball's speed in units per second: stats.ball_speed * ball.boost.
func speed_of(ball: Ball) -> float:
	return stats.ball_speed * ball.boost


## Gives the brick at `cell` one hit, as described at the top. Does nothing if the cell is empty.
## `dir` is passed on to brick_broken. The order of several calls is the order they were made in.
func hit_brick(cell: Vector2i, cause: Cause, dir: Vector2) -> void:
	var brick := board.brick(cell)
	if brick == null:
		return
	brick.hp -= 1
	if stats.combo_rank >= 1.0:
		combo.add(stats)
		combo_changed.emit(combo.count, combo.multiplier)
	if brick.hp > 0:
		tally.dent(combo)
		coins = Coins.total(tally, stats)
		brick_hit.emit(cell, brick.hp, cause)
		return
	if brick == boss:
		for c in board.bricks.keys():
			if board.bricks[c] == boss:
				board.bricks.erase(c)
				_left -= 1
		tally.dent(combo)
		tally.boss = board.boss_pay
	else:
		board.bricks.erase(cell)
		_left -= 1
		tally.add(combo)
	var paid := Coins.total(tally, stats) - coins
	coins += paid
	brick_broken.emit(cell, brick, cause, dir, paid)


## An explosion from the brick cell `cell`, reaching `reach` units out from the cell's edges on every side, so
## the blast is the rectangle board.cell_rect(cell).grow(reach). A brick is hit if its cell rectangle overlaps
## that rectangle; touching edges do not count. At a reach of 64 that is 4 columns to each side and 1 brick row
## above and below; every 32 more adds 2 columns, and brick rows are added whole as soon as the blast enters them.
## Emits `exploded`, then hits each of those bricks stats.explosion_damage times with Cause.BLAST. `cell` itself
## may be empty; if it still stands, it is in the blast too.
# ponytail: nothing in play calls it since the powers went (ticket 080); Explosion (ticket 085) builds on it.
func blast(cell: Vector2i, reach: float) -> void:
	var area := board.cell_rect(cell).grow(reach)
	var centre := area.get_center()
	var cells := board.bricks_in(area)
	exploded.emit(centre, reach, cells)
	for c in cells:
		var away := board.cell_rect(c).get_center() - centre
		for i in int(stats.explosion_damage):
			hit_brick(c, Cause.BLAST, away.normalized() if away else Vector2.RIGHT)


## A moving level's step for group `g` (MOVING LEVELS), `columns` toward the paddle, or with fewer than 0 away
## from it (KNOCKBACK). Returns false, changing nothing, if it has to wait or has stopped.
func _shift(g: int, columns: int) -> bool:
	var step := Vector2i(-columns, 0)
	var by := Vector2(step) * Board.BRICK.x
	var carry := columns < 0 or clock - _shift_at[g] >= ADVANCE_WAIT  # a move back, or a step that has waited long enough
	var moving: Array[PackedVector2Array] = []  # everything that moves, over the whole way it goes
	for cell in board.bricks:
		var brick := board.bricks[cell]
		if brick.group == g:
			var under := board.brick(cell + step)
			if under and under.group != g:
				return false  # another group's brick is in the way
			moving.append(Collide.box(board.cell_rect(cell).merge(board.cell_rect(cell + step))))
	var wall := back_wall()
	var wall_to := minf(wall, back_wall(by.x)) if boss and boss.group == g else wall
	if wall_to < wall:  # the back wall riding on the boss sweeps the whole height
		moving.append(Collide.box(Rect2(wall_to, 0.0, wall - wall_to, board.size().y)))
	for shape in moving:
		for point in shape:
			if point.x < -Collide.SKIN:
				_shift_at[g] = INF  # the group has reached the paddle lane
				return false
			for ball in balls:
				if not carry and Collide.overlap(shape, Collide.box(ball.rect())):
					return false
	var bricks: Dictionary[Vector2i, Brick] = {}
	var landed: Array[Vector2i] = []  # where every brick that moved is now
	for cell in board.bricks:  # what stays first, so what moves is never written over by it
		if board.bricks[cell].group != g:
			bricks[cell] = board.bricks[cell]
	for cell in board.bricks:
		if board.bricks[cell].group == g:
			landed.append(cell + step)
			bricks[cell + step] = board.bricks[cell]
	board.bricks = bricks
	for seed in _seeds:
		if seed[1].group == g:
			seed[0] += step
	if carry:  # carries what is in its way
		for ball in balls:
			var box := Collide.box(ball.rect())
			if moving.any(func(s: PackedVector2Array) -> bool: return Collide.overlap(box, s)):
				var move := minf(by.x, board.size().x - ball.size * 0.5 - ball.pos.x)  # never through the back wall
				ball.pos.x += move
				ball.from.x += move
	moved[g] += columns
	_repeat(g)
	shifted.emit(landed, columns)
	return true


## A repeating pattern's part (Board.repeat, MOVING LEVELS): every copy of group `g` (-1: every group) whose cell is
## less than the widest step right of the grid is made, as a level brick, and counted.
func _repeat(g: int) -> void:
	var reach := board.cols
	for move in board.moves:
		reach = maxi(reach, board.cols + move.by)
	var end := board.pattern_end()
	for seed in _seeds:
		var brick: Brick = seed[1]
		if g != -1 and brick.group != g:
			continue
		var painted: int = moved[brick.group] if brick.group >= 0 else 0  # seed[0] plus this is its column as painted
		while seed[0].x < reach and (board.length == 0 or seed[0].x + painted < end):
			if not board.bricks.has(seed[0]):  # never into the boss
				board.bricks[seed[0]] = brick.copy()
				_left += 1
			seed[0] += Vector2i(board.repeat, 0)


## The clock the next move of group `g` (Board.moves) is due at, or with -1 the soonest of any group: in the past
## while it waits for a ball, INF once it has stopped, for a group there is not, or on a level that stands still.
func next_shift(g := -1) -> float:
	if g == -1:
		return _shift_at.min() if _shift_at else INF
	return _shift_at[g] if g >= 0 and g < _shift_at.size() else INF


## Pushes the field back `columns` columns at the end of the step and pauses the advance `pause` s from now (KNOCKBACK).
# ponytail: nothing in play calls it since the Knockback Brick went (ticket 081); Shove (ticket 091) builds on it.
func knock_back(columns: int, pause: float) -> void:
	_knock += columns
	for g in _shift_at.size():
		_shift_at[g] = maxf(_shift_at[g], clock) + pause


## Adds a ball at `pos` moving along `dir`, turned to the minimum angles (_legal), and emits ball_added.
func add_ball(pos: Vector2, dir: Vector2, boost := 1.0) -> Ball:
	var ball := _spawn(pos, _legal(dir), boost)
	ball_added.emit(ball)
	return ball


## Sets a ball's boost, kept between 1 and stats.boost_cap. The Rear Paddle calls
## set_boost(ball, ball.boost + its amount); the paddle resets it to 1.
func set_boost(ball: Ball, boost: float) -> void:
	ball.boost = clampf(boost, 1.0, maxf(stats.boost_cap, 1.0))


func _spawn(pos: Vector2, dir: Vector2, boost: float) -> Ball:
	var ball := Ball.new()
	ball.id = _next_id
	_next_id += 1
	ball.size = stats.ball_size
	ball.pierce = int(stats.pierce)
	ball.put(pos, dir)
	set_boost(ball, boost)
	balls.append(ball)
	return ball


## Moves one ball for `time` seconds, resolving every contact on the way.
func _move(ball: Ball, time: float) -> void:
	if ball.pos != ball.from + ball.dir * ball.gone:  # someone set pos or dir by hand
		ball.put(ball.pos, ball.dir)
	var still := 0  # contacts in a row that did not move the ball
	var last := Vector2.ZERO  # the normal of the contact before
	for i in MAX_CONTACTS:
		var speed := speed_of(ball)
		var reach := speed * time
		var hit := Collide.sweep(self, ball, reach)
		# The open side: the ball is lost once all of it is past the line.
		if ball.dir.x < 0.0:
			var out := (-board.lane() - ball.size * 0.5 - ball.from.x) / ball.dir.x - ball.gone
			if out <= reach and (hit == null or out < hit.travel):
				ball.gone += maxf(out, 0.0)
				ball.pos = ball.from + ball.dir * ball.gone
				balls.erase(ball)
				ball_lost.emit(ball)
				return
		if hit == null:
			ball.gone += reach
			ball.pos = ball.from + ball.dir * ball.gone
			return
		time = maxf(time - hit.travel / speed, 0.0)
		ball.pos = hit.point
		if _pierce(ball, hit):
			continue
		if hit.surface == Hit.Surface.PADDLE and catching and stats.catch >= 1.0:
			_catch(ball)
			return
		_bounce(ball, hit)
		# Wedged: the ball is where two surfaces close to a gap narrower than itself, and each sends it back into
		# the other (the paddle does not mirror, so its bounces can shrink toward that point for ever), or in a
		# slot between two facing surfaces barely wider than itself. It leaves along the line between the two,
		# turned to a legal angle if that still leaves both.
		still = still + 1 if hit.travel < WEDGE_TRAVEL else 0
		var between := hit.normal + last
		if between.is_zero_approx():  # facing surfaces: along the slot, the way the ball goes
			between = ball.dir.slide(hit.normal)
		if still >= WEDGED and not between.is_zero_approx():
			between = between.normalized()
			var nudged := _legal(between)
			ball.put(ball.pos, nudged if nudged.dot(hit.normal) > 0.0 and nudged.dot(last) > 0.0 else between)
			still = 0
		last = hit.normal


func _bounce(ball: Ball, hit: Hit) -> void:
	var was := _turn(ball, hit)
	if hit.surface == Hit.Surface.BRICK:
		hit_brick(hit.cell, Cause.BALL, was)
		return
	if hit.surface == Hit.Surface.WALL and hit.normal == Vector2.LEFT and on_rear_paddle(ball.pos.y):
		set_boost(ball, ball.boost + stats.rear_paddle)
	ball_bounced.emit(ball, hit)


## Goes through the brick `hit` met if the ball's pierce covers it (PIERCE). Returns false, changing nothing, if not.
func _pierce(ball: Ball, hit: Hit) -> bool:
	var brick := board.brick(hit.cell) if hit.surface == Hit.Surface.BRICK else null
	if brick == null or brick.hp > ball.pierce:
		return false
	var hits := brick.hp
	ball.pierce -= hits
	ball.gone += hit.travel  # on along the same line, so the step size still does not matter (TICK RATE)
	ball.pos = ball.from + ball.dir * ball.gone
	pierced.emit(ball, hit.cell)
	for i in hits:
		hit_brick(hit.cell, Cause.BALL, ball.dir)
	return true


## The paddle catches a ball that touched it (CATCH).
func _catch(ball: Ball) -> void:
	balls.erase(ball)
	set_boost(ball, 1.0)
	ball.pierce = int(stats.pierce)
	caught_balls.append(ball)
	ball_caught.emit(ball)


## A bounce's new direction (ONE BOUNCE), put on the ball; the paddle also resets its boost and
## fills its pierce again. Returns the direction it had. The Guide turns its ghost ball with this too.
func _turn(ball: Ball, hit: Hit) -> Vector2:
	var was := ball.dir
	var n := hit.normal
	if hit.surface == Hit.Surface.PADDLE:
		var where := clampf((ball.pos.y - paddle.y) / (paddle.length * 0.5), -1.0, 1.0)
		ball.put(ball.pos, _legal(Vector2.RIGHT.rotated(deg_to_rad(where * stats.paddle_max_angle)), Vector2.RIGHT))
		set_boost(ball, 1.0)
		ball.pierce = int(stats.pierce)
	elif was.dot(n) < 0.0:
		# Along an axis the mirror is an exact change of sign; off a turned face it is rounded, so it is made a
		# unit vector again or the speed would creep.
		var mirror := was.bounce(n) if n.x == 0.0 or n.y == 0.0 else was.bounce(n).normalized()
		var out := _legal(mirror, n)
		# Turned straight back the way it came (see ONE BOUNCE): every second time, to the other side instead.
		# The turn was across the axis the direction is nearer to, so that is the part that changes sign.
		if out != mirror and out.is_equal_approx(-was):
			if ball.back:
				out *= Vector2(-1.0, 1.0) if absf(out.y) > absf(out.x) else Vector2(1.0, -1.0)
			ball.back = not ball.back
		ball.put(ball.pos, out)
	else:
		ball.put(ball.pos, was)
	return was


## The minimum angles (docs/design/physics.md): `dir`, turned if it has to be so that it is at least
## stats.min_angle_horizontal from level and stats.min_angle_vertical from upright. A direction that is already
## fine comes back untouched, so a bounce off a wall or a brick is an exact mirror.
## `n` is the normal of the surface the ball is leaving, or ZERO for a throw. The turn goes to the side that
## normal points to. That is always away from the surface, and it never turns a ball back into a narrowing gap
## it was on its way out of, which turning to the nearest side can do for ever. What it can do is turn a ball
## straight back the way it came; _bounce sees to that.
func _legal(dir: Vector2, n := Vector2.ZERO) -> Vector2:
	var angle := atan2(absf(dir.y), absf(dir.x))  # from level: 0 to a quarter turn
	var low := deg_to_rad(stats.min_angle_horizontal)
	var high := PI * 0.5 - deg_to_rad(stats.min_angle_vertical)
	if angle >= low and angle <= high:
		return dir
	var side := dir.sign()
	if angle > high and n.x != 0.0:
		side.x = signf(n.x)
	if angle < low and n.y != 0.0:
		side.y = signf(n.y)
	# Dead level or dead upright, off a surface that does not say: toward the board, and down.
	if side.x == 0.0:
		side.x = 1.0
	if side.y == 0.0:
		side.y = 1.0
	angle = clampf(angle, low, high)
	return Vector2(cos(angle), sin(angle)) * side


func _end(why: End) -> void:
	over = true
	reason = why
	tally.score = Coins.points(tally, stats)
	tally.cleared = why == End.CLEARED
	ended.emit(why)
