class_name LevelMove
extends Resource
## One group of a moving level's bricks and when it steps toward the paddle (Round, MOVING LEVELS). A level scene
## lists them in `moves` (levels/level.gd); Levels.read gives each level brick the first move whose `cells` hold
## it as painted (Brick.group, the move's index), and a brick no move holds stands still.

## Brick cells (column, brick row) as painted. A brick inside any of them moves with this group; with none, every
## brick an earlier move did not take does.
@export var cells: Array[Rect2i] = []
## Columns toward the paddle at each step.
@export var by := 1
## Seconds of play before the first step.
@export var first := 3.0
## Seconds between steps.
@export var every := 3.0


## True if a brick painted at `cell` moves with this group (before any earlier move is asked).
func holds(cell: Vector2i) -> bool:
	return cells.is_empty() or cells.any(func(r: Rect2i) -> bool: return r.has_point(cell))
