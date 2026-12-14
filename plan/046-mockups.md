---
id: 046
title: Mockups of the redesign's look
status: ready
kind: group
---

## Original ask
> I want to shift toward some UI / general look changes.

> Write a group of tickets for mockups. I specifically want to iterate on designes and request new mockups with completed mockups being put into a single artifact to compare. Open the artifact in default browser whenever mockups are completed.

> Since these tickets are mockups make sure the runner triggers them as the appear and have some way of consolidating designs into a single artifact.

## Intent
The user is moving on to the game's look, for the redesign in `docs/design/redesign.md` (built by tickets 028–045). Each child ticket mocks up one part of it. The user iterates: each round of feedback asks for a new round of a mockup, and new topics come as new children. Every mockup, every round, ends up in one artifact where any two can be compared, and that artifact opens in the default browser whenever a mockup is finished.

## Standing rules for every child
- **The one artifact.** Every mockup is published into the "BreakIn mockups" artifact, slug `5dec5ea2-5fd1-44c2-b315-6fbdc744bade` (https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR). Never make a separate artifact.
- **Its files live in `plan/mockups/`.** `index.html` there is the gallery: it lists every round from the array between `// MOCKUPS` and `// END MOCKUPS`, and shows one or two at a time in iframes. Write each round as its own page, `plan/mockups/r/<id>-<round>-<slug>.html` (it may hold several variants side by side), and add one line for it to that array: `{t:"<id>", title:"<subject>", r:<round>, file:"r/<file>.html", note:"<what this round tries>"},`. Never remove or change another round's file or line: earlier rounds stay to compare against.
- **Publish** with `publish_files`, slug above, mode patch, files `index.html` and your round's file, each `as` its path under `plan/mockups/` (`index.html`, `r/<file>.html`). Get the live version first with `get_artifact`. Other mockup agents publish to it too: on a conflict, take the version the error names and publish again (your local `index.html` already holds everyone's lines, as all agents share this checkout).
- **Then open it** in the default browser: `xdg-open 'https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR#m<id>-<round>'`.
- **Commit** your round's file, `plan/mockups/index.html` and your ticket file together as `<id>: ready for input` (round 2 on: `<id>: round <n> ready for input`), staging only those paths.
- **A round.** Round 1 answers the ticket. When the ticket comes back with Feedback, make the next round from it, as a new file and line; don't edit the old one.
- **Look.** HTML at the game's 1280 × 720 frame, drawn to `docs/art.md` and `docs/palette.md` (flat squares, no circles, glow only on lit colours; the fonts are Google Fonts: Jersey 10, Silkscreen, Chakra Petch). Show a few variants side by side wherever the choice is open, labelled A, B, C, so the user can answer by letter.
- **Text.** Keep on-screen text to the essentials: no control hints, category or state labels, or explanatory lines (the user: "Claude has a habit of over explaining in ui"). States read from the visuals. Notes in the ticket can explain; the screen doesn't.
- **Scope.** The game is mid-redesign: `docs/design/redesign.md` wins over the other docs. Don't change game code or other docs.
