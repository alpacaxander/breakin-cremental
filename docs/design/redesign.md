# Redesigns

## Chain reactions (2026-12-13)

The redesign decided on 2026-12-13 is built (tickets 027 to 065 in `plan/`) and folded into the other docs:

- The hook, the loop and the open balance question: [design.md](../design.md).
- The flow without Setup, ending a round, coins and keys, the save: [overview.md](overview.md).
- The grid, how a level is built, the advance, the loss line and the boss: [levels.md](levels.md).

Its special bricks, powers and their upgrades are cut by the ball build below. The full spec, with every implementer's decision as `(0NN)`, is in git: `git show 2bff75b:docs/design/redesign.md`; the docs as it left them are at `git show 12615f0:docs/`.

## The ball build (2026-12-14)

Decided in tickets 070 to 078 and written into the docs by 079, which now describe it as the game; tickets 080 to 101 build it (098 gave each proc its own trigger). Upgrades stop changing the field (special bricks placed by counts and chances, powers caught into a queue) and build the ball instead: damage against brick HP that grows deeper into the field and with each level, ball speed, and procs (Explosion, Chain Lightning, Frag, Burn), each with its own trigger, that chain on their own.

- The list of 38 upgrades, its numbers, keys, what is cut and the upgrade screen: [upgrades.md](upgrades.md).
- Brick HP, damage, crit, the procs, splitters, Shove and chains: [bricks.md](bricks.md).
- Ball Speed, the Return Lane, a split ball and the Shield: [physics.md](physics.md).
- Coins from HP: [overview.md](overview.md#coins). HP per level and the bosses: [levels.md](levels.md).
- The procs' looks, the Return Lane's and the Shield's: [art.md](../art.md); the player turning blue: [palette.md](../palette.md); the cues: [audio.md](../audio.md).

The mockups are in `plan/mockups-ball/r/` and the gallery (072 the list, 073 the procs, 075 the Return Lane, 076 the Shield, 077 the web; 074, the cascade at full heat, is still open). Keep 072's page for later iteration.
