extends PlaceableKind
## The Booster: a gate the ball passes through and leaves faster.

## Added to Ball.boost on every hit, before stats.booster_speed: 0.1 is a tenth of the ball's base speed (50 units/s at 500). The
## round caps the boost. It lasts the round: the paddle does not take it away (Round.add_kept_boost).
@export var boost := 0.0


func on_ball_hit(round: Round, ball: Ball, _hit: Hit) -> void:
	round.add_kept_boost(ball, boost + round.stats.booster_speed)


## A shot gets no speed from a Booster; with Booster Shot it is charged (Round, SHOTS).
func on_shot_hit(round: Round, shot: Shot, _hit: Hit) -> void:
	shot.charged = shot.charged or round.stats.booster_shot >= 1.0
