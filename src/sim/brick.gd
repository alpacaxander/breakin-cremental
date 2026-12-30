class_name Brick
extends RefCounted
## One body on a Board: a brick of any shape, the boss included. Bricks are not nodes; BoardView draws them all from
## the board. A body covers its own squares of 16 x 16 units (Board, SQUARES AND BODIES) and has one HP pool and one
## kind.

## Seconds of the round's clock a slide moves on by (slide()).
const TICK := 1.0 / 60.0

## Its place: the square its shape is measured from, in squares (Board.put sets it). It keeps it once it is off the
## board, so a broken brick's rect() is where it stood.
var at := Vector2i.ZERO
## Its footprint: rectangles of squares, measured from `at`, that do not overlap. One for a rectangle (a painted brick
## is 1 x 4); several for any other shape.
var shape: Array[Rect2i] = []
## HP left: a hit takes its damage off, at most what is left (Round.hit_brick). Not rounded, so it can be a
## fraction. At 0 the brick is broken and taken off the board.
var hp := 1.0
## The HP it had whole. Its hole (LevelArena.holed) is the share lost since.
var max_hp := 1.0
## True for the boss (Round, THE BOSS), which is drawn in its own colour (Palette.brick).
var boss := false
## True for an explosive brick (Explosion): it blasts the bricks around it when it breaks (Round, PROCS AND CHAINS), and
## is drawn red (Palette.brick). Its blast grows with its width.
var explosive := false
## Burning (Burn): the damage of the ball's hit that started its chain, which its ticks deal a share of (Round,
## PROCS AND CHAINS); 0 while it is not burning.
var burn := 0.0
## Laid by the boss and still on its way to its place (Round, THE BOSS): it covers no square of the board, so no ball
## meets it and nothing finds or harms it (Board.holds is false), until Round lands it (Board.land) as its slide ends.
var ghost := false
## True for a splitter (Splitter): it takes 1 damage a hit whatever the hit's and splits a ball that hits it (Round,
## SPLITTERS), and is drawn blue (Palette.brick).
var splitter := false
## True for a shove brick (Shove): its break pushes the field back a column (Round, KNOCKBACK), and it is drawn green
## (Palette.brick).
var shove := false
## True for a booster (Booster): a ball passes through it and goes on faster, and each pass or proc hit takes 1 HP, a charge
## (Round, BOOSTERS); drawn sky (LevelArena._booster).
var booster := false
## A booster with One-Way: the round's clock it stops cooling at, open both ways until then; -INF if no ball has
## bounced off it (Round, BOOSTERS).
var open_until := -INF
## A booster: the round's clock at a ball's last pass through it, -INF before one (LevelArena widens its chevrons).
var passed_at := -INF
## A Vault's core (Round, VAULTS): a square of 1 HP whose break pays 1 gold and that leaves the combo alone; drawn gold
## (Palette.brick).
var core := false
## A splitter with Splitter Split (Round, SPLITTERS): it breaks into its two halves, top and bottom, once its hits
## are gone.
var halves := false
## Columns its HP's column stands from the pattern's front (Round._make; Deep Strike): 0 for one not made so; the boss's is the pattern's last column.
var depth := 0
## On a moving level (Round, MOVING LEVELS): the columns it owes now, and the round's clock its next step (LevelMove.by
## columns) is due at, INF for none. A copy owes what the body it copies does.
var owed := 0
var next_at := INF
## On Invaders (Round, INVADERS): the squadron it sweeps with, an index of Round._squads; -1 for none. Its halves keep it.
var squad := -1
## Seconds a ball has held its move to its place on Locks or Teeth (Round._snap, ADVANCE_WAIT).
var held := 0.0
## On a moving level (Round, MOVING LEVELS): as it last moved, at the round's clock `slid_at`, it stood `slid` units
## from its new squares, and it slides onto them steadily over `slid_for` s (slide()).
var slid := Vector2.ZERO
var slid_at := 0.0
var slid_for := 0.0
## On Jostle (Board._jostle, Round, JOSTLE): the crate it is part of; null for none. Its pieces and halves keep it.
var crate: Crate


## A brick of `p_hp` that is a rectangle of `size` squares: 1 x 4, a brick cell, by default.
func _init(p_hp := 1.0, size := Vector2i(1, 4)) -> void:
	hp = p_hp
	max_hp = p_hp
	shape = [Rect2i(Vector2i.ZERO, size)]


## Every square it covers, on the board's squares, or would cover from the square `from`.
func squares(from := at) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for r in shape:
		for x in range(r.position.x, r.end.x):
			for y in range(r.position.y, r.end.y):
				out.append(from + Vector2i(x, y))
	return out


## Its rectangle in units: the whole of its shape's, for one that is not a rectangle too. In a loose crate, the
## bounding rectangle of its box turned onto the board.
func rect() -> Rect2:
	return crate.xform() * box() if loose() else box()


## How far from its squares it stands at the round's clock `now` as it slides onto them (Round, MOVING LEVELS). The
## slide moves on at whole TICKs of the clock only, so at any step size a ball meets it in the same places (Round,
## TICK RATE).
func slide(now: float) -> Vector2:
	var t := tick(now)
	if slid_for <= 0.0 or t >= slid_at + slid_for:
		return Vector2.ZERO
	return slid * (1.0 - maxf(t - slid_at, 0.0) / slid_for)


## The round's clock `now` down to its whole TICK (slide()).
static func tick(now: float) -> float:
	return floorf(now / TICK + 1e-6) * TICK


## Its rectangle where it stands at the round's clock `now`: rect() moved by its slide. A ball meets it there, it
## crosses the loss line from there and the arena draws it there.
func place(now: float) -> Rect2:
	var r := rect()
	if not loose():
		r.position += slide(now)
	return r


## True if it is a body of a loose crate (Jostle): off the squares, in its crate's frame.
func loose() -> bool:
	return crate != null and crate.loose


## Its rectangle on its squares (`at`): where it stands, or in a loose crate where it stands in the crate's frame.
func box() -> Rect2:
	var r := shape[0]
	for i in range(1, shape.size()):
		r = r.merge(shape[i])
	return Rect2(Vector2(at + r.position) * Board.SQUARE, Vector2(r.size) * Board.SQUARE)


## A copy that shares nothing with it but its crate, at the same `at`.
func copy() -> Brick:
	var b := Brick.new(hp)
	b.at = at
	b.shape = shape.duplicate()
	b.max_hp = max_hp
	b.boss = boss
	b.explosive = explosive
	b.ghost = ghost
	b.splitter = splitter
	b.shove = shove
	b.booster = booster
	b.open_until = open_until
	b.passed_at = passed_at
	b.core = core
	b.halves = halves
	b.depth = depth
	b.owed = owed
	b.next_at = next_at
	b.held = held
	b.slid = slid
	b.slid_at = slid_at
	b.slid_for = slid_for
	b.squad = squad
	b.crate = crate
	return b
