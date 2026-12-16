class_name Hit
extends RefCounted
## One contact between a ball and something solid. It is what Collide.sweep returns and the payload of
## Round.ball_bounced.

enum Surface {
	WALL,  ## The top, bottom or back wall. `normal` says which: DOWN, UP or LEFT
	PADDLE,
	SHIELD,  ## The Shield's face layer (Round, THE SHIELD). `normal` is RIGHT
	BRICK,  ## `cell` is set
}

var surface: Surface
## The ball's centre at the moment of contact, in round units.
var point: Vector2
## A unit vector pointing from the surface back toward the ball. A brick hit resolves against exactly one edge,
## so this is always one of LEFT, RIGHT, UP, DOWN.
var normal: Vector2
## How far the ball travelled along its direction before the contact, in units.
var travel: float
## BRICK only: the brick cell that was hit.
var cell: Vector2i
