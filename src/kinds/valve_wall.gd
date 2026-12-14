extends PlaceableKind
## The Valve's wall: a one-way wall. A ball or shot passes it along its chevrons and bounces off its face the other
## way, a ball with stats.valve_kick on its boost (Round, VALVES). The Valve power puts one up (src/kinds/valve.gd);
## nothing places it.


func on_ball_hit(round: Round, ball: Ball, hit: Hit) -> void:
	round.set_boost(ball, ball.boost + round.stats.valve_kick)
	round.bounce_valve(hit.item, ball, hit)


func on_shot_hit(round: Round, shot: Shot, hit: Hit) -> void:
	round.bounce_valve(hit.item, shot, hit)
