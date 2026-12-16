# Bricks, damage and procs

Bricks have HP, the ball deals damage, and upgrades bring in procs, each with its own trigger: Explosion, Chain Lightning, Frag and Burn. Crit is a chance, Splitter makes splitter bricks that split the ball, Shove makes shove bricks that push the field back, and Fracture makes Fracture bricks that break into smaller bricks that pay again; the Vault brings in Vaults, a gold core in a ring of small bricks, which pay gold. The [upgrade web](upgrades.md) brings them in and improves them. Every value is provisional, set by arithmetic, not measured.

See also: [overview.md](overview.md), [levels.md](levels.md), [physics.md](physics.md).

## Brick HP

- **Every painted level brick is plain.** Nothing is placed by counts. The four other kinds are made by chance as a brick is made, thrown ones too: the explosive brick, which Explosion makes (see "Procs"), the splitter, which Splitter makes (see "Splitters"), the shove brick, which Shove makes (see "Shove bricks"), and the Fracture brick, which Fracture makes (see "Fracture bricks"); a brick is never two of them. A plain brick is magenta, a Fracture brick magenta too with a hairline across it, an explosive one red, a splitter blue, a shove brick green, the boss deep violet ([palette.md](../palette.md#brick-colour)). An explosive brick has its column's HP, as a plain one does; a splitter counts hits instead.
- **HP grows with depth.** Each level sets the HP at its pattern's front column and at its last column. In between it grows by the same factor each column, rounded to a whole number: HP(c) = round(front × (back ÷ front)^((c − first) ÷ (last − first))), where first and last are the pattern's front and last columns. A brick's HP is that times its painted HP (every level paints 1 HP today). The pattern's copies (see [levels.md](levels.md#building-a-level)) take their own column's HP.
- **HP grows with each level**, about ×8 to ×10 from one to the next: each level's front and back HP are in the table in [levels.md](levels.md#the-boss).

- **HP shows only as the hole.** No number shows, on a hit or anywhere: the hole is sized by the share of its HP a brick has lost ([art.md](../art.md#level-screen)).

## Damage

- **A ball's hit deals its damage:** (1 + 1 per Damage copy) × (1 + 25% per Damage % copy). With nothing owned it is 1, so level 1's front bricks break on one hit.
- **Crit.** Each ball hit has 5% chance per Crit copy to crit, dealing twice its damage, plus 50% of it per Crit Damage copy (×2, ×2.5 … ×4 with four).
- **Combo Damage.** While a combo runs, damage is raised by 10% of the combo's multiplier above ×1 per copy, the multiplier as the hit lands, before the hit grows it: with one copy, ×1.5 at a combo's ×6.
- **Damage is not rounded.** A brick's HP left can be a fraction; it breaks when that reaches 0. A hit takes off at most the HP left: damage past it is lost (there is no overkill).
- **The boss** takes damage as a brick does, once per hit: an explosion over several of its cells hurts it once.
- **Coins follow HP.** Every point of HP taken off a level brick pays 1 coin, times the combo's multiplier; the boss's HP pays nothing, and its kill pays its lump sum, flat ([overview.md](overview.md#coins)).

## Procs

Each proc has its own trigger, not a shared chance on a hit: Explosion comes from explosive bricks on the field, Chain Lightning from a chance that a static charge raises while the ball is away from the paddle, Frag from charges the paddle loads, and Burn from a high combo.

- **Proc damage.** Each proc deals a share of the damage of the ball's hit that started its chain (that hit's crit and Combo Damage included): 50% to start, and each copy of its own damage upgrade adds 25% of it (Explosion Damage, Lightning Damage, Frag Damage, Burn Damage; 150% with four, 125% with three). Burn's ticks deal half of Burn's share.
- **A proc's hit is a hit.** It takes HP, pays, grows the combo and restarts its window as a ball's does. It never crits or splits a ball (but a proc that breaks a splitter lets a ball out; see "Splitters"), never rolls Chain Lightning, spends no Frag charge and sets no brick burning: only a ball's hit does those. Whatever breaks a brick, a proc's hit included, sets off an explosive brick and spreads a burning one's fire (see "Chains").

| Proc | Trigger | What it does |
|---|---|---|
| **Explosion** | **Explosive bricks.** Each level brick rolls once, as it is made (the painted ones as the round opens, each copy of the pattern just before it comes in at the back), to be explosive: 0.75% chance per Explosion copy. The boss never is | An explosive brick blasts when it breaks, however it broke: the blast is a square centred on the brick, reaching 4 grid squares (64 units; a grid square is 16 units, so a brick is 1 × 4) from its centre on every side, and every level brick it overlaps takes a proc hit: 4 columns to each side and 1 brick row above and below. Each Explosion Size copy reaches 2 grid squares (32 units) further on every side |
| **Chain Lightning** | **A chance, raised by static.** A ball's hit on a level brick (the boss included) has 2% chance per Chain Lightning copy, plus its ball's static charge. Each ball holds its own charge: it grows 2% a second while the ball is in play, up to 10%, and goes back to 0 when the paddle's face touches the ball. Each Static copy adds 2% a second to the growth, each Capacitor copy 10% to the cap (46% at most, with everything owned) | An arc jumps from the brick hit to 3 more bricks, one after another, 0.15 s a jump, the first 0.15 s after the hit. Each jump goes to a random level brick in view 90 to 200 units from the last one (centre to centre; the boss is in reach if one of its cells is) that this arc has not struck yet, which takes a proc hit; with none in reach the arc ends. Each Arcs copy adds 2 jumps. Its first copy costs a key ([upgrades.md](upgrades.md#rules)) |
| **Frag** | **Charges the paddle loads.** When the paddle's face touches a ball, or a ball waits on it to launch, it loads the ball with Frag's charges: 1, plus 1 per Magazine copy (a load fills the ball up, it doesn't add). Each of that ball's next hits on a level brick (the boss included), break or not, spends one | 0.15 s after the hit, the brick throws 3 shards from its cell's centre (from where it stood, if it broke), fanned 30° apart about the way the ball was going before it bounced, each turned up to 8° at random. A shard is a needle that flies 450 units a second for up to 260 units, bouncing off the top and bottom walls and passing through balls and the paddle; the first level brick it meets other than the one that threw it takes a proc hit, and the shard is gone. It is also gone at the back wall or the open side. Each Shards copy adds 2 shards. Its first copy costs keys |
| **Burn** | **A high combo.** While the combo's multiplier is ×7 or more, a ball's hit on a level brick (the boss included) sets it burning. Each Kindling copy lowers the threshold by 2 (×5, ×3). It needs Combo | The brick burns: 3 ticks, 0.5 s apart, each a proc hit. A burning brick doesn't catch again. When a burning brick breaks, however it broke, every level brick in view beside it (sharing an edge) catches 0.15 s later, whatever the combo |

## Splitters

- **Where they come from.** Each level brick that did not roll explosive rolls once, as it is made (when explosive bricks roll), to be a splitter: 2% chance per Splitter copy. The boss never is; a thrown brick can be, and pays nothing as any thrown brick.
- **Its HP counts hits.** A splitter takes 1 damage a hit, whatever the hit's damage, crit, Combo Damage or upgrades: it breaks on its first hit, plus 1 hit per Splitter Health copy. Each hit pays its share of the HP its column gives a plain brick (a 3-hit splitter in a 30-HP column pays 10 a hit), so a splitter pays as the brick it replaced would.
- **A ball that hits it splits** ([physics.md](physics.md#ball)): a copy goes on the way the ball came in. No split while 8 balls are in play.
- **A proc's hit only dents it**, but one that breaks it lets a ball out of its cell's centre, along the way the hit went.
- **Splitter Split.** A splitter breaks as a Fracture brick does (see "Fracture bricks"), once: when its hits are gone it breaks into 2 small splitters, its top and bottom halves (1 × 2 grid squares each), each with half its hits, so a 1-hit splitter's take 1 hit each and a 3-hit one's 2 each. A hit still takes at most 1, so each small one pays half of what its splitter did and the two pay it again, as a Fracture brick's halves do. A small one splits a ball as a splitter does, but leaves nothing when it breaks, so the chain ends. A ball's hit takes the one it struck, a proc's the top one, and the cell counts one break, when its last one goes. Fault Lines and Fracture don't apply to splitters. It looks as a Fracture brick does, in blue: a hairline across it while whole, one hole a small one.

## Shove bricks

Shove makes shove bricks: a level brick that is neither explosive nor a splitter has 2% chance per copy to be one, rolled as it is made, after the explosive and splitter rolls. A shove brick has its column's HP, as a plain one does. Its break, whatever broke it (a proc's included), pushes the whole field, the boss with it, back 1 column at the end of the step ([levels.md](levels.md#the-advance)); breaks in one step add up. No other break pushes. A small splitter is a splitter, so never a shove brick.

## Fracture bricks

Fracture makes bricks that break into smaller bricks, so the field holds more to break and pay for.

- **Where they come from.** A level brick that rolled none of the other kinds rolls once more, last, as it is made: 4% chance per Fracture copy. The boss never is; a thrown brick can be, and pays nothing as any thrown brick. Explosive bricks, splitters and shove bricks never are: it is a plain brick's.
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
- **Gold** shows left of the keys in the HUD with the Stack, and the Summary counts the cores broken and the gold they paid ([art.md](../art.md#hud-numbers)). It is saved, and it buys the Gold category's upgrades, Arena Size alone ([upgrades.md](upgrades.md#rules), "Gold").
- **Looks** ([art.md](../art.md#level-screen)): each square drawn as a brick, lit, the ring plain magenta and the core gold (`ffc825`, [palette.md](../palette.md#meanings)).

## Chains

**The triggers chain on their own**: a blast that breaks an explosive brick sets it off too, a burning brick that breaks spreads its fire, and every proc's hit grows the combo that keeps Burn on. A proc's hit sets off nothing else: an arc's or a shard's hit rolls no lightning and spends no charge.

- **0.15 s a step.** What a ball's hit sets off goes off at once (an arc's first jump comes a jump later, and Frag's shards 0.15 s after the hit). Each step after that lands 0.15 s (`Round.CHAIN_DELAY`) after the step before: an arc's next jump, a burn's spread, and an explosive brick a proc's hit breaks. The delay runs on the round's clock and ends at the first step end past it, so it is the same every run.
- **No decay.** Every proc in a chain deals its share of the ball's hit that started the chain.
- **The blasts die out.** With every Explosion and Explosion Size copy owned, a blast reaches fewer than one other explosive brick on average on every level's pattern: the most level bricks its reach covers times the spawn chance (at 128 units and 2.25%: 19 × 2.25% = 0.43 on Columns, 24 × 2.25% = 0.54 on Pairs, 42 × 2.25% = 0.95 on Checkerboard; `tests/cases/contracts.gd` checks it from the upgrade files). A rebalance that takes that to 1 or more lets one blast clear the field.
- **Nothing else caps a chain.** The field runs out first.
- **A chain still to land keeps the round alive:** an arc with jumps left, a shard in flight or waiting its 0.15 s, a burning brick and an explosive brick waiting its 0.15 s ([overview.md](overview.md#level-phases)).
- **How a cascade looks**: a proc's hit counts as any hit for the combo's effects, with no thinning for hits that come from procs; the procs' effects grow with the combo's heat as every effect does ([art.md](../art.md#effects)); and procs share a cap on the shake, as breaks do.

The numbers are in `data/balance.tres` and each upgrade's file in `data/upgrades/`.
