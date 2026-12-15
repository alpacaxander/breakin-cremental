---
id: 071
title: The ball build mockups gallery
status: done
kind: build
parent: 070
---

## Original ask
> Present mockups in a consolidated artifact for this.

(The user picked a new gallery over the existing "BreakIn mockups" artifact.)

## Intent
Every mockup of the ball build goes into one new artifact where any two rounds can be compared, apart from the redesign's gallery. This ticket makes that gallery empty, so the mockup tickets can publish into it in parallel.

## Done when
- `plan/mockups-ball/index.html` exists, works as `plan/mockups/index.html` does (one or two rounds side by side in iframes, picked from the list), and holds an empty array between `// MOCKUPS` and `// END MOCKUPS`.
- It is published as a new artifact titled "BreakIn ball build mockups", and its slug and link are under this ticket's Notes.
- The gallery and this ticket are committed together.

## Decided
- A new artifact, not the old "BreakIn mockups" one.

## Your call
- Whatever the old gallery does that an empty one doesn't need.

## Pointers
- `plan/mockups/index.html`: the gallery to copy.
- `plan/070-ball-build-mockups.md`: the standing rules the children follow (read its Standing rules only).

## Feedback

## Notes
- Gallery published: slug `c17cd350-d2bc-4689-8b25-a43735ea50ad`, link https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (owner only, first version `1797297106-bcdf`).
- `plan/mockups-ball/index.html` is `plan/mockups/index.html` with its 16 rounds cut (empty `const M = [];` between the markers) and the title, heading and search meta renamed; picking, Compare, `#m<id>-<round>` links and the empty state are unchanged.
- Cut nothing else: the old gallery has no feature an empty one doesn't need, and keeping it identical lets children follow the same contract. `r/` is created by the first child (git keeps no empty folder).
