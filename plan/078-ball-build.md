---
id: 078
title: Build the ball build
status: ready
kind: group
---

## Original ask
> I want to theory craft a dramatic shift in how the upgrades generally work so that they are more like more casual incremental roguelites.
>
> In this game that would translate to:
> Bricks having more health as a round goes on and levels increasing starting hp / hp scaling,
> Upgrades around the ball doing more damage
> Upgrades that revolve around speeding balls up
> Upgrades giving a chance for hits to trigger stuff like explosions, lightning bolts, frag explosions

> Damage numbers do not need to pop up.
>
> Cut gold brick
>
> Keep combos for sure. Coins based on brick hp is fine. Combo damage multiplier can be a late game upgrade.

> How tough a brick is does not need to be shown other than the hole being based on percent damage.
>
> We do not need a respawn. The round ending when the balls are dropped is fine.

> 76: Lets use option C but put it just behind the bumber as a sort of failsafe. Move the paddle and the loss line up if needed.
> 75: I don't like the concept of the overkill. Scrap it. The Slow should be a cap which goes 1 -> .75 -> .5 based on number of upgrades of this type. Step edge. inbound only. B, edge.
> 73: Explosion C; Chain lightning Show me more versions of C with varying levels of intensity and different variations; Frag C; Burn C; Crit A; Scrap Echo.
> 72: This is a great mockup which will be useful later as a reference to build off of. Use this default but keep the mockup around somewhere for later iteration after I get to play with it.

> /planner how would you plan the implementation of this?

> 77:
> 1. Option B
> 2. Mix
> 3. Procks as blue
> 4. Remove the count of copies and total copies ie the '4/10'
> 5. I will need to do a rebalance pass later. Use best guess for now.
>
> 73: Round 1; wide; pixel; centre; flicker on; forked on; linger off; jump 0.15s; from brick hit; reach 90-200; jumps is an upgrade; storm could be an upgrade later.
>
> 60: Player goes blue; bricks stay magenta;

> Keys are still good as a gate for certain mechanics. Update this proposal but do not start it yet.

## Intent
The game moves from upgrades that change the field (special bricks placed by counts and chances, powers caught into a queue) to upgrades that build the ball, as in casual incremental roguelites. The ball deals damage; brick HP grows deeper into the field and with each level; upgrades raise damage and ball speed and give hits a chance to set off procs (Explosion, Chain Lightning, Frag, Burn, Crit) that chain. The upgrade list is the default of the 072 spec with the changes below. The children build it in steps that each leave the game working: the docs first, then the cuts, then the new rules, then the web and the balance.

## Decided
- **The upgrade list** is the 072 spec as drawn (`plan/mockups-ball/r/072-1-upgrade-list.html`, gallery #m072-1), as 077 revised it (25 upgrades), with these changes: Overkill and Echo are scrapped; the Return Lane is an upgrade (below); the Shield is 076's option C (below). Its defaults stand, except keys: Paddle Speed is the seed, brick HP and coins are as drawn, the long stage 1 on levels 2 and 3 is accepted for now. What it says goes of today's 41 upgrades goes, with the mechanics they belong to (the power queue and drops, the special bricks and their placement).
- **Keys stay** as a gate for certain mechanics (072's option B gated Chain Lightning and Frag; which mechanics is still open). The first boss kills keep paying them.
- Keep the 072 mockup for later iteration: it stays in the gallery and in `plan/mockups-ball/`; never delete it.
- No damage numbers pop up. How tough a brick is shows only through its hole, sized by the percent of its HP lost.
- The gold brick is cut.
- Combos stay. Combo Damage, a combo damage multiplier, is a late-game upgrade.
- Coins are based on brick HP (072: each point of HP taken off a level brick pays 1 coin, times the combo's multiplier, plus the boss's lump sum, flat).
- No respawn: the round ends when the balls are lost, as now (Spare Ball stays, as an upgrade, per 072).
- **Return Lane:** a cap on the ball's speed in a band by the paddle, of 1, 0.75 and 0.5 of base speed by the copies owned; the speed changes at the lane's edge (a step, not eased); it slows inbound balls only; it is drawn as 075's look B, edge marks.
- **Shield:** 076's option C, three layers, placed just behind the paddle as a failsafe; move the paddle and the loss line right if needed.
- **Proc looks** (073): Explosion C (lighter, in blue), Frag C (blue needles with a tail), Burn C (smoulder, orange), Crit A (Heavy). Chain Lightning (073 round 3): round 1's intensity, wide kinks, pixel, centre ends, flicker on, forked on, linger off, 0.15 s a jump, starting from the brick hit, reach 90 to 200 units; the number of jumps is an upgrade (Arcs). Storm is not built now; it could be an upgrade later.
- **Palette** (060): the player goes blue (060's B: blue is both the player and "a positive effect for the player", so cyan goes); plain bricks stay magenta; violet is the boss and keys, which match the boss; the combo's amber, orange and red and danger red stay; gold is gone.
- **The cascade** (074): a proc's hit counts as any hit for the combo's effects (no thinning when hits come from procs). Heat A: the procs' effects grow with the combo's heat as every effect does in art.md. Procs share a cap on the shake, as breaks do. The user follows the ball fine through a long cascade.
- **Proc triggers** (2026-12-15; the user's ask in 098, the defaults below accepted as "Defaults are good"): each proc has its own trigger, not a shared chance on a hit.
  - **Explosion:** explosive bricks. As each column enters from the back, each of its bricks rolls the spawn chance (per Explosion copy) to be explosive. An explosive brick blasts when it breaks; a blast that breaks another explosive brick sets it off too. Explosion Size stays.
  - **Chain Lightning:** a low base chance on a ball's hit, raised by a static charge. Each ball holds its own charge; it grows each second the ball is away from the paddle and resets when the paddle touches it. One upgrade raises its growth, one its cap. Arcs stays.
  - **Burn:** while the combo is past a threshold, every hit sets the brick burning. An upgrade lowers the threshold.
  - **Frag:** the paddle loads a ball with charges (1 to start); each of its next hits on a brick, break or not, spends one and fires the shards 0.15 s later. Only a ball's hits spend charges. Upgrades: Shards (more shards), and one for more charges.
  - **Damage:** each proc has its own damage upgrade; Proc Damage is cut.
  - **Cascade is cut:** the triggers chain on their own (explosive bricks set each other off, proc hits grow the combo that keeps Burn on, burning bricks spread).
  - Keys still gate Chain Lightning and Frag.
- **The web** (077): one node per upgrade holding its ranks (option B); the categories mix across the web, as today's does; Procs nodes are blue; the card shows no count of copies (no "4/10"); prices and order are a best guess, rebalanced later by the user.

## Standing rules for every child
- **Docs are the spec.** Ticket 079 writes the ball build into `docs/`; later children follow it. Where the code shows a doc is wrong or silent, fix the doc in the same commit.
- **Leave it working.** Each commit keeps `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` passing, the Admin panel working, and the upgrade web connected (every owned node still reaches the seed). Delete what a cut leaves unused (code, data, tests, shots, cues, hints); don't stub it.
- **Clips and store shots** (`tests/clips/`, `tests/run.sh shots store`) that show cut mechanics may break: list them in Notes, don't fix them.
- Follow `docs/architecture.md` (rules in `src/sim/`, no nodes) and CLAUDE.md's conventions.

## Pointers
- `plan/mockups-ball/r/072-1-upgrade-list.html`: the upgrade list, brick HP, bosses and coins.
- `plan/072-ball-build-upgrade-list.md`, `073-…`, `075-…`, `076-…`: each spec's Notes and Feedback.
- `plan/mockups-ball/r/073-1-procs.html`, `075-1-fast-ball.html`, `076-1-shield.html`: the picked looks.
