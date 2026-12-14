extends AbilityKind
## Multiply: fired off the queue, every ball in play (Round.balls; not a caught, held or waiting ball, nor a shot)
## becomes `balls` balls. The copies leave from where it is, with its boost, turned `spread` degrees each way in turn
## (+spread, -spread, +2 spread ...), as plain balls: a charge stays with the original.
## ponytail: no ball is added once the round holds `cap`; each Multiply doubles the balls, so it keeps a long chain
## of them in step. Raise it if the sim keeps up.

@export var balls := 2
@export var spread := 30.0
@export var cap := 64


func use(round: Round) -> void:
	for ball: Ball in round.balls.duplicate():
		for i in range(1, balls):
			if round.balls.size() >= cap:
				return
			var turn := spread * ceili(i / 2.0) * (1 if i % 2 else -1)
			round.add_ball(ball.pos, ball.dir.rotated(deg_to_rad(turn)), ball.boost).kept = ball.kept
