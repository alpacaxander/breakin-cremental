// 266 Swarm: a variation of 252's Drone for 265's look switch. Three small drones in a loose arrowhead; they take turns
// at point, on the row's centre, and the one at point fires. Each holds its share of the hits as pips; one whose share
// is spent peels off and climbs away, so the formation thins from three to one as the cannon runs down.
(() => {
const ease = u => 1 - (1 - u) ** 3, clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const N = 3, B = 7;   // drones; half a drone's body (14 units)
const SLOT = [[9, 0], [-9, -17], [-9, 17]];   // point (the row's centre, its nose at the box's right edge), upper wing, lower wing
const share = (i, hits) => { let n = 0; for (let h = 1; h <= hits; h++) if ((h - 1) % N === i) n++; return n; };   // the shot fired at h hits left is drone (h - 1) % 3's
const order = hits => [0, 1, 2].map(k => hits - 1 - k).filter(h => h >= 0).map(h => h % N);   // point, upper, lower

// one small drone at (x, y) in the current transform: 252's parts at 14 units
function mini(s, x, y, o) {
  const C = s.C, fl = 1 + .35 * Math.sin(o.t * 47 + o.i * 2.1) * Math.sin(o.t * 29 + o.i);
  s.turn(x, y, o.rot || 0, () => {
    const len = 2 + o.lift * 4 * fl;   // its lift pod's flame, under it
    s.rect(-1.5, B + 2, 3, len, C.sky, o.a, true); s.rect(-1, B + 2 + len, 2, len * .7, C.skyDim, o.a * .8, false);
    if (o.rear > .02) { const r = 3 + o.rear * 8 * fl; s.rect(-B - 2 - r, -1.5, r, 3, C.sky, o.a, true); }
    s.rect(-B - 1, -B - 1, 2 * B + 2, 2 * B + 2, C.base, o.a, false);
    s.rect(-B, -B, 2 * B, 2 * B, C.slate, o.a, false);
    s.rect(-3, B, 6, 2, C.slate, o.a, false);   // the pod
    s.rect(-4, -3, 8, 7, C.inset, o.a, false);
    s.rect(B, -2, 3, 4, C.slate, o.a, false);   // the nose, its tip lit when it is the one at point
    s.rect(B + 3, -1.5, 1, 3, o.point ? C.sky : C.skyDim, o.a, !!o.point);
    const k = 5 + 3 * o.charge; s.rect(-k / 2, .5 - k / 2, k, k, o.lit ? C.sky : C.skyDim, o.a, o.lit);
    if (o.charge > 0) s.rect(-k / 4, .5 - k / 4, k / 2, k / 2, C.hot, o.a * o.charge);
    for (let j = 0; j < Math.min(o.pips, 4); j++) s.rect(-5 + j * 3, -B + 1.5, 2, 1.5, C.sky, o.a, true);   // its share of the hits
  });
}

(window.CANNON_LOOKS ??= []).push({id: 'swarm', name: 'Swarm', ticket: '266', w: 40, h: 56,
 about: "266's Swarm: three 14-unit drones, 252's parts at two thirds the size, in a loose arrowhead. They take turns at point, on the row's centre, and the one at point fires, kicks back and drops to the wing while the next slides forward. Each carries its share of the five hits as pips (2, 2 and 1); one whose share is spent peels off and climbs away, so the formation thins from three to one as the cannon runs down. The ball bounces off the formation's box.",
 update(s, c, dt) {
   const m = c.my.sw ??= {pos: [], had: null, rot: [0, 0, 0]}, ord = order(c.hits);
   if (m.had) for (let i = 0; i < N; i++) if (m.had[i] && !share(i, c.hits) && c.hits > 0 && c.state === 'set') {   // spent: peels off upward, dimming
     const [px, py] = m.pos[i], x0 = c.x + px, y0 = c.by + py, up = c.by < 120 ? 1 : -1;   // up, or down from the top rows
     s.add({life: .7, draw: u => { const e = ease(u); mini(s, x0 - 30 * e, y0 + up * 90 * e, {i, t: s.clock, rot: .5 * e * up, lift: 1, rear: .6, charge: -1, lit: false, pips: 0, a: 1 - u}); }});
     for (let k = 0; k < 4; k++) s.exhaust(x0, y0 + 8, Math.PI / 2 + (s.rng() - .5) * .8);
   }
   m.had = [0, 1, 2].map(i => share(i, c.hits) > 0);
   for (let i = 0; i < N; i++) {
     const k = ord.indexOf(i), [tx, ty] = SLOT[Math.max(0, k)];
     if (!m.pos[i] || k < 0) { m.pos[i] = k < 0 ? [tx - 40, ty] : [tx, ty]; continue; }   // one rejoining (a second cannon on its row) flies in from behind
     m.pos[i][0] += (tx - m.pos[i][0]) * Math.min(1, dt * 7); m.pos[i][1] += (ty - m.pos[i][1]) * Math.min(1, dt * 7);
     const want = s.clock - c.fireT < .25 || !s.ball || k === 0 && s.clock - c.fireT < .4 ? 0 : clamp((s.ball.y - c.by - ty) / 220, -.4, .4);
     m.rot[i] += (want - m.rot[i]) * Math.min(1, dt * 6);
     if (c.state === 'set' && s.rng() < dt * 5) s.exhaust(c.x + m.pos[i][0], c.by + m.pos[i][1] + B + 6, Math.PI / 2 + (s.rng() - .5) * .6);
   }
 },
 fire(s, c, x, y) { for (let k = 0; k < 3; k++) s.exhaust(x - 2 * B - 4, y, Math.PI + (s.rng() - .5) * .5); },
 draw(s, c, p) {
   const m = c.my.sw, ord = order(c.hits), shooter = c.hits % N;   // the one that fired last: it held the shot at hits + 1
   if (!m || !m.pos.length) return;
   for (const i of [...ord].reverse()) {
     const k = ord.indexOf(i), [px, py] = m.pos[i];
     const bob = p.falling ? 0 : Math.sin(p.t * 2.6 + i * 2.1) * 2.5, sway = p.falling ? 0 : Math.sin(p.t * 1.3 + i * 1.7) * 1.5;
     const kick = i === shooter ? 6 * Math.exp(-p.since * 12) : 0, jolt = p.hitAgo < .12 ? 2 * (1 - p.hitAgo / .12) : 0;
     mini(s, px + sway - kick - Math.cos(c.hitFace) * jolt, py + bob - Math.sin(c.hitFace) * jolt, {i, t: p.t, rot: p.falling ? 0 : m.rot[i],
       lift: p.falling ? .2 : .45, rear: i === shooter ? Math.exp(-p.since * 6) : 0, charge: i === shooter && p.since < .1 ? 1 - p.since / .1 : -1,
       lit: true, point: k === 0, pips: share(i, c.hits), a: 1});
   }
 }});
})();
