---
id: 157
title: The Valve booster, with Booster, Booster Charges and One-Way
status: done
kind: build
parent: 133
blocked_by: [156, 159]
---

## Original ask
> 155:
> P Valve -
> 3 upgrades:
>   - Very small Spawn chance upgrade
>   - 3 ranks, each adding a chevron / charge
>   - 1 way pass cd. First rank is what enables the bounce on the way back (this requires a new mockup where there is no bar for the bounce back). It will be pass through on both sides with out this upgrade.

> 1. 1, up to 4
> 2. Keep as a fourth booster upgrade
> 3. The look is sky P (valve).

## Intent
The booster brick takes 155's design P, the Valve, and the look 156 settles on before One-Way. Its upgrades:
- **Booster:** a very small chance a brick is a booster.
- **Booster Charges:** 3 ranks, each adding a chevron, which is a charge (one pass): 1 chevron with none, up to 4.
- **Booster Speed** stays, as a fourth booster upgrade.
- **One-Way:** its first rank makes the booster one-way. A ball moving toward the paddle bounces off its face, and then the booster cools, open both ways. Without it, a ball passes a booster both ways.

## Done when
- A booster is drawn as T Bare before One-Way and as P once it is owned, and its chevrons are its charges, one going dark a pass.
- The upgrades work as above, and rules tests cover a pass both ways, a bounce with One-Way and the cooldown.
- The docs (bricks.md "Booster bricks", upgrades.md, art.md, physics.md for the bounce) give the new booster.
- `tests/run.sh test`, `boot` and `bot check` pass, and the level shots show boosters.

## Decided
- Design P (155) in sky `00cdf9`, with pass look 4 (Valve). Two-way until One-Way's first rank.
- Before One-Way, the booster is 156's T Bare: no face, the dim body filling the brick, the chevrons centred. "Implement the two way valve booster with 'T Bare'"
- 1 chevron with no Booster Charges, up to 4. Booster Speed stays.
- One resource per upgrade (133). No balance pass follows (145's Feedback).

## Your call
- Prices and the spawn chance, and how far One-Way's later ranks shorten the cooldown.

## Pointers
- `plan/155-blue-booster-mockup.md` (round 3's P: its bounce, cooldown and looks), `plan/mockups-ball/r/155-3-blue-booster-valve.html`, `plan/mockups-ball/r/156-1-two-way-valve.html` (T Bare).
- `data/upgrades/booster_chance.tres`, `booster_boost.tres`, `src/hub/web.tscn`, `src/sim/round.gd` (boosters), `src/level/arena.gd`.
- The old Valve: `git show b818214` (its one-way rule, `Round.lets`, `bounce_valve`, and its drawing).
- `docs/design/bricks.md`, `docs/design/upgrades.md`, `docs/art.md`, `docs/palette.md`, `docs/design/physics.md`.

## Feedback

## Notes
- Built: a booster has `booster_charges` HP (base 1, +1 a Booster Charges copy, up to 4), drawn as T Bare (dim `0069aa` body, centred sky chevrons, spent ones `0c2e44` from the top) until One-Way, then P with its 4-unit lit back face (`LevelArena._booster`). With One-Way a ball moving toward the paddle bounces off it as a WALL hit carrying `hit.brick` (sound and fuzz checks treat it as a wall), then it cools (`Brick.open_until`, `Round.lets`, `Round.booster_cooldown`); the Guide follows the same rule. Pass look 4 (chevrons twice as thick 0.15 s, no chips) and the Valve's bounce look (outline +18 over 0.25 s, 4 squares) are in. New nodes BoosterCharges (2, 6) off Booster and OneWay (2, 8) off it; Booster Speed unchanged. `Palette.BOOSTER` is now the player's sky.
- My calls: Booster +1% a copy (was 2%), 5 copies, prices kept (40,000 ×8); Booster Charges 3 copies, 50,000 ×8; One-Way 3 copies, 80,000 ×8, cooldown 2 s, then 1.5 s and 1 s (`Round.BOOSTER_COOL`).
- Checks: `test`, `boot` and `bot check` pass; rules cover a pass both ways, the One-Way bounce and the cooldown; `shots level` has `play_boosters` (T Bare, 4 charges) and `play_boosters_one_way` (P, one cooling), looked at. tests/cases/fx.gd's pop-up check picked a brick with no neighbour two columns on once the booster odds changed the maxed layout; it now picks one that has it.
- Not done: CLAUDE.md still calls the booster lemon. Nobody has seen any of it move.
