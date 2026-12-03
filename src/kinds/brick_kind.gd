class_name BrickKind
extends Kind
## A special brick: power, gold, hourglass, tough. When a round is built, rolls() standard bricks are replaced by
## this kind (see Round, "Building"). What it does when it breaks is its on_broken hook.

## The HP a brick has once it becomes this kind, whatever it had before.
@export var hp := 1
## How many bricks it counts as when coins are calculated (gold: 20). See Coins.
@export var worth := 1
## 0: a count, each copy owned replaces one brick (hourglass, power). Above 0: a share, each copy replaces this
## much of the level's standard bricks on the grid at the start, rounded, at least 1 (gold, tough: 0.05).
@export var share := 0.0


## How many bricks `copies` owned replace among `standard` standard bricks (upgrades.md, "Counts come from ranks").
func rolls(copies: int, standard: int) -> int:
	return copies * (maxi(1, roundi(share * standard)) if share > 0.0 else 1)
