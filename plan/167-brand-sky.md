---
id: 167
title: The brand stills in sky, as approved in 166
status: done
kind: build
parent: 133
blocked_by: [166]
---

## Original ask
> 2. Queue it up but make sure there is a validation where you show me the before and after of the brand for me to approve.

## Intent
Apply the brand change the user approves in 166.

## Done when
- `tests/media/brand.sh` makes the "after" stills 166 showed, as approved, and they are remade.
- `docs/business/media/README.md` follows.

## Decided
- 166's after is approved as shown ("1. Approved"), with brand.sh's diff in 166's Notes.
- Both emoji: "2. Create booster brick & key". The booster brick (166's diff) and a key glyph (`7a09fa`, as 166 showed beside it), each committed under `brand/emoji/`.
- The early frame stays as it is: "3. Leave it".

## Your call

## Pointers
- `plan/166-brand-sky-before-after.md` (Notes: the changes), `tests/media/brand.sh`.

## Feedback

## Notes
- Applied 166's diff to `tests/media/brand.sh` and added a `key` emoji (KEY_RECTS from `src/ui/coin.gd` at 8 px a step, `7a09fa`). `brand.sh render` ran clean (2 min 50 s); all six emoji are byte-identical to 166's after, and icon, library logo and avatar are unchanged.
- Committed: `brand/emoji/{coin,booster,key}.png` and `brand/palette.png`. My call: the palette sheet is committed again now that it follows docs/palette.md (123 deleted it as out of date); the 4K frames, capsules and banners were remade and checked (sky in play), then removed, as README keeps them for the re-record.
- README's brand table lists the six emoji and the palette sheet; the "still draws a black_hole" line is gone. The early frame and brand.sh's "no text" comment about it are left as they are ("3. Leave it").
