extends BrickKind
## The Booster: a special gate brick (redesign.md, "Special bricks"). A ball passes through it instead of bouncing,
## leaves faster, and the brick loses 1 HP (Round, GATE BRICKS). Broken with no ball, it does nothing.

## Added to Ball.boost on every pass, before stats.booster_speed: 0.1 is a tenth of the ball's base speed (50 units/s at 500). The
## round caps the boost. It lasts the round: the paddle does not take it away (Round.add_kept_boost).
@export var boost := 0.0


func on_ball_hit(round: Round, ball: Ball, _hit: Hit) -> void:
	round.add_kept_boost(ball, boost + round.stats.booster_speed)


## A shot gets no speed from a Booster; with Booster Shot it is charged (Round, SHOTS).
func on_shot_hit(round: Round, shot: Shot, _hit: Hit) -> void:
	shot.charged = shot.charged or round.stats.booster_shot >= 1.0
