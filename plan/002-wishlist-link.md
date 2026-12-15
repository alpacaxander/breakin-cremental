---
id: 002
title: Fill in the wishlist link once the Steam page exists
status: cancelled
kind: build
---

## Original ask
> No end of game screen eg thanks for playing demo, wishlist on steam. Mark this as blocked by needing a steam page.

## Intent
The end screen and the main menu already have a wishlist button, but it is hidden because `WISHLIST_URL` is empty. Once the Steam page exists, set the link so the button shows and opens the store page.

## Done when
- `WISHLIST_URL` holds the Steam page's URL, and the wishlist button shows on the main menu and on the end screen.
- The button opens the store page in the system browser.
- `docs/demo-release.md` says the wishlist part of item 24 is done.

## Decided
- Blocked until the Steam page exists. The user gives the URL; it goes under Feedback.

## Your call
- Nothing.

## Pointers
- `src/ui/links.gd` — `WISHLIST_URL`, the one place the link is set.
- `docs/demo-release.md` — item 24 and its "Waiting on a human" lines.

## Feedback
> Cancel 002

## Notes
Waiting on the Steam page's URL (docs/demo-release.md item 1, and the paperwork in docs/business/release-and-marketing.md). The planner keeps this ticket at needs-input until the user gives the URL.
