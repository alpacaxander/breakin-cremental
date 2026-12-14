extends BrickKind
## The Black Hole Brick: when it goes off it spawns `holes` Black Holes for each copy of its upgrade
## (stats.black_hole_count), each lasting `seconds`, at least `apart` units from every other (Round.spawn_holes). A
## level gets at most `most` of the brick, so copies raise what one does instead of how many there are.

## The Black Hole it spawns.
@export var hole: PlaceableKind
## Holes spawned per copy of the upgrade.
@export var holes := 2
## Seconds each hole lasts.
@export var seconds := 6.0
## Least distance, in units, between two holes' centres.
@export var apart := 128.0


func on_broken(round: Round, _cell: Vector2i, _brick: Brick, _cause: Round.Cause, _dir: Vector2, _ball: Ball) -> void:
	round.spawn_holes(hole, holes * round.stats.count(id), seconds, apart)
