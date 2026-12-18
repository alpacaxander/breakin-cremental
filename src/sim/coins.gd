class_name Coins
## The coin formula: one function that turns a tally into coins. Nothing else decides what a round pays.
##
## The formula is an open question (docs/design/overview.md, "Coins"). For now: every level brick broken scores its
## size plus the level, plus 1 a Bounty copy (worth()), whatever its HP, and a combo multiplies every point scored
## while it ran, Bounty's too, by the multiplier it reached. Written against the tally:
##
##     floor(stats.coins_per_brick * (tally.scored + sum over combos c of c.worth * (c.multiplier - 1)))
##
## So the breaks pay once at x1 and each combo adds its bonus on top; the Summary shows them apart. The boss pays
## nothing: its kill pays only the key of a first clear. The sum before the floor is the round's score (points()).


## Coins for `points` points: floor(stats.coins_per_brick * points).
static func pay(points: float, stats: Balance) -> int:
	return floori(stats.coins_per_brick * points)


## The points a brick's break scores on `board`: its size in squares, at most 4, plus Board.level, plus
## stats.brick_coins (Bounty's copies); none for the boss or a brick it threw.
static func worth(brick: Brick, board: Board, stats: Balance) -> int:
	if brick.boss or brick.thrown:
		return 0
	return mini(brick.squares().size(), 4) + board.level + int(stats.brick_coins)


## What a combo adds on top of its points: their worth times its multiplier above 1.
static func bonus(run: Tally.Run) -> float:
	return run.worth * (run.multiplier - 1)


## The round's score in points: the breaks and the combos' bonuses.
static func points(tally: Tally, _stats: Balance) -> float:
	var sum := tally.scored
	for run in tally.combos:
		sum += bonus(run)
	return sum


static func total(tally: Tally, stats: Balance) -> int:
	return pay(points(tally, stats), stats)
