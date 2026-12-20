---
id: 189
title: "Trailer chapter 8a: a few more exciting boss battles"
status: done
kind: explore
parent: 169
---

## Original ask
> 8a.4 (plus the rest of 8a.) The boss battle should be a little more exciting. Give me a few versions of this specifically.

## Intent
Chapter 8a's boss battle, 8a.4 and the rest of 8a, is made a little more exciting, in a few versions for the user to pick from.

Like 170 to 173: its own worktree reset to main, masters in the shared `raw/`, a draft committed on its branch; 190 puts it in the cut and the artifact.

## Done when
- A few versions of chapter 8a's boss battle, each as its own alternative, with masters in the shared `raw/` (as `tb2_ch8_*`) and committed on this ticket's branch in `tests/media/trailer/drafts/ch8-end.txt`.
- Notes say what each cut and alternative shows, its in-point and beats, which cut it replaces, and the questions it raises.

## Decided
- See 169: its standing rules (the cursor, xvfb only, recipes not videos, the archive, the recording rules). Every clip starts at 0 coins (174).

## Your call
- What makes each version more exciting, and how many versions.

## Pointers
- Chapter 8a in `tests/media/trailer/main.txt`, `tests/clips/tb2_ch8_giant.gd`, `tb2_ch8_kill.gd`, `tests/media/trailer/drafts/ch8-end.txt`, `plan/179-trailer-ch8-boss-on-screen.md` and `plan/173-trailer-climax-and-end.md` (Notes).
- docs/design/levels.md (the boss and its throws).

## Feedback

## Notes
- **Done (5fc31bd on branch worktree-agent-acee367d1cc031745, cherry-picked to main):** shared base `tests/clips/tb2_ch8_fight.gd` (on `tb2_ch8_giant`, knobs for extra balls, throw rate, return to real time) and four versions, each 22 beats replacing 8a's 24: 8a's board shot and x42 cash-out from its own master, 8a.2 dropped, two boss shots (6 and 3 beats), then kill, key, LEVEL CLEARED. In all four the boss's hole tears open from nothing to the kill (in giant it started at 60%).
  - 8d the swarm (`tb2_ch8_swarm`, 64.95 s): seven more balls fan out of the paddle as the boss comes in.
  - 8e the close call (`tb2_ch8_close`, 114.75 s): the boss walks on to 14 columns from the paddle, one ball rattling in the slot; dies with the loss line in reach.
  - 8f all in (`tb2_ch8_allin`, 116.10 s): close call + swarm + a throw every 0.6 s; the kill lands with the combo's cash-out flash. The agent's pick.
  - 8g the boss fights back (`tb2_ch8_rage`, 66.02 s): throws every 0.6 s; the weakest (throws land in 2 columns and mostly blow up at once).
  - Cut together: 88 beats, -16.5 LUFS, -3.6 dBTP. The masters' own true peak is +0.3 to +1.2 dBFS, over run.sh's -1 target.
  - Found: if a clip script fails to parse, `tests/clips.gd` doesn't quit and the recording runs unbounded (~5 GB each before stopped).
- **Questions for 190's artifact:** 8a's default: 8d, 8e, 8f or 8g (agent: 8f, 8e the calmer)? 8d/8f: the extra balls are staged (no Splitter in the build) and just appear: should they come from somewhere? 8e/8f: is a boss this close to the paddle fine to show? 8g: keep or drop? The kill in slow motion (0.5 on the kill cut, costs 1 beat)?
