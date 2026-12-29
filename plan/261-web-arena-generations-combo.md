---
id: 261
title: "Arena Generations: Combo closer to the root"
status: done
kind: explore
parent: 229
---

## Original ask
> Move the health fun line lane & wind to be connected to shield.
>
> Arena generations is good but move combo closer to seed.
>
> Damage braid is good but move closer to seed.
>
> Procs make the branches off of main more diagonal down and move closer to seed.

(Said of round 6 of the compass web, `232-6-branches.html`. 260 to 263 each take one line of it, at the same time.)

## Intent
Keep Arena's Generations layout, with Combo moved closer to the root.

## Done when
- In Generations, Combo sits closer to the root than it does now, and its subtree follows sensibly.
- Every mix of the menus still draws with no `232-6:` warning; edits, drag connections and export still work.
- Only `plan/mockups-ball/r/232-6-arena.js` (its Generations object) is changed, and only that file is published to the gallery (re-read the live version just before). Notes say what moved.

## Decided
- Arena: Generations is good (Original ask).
- Combo closer to the root (Original ask).

## Your call
- How far it moves, and whether the rows above it move in with it.
- If 234's rules (the wedge: a node v slots off its axis at least |v| + 1 slots out) stop a move, the nearest version that fits, and say in Notes how close it got.

## Pointers
- `plan/234-web-branch-switcher.md` Notes: the variation format and its rules.
- `plan/237-web-arena-variations.md` Notes: Generations.

## Feedback
- Approved: asked for directly.
- 2026-12-27: "I did reorganizations to use." (No export given yet; asked for one.)

> Mark all outstanding needs input tickets / mockups as done.

## Notes
Generations with Combo closer to the root: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (Arena: Generations; gallery version `1798412233-287b`, only `r/232-6-arena.js` sent). The file's Lanes and Fork are untouched. Checked in headless Chrome: all 48 mixes of Damage (Round 5, Braid, Rings) × Health (Round 5, Fun line, Lanes, Timeline) × Arena (Round 5, Lanes, Fork, Generations) draw with no `232-6:` warning or error, and level 10 P3 shows all 23 Arena nodes. The page code is unchanged, so edits, drag connections and export work as before.

What moved:
- **Combo** from 3 out to 2 out, where round 5 has it and where the other three arms start, so its trunk from the root is as short as theirs. It can't go to 1 out: Damage's lines from the root reach 1 slot off its axis there.
- **The whole tree moves in with it**, a row each: Combo's children are 3 out, the last node (Gilded) is 8 out, where it was 9.
- To fit the narrower rows near the root (the wedge allows 2 slots each side at 3 out, 3 at 4 out), it packs tighter: Combo Window, Bounty and Burn sit 2 apart, not 3; Booster sits just left of Combo Window, with nothing under Combo Window itself; Bounty is over the middle of Vault and Arena Size.
- **Kindling and Burn Damage swap sides** (both are offered at level 4 P3, so the offer order still holds): Burn Damage II now runs straight up from Burn Damage on the right edge without clashing with Brick Density. Kindling now sits right above Brick Density, with no line between them.
- No parent, offer or copies changed.

Question:
1. Is the whole tree moving one row in what you wanted, or should only Combo move, with the rows above it left where they were (a longer line from Combo to its children)?
