class_name LevelMove
extends Resource
## How a moving level comes on toward the paddle (Round, MOVING LEVELS). A level scene names one (levels/level.gd
## `advance`, Board.advance); with none it stands still. Every `every` s from `first` a cycle begins: each body on the
## field is sorted into a wave by where it stands in the pattern (`waves`), and each wave steps `by` columns at its
## own time into the cycle. `by` over `every` is how fast the field comes on.

enum Waves {
	FIELD,  ## One wave: the whole field at once
	LANES,  ## Lanes `size` columns wide from the pattern's front (a wall and the gap behind it) step front to back, `apart` s from one to the next
	BANDS,  ## Bands `size` square rows tall from the top, A and B by turns: the B bands step `apart` s after the A bands (the A bands -`apart` s after the B bands, below 0)
	PAIRS,  ## Columns of squares `size` columns wide from the pattern's front, in pairs, a pair every `repeat` columns (Board.repeat; 2 `size` with none): the rear of a pair steps into the front's holes and the front follows half a cycle later; the pairs ripple back to front, `apart` s for every 2 `size` columns from one to the next, and the boss steps last, with the frontmost pair's front
	ROWS,  ## Rows `size` square rows tall, top to bottom and bottom to top by turns, the cycle rolled over them: one steps every `every` over their count, so the shear never stops
	LOCKS,  ## Units from the pattern's front of an A frame and a B door `size` columns wide each and a room behind (Board._locks, Board.slab): from a cycle's start the doors' halves slide shut one after another, front to back, meeting in the middle, and Round.SHUT_CYCLES on slide back open back to front, Round.OPEN_CYCLES before they shut again (Round, LOCKS), and the whole field steps half a cycle on
	TEETH,  ## Lanes `size` columns wide from the pattern's front (the first `cut` short), each a tooth and the gap behind it, against the floor and the ceiling by turns from the floor (Board._teeth): the ceiling's comb steps at the cycle's start and the floor's `apart` s on; half a cycle on, the comb painted on the ceiling switches walls, and the other a quarter cycle after it (Round, TEETH), so the combs trade walls every cycle
	SHOVE,  ## Lanes `size` columns wide from the pattern's front, each a block and the space behind it (Board._blocks): the boss steps first, then the lanes back to front, `apart` s from one to the next (less if they would take over half a cycle)
	INVADERS,  ## Squadrons every `size` columns from the pattern's front (Board._invaders), each sweeping on its own (Round, INVADERS): a square up or down a tick, `by` columns toward the paddle at a wall. Only the boss steps in the cycles, `by` columns at each start, banking none it could not take
	JOSTLE,  ## Crates of bricks (Board._jostle, Crate), racked on the grid until knocked loose (Round, JOSTLE): the whole field steps `by` columns at each cycle's start, the boss with it, and a loose crate slides and spins on its own as well
}

@export var waves := Waves.FIELD
## Columns each wave steps a cycle.
@export var by := 1
## A lane's or a square's width in columns, or a band's height in squares (`waves`).
@export var size := 8
## Seconds from one wave to the next (`waves`).
@export var apart := 0.0
## Seconds of play before the first cycle begins.
@export var first := 1.0
## Seconds from one cycle to the next.
@export var every := 1.0
## The share of `every` a step slides over, steadily, onto its squares (Round, SLIDES); at 0 it moves at once. At 1
## the field creeps on and never stops, and no glow or landing marks a step.
@export_range(0.0, 1.0) var glide := 0.5
## The advance's effects pushed harder, for a level whose blocks should feel heavy (207's Shove): a longer, wider, paler
## warning strip, a bigger landing shake, more squares off the front faces and a bigger swell (Fx's HEAVY_ constants).
@export var heavy := false
## How the boss lays the level as it comes on (Laying, Round, THE BOSS): the pattern's own rule, a script in
## src/sim/laying/; none lays nothing, and the boss comes on with the field from Board.length.
@export var lays: Laying
## Teeth (Board._teeth): the columns its front lane is cut short by, so the lanes start that far before the pattern's
## front column; 0 for none.
@export_storage var cut := 0
## BANDS: a ladder (March, 416). Each set of bands steps a whole repeat (Board.repeat), so it passes the other:
## Board.densify keeps `by` its layout's repeat, at the same columns a second. The boss steps with both sets, half its
## cycle's columns (rounded down) with the first and the rest with the later (Round, THE BOSS).
@export var ladder := false


## Seconds a step slides over (`glide`).
func slide_time() -> float:
	return glide * every


## True if the field creeps on and never stops (`glide`).
func creeps() -> bool:
	return glide >= 1.0


## The lane or column of squares (`size` columns from the pattern's front column `first`, the first `cut` short) the
## column `x` as painted is in.
func lane(x: int, first: int) -> int:
	return floori(float(x - first + cut) / size)


## Seconds into its cycle that a body whose squares as painted are `span` steps (`waves`), on a pattern whose front
## column is `first` and that repeats every `repeat` columns: `front` is the frontmost lane and `rear` the rearmost
## column of squares of any body, on a grid `height` squares tall in cycle `cycle` from 0. A body across waves goes
## with the later.
func wave_at(span: Rect2i, first: int, front: int, rear: int, repeat: int, height: int, cycle: int) -> float:
	match waves:
		Waves.LOCKS:  # the lock at the cycle's start, the step half a cycle on
			return every * 0.5
		Waves.TEETH:  # the floor's comb after the ceiling's: the odd lanes are on the ceiling in an even cycle
			for j in range(lane(span.position.x, first), lane(span.end.x - 1, first) + 1):
				if posmod(j, 2) == cycle % 2:
					return apart
		Waves.SHOVE:  # the boss (the one body the whole height) first, then back to front, by its back column
			if span.size.y >= height:
				return 0.0
			var last := lane(first + repeat - 1, first)
			return (last + 1 - lane(span.end.x - 1, first)) * minf(apart, every * 0.5 / (last + 2))
		Waves.INVADERS, Waves.JOSTLE:  # only the boss (the one body the whole height): the squadrons sweep on their own, and Jostle's field steps whole (Round, INVADERS, JOSTLE)
			return 0.0 if span.size.y >= height else INF
		Waves.ROWS:  # down in an even cycle, by its bottom row, up in an odd one, by its top row
			var count := ceili(float(height) / size)
			@warning_ignore("integer_division")
			var k := (span.end.y - 1) / size if cycle % 2 == 0 else count - 1 - span.position.y / size
			return k * every / count
		Waves.LANES:  # front to back, by its back column
			return (lane(span.end.x - 1, first) - front) * apart
		Waves.BANDS:  # B after A, or A after B below 0
			for y in range(span.position.y, span.end.y):
				if (y / size) % 2 == int(apart > 0.0):
					return absf(apart)
		Waves.PAIRS:  # the pairs back to front, and in each the front half a cycle after the rear
			var period := repeat if repeat > 0 else size * 2  # a pair and the gap behind it
			if span.size.y >= height:  # the boss (the one body the whole height): last, with the frontmost pair's front, so the field has made it room
				return (_pair(rear, period) - _pair(front, period)) * apart + every * 0.5
			var at := 0.0
			for j in range(lane(span.position.x, first), lane(span.end.x - 1, first) + 1):
				at = maxf(at, (_pair(rear, period) - _pair(j, period)) * apart + (every * 0.5 if posmod(j * size, period) < size else 0.0))
			return at
	return 0.0


# Where column of squares `j`'s pair stands, in pairs of 2 `size` columns from the pattern's front, on a pattern
# with a pair every `period` columns.
func _pair(j: int, period: int) -> float:
	return floori(float(j * size) / period) * period / (size * 2.0)
