---
id: 243
title: Round 6's Damage menu cleared for six new concepts
status: done
kind: build
parent: 229
---

## Original ask
> Mock up each of these and remove all previous mockups for the damage section

("These": six concepts for laying out Damage, 244 to 249.)

## Intent
Take every earlier Damage layout out of round 6's Damage menu (Round 5, Stairs, Ladder, Conditions, Stat stairs), and give 244 to 249 a file each that the page loads, so six agents can add one concept each at the same time.

## Done when
- The Damage menu lists only what 244 to 249 add. Until a file exists, the page still draws Damage somehow (for example round 5's layout as a hidden fallback) with no error.
- 244 to 249 each have a file of their own the page loads (for example `r/232-6-damage-244.js`), in the variation format of 234's Notes; a missing one adds nothing and warns of nothing.
- `232-6-damage.js` and `232-6-damage-240.js` to `-242.js` are deleted from the tree and from the gallery (they stay in git history, last at 9b851c7).
- Every Health and Arena choice still draws with no `232-6:` warning; edits, drag connections and export still work.
- The page and the deletions are committed, and the gallery is updated: re-read the live version just before, publish only the page and remove only those four files. The ticket's Notes name the six files.

## Decided
- Remove all previous Damage mockups (Original ask).

## Your call
- File names, how the page loads them, and what Damage draws when no concept file is there.

## Pointers
- `plan/mockups-ball/r/232-6-branches.html` (script tags near line 89; the comment near line 235), `plan/239-web-damage-stairs-files.md` Notes (how 239 added the last files).
- `plan/234-web-branch-switcher.md` Notes: the variation format and rules.

## Feedback
- Approved: asked for directly.

## Notes
Round 5, Stairs, Ladder, Conditions and Stat stairs are gone: `r/232-6-damage.js` and `-240.js` to `-242.js` are deleted from the tree and the gallery (last at 9b851c7); gallery version `1798410228-8698`, only the page changed.
- **The six files:** 244 writes `r/232-6-damage-244.js`, 245 `-245.js`, 246 `-246.js`, 247 `-247.js`, 248 `-248.js`, 249 `-249.js`, beside the page, in 234's format (`branch: 'Damage'`, a name of its own). The page loads them by `<script src>` in that order, so the menu reads 244 to 249; each publishes only its own file (publish_files, patch mode).
- **The fallback:** while no Damage file is there, Damage draws round 5's layout and its menu shows "Round 5"; once one is, "Round 5" drops out of the Damage menu and the first file's variation is the default (a saved mix naming "Round 5" falls to it).
- Checked in headless Chrome: with no Damage file, all 16 Health × Arena mixes draw with no `232-6:` warning or error and their exports name the mix; with two throwaway Damage files, the menu lists only those two and all 32 mixes pass the same. The drag connections were not re-checked (their code is untouched).
