---
id: 181
title: "Trailer clips: balls launch from the centre with no paddle there"
status: ready
kind: build
parent: 169
---

## Original ask
> It looks like 7 (and maybe other parts) have a bug where at the start of the level the balls fly off of the center but the paddle is not there.

## Intent
In chapter 7's clips, and maybe others, the round's first balls fly off from the centre while the paddle is somewhere else. Find why, fix it where it starts (the clips' kit, the clip contract or the game), and re-record every trailer master that shows it.

## Done when
- The cause is found and fixed; Notes say where it was and whether the game itself does it.
- Every `tb2_*` master's opening is checked; those that showed it are re-recorded, with the balls leaving from the paddle.
- If the game had the bug, a test fails without the fix. `tests/run.sh test` passes.

## Decided
- See 169 (xvfb only, recipes committed, never videos). Every clip starts at 0 coins (174).

## Your call
- The fix, and how the masters are checked.

## Pointers
- Chapter 7 in `tests/media/trailer/main.txt` (7.1 to 7.3, in-point 0.10); `tests/clips/tb2_ch7_*.gd`, their base `tests/clips/tb2_ch6_kit.gd`, `tests/clips.gd` (the contract).
- The other `tests/clips/tb2_*.gd`; `docs/design/physics.md` (launch, the opening volley).
- The trailer artifact: https://claude.ai/artifact/9VZPoDTCCouWtLp6yUsFVe.

## Feedback
> yes

## Notes
