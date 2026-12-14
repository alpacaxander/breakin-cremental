extends PlaceableKind
## The Cannon: a bar the ball bounces off. Every ball hit fires a shot out of its firing end (the +x end before it is
## turned), along its length (Round, SHOTS). One a Cannon Brick set up wears out after `hp` hits. A shot that touches
## it bounces off and fires nothing.


func on_ball_hit(round: Round, _ball: Ball, hit: Hit) -> void:
	round.fire_cannon(hit.item)
