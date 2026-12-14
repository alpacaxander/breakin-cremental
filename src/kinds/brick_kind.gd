class_name BrickKind
extends Kind
## A special brick: power, gold, knockback, tough, splitter, booster. When a round is built, standard bricks are picked to become this
## kind by its count, then by its chance (see Round, "Building"). What it does when it breaks is its on_broken hook.

## The HP a brick has once it becomes this kind, whatever it had before.
@export var hp := 1
## How many bricks it counts as when coins are calculated (gold: 20). See Coins.
@export var worth := 1
## True for a gate brick (the Booster): balls and shots pass through it instead of bouncing, each pass a hit, and its
## on_ball_hit (on_shot_hit for a shot) runs as they go in (Round, GATE BRICKS).
@export var gate := false
