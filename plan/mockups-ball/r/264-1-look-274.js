// 274: Lensed pull rings. The Old look's falling pull rings, turning ever faster and brighter as they fall,
// settle into a two-ring disc round the Old frame; the Lens bend draws them (and the field) in and twists them.
(window.BLACK_HOLE_LOOKS ??= []).push({
  id: 'rings', name: 'Lensed pull rings',
  about: `<p>274's look, on the Old one. <b>The hole:</b> the Old frame, centre square and held glow. <b>The pull:</b> the Old look's square rings fall in from the reach as before, four of them, one every 0.375 s, but each turns as it falls, slowly at the reach and faster near the frame, and grows thicker and brighter as it goes: dim blue, then mid blue, then lit sky inside about 60 units, as the Disc look's rings do. Near the frame they join two lit rings that never fall, turning fastest, so the inside reads as a disc.</p>
<p><b>The bend:</b> the Lens look's bend, so the rings, the bricks, the walls, the balls and the paddle are drawn pulled in and twisted near the hole. A ball caught makes the bend throb and every ring flash. There is no grid.</p>
<p><b>The end:</b> over the last 0.6 s the rings tighten halfway onto the frame and spin up; then they snap to a point with the frame, the bend shuts, and the Lens look's square ripple runs out.</p>
<p class="alt"><b>Unlike</b> Old: the rings turn, light up and bend. Lens: the rings take the grid's place. Disc: the rings fall in, never stand still at the reach, and the core is the Old frame, not a black square.</p>`,
  bend: true,
  under(h, S) {
    const {C, REACH, HALF, box, ease, clamp} = S, end = S.endOf(h), fl = h.flash;
    const tight = r => HALF + (r - HALF) * (1 - .5 * end), spinUp = h.spin * 5 * end * end;
    // the falling rings: Old's fall (u², 1.5 s), turning faster as they near the frame
    for (let j = 0; j < 4; j++) {
      const age = h.t - .375 * j;
      if (age < 0) continue;
      const n = Math.floor(age / 1.5), u = (age % 1.5) / 1.5, half = REACH - (REACH - HALF - 6) * u * u, p = 1 - half / REACH;
      const ang = h.spin * (.15 * h.t + .7 * n + .45 * j + 1.4 * u ** 4) + spinUp;
      const c = p < .45 ? C.dark : p < .65 ? C.dim : C.sky, lit = c === C.sky || fl > .3;
      box(h.x, h.y, 2 * tight(half), 1 + 2 * p * p, c, Math.min(1, (.5 + .6 * p) * p + .5 * fl), lit, ang);
    }
    // the settled disc: two lit rings round the frame, the Disc look's first two (18.6 and 28.8 units), turning fastest
    for (const i of [1, 2]) {
      const u = ease(clamp((h.t - (h.born[i] ?? 9)) / .25, 0, 1));
      if (u) box(h.x, h.y, 2 * tight(HALF + (HALF * 1.55 ** i - HALF) * u), 3.5 - i, C.sky, Math.min(1, (1 - .25 * i + .4 * fl + .3 * end) * u), true, h.ang[i]);
    }
  },
  close(h, S) {
    const {x, y, spin} = h, {C, HALF, box, quad, ease, add} = S;
    add({life: .12, draw(u) {
      const e = ease(u);
      for (const [r, w] of [[28.8, 1.5], [18.6, 2.5], [HALF, 3]]) box(x, y, 2 * r * (1 - e) + 2, w, C.sky, 1 - .5 * u, true, spin * u * 4);
      quad(x, y, 4, 4, 0, C.sky, 1 - u);
    }});
    S.close(h, 'lens');
  },
});
