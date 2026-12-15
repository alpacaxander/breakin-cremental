class_name Tally
extends RefCounted
## What a round has hit and broken so far. Coins are calculated from this (Coins.total), never handed out per
## brick, and the summary screen shows it.
##
## Every hit on a level brick scores 1 point, the hit that breaks it too. So a brick with n HP scores n in all:
## the n - 1 in `dents`, the last in `broken`.

## One combo: every point scored while it ran is paid again at its multiplier (Coins.total).
class Run:
	var count := 0  ## Bricks hit or broken in it
	var multiplier := 1  ## The multiplier it reached
	var worth := 0  ## Points scored while it ran: its breaks and its dents

## Level bricks broken, the boss left out.
var broken := 0
## The round's combos in order; the last is the running one while the round's combo.count > 0. Empty while
## combos are off.
var combos: Array[Run] = []
## Hits that left a level brick standing: 1 point each.
var dents := 0
## The highest combo count the round reached.
var best_combo := 0
## The boss's lump sum in points: its hp, once it has died (Round, THE BOSS). 0 before then.
var boss := 0
## How the round ended, set once when it does (Round._end).
var score := 0  ## The score (Coins.points)
var cleared := false  ## The level is cleared: the boss died (Round.End.CLEARED)


## Counts a hit that left a level brick standing: 1 point. `combo` is the round's combo, already grown by this hit
## as by a break (count 0 while combos are off).
func dent(combo: Combo) -> void:
	dents += 1
	_record(combo, 1)


## Counts a brick that has just broken. `combo` is the round's combo, already grown by this break (count 0 while
## combos are off).
func add(combo: Combo) -> void:
	broken += 1
	_record(combo, 1)


# Keeps the best combo, and brings the running combo's Run up to `combo`, which a hit scoring
# `points` has just grown.
func _record(combo: Combo, points: int) -> void:
	best_combo = maxi(best_combo, combo.count)
	if combo.count == 0:
		return
	if combos.is_empty() or combo.count <= combos.back().count:  # a new combo (or one set up by hand)
		combos.append(Run.new())
	var run: Run = combos.back()
	run.count = combo.count
	run.multiplier = combo.multiplier
	run.worth += points
