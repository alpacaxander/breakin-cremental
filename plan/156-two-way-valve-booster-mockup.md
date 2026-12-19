---
id: 156
title: Mockup of the Valve booster before One-Way, with no bounce bar
status: done
kind: explore
parent: 133
---

## Original ask
> 155:
> P Valve -
> 3 upgrades:
>   - Very small Spawn chance upgrade
>   - 3 ranks, each adding a chevron / charge
>   - 1 way pass cd. First rank is what enables the bounce on the way back (this requires a new mockup where there is no bar for the bounce back). It will be pass through on both sides with out this upgrade.

## Intent
155's design P (the Valve) is picked. Without the one-way upgrade the booster lets a ball pass both ways, so it needs a look with no bar for the bounce back. Show that look next to P as it is with the upgrade, so the two states read apart.

## Done when
- A round in the gallery (`plan/mockups-ball/r/156-1-*.html`, linked from `plan/mockups-ball/index.html` and in its STATUS map) shows a few versions of P with no bounce face, two-way, beside P with its face, one-way, on round 3's field and ball.
- Its chevrons (one to four) go dark a pass as in P.

## Decided
- Design P, from `plan/mockups-ball/r/155-3-blue-booster-valve.html`.
- Two-way until the one-way upgrade's first rank, one-way with a bounce after it.

## Your call
- How the face-less versions differ, and the pass look and the marks' blue (155's questions 3 and 4, still unanswered).

## Pointers
- `plan/155-blue-booster-mockup.md` (Notes and Feedback), `plan/mockups-ball/r/155-3-blue-booster-valve.html`.
- `docs/palette.md`, `docs/art.md`, `plan/mockups-ball/index.html`.

## Feedback
- Round 1: "Implement the two way valve booster with 'T Bare'". T Bare is the look before One-Way; closed into 157.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m156-1 (`plan/mockups-ball/r/156-1-two-way-valve.html`, gallery version `1797640215-8959`; `plan/mockups-ball/index.html` lists it, with `"156":"needs-input"` in STATUS). Both files left in the tree, not committed. Built on 155 round 3 (its field, its fixed ball, +25/+100); P's drawing and one-way rule unchanged. Checked with headless Chrome screenshots of the Kinds sheet and the field (T at 3 chevrons, P at 4); the play doesn't advance in a headless shot, so nobody has watched it move. The physics is 155's, untouched but for P being the only one-way look.

- **Looks:** P Valve, one-way (with One-Way's first rank), beside three two-way looks with no bounce face (before it):
  - T Bare: no face at all; the body fills the brick and the chevrons sit centred.
  - U Socket: the face's 4-unit slot drawn empty and unlit (`0c2e44`), where One-Way's face will go; the chevrons stay where P has them.
  - V Open face: the face broken into seven dim dashes (30% toward lit), open; the chevrons stay where P has them.
- **Chevrons 1 to 4:** a Chevrons control (1 base, +1 a rank); every booster in view takes it, whole. They spread evenly down the brick; one goes dark a pass, from the top. The Kinds sheet shows each look whole at 1, 2, 3 and 4, then 4 after a pass, and P also 1 s into its cooldown.
- **My calls on 155's questions 3 and 4:** pass look 4 Valve (the chevrons twice as wide for 0.15 s, no squares), since it is the Valve's own and needs no face, so it works the same on all four looks; and Sky `00cdf9` marks, so the booster reads apart from the solid blue splitter beside it. Sky means a new row in palette.md at the build (157). Both controls are dropped from this round.

Questions:
1. Which two-way look: T Bare, U Socket or V Open face?
2. Do Sky marks and pass look 4 stand, or do you want Blue `0098dc` (no new palette row) back on the table?
