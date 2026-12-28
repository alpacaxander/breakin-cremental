// 267 Tether: a variation of 252's Drone for 265's look switch. The drone is held on a lit tether to a winch anchored on its row,
// 34 units back, just left of the loss line. Each shot throws it out on an arc around the anchor and pays the line out; the winch reels it back in.
// The hits left are the winch's spool, not pips on the drone. Look units, origin at the box's centre (265's Notes give the format).
(window.CANNON_LOOKS ??= []).push({
  id: 'tether', name: 'Tether', ticket: '267', w: 22, h: 22,
  about: "252's drone on a lit tether to a winch anchored on its row, 34 units back, just left of the loss line. Each shot throws it out on an arc around the anchor, away from the ball's way, and pays out 10 units of line, the tether flashing pale; after 0.12 s the winch reels it back in, a pale square running down the line, and it settles on its spot. A hit that fires nothing only nudges it. The hits left are five bars on the winch's spool, lit bottom up; the last shot snaps the line. The ball passes over the winch and the tether.",
  update(s, c, dt) {
    const m = c.my;
    if (m.th === undefined) Object.assign(m, {th: 0, w: 0, ext: 0, reel: -99, fire: c.fireT, hit: c.hitT, side: 1});
    const away = () => {   // which way the drone is thrown: off the face the ball struck, else along the ball's way, else turn about
      if (s.clock - c.hitT < .02 && Math.abs(Math.abs(c.hitFace) - Math.PI / 2) < .1) return c.hitFace < 0 ? 1 : -1;
      if (s.ball && Math.abs(s.ball.vy) > 60) return Math.sign(s.ball.vy);
      return m.side = -m.side;
    };
    if (c.fireT !== m.fire) {
      m.fire = c.fireT; m.w += away() * 4; m.ext = 10; m.reel = s.clock;
      if (c.hits <= 0 && !m.snap) { m.snap = true; s.burst(c.x - 12, c.by, 6, Math.PI, Math.PI, s.C.sky, [8, 30]); }
    } else if (c.hitT !== m.hit) m.w += away() * 1.6;
    m.hit = c.hitT;
    m.w += (-70 * m.th - 4.5 * m.w) * dt;   // a damped swing about the anchor
    m.th = Math.max(-1, Math.min(1, m.th + m.w * dt));
    if (s.clock - m.reel > .12) m.ext = Math.max(0, m.ext - 40 * dt);   // the winch reels at 40 units/s
    if (c.state === 'set' && s.rng() < dt * 12) {
      const r = 34 + m.ext;
      s.exhaust(c.x - 34 + r * Math.cos(m.th) + (s.rng() < .5 ? -6 : 6), c.by + r * Math.sin(m.th) + 16, Math.PI / 2 + (s.rng() - .5) * .6);
    }
  },
  draw(s, c, p) {
    const C = s.C, m = c.my, AX = -34;
    const winch = (ax, ty) => {   // 10 x 24: slate, a spool of five bars (the hits left), a drum where the line leaves
      s.rect(ax - 5, -12, 10, 24, C.base, 1, false);
      s.rect(ax - 4, -11, 8, 22, C.slate, 1, false);
      s.rect(ax - 3, -9, 4, 18, C.inset, 1, false);
      for (let i = 0; i < s.HITS; i++) { const on = s.HITS - 1 - i < c.hits; s.rect(ax - 2, -8 + i * 3.4, 2, 2, on ? C.sky : C.base, 1, on); }
      s.rect(ax + 2, -5, 2, 10, C.slateHi, 1, false);
      s.rect(ax + 2, ty, 2, 2, C.inset, 1, false);
    };
    if (p.falling) {   // folded: the winch rides on its back
      winch(-17, -1);
      s.drone(0, 0, {rot: 0, charge: -1, ready: true, pipsN: 0, lift: [.15, .15], rear: 0, t: p.t});
      return;
    }
    const e = 1 - (1 - Math.min(1, Math.max(0, (p.t - c.setT) / .2))) ** 3, ax = -17 + (AX + 17) * e;   // the winch drops back to its spot as it sets up
    const th = m.th || 0, ext = m.ext || 0, r = -AX + ext, rot = th * .6, k = 5 * Math.exp(-p.since * 12);
    const x = AX + r * Math.cos(th) - k * Math.cos(rot), y = r * Math.sin(th) + Math.sin(p.t * 2.6) * 2 - k * Math.sin(rot);
    if (!m.snap) {   // the line: 2-unit lit squares every 4 units, sagging 2 when slack, taut and pale as it pays out
      const bx = x - 11 * Math.cos(rot), by = y - 11 * Math.sin(rot), x0 = ax + 5, len = Math.hypot(bx - x0, by), n = Math.max(1, Math.round(len / 4));
      const taut = Math.min(1, ext / 4 + Math.abs(m.w || 0) / 3), sag = 2 * (1 - taut), flash = Math.max(0, 1 - p.since / .15);
      const reeling = ext > 0 && p.since > .12, pulse = reeling ? 1 - (p.t * 3 % 1) : -1;
      for (let i = 0; i <= n; i++) {
        const u = i / n, px = x0 + (bx - x0) * u, py = by * u + sag * Math.sin(Math.PI * u);
        s.rect(Math.round(px) - 1, Math.round(py) - 1, 2, 2, flash > 0 ? C.hot : C.sky, .7 + .3 * Math.max(taut, flash));
      }
      if (pulse >= 0) s.rect(Math.round(x0 + (bx - x0) * pulse) - 1.5, Math.round(by * pulse + sag * Math.sin(Math.PI * pulse)) - 1.5, 3, 3, C.hot);
    }
    winch(ax, -3 + ((ext * 1.5) % 6));
    if (p.hitAgo < .12) s.box(x, y, 26 + 6 * p.hitAgo / .12, 2, C.sky, 1 - p.hitAgo / .12);
    const lift = .35 + .45 * Math.min(1, Math.abs(m.w || 0) / 4);
    s.drone(x, y, {rot, charge: p.since < .1 ? 1 - p.since / .1 : -1, ready: true, pipsN: 0, lift: [lift, lift], rear: 0, t: p.t});
  },
});
