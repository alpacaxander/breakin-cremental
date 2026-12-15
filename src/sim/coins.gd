class_name Coins
## The coin formula: one function that turns a tally into coins. Nothing else decides what a round pays.
##
## The formula is an open question (docs/design/overview.md, "Coins"). For now: every point of HP taken off a level
## brick scores 1 point, and a combo multiplies every point scored while it ran by the multiplier it reached.
## Written against the tally:
##
##     floor(stats.coins_per_brick * (tally.taken + sum over combos c of c.worth * (c.multiplier - 1) + tally.boss))
##
## So the HP taken pays once at x1 and each combo adds its bonus on top; the Summary shows them apart.
## tally.boss is the boss's lump sum, paid once and never multiplied. The sum before the floor is the round's score
## (points()).


## Coins for `points` points: floor(stats.coins_per_brick * points).
static func pay(points: float, stats: Balance) -> int:
	return floori(stats.coins_per_brick * points)


## What a combo adds on top of its points: their worth times its multiplier above 1.
static func bonus(run: Tally.Run) -> float:
	return run.worth * (run.multiplier - 1)


## The round's score in points: the HP taken, the combos' bonuses and the boss's lump sum.
static func points(tally: Tally, _stats: Balance) -> float:
	var sum := tally.taken + tally.boss
	for run in tally.combos:
		sum += bonus(run)
	return sum


static func total(tally: Tally, stats: Balance) -> int:
	return pay(points(tally, stats), stats)
