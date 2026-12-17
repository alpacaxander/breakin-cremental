# Bricks, damage and procs

Bricks have HP, the ball deals damage, and upgrades bring in procs, each with its own trigger: Explosion, Chain Lightning, Frag and Burn. Crit is a chance, Splitter makes splitter bricks that split the ball, Shove makes shove bricks that push the field back, Booster makes booster bricks that speed a ball up as it passes through, and Fracture makes Fracture bricks that break into smaller bricks that pay again; the Vault brings in Vaults, a gold core in a ring of small bricks, which pay gold. The [upgrade web](upgrades.md) brings them in and improves them. Every value is provisional, set by arithmetic, not measured. Lines marked *planned (13x)* are the incremental pacing design (133), not in the code yet.

See also: [overview.md](overview.md), [levels.md](levels.md), [physics.md](physics.md).

## Brick HP

- **Every painted level brick is plain.** Nothing is placed by counts. The five other kinds are made by chance as a brick is made, thrown ones too, in this order: the explosive brick, which Explosion makes (see "Procs"), the splitter, which Splitter makes (see "Splitters"), the shove brick, which Shove makes (see "Shove bricks"), the booster, which Booster makes (see "Booster bricks"), and last the Fracture brick, which Fracture makes (see "Fracture bricks"). A brick takes the first kind it rolls, so it is never two of them; the boss never rolls, and a thrown brick, of any kind, pays nothing. A plain brick is magenta, a Fracture brick magenta too with a hairline across it, an explosive one red, a splitter blue, a shove brick green, a booster lemon, the boss deep violet ([palette.md](../palette.md#brick-colour)). An explosive brick is a square cut out of plain bricks, with their HP by its area (see "Explosive bricks"); a splitter counts hits instead.
- **HP grows with depth.** Each level sets the HP at its pattern's front column and at its last column. In between it grows by the same factor each column, rounded to a whole number: HP(c) = round(front × (back ÷ front)^((c − first) ÷ (last − first))), where first and last are the pattern's front and last columns. A brick's HP is that times its painted HP (every level paints 1 HP today). The pattern's copies (see [levels.md](levels.md#building-a-level)) take their own column's HP.
- **HP grows with each level**, about ×8 to ×10 from one to the next: each level's front and back HP are in the table in [levels.md](levels.md#the-boss).

- **HP shows only as the hole.** No number shows, on a hit or anywhere: the hole is sized by the share of its HP a brick has lost ([art.md](../art.md#level-screen)).

## Damage

- **A ball's hit deals its damage:** (1 + 1 per Damage copy) × (1 + 25% per Damage % copy) × (1 + its conditional bonus) × its crit, and on the boss × (1 + 25% per Boss Damage copy), which a proc's share does not carry. With nothing owned it is 1. Level 1's bricks are scaled so it is too little at first, and the level's Damage copies take it to one hit for a front brick and two for a back one ([design.md](../design.md#progression)).
- **Conditional damage**. Each adds its share to one bonus for the hit, when its condition holds as the hit lands:
  - **Execute:** +20% per copy on a brick below half its HP.
  - **Opener:** +25% per copy on the first hit on an undamaged brick (one at its full HP).
  - **Deep Strike:** +1% per copy for each column the brick stands from the pattern's front, counted as its HP's column is (see "Brick HP"; a thrown brick counts as the pattern's last column), so it answers the HP's growth with depth. The boss takes none; Boss Damage is its.
  - They are a ball's hit's, as crit is; a proc's share carries them (see "Procs"). The round tallies the damage each adds, as it tallies each proc's, so the bot can report damage by source: the ball, crit's extra, Execute, Opener, Deep Strike, Boss Damage, Explosion, Lightning, Frag and Burn.
- **Crit.** Each ball hit has 5% chance per Crit copy to crit, 50% at most, dealing twice its damage, plus 25% of it per Crit Damage copy *(planned, 142; today +50% a copy)*.
- **Combo Damage.** While a combo runs, damage is raised by 10% of the combo's multiplier above ×1 per copy, the multiplier as the hit lands, before the hit grows it: with one copy, ×1.5 at a combo's ×6.
- **Damage is not rounded.** A brick's HP left can be a fraction; it breaks when that reaches 0. A hit takes off at most the HP left: damage past it is lost (there is no overkill).
- **The boss** takes damage as a brick does, once per hit: an explosion over several of its cells hurts it once.
- **Coins follow HP.** Every point of HP taken off a level brick pays 1 coin, times the combo's multiplier; the boss's HP pays nothing, and its kill pays its lump sum, flat ([overview.md](overview.md#coins)).

## Procs

Each proc has its own trigger, not a shared chance on a hit: Explosion comes from explosive bricks on the field, Chain Lightning from a chance that a static charge raises while the ball is away from the paddle, Frag from charges the paddle loads, and Burn from a high combo.

- **Proc damage.** Each proc deals a share of the damage of the ball's hit that started its chain (that hit's crit, conditional bonus and Combo Damage included): 50% to start, and each copy of its own damage upgrade adds 25% of it (Explosion Damage, Lightning Damage, Frag Damage, Burn Damage; 30 copies each, *planned, 142*). Burn's ticks deal half of Burn's share.
- **A proc's hit is a hit.** It takes HP, pays, grows the combo and restarts its window as a ball's does. It never crits or splits a ball (but a proc that breaks a splitter lets a ball out; see "Splitters"), never rolls Chain Lightning, spends no Frag charge and sets no brick burning: only a ball's hit does those. Whatever breaks a brick, a proc's hit included, sets off an explosive brick and spreads a burning one's fire (see "Chains").

| Proc | Trigger | What it does |
|---|---|---|
| **Explosion** | **Explosive bricks.** Each level brick rolls once, as it is made (the painted ones as the round opens, each copy of the pattern just before it comes in at the back), to hold an explosive brick: 2.25% with Explosion owned *(planned, 142: one key copy; today 0.75% per copy, three copies)*, divided by the explosive brick's area in grid squares (a quarter at 2 × 2, a sixteenth at 4 × 4), so the field's share of red stays the same as they grow. The boss never does (see "Explosive bricks") | An explosive brick goes off when it breaks, however it broke: a blast, a square centred on it reaching 4 grid squares (64 units; a grid square is 16 units, so a brick is 1 × 4) from its centre on every side for a 1 × 1, 8 for a 2 × 2 and 16 for a 4 × 4, and every level brick it overlaps takes a proc hit (at 64 units, 4 columns to each side and 1 brick row above and below). Past 1 × 1 it then throws 4 fragments (see "Explosive bricks"). Each Explosion Size copy makes every blast, a fragment's included, reach 2 grid squares (32 units) further on every side |
| **Chain Lightning** | **A chance, raised by static.** A ball's hit on a level brick (the boss included) has 6% chance with Chain Lightning owned *(planned, 142: one key copy; today 2% per copy, three copies)*, plus its ball's static charge. Each ball holds its own charge: it grows 2% a second while the ball is in play, up to 10%, and goes back to 0 when the paddle's face touches the ball. Each Static copy adds 2% a second to the growth, each Capacitor copy 10% to the cap (56% at most, with everything owned) | An arc jumps from the brick hit to 3 more bricks, one after another, 0.15 s a jump, the first 0.15 s after the hit. Each jump goes to a random level brick in view 90 to 200 units from the last one (centre to centre; the boss is in reach if one of its cells is) that this arc has not struck yet, which takes a proc hit; with none in reach the arc ends. Each Arcs copy adds 2 jumps. It costs a key ([upgrades.md](upgrades.md#rules)) |
| **Frag** | **Charges the paddle loads.** When the paddle's face touches a ball, or a ball waits on it to launch, it loads the ball with Frag's charges: 1, plus 1 per Magazine copy (a load fills the ball up, it doesn't add). Each of that ball's next hits on a level brick (the boss included), break or not, spends one | 0.15 s after the hit, the brick throws 3 shards from its cell's centre (from where it stood, if it broke), fanned 30° apart about the way the ball was going before it bounced, each turned up to 8° at random. A shard is a needle that flies 450 units a second for up to 260 units, bouncing off the top and bottom walls and passing through balls and the paddle; the first level brick it meets other than the one that threw it takes a proc hit, and the shard is gone. It is also gone at the back wall or the open side. Each Shards copy adds 2 shards. It costs a key |
| **Burn** | **A high combo.** While the combo's multiplier is ×7 or more, a ball's hit on a level brick (the boss included) sets it burning. Each Kindling copy lowers the threshold by 1, to ×2 with five *(planned, 142; today by 2, two copies)*. It needs Combo, and hangs off it on the web | The brick burns: 3 ticks, 0.5 s apart, each a proc hit. A burning brick doesn't catch again. When a burning brick breaks, however it broke, every level brick in view beside it (sharing an edge) catches 0.15 s later, whatever the combo |

### Explosive bricks

Explosion's bricks (ticket 128, from the mockup of 125). An explosive brick is a square of grid squares, red at every size, that grows with two upgrades on the web: 1 × 1 to start, 2 × 2 with Cluster and 4 × 4 with Payload as well.

- **Cut out of the plain bricks.** The brick that rolled is its back column; it covers that brick and, past 1 × 1, the plain bricks beside it toward the paddle in its brick row (2 columns at 2 × 2, 4 at 4 × 4), at a random height in the row (a 4 × 4 fills it). Those bricks give up its squares and keep the rest as shorter plain bricks, pieces as a Fracture brick's halves are (a 1 × 1 leaves a 1 × 1 and a 1 × 2 in its column, or a 1 × 3). Where the bricks beside it are not all plain (a gap, the pattern's edge, a special brick or one already cut) it is the biggest size that fits, 1 × 1 at least.
- **Its HP scales with its size.** It takes its squares' share of the HP of the bricks it is cut from, a quarter of a brick's a square: a 1 × 1 a quarter of its column's HP, a 2 × 2 a brick's, a 4 × 4 four bricks'. What is left of them keeps the rest, so the HP on the field is the same. Every HP taken off it pays as off any brick.
- **The procs.** A ball's hit takes what it struck. A proc's hit on a cell an explosive brick is in takes the explosive brick first (as a Vault's core), so a blast over a 4 × 4 hits it once for each of its 4 cells, by its 4 bricks' HP.
- **Fragments.** Past 1 × 1, once its blast is off it throws 4 fragments, explosive bricks of half its size: a 2 × 2 throws four 1 × 1s and a 4 × 4 four 2 × 2s, each of which throws its own four 1 × 1s as it goes off. They leave 90° apart from a random turn, each turned up to 20° more, and land 36 to 64 units out times half the thrower's size (`Round.FRAGMENT_GO`), anywhere on the grid, so a fragment and what it throws land inside its thrower's blast. Each flies 0.5 s (`Round.FRAGMENT_FLY`) through everything, then goes off where it lands as an explosive brick of its size does: a 1 × 1 blasts small, a 2 × 2 blasts medium and throws its own. A 4 × 4 is one large blast, 4 medium and 16 small.
- **A fragment's blast is a blast.** It deals the same damage, sets off the explosive bricks it breaks and hurts the boss once, however many of its cells it covers; fragments that land on the boss hurt it once each.

## Splitters

- **Where they come from.** A level brick rolls to be a splitter after the explosive roll (see "Brick HP"): 4% with Splitter owned *(planned, 142: one key copy; today 2% per copy)*.
- **Its HP counts hits.** A splitter takes 1 damage a hit, whatever the hit's damage, crit, Combo Damage or upgrades: it breaks on its first hit, plus 1 hit per Splitter Health copy. Each hit pays its share of the HP its column gives a plain brick (a 3-hit splitter in a 30-HP column pays 10 a hit), so a splitter pays as the brick it replaced would.
- **A ball that hits it splits** ([physics.md](physics.md#ball)): a copy goes on the way the ball came in. No split while 8 balls are in play.
- **A proc's hit only dents it**, but one that breaks it lets a ball out of its cell's centre, along the way the hit went.
- **Splitter Split.** A splitter breaks as a Fracture brick does (see "Fracture bricks"), once: when its hits are gone it breaks into 2 small splitters, its top and bottom halves (1 × 2 grid squares each), each with half its hits, so a 1-hit splitter's take 1 hit each and a 3-hit one's 2 each. A hit still takes at most 1, so each small one pays half of what its splitter did and the two pay it again, as a Fracture brick's halves do. A small one splits a ball as a splitter does, but leaves nothing when it breaks, so the chain ends. A ball's hit takes the one it struck, a proc's the top one, and the cell counts one break, when its last one goes. Fault Lines and Fracture don't apply to splitters. It looks as a Fracture brick does, in blue: a hairline across it while whole, one hole a small one.

## Shove bricks

Shove makes shove bricks: a level brick that is neither explosive nor a splitter has 2% chance per copy to be one, rolled as it is made, after the explosive and splitter rolls. A shove brick has its column's HP, as a plain one does. Its break, whatever broke it (a proc's included), pushes the whole field, the boss with it, back 1 column at the end of the step ([levels.md](levels.md#the-advance)); breaks in one step add up. No other break pushes. A small splitter is a splitter, so never a shove brick.

## Booster bricks

Booster makes booster bricks, for speed (the ball build cut an older booster; this one is new).

- **Where they come from.** A level brick rolls to be a booster after the shove roll (see "Brick HP"): 2% chance per Booster copy.
- **Its HP counts passes.** A ball passes through it without bouncing and goes on 25 units/s faster, plus 25 per Booster Speed copy, flat, for the rest of the round and with no cap ([physics.md](physics.md#ball)). Each pass takes 1, whatever the ball's damage, and a proc's hit takes 1 too; it has 3 and breaks at 0. Each pass pays its share of the HP its column gives a plain brick, as a splitter's hit does, so it pays as any level brick, and grows the combo and restarts its window. A pass sets off no proc and spends no Frag charge.
- **Looks:** lemon, the Speed hue ([palette.md](../palette.md#meanings)), with its HP as its hole and a dashed line down its middle in the background's colour, the way through (`LevelArena.BOOSTER_DASH`); not yet seen by the owner.

## Fracture bricks

Fracture makes bricks that break into smaller bricks, so the field holds more to break and pay for.

- **Where they come from.** A level brick rolls to be a Fracture brick last (see "Brick HP"): 3% chance per Fracture copy *(planned, 142; today 4%)*.
- **It breaks once its HP is gone.** It has its column's HP, as a plain brick does. When its HP is gone it breaks into its top and bottom halves (1 × 2 grid squares each), each a brick with half its HP, full. With Fault Lines each half, once its own HP is gone, breaks the same way into its quarters (1 × 1 grid square), each with a quarter; without it, or for a quarter, a piece's break leaves its place empty. A ball passes where a piece has gone.
- **Every piece pays its HP.** Each HP taken off a piece pays as off any brick, so the whole brick pays its HP, its halves pay it again and, with Fault Lines, its quarters a third time.
- **The procs.** A ball's hit takes the piece it struck. A proc's (a blast's, an arc's, a shard's, a burn's tick) hits the cell once, as any brick, and takes its top piece. The cell counts as one brick: Chain Lightning strikes it once, a burn on it keeps burning its pieces, and its fire spreads, and its break counts, only when its last piece goes. It is never explosive, so pieces don't add explosive bricks to a blast's reach.
- **Looks** ([art.md](../art.md#level-screen)): a plain magenta brick with a hairline across its middle, the break it takes next. Each piece is drawn as a brick, with its own hole and, if it has a break left, its own hairline.

## Vaults

The Vault upgrade brings in Vaults: a gold core in a ring of bricks that the ball has to break through, paying gold, a third resource beside coins and keys (mocked up in 117).

- **Where they come from.** With the Vault owned, as the round is built, each column of the pattern, front to last, has a 4% chance to bring one in, its core in the next column at a random height. A Vault goes only on cells the pattern and the other Vaults leave empty, so it never takes a plain brick's place: on Columns in the gaps between the walls, on Pairs in the empty rows, on Checkerboard in the empty squares. If its 3 × 3 does not fit there, there is none. It moves with the field.
- **The shape.** Squares of 1 × 1 grid square (16 × 16 units, a quarter of a brick, the size of a Fault Lines quarter), each 1 HP at every level: the core, the 8 round it, and 0 to 4 more touching those at random (8 to 12 in the ring), any that would not fit left out. The seams between them are narrower than the ball, so the ball reaches the core only through a gap it has broken.
- **The ring** is level bricks in all but their size and HP: each square pays 1 coin times the combo and grows the combo, and the procs hit them as any brick.
- **The core** pays 1 gold when it breaks, whatever broke it, and leaves the combo alone: its hit neither grows nor restarts it, and pays no coins. A proc reaches it through the ring: a blast, an arc, a shard or a burn's tick on its cell takes the core first. A ball's hit takes the square it struck.
- **Gold** shows left of the keys in the HUD with the Stack, and the Summary counts the cores broken and the gold they paid ([art.md](../art.md#hud-numbers)). It is saved, and it buys the Gold category's upgrades *(planned, 142; today Arena Size alone)* ([upgrades.md](upgrades.md#rules), "Gold").
- **Looks** ([art.md](../art.md#level-screen)): each square drawn as a brick, lit, the ring plain magenta and the core gold (`ffc825`, [palette.md](../palette.md#meanings)).

## Chains

**The triggers chain on their own**: a blast that breaks an explosive brick sets it off too, a burning brick that breaks spreads its fire, and every proc's hit grows the combo that keeps Burn on. A proc's hit sets off nothing else: an arc's or a shard's hit rolls no lightning and spends no charge.

- **0.15 s a step.** What a ball's hit sets off goes off at once (an arc's first jump comes a jump later, and Frag's shards 0.15 s after the hit). Each step after that lands 0.15 s (`Round.CHAIN_DELAY`) after the step before: an arc's next jump, a burn's spread, and an explosive brick a proc's hit breaks; a fragment lands 0.5 s after its thrower goes off. The delay runs on the round's clock and ends at the first step end past it, so it is the same every run.
- **No decay.** Every proc in a chain deals its share of the ball's hit that started the chain.
- **The blasts die out.** With every Explosion and Explosion Size copy owned, an explosive brick of each size going off reaches fewer than one other explosive brick on average on every level's pattern. Its fragments, and theirs, land and blast inside its own blast (see "Explosive bricks"), so that is the most level bricks its blast covers times the chance each holds one of its size: at 2.25%, 1 × 1s reaching 128 units give 19 × 2.25% = 0.43 on Columns, 24 × 2.25% = 0.54 on Pairs and 42 × 2.25% = 0.95 on Checkerboard; 2 × 2s reaching 192 at 0.56% give 0.13, 0.20 and 0.49; 4 × 4s reaching 320 at 0.14% give 0.03, 0.10 and 0.19 (`tests/cases/contracts.gd` checks it from the upgrade files). A rebalance that takes that to 1 or more lets one blast clear the field.
- **Nothing else caps a chain.** The field runs out first.
- **A chain still to land keeps the round alive:** an arc with jumps left, a shard in flight or waiting its 0.15 s, a burning brick, an explosive brick waiting its 0.15 s and a fragment in flight ([overview.md](overview.md#level-phases)).
- **How a cascade looks**: a proc's hit counts as any hit for the combo's effects, with no thinning for hits that come from procs; the procs' effects grow with the combo's heat as every effect does ([art.md](../art.md#effects)); and procs share a cap on the shake, as breaks do.

The numbers are in `data/balance.tres` and each upgrade's file in `data/upgrades/`.
