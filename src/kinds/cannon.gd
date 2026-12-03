extends PlaceableKind
## The Cannon: a bar the ball bounces off. Every touch, by a ball or a shot, fires a shot out of its firing end
## (the +x end before it is turned), along its length (Round, SHOTS).


func on_ball_hit(round: Round, _ball: Ball, hit: Hit) -> void:
	round.fire_cannon(hit.item)


func on_shot_hit(round: Round, _shot: Shot, hit: Hit) -> void:
	round.fire_cannon(hit.item)
