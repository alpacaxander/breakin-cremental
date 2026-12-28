class_name Combo
extends RefCounted
## The combo of one round. The round owns it and changes it; screens read it.
##
## Combos are off until the Combo upgrade is bought (stats.combo_rank 0): count stays 0 and multiplier stays 1.
## With combos on, every hit on a level brick, broken or not, adds 1 to count and
## restarts the window, starting a combo if none is running. When the window runs out the combo resets.
## The numbers and the two formulas are in Balance, under "Combo".

## Hits and breaks in the combo that is running. 0 when none is.
var count := 0
## What a point scored now is worth: coins = points * multiplier. Whole, and at least 1.
var multiplier := 1
## Seconds left to hit the next brick before the combo resets. 0 when no combo is running.
var time_left := 0.0
## The full length of the window that is counting down, so time_left / window is the HUD bar's fill.
## 0 when no combo is running.
var window := 0.0


## A level brick was hit or a brick broke: the combo grows by one and its window starts again. The round calls
## this only while combos are on. `gone` is the seconds of the step already gone at the hit, which the step's tick
## still takes off, so the window counts from the hit, whatever the step size; a combo whose window ran out in
## them resets first. True if it did.
func add(stats: Balance, gone := 0.0) -> bool:
	var ran_out := count > 0 and time_left - gone <= Round.TIME_SLOP
	if ran_out:
		count = 0
	count += 1
	@warning_ignore("integer_division")
	multiplier = 1 + count / maxi(stats.combo_breaks_per_step, 1)
	window = maxf(stats.combo_window_min, start_window(stats, stats.combo_rank) * pow(stats.combo_window_shrink, multiplier - 1))
	time_left = window + gone
	return ran_out


## The window before it shrinks, at combo_rank `rank` (1: combos on, each rank above widens it).
static func start_window(stats: Balance, rank: float) -> float:
	return stats.combo_window + stats.combo_window_per_rank * (rank - 1.0)


## Counts the window down by `delta` seconds. True if a combo was running and has just run out: it is reset.
## Less than Round.TIME_SLOP left is none (see there): a 1.6 s window at 60
## steps a second is gone on step 96, not on step 97 at the rates where rounding leaves a hair over 0.
func tick(delta: float) -> bool:
	if count == 0:
		return false
	time_left -= delta
	if time_left > Round.TIME_SLOP:
		return false
	count = 0
	multiplier = 1
	time_left = 0.0
	window = 0.0
	return true
