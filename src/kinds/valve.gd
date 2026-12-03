extends PlaceableKind
## The Valve: a one-way wall. A ball or shot passes it along its chevrons and bounces off its face the other way,
## and a bounce lets everything through both ways for a while (Round, VALVES).


func on_ball_hit(round: Round, ball: Ball, hit: Hit) -> void:
	round.bounce_valve(hit.item, ball, hit)


func on_shot_hit(round: Round, shot: Shot, hit: Hit) -> void:
	round.bounce_valve(hit.item, shot, hit)
