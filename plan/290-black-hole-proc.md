---
id: 290
title: The Black hole proc, its upgrades and its Spaghetti look
status: done
kind: build
parent: 288
cleanup: simplify
---

## Original ask
> Ok here is how I think the blackhole should work. It uses the old look with damage. It is triggered when a ball triggers 3 critals in a row with a later upgrade that makes it only require 2. The black hole spawns where the the last hit took place. The balls that colide with the black hole, including the one that spawned it, are taken into the black hole and stay there. This also increses the size of the black hole and reset its durration. An upgrade can increase the size of this increase. Once the black hole is done it will create a second, different, black hole which shoots out all of the black holes consumed. This second black hole can only spawn in the back 25% of the arena or the 25% of the arena in front of the boss if the boss is there. This second black hole is different as it does not do damage and only stays in play for a little bit to shoot out the balls one at a time then collapse.

> Only the normal crit chance hit is counted, no other procs. Add an upgrade to allow destroyed bricks to grow the hole a little bit as well with a few ranks to increase this amount. And another that will turn bricks into more balls as it consumes them. Exit direction how they entered the hole.

> For black hole I like spagheti.

> Ok I like the cannon with my favourite settings and round 5 spaghetti. Mark them as complete.

## Intent
Build 278's Black hole in the game with Spaghetti (281) as the way balls are consumed: a streak of ball crits opens a damaging hole where the last hit landed, it takes in balls and grows, and when it ends an exit hole in the back quarter of the arena fires the balls out one at a time, the way each came in. Its five upgrades are files like any other upgrade.

## Done when
- 3 crits in a row from one ball's own hits (procs don't count) open the hole at the last hit; Hair Trigger makes it 2.
- Balls that touch it, the one that opened it included, are taken in and held; each grows the hole and resets its timer, and Mass raises the growth. It damages what it covers, as the old look's hole did.
- When it ends, an exit hole opens in the back 25% of the arena, or the 25% in front of the boss once the boss is in, does no damage, fires the held balls out one at a time in the direction each entered, and collapses.
- Accretion (ranks): destroyed bricks grow the hole. Rebirth: bricks it consumes become balls.
- The look is 278's old look with 281's Spaghetti consume; the sound has cues for opening, taking a ball, the exit and collapsing.
- The five upgrades exist as resource files with placeholder prices, buyable from the Admin panel; 294 puts them on the web.
- `docs/design/bricks.md`, `docs/design/upgrades.md`, `docs/art.md` and `docs/audio.md` describe it; `tests/run.sh test` passes, with a case for the trigger and the exit.

## Decided
- All of the Original ask, which 278 mocked up and the owner closed.
- The consume look is Spaghetti, 281 (round 5 of the Black hole group).
- Five upgrades: the Black hole itself, Hair Trigger (2 in a row), Mass (bigger growth), Accretion (destroyed bricks grow it, ranks), Rebirth (consumed bricks become balls). The names are 278's placeholders.

## Your call
- 278's open numbers (its Notes): 4 s, +25% a ball (+50% with Mass) up to 2.5×, Accretion's rate, Rebirth's rate, 0.3 s between exit balls, whether brick balls grow the hole, whether the blast at the end stays. Start from the mockup's.
- 281's open questions: wind balls back out at the exit or fire them straight; how held balls are counted.
- How a held ball counts for "the last ball is lost" and for Multiball's respawn.

## Pointers
- `plan/278-black-hole-crit-design.md` (design, Notes) and `plan/mockups-ball/r/278-1-black-hole-crit.html`.
- `plan/281-black-hole-consume-spaghetti.md` and `plan/mockups-ball/r/281-1-black-hole-spaghetti.html`; `plan/264-black-hole-one-mockup.md` and `r/264-1-black-hole-looks.html` (the old look).
- `docs/design/bricks.md` "Procs", `docs/architecture.md`, `src/sim/`.

## Feedback

## Notes
- Built in `Round` ("THE BLACK HOLE": `Ball.streak`, `Round.Hole`, `_pull`/`_take`/`_hole_step`, four `hole_*` signals), five Balance stats and upgrade files (off the web, in `contracts.gd`'s OFF_WEB until 294; Progress refunds their ranks on load like any nodeless upgrade, and `black_hole` left Progress.GONE), the look in `src/level/fx/hole.gd` (`HoleLook`, two Fx layers, `Fx.ball_stretch` for the arena), four synthesised cues, a rules case for trigger, growth, exit and Accretion/Rebirth, and the `hole_take`/`hole_exit` strips in `tests/shots/fx.gd` (looked at; not seen in motion).
- Numbers kept from 278's mockup: 4 s from the last ball, +25% a ball (+50% Mass) up to 2.5x, Accretion +3% a rank a broken brick, Rebirth every 3rd (16 held at most), exit 0.4 s then 0.3 s apart; Rebirth's balls neither grow the hole nor reset its time (else Accretion never ends); the end blast stays (twice reach, full damage, 0.12 s after); damage tallied as `black_hole`, the boss included.
- 281's: held balls wind out of the exit to their bearing and leave from its edge along their way (turned legal); counted as on its orbit, evenly spaced, two tracks past 6. Exit zone: a quarter of field plus lane in front of the back wall, or the boss's face while it is in view, clear of bricks (20 tries).
- Held balls are in play: no BALL_LOST while any hole (entry or exit) stands, and they count toward Multiball's respawn. One hole at a time; a streak finished while one stands is spent. Fuzz_physics leaves the hole's stats out of its random ranks (its pull bends angles, its exit fires without `ball_added`). Pull and touch are once a step, not swept (ponytail note in Round).
