// 268: Gunship, a Drone variation for 265's look switch. Bigger and heavier than 252's Drone: a level hull that bobs slowly
// on two lift fans, with a chin turret hung under its nose on a pylon. The turret is gimballed: it stays on its row while the
// hull bobs, and turns on a slow servo to follow the ball; it snaps level as it fires. Box 44 x 44, origin at its centre.
{
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
(window.CANNON_LOOKS ??= []).push({
  id: 'gunship', name: 'Gunship', ticket: '268', w: 44, h: 44,
  about: "268's Gunship, a heavier Drone: a 34-unit slate hull on two lift fans and a rear thruster, with a chin turret hung under its nose on a pylon. The hull bobs slowly; the turret is gimballed and holds its row, the pylon stretching between them, and its barrel follows the ball on a slow servo, snapping level as it fires. A shot kicks the barrel 6 units into the turret and shoves the whole ship back and nose up, settling with a heavy wobble while the rear thruster flares and the fans surge. Its five ammo cells along the hull are the hits left: each shot darkens one and throws its spent casing up off the hull.",
  update(s, c, dt) {
    const m = c.my, since = s.clock - c.fireT;
    let want;
    if (s.ball) want = clamp((s.ball.y - c.y) / 250, -.5, .5);   // toward the ball's height
    else want = Math.sin(s.clock * .9 + c.x) * .35;   // the close-up has no ball: a slow search
    m.aim = since < .3 ? 0 : (m.aim || 0) + clamp(want - (m.aim || 0), -2.2 * dt, 2.2 * dt);   // level as it fires; then a slow servo
    if (c.state === 'set' && s.rng() < dt * (since < .4 ? 40 : 16))
      s.exhaust(c.x + (s.rng() < .5 ? -14.5 : -4.5), c.by - 8 + (m.hb || 0), Math.PI / 2 + (s.rng() - .5) * .7);
  },
  fire(s, c) {   // the spent casing, thrown up off the hull from the cell just spent (hits is already one less)
    const x = c.x - 13 + c.hits * 4 + 1.5, y = c.by - 16 + (c.my.hb || 0);
    s.spark(x, y, -Math.PI / 2 - .6 - s.rng() * .5, 18 + s.rng() * 10, 3, s.C.slateHi, .5, false);
  },
  draw(s, c, p) {
    const C = s.C, fall = p.falling, since = p.since;
    const fl = i => 1 + .3 * Math.sin(p.t * 41 + i * 2.3) * Math.sin(p.t * 23 + i);
    const hb = fall ? 0 : Math.sin(p.t * 1.7 + c.y * .01) * 2;   // the hull's bob; the turret holds its row
    c.my.hb = hb;
    const kick = fall ? 0 : -7 * Math.exp(-since * 4.5) * Math.cos(since * 11);   // a heavy shove back, settling with a wobble
    const pitch = fall ? 0 : -.12 * Math.exp(-since * 5) * Math.cos(since * 9);   // nose up
    const j = !fall && p.hitAgo < .15 ? 3 * (1 - p.hitAgo / .15) : 0;   // the ball's jolt, away from the face it struck
    const ox = kick - Math.cos(c.hitFace) * j, oy = -Math.sin(c.hitFace) * j;
    const surge = fall ? 0 : Math.exp(-since * 5);
    const lift = fall ? .2 : .45 + .55 * surge, rear = fall ? .1 : .15 + .85 * Math.exp(-since * 3);
    const ty = p.dy + oy * .4;   // the turret's line: its row, the jolt mostly soaked by the gimbal

    // the hull, its fans and thruster, pitched about its centre
    s.turn(ox - 2, -16 + hb + oy, pitch, () => {
      for (const [i, px] of [[0, -12.5], [1, -2.5]]) {   // lift fan plumes, down
        const n = lift * fl(i);
        for (let k = 0; k < 3; k++) { const w = 5 - k * 1.2, len = 4 + n * 7; s.rect(px - w / 2, 8 + k * len * .55, w, len * .5, k ? C.skyDim : C.sky, 1 - k * .25, k === 0); }
      }
      { const n = rear * fl(3); for (let k = 0; k < 3; k++) { const w = 6 - k * 1.5, len = 4 + n * 13; s.rect(-22 - k * len * .6 - len * .5, -w / 2, len * .5, w, k ? C.skyDim : C.sky, 1 - k * .25, k === 0); } }
      s.rect(-19, -6, 38, 12, C.base, 1, false);
      s.rect(-22, -3, 4, 6, C.slate, 1, false);                 // rear thruster
      s.rect(-18, -5, 34, 10, C.slate, 1, false);               // hull
      s.rect(-18, -5, 34, 1, C.slateHi, 1, false);
      s.rect(16, -3, 4, 6, C.slate, 1, false);                  // nose
      s.rect(19, -1, 2, 2, C.sky);                              // nose light
      s.rect(-16, 5, 7, 3, C.slate, 1, false); s.rect(-6, 5, 7, 3, C.slate, 1, false);   // fan pods
      s.rect(-12, -3, 20, 6, C.inset, 1, false);                // ammo panel: the hits left, 5 cells
      for (let i = 0; i < s.HITS; i++) { const on = i < c.hits; s.rect(-11 + i * 4, -2, 3, 4, on ? C.sky : C.base, 1, on); }
    });

    // the pylon, stretching between the bobbing hull and the steady turret
    const top = -11 + hb + oy, bot = ty - 6;
    if (bot > top) { s.rect(ox + 7, top, 4, bot - top, C.slate, 1, false); s.rect(ox + 8, top, 2, bot - top, C.seam, 1, false); }

    // the chin turret: a 12-unit square turning about its centre, its barrel reaching the box's right edge
    const tk = fall ? 0 : 6 * Math.exp(-since * 9), flare = fall || since > .1 ? 0 : 1 - since / .1;
    s.turn(ox + 9, ty, fall ? 0 : c.my.aim || 0, () => {
      s.rect(-7, -7, 14, 14, C.base, 1, false);
      s.rect(6 - tk, -3, 8, 6, C.base, 1, false);
      s.rect(7 - tk, -2, 6, 4, C.slate, 1, false);              // barrel
      s.rect(7 - tk, -1, 6, 2, C.sky);                          // its lit bore
      s.rect(11 - tk, -2, 2, 4, flare ? C.hot : C.sky);         // muzzle
      s.rect(-6, -6, 12, 12, C.slate, 1, false);
      s.rect(-6, -6, 12, 1, C.slateHi, 1, false);
      s.rect(-4, -4, 8, 8, C.inset, 1, false);
      const e = 4 + 2 * flare; s.rect(-e / 2, -e / 2, e, e, flare ? C.hot : C.sky);   // the sight
    });
  },
});
}
