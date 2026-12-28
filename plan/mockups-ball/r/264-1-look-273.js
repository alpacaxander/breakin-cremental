// 273: Lensed disc. The Old frame inside a tilted disc of turning square rings; the lens bends the field and the disc,
// and the far side of the disc shows bent over the top of the hole and under it.
(() => {
  const TILT = .3, RINGS = 5;
  // a ring: a square of half-side r turned by ang, tilted so its height is TILT of its width, its edges in steps of 8 units
  function ringSegs(h, r, ang) {
    const segs = [], cs = [0, 1, 2, 3].map(c => { const a = ang + Math.PI / 4 + c * Math.PI / 2; return [r * Math.SQRT2 * Math.cos(a), TILT * r * Math.SQRT2 * Math.sin(a)]; });
    for (let c = 0; c < 4; c++) {
      const [x0, y0] = cs[c], [x1, y1] = cs[(c + 1) % 4], n = Math.max(1, Math.ceil(Math.hypot(x1 - x0, y1 - y0) / 8));
      for (let j = 0; j < n; j++) segs.push([x0 + (x1 - x0) * j / n, y0 + (y1 - y0) * j / n, x0 + (x1 - x0) * (j + 1) / n, y0 + (y1 - y0) * (j + 1) / n]);
    }
    return segs;
  }
  // near: the half in front of the hole (below its centre), drawn over the frame; else the far half, drawn under it
  function disc(h, S, near) {
    const end = S.endOf(h), beat = h.pt < 0 ? -9 : (h.t - h.pt) / .2 * RINGS;
    for (let i = RINGS; i >= 1; i--) {
      const u = S.ease(S.clamp((h.t - (h.born[i] ?? 9)) / .25, 0, 1));
      if (!u) continue;
      const r = S.HALF + (S.ringHalf(h, i) - S.HALF) * u, outer = i >= 3, lift = Math.max(0, 1 - Math.abs(beat - i)) * .5;
      const base = Math.min(1, (Math.max(.45, .9 ** i) + lift + .3 * end) * u), w = Math.max(1, 3 - .4 * i);
      for (const [x0, y0, x1, y1] of ringSegs(h, r, h.ang[i])) {
        if ((y0 + y1 > 0) !== near) continue;
        // the side turning toward us is brighter
        const beam = .7 + .3 * h.spin * -(x0 + x1) / (2 * r * Math.SQRT2);
        const [ax, ay] = S.warp(h.x + x0, h.y + y0), [bx, by] = S.warp(h.x + x1, h.y + y1);
        S.line(ax, ay, bx, by, w, outer ? S.C.dim : S.C.sky, base * beam, !outer || lift > .2);
      }
    }
  }
  // the far side's light, bent round the hole: square arches over it and, fainter, under it, with light running along them
  function halo(h, S) {
    const o = S.ease(S.clamp((h.t - .1) / .3, 0, 1)), end = S.endOf(h), fl = Math.max(h.flash, S.holding(h) ? .5 + .3 * Math.sin(h.t * 30) : 0);
    if (!o) return;
    for (const [side, n, d0, gap, w, a0, wide] of [[-1, 3, 7, 6, 2, .9, 10], [1, 2, 5, 5, 1.5, .55, 5]]) for (let j = 0; j < n; j++) {
      const d = S.HALF + (d0 + gap * j) * (1 - .5 * end), x = d + wide, pts = [[-x, side * 2], [-x, side * d], [x, side * d], [x, side * 2]];
      let s = 0;
      for (let c = 0; c < 3; c++) {
        const [x0, y0] = pts[c], [x1, y1] = pts[c + 1], len = Math.hypot(x1 - x0, y1 - y0), k = Math.ceil(len / 4);
        for (let q = 0; q < k; q++, s += len / k) {
          const run = .5 + .5 * Math.cos(2 * Math.PI * s / (2 * x + 2 * d) * 2 - h.t * 5 * h.spin * side - j);
          const a = o * a0 * (1 - .25 * j) * (.45 + .55 * run) * (1 + .6 * fl + .4 * end);
          S.line(h.x + x0 + (x1 - x0) * q / k, h.y + y0 + (y1 - y0) * q / k, h.x + x0 + (x1 - x0) * (q + 1) / k, h.y + y0 + (y1 - y0) * (q + 1) / k, w, S.C.sky, Math.min(1, a), true);
        }
      }
    }
  }
  (window.BLACK_HOLE_LOOKS ??= []).push({
    id: 'lensed-disc', name: 'Lensed disc',
    about: `<p>273's look, on the Old. The Old frame, hold and exit line inside a tilted disc: five of the Disc look's square rings, each turning at its own speed and seen from just above, so each is a flat square that turns between a band and a diamond. The half in front crosses over the frame; the half behind passes under it, and the side turning toward you is brighter.</p>
<p><b>The lens:</b> the field bends toward the hole as in the Lens look (walls, bricks, balls, paddle, and the disc's rings with them), and the far side of the disc shows bent round the hole: three square arches over the frame and two fainter under it, light running along them as the disc turns.</p>
<p><b>Capture:</b> the Old ring, the arches flare and a beat runs out through the rings; held, the arches pulse. <b>End:</b> the rings tighten and spin up, the core shuts and a ripple bends the field outward, with a flash along the disc. No grid and no pull rings: the disc's rings and the bend show the reach.</p>`,
    bend: true,
    under() {},
    hole(h, S) {
      disc(h, S, false);
      S.quad(h.x, h.y, 24, 24, 0, S.C.base, 1, true);   // the base eats the far side's glow
      S.hole(h, 'old');
      halo(h, S);
      disc(h, S, true);
    },
    close(h, S) {
      S.close(h, 'lens');
      S.add({life: .3, draw(u) { const e = S.ease(u); S.quad(h.x, h.y, 40 + 260 * e, 3 * (1 - u) + 1, 0, S.C.sky, 1 - u); }});
    },
  });
})();
