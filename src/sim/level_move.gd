class_name LevelMove
extends Resource
## How a moving level comes on toward the paddle (Round, MOVING LEVELS). A level scene names one (levels/level.gd
## `advance`, Board.advance); with none it stands still. Every `every` s from `first` a cycle begins: each body on the
## field is sorted into a wave by where it stands in the pattern (`waves`), and each wave steps `by` columns at its
## own time into the cycle. `by` over `every` is how fast the field comes on.

enum Waves {
	FIELD,  ## One wave: the whole field at once
	LANES,  ## Lanes `size` columns wide from the pattern's front (a wall and the gap behind it) step front to back, `apart` s from one to the next
	BANDS,  ## Bands `size` square rows tall from the top, A and B by turns: the B bands step `apart` s after the A bands
	PAIRS,  ## Columns of squares `size` columns wide from the pattern's front, in pairs: the rear of a pair steps into the front's holes and the front follows half a cycle later; the pairs ripple back to front, `apart` s from one to the next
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
