---
id: 225
title: A heavier Frag look (mockup)
status: done
kind: explore
---

## Original ask
> Give me a mockup of the frag that is more visually heavy. Right now it kind of dissapears since it is not that intense.

## Intent
Mockups of Frag that read as heavier and more intense than today's look, which gets lost on the field.

## Done when
- A gallery round (`plan/mockups-ball/r/225-1-*.html`, linked from `plan/mockups-ball/index.html`) shows Frag's new looks next to today's, in play.

## Decided
- Only the look changes; Frag's rules stay as `docs/design/bricks.md` "Procs" has them, except that from round 2 the shards shoot from the ball just after it bounces off a brick, with options for the timing, spread evenly round a full circle (Feedback).

## Your call
- How many looks, and what makes them heavier (the shards, their trails, the throw, the hits, light, shake, sound cues described).
- Whatever assumptions the mockup needs.

## Pointers
- `docs/art.md`: the Frag shard row (Level screen) and the Frag effect row; the rendering rules in CLAUDE.md (squares, bloom only, sky for the player's colour, white only for the ball).
- Today's look came from 073's Frag C: `plan/mockups-ball/r/073-1-procs.html`.
- `src/level/fx/fx.gd` (how it is drawn now).
- Rounds 225, 226 and 227 go into the gallery at the same time: add your `M` line to `plan/mockups-ball/index.html` and publish just after re-reading both it and the live version, so no other round's line is lost.

## Feedback
- Approved: asked for directly.

- "Iterate on the new frag looks. The frag should shoot from the ball just after the ball bounces off of a brick. Allow some options for this timing." (round 2: `r/225-2-...` and its own M line, round 1 stays. The shards now leave from the ball after its bounce; the timing options are the agent's call, and the looks carry over from round 1, changed only as the new throw needs.)

- "The shards on the frag should be evenly distributed in a circle, right now it looks like they all shoot in the same direction" (round 3, of round 2: `r/225-3-...` and its own M line, earlier rounds stay. The shards leave the ball spaced evenly round a full circle, in place of the Its way / Way it came fan; round 2's timings and looks carry over.)

- "225 Option D, 0.1s, any direction. Mark as done" (closed: look D Barrage, shards thrown 0.1 s after the bounce, Any turn. Question 4, whether Frag's damage goes up for about a third fewer shard hits, was not answered; it goes to the build.)

## Notes
- Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m225-1 (`plan/mockups-ball/r/225-1-frag-heavier.html`, its line in `plan/mockups-ball/index.html`; neither committed).
- What I chose: four looks on a ladder, each keeping the one before it. All four panels play the same round, the arena's full height at level 2's zoom with a ball playing itself, so only the look differs. A Today (073 C, as `fx.gd` draws it). B Tracers: a 3 × 14 needle and an 80-unit streak that bends at the walls and lingers 0.25 s dim; where it lands, a square ring, 6 squares and a 6-unit swell. C Volley: B, plus a sky pip on the ball's corners for each charge, corner marks locking onto the struck brick over the 0.15 s, a muzzle ring and a 0.12 shake on the throw. D Barrage: C, plus an 18 × 4 bolt with a square head and a pool of light, the shard sticking in the brick for 0.12 s, an edge flash, a cross, and a 0.06 shake for each landing. Everything stays sky, square and lit only by bloom; Frag's rules are unchanged. The sound for each look is written under its panel (from today's tick up to a thump on the throw and a heavier click on landing).
- Controls: Open field (about 20% full), Packed (about 45%), or Busy (packed, plus explosive bricks with 073 C's blue blast and a second ball); 3, 5 or 7 shards; heat 0 or 0.75; ¼× speed.
- Finding: in a packed field most shards hit the next brick a few units away, so they are in flight for only a few frames, and today's three 2-unit squares where they land are all that shows. That is likely why Frag disappears. The weight has to come from the throw and the landing (C's and D's), not only from the flight. Explosion and Chain Lightning are sky too, so in Busy the shapes have to tell the procs apart: streaks and corner marks for Frag, against the blast's rings.
- Questions: 1. Which look (or which pieces from several)? 2. Show Frag's charges on the ball (C's pips)? art.md says today they don't show. 3. Is D's shake on every landing too much once 7 shards land together? It stays under the procs' 0.5 cap.
- Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m225-2 (`plan/mockups-ball/r/225-2-frag-from-ball.html`, its line in `plan/mockups-ball/index.html`; neither committed). Round 1 is unchanged.
- What I chose: round 1's four looks on the same round, the shards leaving from wherever the ball is when they go. When: 0 s (at the bounce), 0.05 s (the default), 0.1 s, 0.15 s, Stream (one shard at a time, 0.04 s apart from 0.05 s, sweeping across the fan; half a muzzle ring and half a shake a shard), or From the brick (today's rule, to compare). Aim: Its way (fanned 30° apart about the way the ball goes at the throw, the default, the plain reading of "shoot from the ball") or Way it came (about its way before the bounce, today's aim, back through the brick it bounced off; that brick never stops its own shards, as today). The look changed only where the throw needed it: C's corner marks close on the ball and ride with it until the throw (none at 0 s), and the muzzle ring and D's pool go off on the ball. Shards are now drawn over the balls, because the middle shard (450 units/s against the ball's 500) trails inside the ball's white trail.
- Finding: with Its way, most shards miss. A ball that bounces off a brick is usually heading back toward the paddle, so the fan goes out of the field. Shards landed per 3-shard volley over 20 s of the mockup's sim: Packed 0.9 at 0 s, 0.5 at 0.05 s, 0.1 at 0.1 s, 0.05 at 0.15 s (Open about 1 at every timing); Way it came 2.5 to 2.7 Packed and 2.1 to 2.4 Open at every timing; From the brick 2.8 Packed and 2.1 Open. So Its way would cut Frag's damage by half or more, and the later the throw, the more it misses.
- Questions: 1. Aim: Its way (fewer hits, needs a damage retune) or Way it came (today's hits, but the shards fly back through the brick the ball bounced off)? 2. Which timing? 3. Which look, or which pieces, now that the throw comes from the ball (round 1's questions still stand)?
- Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m225-3 (`plan/mockups-ball/r/225-3-frag-circle.html`, its line in `plan/mockups-ball/index.html`; neither committed). Rounds 1 and 2 are unchanged.
- What I chose: round 2's page with the fan swapped for a full circle, the shards exactly 360° ÷ n apart with no jitter. The Aim toggle became Turn: Any turn (the circle's turn drawn at random each volley, the default) or One on its way (one shard the way the ball is going at the throw; for From the brick, the way it came in). Stream sweeps round the circle, its turn fixed at its first shot so a bounce mid-stream doesn't break the spacing. Round 2's timings, looks and other controls are unchanged; the brick the ball bounced off still never stops its own shards.
- Finding: shards landed per 3-shard volley over 60 s of the mockup's sim, Look A: from the ball 1.3 to 1.9 (Packed 1.8 at 0 s, 1.7 at 0.05 s, 1.5 at 0.1 s, 1.3 to 1.7 at 0.15 s; Open about the same), from the brick about 2.0. Round 2's Its way landed 0.1 to 0.9 Packed and Way it came about 2.6. So the circle keeps about two thirds of today's hits: the shards that go back toward the paddle mostly miss, and the later the throw, the further the ball is from the bricks.
- Questions: 1. Any turn or One on its way? 2. Which timing (round 2's question still stands)? 3. Which look, or which pieces (round 1's questions still stand)? 4. Is about a third fewer shard hits fine, or should Frag's damage go up to match?
