class_name Tally
extends RefCounted
## What a round has hit and broken so far. Coins are calculated from this (Coins.total), never handed out per
## brick, and the summary screen shows it.
##
## A level brick scores as it breaks: its size plus the level (Coins.worth), whatever its HP; a hit that leaves it
## standing scores nothing. The boss scores nothing, nor a brick it throws (Brick.thrown), nor a Vault's core.

## One combo: every point scored while it ran is paid again at its multiplier (Coins.total).
class Run:
	var count := 0  ## Bricks hit or broken in it
	var multiplier := 1  ## The multiplier it reached
	var worth := 0.0  ## Points scored while it ran: the breaks in it

## Level bricks broken, the boss left out.
var broken := 0
## Points the breaks of level bricks scored (Coins.worth).
var scored := 0.0
## The round's combos in order; the last is the running one while the round's combo.count > 0. Empty while
## combos are off.
var combos: Array[Run] = []
## The highest combo count the round reached.
var best_combo := 0
## Gold the round paid (Round, VAULTS): the Vaults' cores' and Gilded Bricks', outside the coins and the combo.
var gold := 0
## HP taken off every body, the boss and Vaults included, by source (Round.SOURCES; a ball hit's extras under Round.EXTRAS):
## what each proc upgrade's damage comes to. Overkill is not counted.
var damage := {}
## The same, the boss's alone.
var boss_damage := {}
## How the round ended, set once when it does (Round._end).
var score := 0.0  ## The score (Coins.points)
var cleared := false  ## The level is cleared: the boss died (Round.End.CLEARED)


## Counts a hit, broken or not, that scored `points` (0 for one that broke nothing, and for the boss). `combo` is
## the round's combo, already grown by this hit (count 0 while combos are off). Round counts `broken` itself.
func hit(combo: Combo, points: float) -> void:
	scored += points
	_record(combo, points)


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


## Counts `hp` taken off a body by `source` (damage), and off the boss too if `on_boss` (boss_damage).
func dealt(source: StringName, hp: float, on_boss := false) -> void:
	damage[source] = damage.get(source, 0.0) + hp
	if on_boss:
		boss_damage[source] = boss_damage.get(source, 0.0) + hp
