extends AbilityKind
## The Valve: fired off the queue, it puts up `wall` the full height of the arena on the loss line for
## stats.valve_duration s (Round.raise_valve, VALVES). It fires no ball.

## The wall it puts up.
@export var wall: PlaceableKind


func use(round: Round) -> void:
	round.raise_valve(wall)
