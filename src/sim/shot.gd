class_name Shot
extends Ball
## A Cannon's shot (Round, SHOTS): a small square at the base speed that pierces level bricks, bounces off walls
## and placed items, and never touches the paddle. The round keeps shots in `shots`, apart from `balls`.

## True once it has passed through a Booster with Booster Shot (stats.booster_shot): every brick it hits then
## sets off a blast (Round._shot_blast).
var charged := false
## Seconds since it was fired. Past stats.shot_life it is gone.
var age := 0.0
