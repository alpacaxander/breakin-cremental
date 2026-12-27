---
id: 239
title: Round 6's Damage menu down to Stairs, with room for its variations
status: done
kind: build
parent: 229
---

## Original ask
> Remove the other versions of damage. Instead lets get some variations of stairs with different organizations of the spine vs the branches off the spine.

(Said of round 6's Damage menu: Round 5, Lanes, Rungs, Line, Stairs.)

## Intent
Take Lanes, Rungs and Line out of round 6's Damage menu, leaving Stairs, and let 240, 241 and 242 each add one Stairs variation at the same time without touching the page or each other's file.

## Done when
- The Damage menu lists Round 5 *(assumed: it is the page's built-in layout, kept as the baseline)* and Stairs, plus whatever 240 to 242 add.
- 240, 241 and 242 each have a file of their own the page loads (for example `r/232-6-damage-240.js`, in the same format as `232-6-damage.js`); a missing file adds nothing and warns of nothing.
- Stairs and every Health and Arena choice still draw with no `232-6:` warning; edits, drag connections and export still work.
- `232-6-damage.js` (Stairs only) and the page are committed, and both are updated in the gallery (re-read the live version just before; publish only those files and leave the rest). The ticket's Notes name the three files.

## Decided
- Remove the other Damage versions; Stairs stays (Original ask).

## Your call
- The file names and how the page loads them.

## Pointers
- `plan/mockups-ball/r/232-6-branches.html` (script tags near line 89), `plan/mockups-ball/r/232-6-damage.js` (uncommitted; Stairs is its last object).
- `plan/234-web-branch-switcher.md` Notes: the variation format and its rules.

## Feedback
- Approved: asked for directly.

## Notes
Lanes, Rungs and Line are out of `r/232-6-damage.js`, which now holds only Stairs; the Damage menu lists Round 5 and Stairs (gallery version `1798409107-9374`, only the page and `232-6-damage.js` updated).
- **The files:** 240 writes `r/232-6-damage-240.js`, 241 `r/232-6-damage-241.js`, 242 `r/232-6-damage-242.js`, beside the page, in `232-6-damage.js`'s format (234's Notes; `branch: 'Damage'`, a name of its own, as the menu drops a repeated name). The page loads each by `<script src>` right after `232-6-damage.js`, so the menu reads Round 5, Stairs, 240, 241, 242; each publishes only its own file to the gallery (publish_files, patch mode).
- Checked in headless Chrome: with none of the three files, all 32 mixes (2 × 4 × 4) draw 95 tiles with no `232-6:` warning or error, and a drag to a new parent, its undo, an export (it names the variations) and loading that export work in each; a throwaway `232-6-damage-240.js` showed up as a third choice and passed the same. Not checked: what the gallery serves for a file not yet published (a 404 adds nothing; locally a missing file logs only the browser's own load failure).
