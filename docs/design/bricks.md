# Bricks, damage and procs

Bricks have HP, the ball deals damage, and upgrades give hits a chance to set off procs: Explosion, Chain Lightning, Frag and Burn. Crit, Split and Shove are chances too. The [upgrade web](upgrades.md) brings them in and improves them. Every value is provisional: the numbers are the 072 spec's (`plan/mockups-ball/r/072-1-upgrade-list.html`, gallery #m072-1), set by arithmetic in its model, not measured.

See also: [overview.md](overview.md), [levels.md](levels.md), [physics.md](physics.md).

## Brick HP

- **Every level brick is plain.** There are no special kinds: no gold, tough, Splitter, Booster, Knockback, Black Hole, Cannon or power bricks, and nothing is placed by counts or chances. A plain brick is magenta, the boss deep violet ([palette.md](../palette.md#brick-colour)).
- **HP grows with depth.** Each level sets the HP at its pattern's front column and at its last column. In between it grows by the same factor each column, rounded to a whole number: HP(c) = round(front × (back ÷ front)^((c − first) ÷ (last − first))), where first and last are the pattern's front and last columns. A brick's HP is that times its painted HP (every level paints 1 HP today). The pattern's copies (see [levels.md](levels.md#building-a-level)) take their own column's HP.
- **HP grows with each level**, about ×8 to ×10 from one to the next:

  | Level | Front HP | Back HP | Columns | Boss HP |
  |---|---|---|---|---|
  | 1 Columns | 1 | 5 | 34 to 67 | 125 |
  | 2 Pairs | 8 | 32 | 24 to 83 | 6,000 |
  | 3 Checkerboard | 75 | 300 | 48 to 115 | 80,000 |

- **HP shows only as the hole.** No number shows, on a hit or anywhere: the hole is sized by the share of its HP a brick has lost ([art.md](../art.md#level-screen)).

## Damage

- **A ball's hit deals its damage:** (1 + 1 per Damage copy) × (1 + 25% per Damage % copy). With nothing owned it is 1, so level 1's front bricks break on one hit.
- **Crit.** Each ball hit has 5% chance per Crit copy to crit, dealing twice its damage, plus 50% of it per Crit Damage copy (×2, ×2.5 … ×4 with four).
- **Combo Damage.** While a combo runs, damage is raised by 10% of the combo's multiplier above ×1 per copy, the multiplier as the hit lands, before the hit grows it: with one copy, ×1.5 at a combo's ×6.
- **Damage is not rounded.** A brick's HP left can be a fraction; it breaks when that reaches 0. A hit takes off at most the HP left: damage past it is lost (there is no overkill).
- **The boss** takes damage as a brick does, once per hit: an explosion over several of its cells hurts it once.
- **Coins follow HP.** Every point of HP taken off a level brick pays 1 coin, times the combo's multiplier; the boss's HP pays nothing, and its kill pays its lump sum, flat ([overview.md](overview.md#coins)).

## Procs

A ball's hit on a level brick (the boss included) rolls each proc owned: each copy adds 4% chance. Frag rolls on the hit's break instead. Any that land go off together.

- **Proc damage.** A proc's hit deals 50% of the damage of the ball's hit that set it off (its crit and Combo Damage included), raised by 25% of that per Proc Damage copy (50%, 62.5% … 100% with four).
- **A proc's hit is a hit.** It takes HP, pays, grows the combo and restarts its window as a ball's does. It never rolls procs, crit or Split, except through Cascade (see "Chains").

| Proc | What it does | Upgrades |
|---|---|---|
| **Explosion** | Blasts every level brick within 1 square (64 units) of the cell edges of the brick hit, that brick included, as today's Blast did: each takes a proc hit. Each Explosion Size copy reaches one square further | Explosion (+4%, 5 copies), Explosion Size (2) |
| **Chain Lightning** | An arc jumps from the brick hit to 3 more bricks, one after another, 0.15 s a jump, the first 0.15 s after the hit. Each jump goes to a random level brick in view 90 to 200 units from the last one (centre to centre; the boss is in reach if one of its cells is) that this arc has not struck yet, which takes a proc hit; with none in reach the arc ends. Each Arcs copy adds 2 jumps. Its first copy costs a key ([upgrades.md](upgrades.md#rules)) | Chain Lightning (+4%, 5), Arcs (2) |
| **Frag** | A brick a ball's hit breaks throws 3 shards, fanned 30° apart about the way the ball was going, each turned up to 8° at random. A shard is a needle that flies 450 units a second for up to 260 units, bouncing off the top and bottom walls and passing through balls and the paddle; the first level brick it meets takes a proc hit, and the shard is gone. It is also gone at the back wall or the open side. Each Shards copy adds 2 shards. Its first copy costs keys | Frag (+4%, 3), Shards (1) |
| **Burn** | The brick hit burns: 3 ticks, 0.5 s apart, each a proc hit at half the proc damage. A burning brick doesn't catch again. When a burning brick breaks, however it broke, every level brick beside it (sharing an edge) catches 0.15 s later | Burn (+4%, 2) |

Two upgrades extend every proc: **Proc Damage** (above) and **Cascade** (below).

## Other chances

| Chance | What it does | Upgrade |
|---|---|---|
| **Split** | A ball's hit on a level brick has 3% chance per copy to split the ball: a copy leaves from where it struck ([physics.md](physics.md#ball)). No split while 8 balls are in play | Split (2 copies) |
| **Shove** | Every break, whatever broke it, has 2% chance per copy to push the whole field, the boss with it, back 1 column at the end of the step, as the cut Knockback did ([levels.md](levels.md#the-advance)) | Shove (3) |

## Chains

**Everything chains through Cascade.** With Cascade, a proc's hit rolls every proc owned at 25% of its chance per copy (Frag on the proc hit's break), so one ball hit can set off a chain that clears the screen.

- **0.15 s a step.** A proc a ball's hit sets off goes off at once (an arc's first jump comes a jump later). Each step it sets off after that lands 0.15 s (`Round.CHAIN_DELAY`) after the step before: an arc's next jump, a burn's spread, and every proc a proc's hit sets off through Cascade. The delay runs on the round's clock and ends at the first step end past it, so it is the same every run.
- **No decay.** Every proc in a chain deals the proc damage of the ball's hit that started the chain.
- **Nothing caps a chain.** The field runs out first.
- **A chain still to land keeps the round alive:** an arc with jumps left, a shard in flight, a burning brick and a proc waiting its 0.15 s ([overview.md](overview.md#level-phases)).
- **How a cascade looks** (074, decided in 078): a proc's hit counts as any hit for the combo's effects, with no thinning for hits that come from procs; the procs' effects grow with the combo's heat as every effect does ([art.md](../art.md#effects)); and procs share a cap on the shake, as breaks do.

The numbers are in `data/balance.tres` and each upgrade's file in `data/upgrades/`.
