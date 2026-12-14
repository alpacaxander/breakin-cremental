class_name PlaceableKind
extends Kind
## An item on a Layout. Nothing places one now (ticket 031); the kinds stay for the special bricks of tickets
## 034 to 040. A layout may hold stats.count(id) of it.
## The two placements are docs/design/placeables.md's free-form items and placeable bricks; Layout.fits holds
## their rules.

enum Placement {
	FREE,  ## Anywhere in the grid area, not snapped. A rectangle the ball bounces off. Uses size, turn
	BRICK,  ## Snaps to an empty brick cell and becomes a brick of this kind there, with `hp`
}

@export var placement: Placement
## In round units. FREE: the rectangle's width by height before it is turned. BRICK: unused, it fills its brick
## cell.
@export var size: Vector2
## FREE only: degrees the rectangle is always turned by, clockwise on screen. The Bumper is 30 x 30 with turn 45.
@export var turn: float
## FREE only: true if the player may rotate it. Its Layout.Item.rot is then added to `turn`.
@export var rotatable: bool
## FREE only: a one-way wall (the Valve). A ball or shot moving along its +x (before it is turned) passes through it
## and one moving against it bounces off, unless it is cooling (Round, VALVES).
@export var one_way := false
## FREE only: a Black Hole. Not solid: it pulls balls, holds one that reaches it and sends it out (Round, BLACK HOLES).
@export var hole := false
## FREE only: the advance and a knockback pass under it and never push it (the Black Hole, the Cannon).
@export var still := false
## FREE only: the stat whose value is added to size.y, its length (the Valve's valve_size); &"" for none. Layout.fits
## sets Layout.Item.grow from it.
@export var grow_stat: StringName
## BRICK: the placed brick's HP. FREE: the hits one a special brick sets up takes before it is gone (the Cannon:
## Round, SHOTS).
@export var hp := 1
## BRICK only: true for a block that never breaks (Refresh). The ball bounces off it as off a brick, and a hit
## from a ball, a blast or a Zap takes no HP: it counts in the tally's `hits`, emits brick_hit and calls on_hit.
@export var unbreakable := false
## Unbreakable only: the block is drawn as a frame round this many base-colour panes, stacked, so blocks that do
## different things look different (Refresh 2).
@export var panes := 1
