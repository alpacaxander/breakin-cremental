class_name Tally
extends RefCounted
## What a round has hit and broken so far. Coins are calculated from this (Coins.total), never handed out per
## brick, and the summary screen shows it.
##
## Every point of HP a hit takes off a level brick scores 1 point, the hit that breaks it too. So a brick with n HP
## scores n in all. The boss's HP scores nothing, nor a brick it throws (Brick.thrown); its kill pays its lump sum.

## One combo: every point scored while it ran is paid again at its multiplier (Coins.total).
class Run:
	var count := 0  ## Bricks hit or broken in it
	var multiplier := 1  ## The multiplier it reached
	var worth := 0.0  ## Points scored while it ran: the HP its hits took off level bricks

## Level bricks broken, the boss left out.
var broken := 0
## HP taken off level bricks, by every hit: 1 point each.
var taken := 0.0
## The round's combos in order; the last is the running one while the round's combo.count > 0. Empty while
## combos are off.
var combos: Array[Run] = []
## The highest combo count the round reached.
var best_combo := 0
## The boss's lump sum in points: its Board.boss_pay, once it has died (Round, THE BOSS). 0 before then.
var boss := 0
## Gold the Vaults' cores paid (Round, VAULTS): 1 a core, outside the coins and the combo.
var gold := 0
## HP taken off every body, the boss and Vaults included, by source (Round.SOURCES; a ball hit's extras under Round.EXTRAS):
## what each proc upgrade's damage comes to. Overkill is not counted.
var damage := {}
## How the round ended, set once when it does (Round._end).
var score := 0.0  ## The score (Coins.points)
var cleared := false  ## The level is cleared: the boss died (Round.End.CLEARED)


## Counts a hit, broken or not, that took `hp` off a brick (0 for the boss). `combo` is the round's combo, already
## grown by this hit (count 0 while combos are off). Round counts `broken` itself.
func hit(combo: Combo, hp: float) -> void:
	taken += hp
	_record(combo, hp)


# Keeps the best combo, and brings the running combo's Run up to `combo`, which a hit scoring
# `points` has just grown.
func _record(combo: Combo, points: float) -> void:
	best_combo = maxi(best_combo, combo.count)
	if combo.count == 0:
		return
	if combos.is_empty() or combo.count <= combos.back().count:  # a new combo (or one set up by hand)
		combos.append(Run.new())
	var run: Run = combos.back()
	run.count = combo.count
	run.multiplier = combo.multiplier
	run.worth += points


## Counts `hp` taken off a body by `source` (damage).
func dealt(source: StringName, hp: float) -> void:
	damage[source] = damage.get(source, 0.0) + hp
