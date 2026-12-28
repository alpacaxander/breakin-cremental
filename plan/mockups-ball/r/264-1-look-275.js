// 275: Lensed debris. The Old look, with the Lens bend wound hard round it, bending a swarm of debris squares
// that spiral in on square orbits (the Disc look's matter, without its rings); a thin lit ring sits pinned outside the frame.
(window.BLACK_HOLE_LOOKS ??= []).push({
  id: 'debris', name: 'Lensed debris',
  about: `<p>275's look. Old's frame, centre square, falling pull rings, capture, hold glow and exit line, with no grid. In the grid's place, <b>debris</b>: 40 squares, 2 to 4 units, each falling from near the reach to the frame on a square orbit, turning faster the nearer it gets (a spiral, about 2.5 s a fall), dim blue out at the edge and lit sky near the frame, each trailing a short streak. A thin <b>ring of light</b> sits pinned 3 units outside the frame and does not move or bend.</p>
<p><b>The bend:</b> Lens's, out to the same 160, but wound harder (about 3 times the twist, a little more pull), so the debris and its streaks curl into arcs near the frame, and the bricks, walls, balls and paddle bend with them. A ball caught makes the debris flare and the ring brighten; at the end the debris is drawn in and the bend winds up, then Old's frame fades and the last debris flies out, hitting nothing.</p>
<p class="alt"><b>Against the others:</b> Old has the rings but nothing bends; Lens bends a grid; Disc draws nested turning rings round a black core. Here the frame is Old's, the bend Lens's, and what it bends is loose matter, not rings or a grid. <b>The brick:</b> Old's.</p>`,
  bend: (h, S) => {
    const o = Math.min(1, h.t / .3), end = S.endOf(h);
    return {R: S.REACH, tw: h.spin * (.9 + 1.6 * end) * o, A: Math.min(.9, .45 * S.backOut(o) * (1 + .25 * h.flash) * (1 + .8 * end))};
  },
  under(h, S) {
    S.pull(h);
    h.deb ??= Array.from({length: 40}, (_, i) => ({off: i / 40 + S.rng() * .03, ph: S.rng() * 6.283, sz: 2 + Math.floor(S.rng() * 3), out: .6 + S.rng() * .3}));
    const end = S.endOf(h), on = S.clamp(h.t / .4, 0, 1), flare = Math.max(h.feed, S.holding(h) ? .5 : 0), IN = 15;
    // a log spiral: falling at a steady rate, the angle grows as ln(out / r), so it turns faster the nearer it is
    const at = (d, u) => {
      const ro = S.REACH * d.out, r = (ro - (ro - IN) * u) * (1 - .7 * end) + IN * .7 * end;
      const f = d.ph + h.spin * 3 * Math.log(ro / r), c = Math.cos(f), s = Math.sin(f), q = r / Math.max(Math.abs(c), Math.abs(s));
      return [h.x + c * q, h.y + s * q, r];
    };
    for (const d of h.deb) {
      const u = (h.t / 2.5 + d.off) % 1;
      for (let j = 5; j >= 0; j--) {
        const uj = u - j * .012;
        if (uj < 0) continue;
        const [x, y, r] = at(d, uj), near = 1 - r / S.REACH, lit = r < 60;
        const a = Math.min(1, (.25 + .75 * near) * (1 + flare)) * on * (1 - j / 6) * Math.min(1, u / .1) * Math.min(1, (1 - u) / .05);
        const z = d.sz * (1 - j * .12);
        S.rect(x - z / 2, y - z / 2, z, z, lit ? S.C.sky : S.C.dim, a, lit);
      }
    }
  },
  hole(h, S) {
    S.hole(h, 'old');
    const fl = Math.max(h.flash, S.holding(h) ? .6 : 0), on = S.clamp(h.t / .2, 0, 1);
    S.box(h.x, h.y, 30 + 2 * fl, 1, S.C.sky, on * Math.min(1, .55 + .12 * Math.sin(h.t * 9) + .4 * fl + .3 * S.endOf(h)));
  },
  close(h, S) {
    S.close(h, 'old');
    S.burst(h.x, h.y, 14, 0, Math.PI, [24, S.REACH * .8], [2, 4], S.C.sky, .45);
  },
});
