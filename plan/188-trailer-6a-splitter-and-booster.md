---
id: 188
title: "Trailer chapter 6a: a splitter cut and a booster cut in place of Burn and the blasts"
status: done
kind: explore
parent: 169
---

## Original ask
> 6a.3 replace the burn with something like 6b.1 showing off the splitter.
>
> 6a.4 replace this with the booster but orchestrate it to have the line of balls fly through some booster and have max speed upgrades for the boosters. The booster bricks should have nothing behind it so the balls clearly fly out the back much faster.

## Intent
In chapter 6a (the mechanics):
- 6a.3 shows off the splitter, like 6b.1 (one ball becoming many), in place of Burn.
- 6a.4 shows the booster in place of the chain of blasts: a line of balls flies through booster bricks, with the booster's speed upgrades maxed, and nothing behind the boosters, so the balls clearly fly out the back much faster.

Like 170 to 173: its own worktree reset to main, masters in the shared `raw/`, a draft committed on its branch; 190 puts it in the cut and the artifact.

## Done when
- New masters in the shared `raw/` (as `tb2_ch6_*`), and chapter 6a's new 6a.3 and 6a.4 committed on this ticket's branch in `tests/media/trailer/drafts/ch6-7.txt`.
- Notes say what each cut and alternative shows, its in-point and beats, which cut it replaces, and the questions it raises.

## Decided
- See 169: its standing rules (the cursor, xvfb only, recipes not videos, the archive, the recording rules). Every clip starts at 0 coins (174).
- Booster Speed maxed in 6a.4, and nothing behind the boosters.

## Your call
- How the line of balls and the lone boosters are staged (a staged clip is fine, as 179's boss was); the level and seeds.

## Pointers
- Chapter 6a and 6b in `tests/media/trailer/main.txt`, `tests/clips/tb2_ch6_kit.gd`, `tb2_ch6_splitter.gd`, `tb2_ch6_booster.gd`, `tests/media/trailer/drafts/ch6-7.txt`, `plan/172-trailer-mechanics-and-levels.md` (Notes: the booster reads as a thin sliver).
- docs/design/bricks.md (splitter, booster), `data/upgrades/` (Booster, Booster Speed, Booster Charges, One-Way).

## Feedback

## Notes
- **Done (2469aca on branch worktree-agent-a1925c3b2ec41c55f, cherry-picked to main):** chapter 6a in `tests/media/trailer/drafts/ch6-7.txt` (17 beats; cuts clean, -17.4 LUFS), alternatives in block `6a2`. New masters `tb2_ch6_boostline` (6.0 s), `tb2_ch6_boostall` (6.0 s), `tb2_ch6_split3` (5.0 s); `tb2_ch6_kit.gd` gained a `stage(round)` hook.
  - 6a.3 pick: `tb2_ch6_splitter|1.00|3` (6b.1's master, one ball to eight on March). Alt 6a2.3: `tb2_ch6_split3`, staged on level 3's late save (a lone ball met no splitter in 4 s on 8 seeds; the launch is aimed and the brick made a maxed splitter).
  - 6a.4 pick: `tb2_ch6_boostline|0.70|4`, staged: level 3, booster upgrades and Multiball maxed, no One-Way, the field cleared to one booster wall 4 squares thick at the front, nothing behind. 7 balls in a line; the first four leave at 1,100 (2.2x), then the boosters' 4 charges are spent and the last three pass at 500. Alt 6a2.4: `tb2_ch6_boostall`, 7 charges a booster (beyond the game's 4) so the whole line speeds up.
- **Questions for 190's artifact:** 6a.3: 6b.1's March master (navy) or the staged level 3 one (matches 6a, a smaller swarm)? 6a.4: is a fully staged field (an empty arena with one booster wall) acceptable? The game's true 4 charges (slow tail) or the 7-charge alternative? The COMBO 10 / COMBO 25 call-outs and orange flash land as the line passes the wall: keep, or record hidden (172's open question)?
