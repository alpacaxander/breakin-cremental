class_name Ball
extends RefCounted
## One ball in a round. The round moves it; views read it every frame.

## Unique within its round, counted up from 0 in the order balls are made. Views key on it.
var id: int
## The centre, in round units.
var pos: Vector2
## The direction of travel, a unit vector. A bounce changes this and nothing else.
var dir: Vector2
## The side of its square, in units (Balance.ball_size).
var size: float
## Units a second added to its speed: 0 is no boost. The ball's speed is always stats.ball_speed + boost (see
## Round.speed_of), with no cap: each of its hits on the boss adds stats.boss_boost (Boss Rush) and each pass through
## a booster stats.booster_boost (Round, BOOSTERS), and it lasts as long as the ball.
var boost := 0.0
## Chain Lightning's static charge, added to its chance on this ball's hits (Round, PROCS AND CHAINS). 0 at the start.
var static_charge := 0.0
## Frag's charges left: each of this ball's next brick hits spends one (Round, PROCS AND CHAINS). 0 at the start.
var frag_charges := 0
## Its own hits that crit in a row, toward the Black hole (Round, THE BLACK HOLE). 0 at the start.
var streak := 0
## Overkill's carry: damage its next brick hit adds (Round, A BALL'S HIT). 0 at the start.
var overkill := 0.0
## Rules only: the straight line the ball is on. It began at `from` and the ball is `gone` units along it, so
## pos is always from + dir * gone. The sweep measures every contact from `from`, never from pos, so where a
## ball bounces next does not depend on how the time was cut into steps.
var from: Vector2
var gone := 0.0
## Rules only: true when the minimum angles have turned this ball straight back along the line it came on, so
## the next time they would, it goes to the other side (Round, ONE BOUNCE).
var back := false
## Rules only: how many times a slide has pushed it out of a body (Round._nudge).
var pushes := 0
## Rules only: the boosters it went into since it last turned (Round, BOOSTERS), so the sweep does not meet one again
## on its way out. put() clears it.
var through: Array[Brick] = []


## Puts the ball at a point, heading along a unit vector, and starts its line there. The round aims a ball with
## this after every bounce. Setting pos or dir by hand also works: the round sees it on the ball's next move.
func put(p_pos: Vector2, p_dir: Vector2) -> void:
	pos = p_pos
	dir = p_dir
	from = p_pos
	gone = 0.0
	through.clear()


## The ball's square, in units.
func rect() -> Rect2:
	return Rect2(pos - Vector2.ONE * size * 0.5, Vector2.ONE * size)
