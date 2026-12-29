---
id: 263
title: "Procs line: diagonal branches, closer to the root"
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
Procs keeps round 5's line south through Frag, the new brick and the new proc, but each unlock's two branches leave the line more diagonally, angled down (south-west and south-east) rather than straight across, and the whole branch sits closer to the root.

## Done when
- Each unlock's two branches (its own upgrades, and its keyed proc with its upgrades) leave the main line angled downward.
- The Procs branch starts nearer the root than it does now.
- Every mix of the menus still draws with no `232-6:` warning; edits, drag connections and export still work.
- Only `plan/mockups-ball/r/232-6-branches.html` (Procs' layout is in the page; no menu for Procs) is changed, and only that file is published to the gallery (re-read the live version just before). Notes say what moved.

## Decided
- Branches off the main line more diagonal, down (Original ask).
- Closer to the root (Original ask).
- Sides as round 5 has them (own upgrades west, keyed proc east).

## Your call
- The angle, and how far in it moves.
- Whether to do it by editing round 5's Procs positions in the page or by adding a Procs variation file and menu; the smaller change is fine.
- If 234's rules (the wedge: a node v slots off its axis at least |v| + 1 slots out) stop a move, the nearest version that fits, and say in Notes how close it got.

## Pointers
- `plan/234-web-branch-switcher.md` Notes: the variation format and its rules.
- `plan/232-web-mockup-quadrants.md` Notes, round 5: the Procs line.

## Feedback
- Approved: asked for directly.
- 2026-12-27: "I did reorganizations to use." (No export given yet; asked for one.)

> Mark all outstanding needs input tickets / mockups as done.

## Notes
Round 6 updated: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-6 (`plan/mockups-ball/r/232-6-branches.html`, gallery version `1798412224-42cd`; only that file published). Checked in headless Chrome: every mix of the menus draws with no `232-6:` warning or error, and Export still fills; edits and drag connections are code I did not touch.

What I chose:
- **The angle:** 45 degrees. Each side's tidy tree is sheared so a step in depth goes one slot out and one slot down; siblings still stack down the line, so a side reads as parallel diagonal chains. A line in from a parent goes half a slot diagonally, down the gap if the child is a later sibling, then half a slot diagonally in (a straight diagonal for a first child). Sides as round 5 (own upgrades west, keyed proc east).
- **How far in:** Frag moves from 4 slots out to 2, where the other arms start (the root's own Damage shoots keep their room). Each next unlock sits as near as leaves one free slot under the last block in every column, and at least 2 below the last unlock: the new brick at 5 (was 7), the new proc at 7 (was 9). The deepest node is now row 11 (was 10), since the diagonals reach down.
- **How:** edited round 5's Procs layout code in the page (no variation file or menu). With 45-degree diagonals the wedge holds by itself, so nothing was cut short.

Question: 45 degrees, or shallower (e.g. 2 out for each 1 down), which would widen the branch but shorten it?
