# Special bricks and powers

Special bricks are level bricks of a kind that does something, mixed into the field as the round is built. Power bricks among them drop powers for the paddle to catch. Upgrades in the Bricks and Powers categories of the [upgrade web](upgrades.md) bring them in and improve them. Every value is provisional.

See also: [overview.md](overview.md), [levels.md](levels.md), [physics.md](physics.md).

## Placing special bricks

Each kind has a count (`<kind>_count`) and a chance (`<kind>_chance`), and an upgrade's `stat` names the one it adds to. Gold and Tough add a chance, 5% a copy; every other special brick's upgrade adds to its count (see [upgrades.md](upgrades.md#the-demos-web) for how much a copy adds).

When the round is built:

1. Each kind with a count, in kind order, turns that many bricks into its kind, at random among the plain level bricks no earlier count took. There is no spacing rule.
2. Each plain brick left then rolls the chances in the same order; the first that lands wins, so a brick is never two kinds.

The pick covers the whole level: the bricks on the board, off screen included, and every copy the pattern will make before its end distance (see [levels.md](levels.md)). A copy not made yet keeps its kind (`Round.ahead`) and takes it when it is made. The boss is never special, and a special brick painted in a scene stays as painted. The bricks are picked again every round.

A special brick pays, grows the combo and counts toward a clear like any level brick, and a charged ball spends its charge on it.

## Chains

**Everything chains.** A special brick goes off however it broke: a ball, a pierce, a blast, a Zap or a cannon shot.

- One a ball, a pierce or a cannon shot breaks goes off at once (a shot's flight already shows the step).
- One a blast or a Zap breaks pays, grows the combo and throws its debris at once, and goes off 0.15 s later (`Round.CHAIN_DELAY`), so each step of a chain lands that much after the step that set it off. The delay runs on the round's clock and ends at the first step end past it, so it is the same every run.
- A brick waiting to go off keeps the round alive and moves with the field. It shows as a 2-unit frame in its colour where it stood, brightening to twice the lit glow as its time comes (steady under reduce flashing).
- Kinds whose break does nothing (Gold, Tough, a Booster broken with no ball) never wait.

## Special bricks

| Brick | HP | What it does |
|---|---|---|
| **Gold** | 1 | Counts as 20 bricks in the round's tally |
| **Tough** | 3 | Nothing more. Each hit scores a point. Drawn deep violet, like the boss |
| **Splitter** | 1, plus Splitter Health | A ball that hits it splits in two: one bounces back as usual and the other goes on the way the ball came in, out of its far side (through the gap, if it broke). If it still stands and the far side holds a brick or is past a wall, the new ball leaves the near side instead, mirrored to the bounced one. A ball that pierces it goes on, and the new ball goes back the bounced way. Broken with no ball (a blast or a Zap after the delay, a cannon shot at once), it lets one new ball out of its cell's centre along the hit's direction; one only dented splits nothing. With Splitter Spread, each copy gives 10% (the kind's `spread`) that one plain level brick of the 8 cells around a breaking Splitter becomes a Splitter with full HP; it never turns a special brick or the boss, and there is no cap |
| **Booster** | 3 | A gate. A ball passes through without turning or spending its pierce and gets a boost of 10% of its base speed (50 units/s) plus Booster Speed (see [physics.md](physics.md#ball)). Each pass is a hit: it scores, grows the combo and takes 1 HP. A cannon shot passes through too, taking 1 HP and gaining no speed; with Booster Shot it comes out charged, and then blasts at each further Booster it goes through. Broken with no ball, it does nothing |
| **Knockback** | 1 | Pushes the whole field, the boss with it, back 2 columns plus 1 per copy of Knockback Distance, at the end of the step it goes off in. Knockback Freeze then puts the next advance step off 1 s per copy. Knockbacks in one step add their columns, and freezes add their time; nothing caps either. A ball or a shot the field's way back overlaps is carried back by the same distance, short of the back wall |
| **Black Hole** | 1 | One to a level once the Black Hole upgrade is owned. When it goes off it spawns 2 Black Holes per copy (2, 4, 6) at random, each square wholly inside the grid and right of the loss line, each centre at least 128 units from every hole standing; a hole with no such spot in 20 tries is left out. A hole is a 24-unit square that pulls every ball within 160 units toward it, strongly near it and fading to nothing at the edge, turning it without changing its speed. A ball whose centre reaches it is held 0.5 s, then sent out the way it came, faster by 20% of base speed plus Black Hole Speed, as a boost. With Wormhole it comes out of a random other hole instead, and each further copy sends out a copy of the ball from another. A hole lasts 6 s, longer while it still holds a ball. Holes stay put: the advance and a knockback pass under them, and they ignore bricks. One the back wall moves over closes |
| **Cannon** | 1 | When it goes off, a half-size Cannon moves left from it at 250 units/s through everything and sets itself up on the brick's row with its end 4 units right of the loss line, facing right. While a ball overlaps that spot it waits there, still falling and not solid. A set-up Cannon (64 × 12) has 5 hits: each ball hit fires a shot right along its row and takes one, and it is gone with the last. A shot pierces 4 HP of bricks, plus Cannon Pierce, and dies when that runs out. A shot that touches a Cannon bounces off it and fires nothing. A Cannon set up on the line of one already standing adds its hits to that one. A falling Cannon doesn't keep the round alive. Cannons stay put, like holes |
| **Power bricks** | 1 | One kind per power: Zap, Blast, Valve, Volley and Multiply Bricks. When it breaks it drops its power (see "Powers") |

Bumpers and Refresh blocks are still in the code as placeable kinds, from when the player placed items, but nothing places them. The Black Hole, the Cannon and the Valve's wall are placeable kinds too (`hole`, `turret`, `valve_wall`), placed only by the rules.

## Powers

A power brick that breaks makes a drop at its cell that moves toward the paddle side at 250 units/s. The paddle catches it, or it is lost. A falling drop doesn't keep the round alive.

- **The queue:** caught powers line up in the order they were caught, with no limit. A click (or Space) fires the next one; the player can't choose. The queue doesn't keep the round alive. It is drawn behind the paddle (see [art.md](../art.md)).
- **The click:** it sends what is on the paddle's face first: the ball held at the launch, then caught balls (Catch). Only with nothing there does it fire the next power.
- No upgrade is needed to fire a power: whatever is caught can be fired. The power's upgrade adds its brick.

| Power | What it does |
|---|---|
| **Zap** | Fires a new ball off the paddle's face along the launch sway, carrying Zap. On its first level-brick hit, after that brick takes the ball's hit, every other brick in that brick row within 8 columns on both sides takes 1 hit. Each copy of Zap Range reaches 2 columns further each way, and each copy of Zap Damage adds 1 hit. Then it plays on as a plain ball |
| **Blast** | Fires a new ball carrying Blast. On its first level-brick hit every brick within the blast takes 1 hit, and 1 more per copy of Blast Damage. The blast reaches 1 square (1 brick height) out from the cell's edges in every direction, and each copy of Blast Size adds one more. With Shockwave every ball inside it is thrown straight away from its centre, its speed raised by a quarter as a boost (see [physics.md](physics.md#ball)); a ball waiting on the paddle is not thrown |
| **Valve** | A wall the board's height and 12 units wide, its face on the loss line. Balls pass through it going right and bounce off it going left, so no ball can be lost while it stands (one already past the line, moving left, still can). It stands 6 s, and 3 s more per copy of Valve Duration; one fired while a Valve stands adds its time to that one. Each copy of Valve Kick adds 0.2 to the boost of a ball that bounces off it, as the Rear Paddle's boost: it stacks per bounce up to the boost cap and lasts until the ball next touches the paddle. A shot gets no kick. It stays put |
| **Volley** | Fires 3 plain balls off the paddle's face at once, fanned 20° apart around the launch line |
| **Multiply** | Every ball in play (not one caught, held in a hole or waiting, nor a shot) becomes 2: the copy leaves from where its ball is, with its boost, turned 30° off its way, as a plain ball; a charge stays with the original. No ball is added once the round holds 64. With no ball in play it does nothing |

Every ball a power fires keeps to the minimum angles (see [physics.md](physics.md#ball)). The numbers are in each kind's file in `data/kinds/` and in `data/balance.tres`.
