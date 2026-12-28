// 271 Old moves: the old Cannon (art.md at ec2db74: a 64 x 12 lit bar, a 4-unit bore down the 24 units at its firing
// end, the 3-unit kick) on the move, for 265's look switch. Each moves the cannon itself, its box (the ball bounces off
// it where it is drawn) and its muzzle with it: update() shifts c.x and c.by after the page has put them on the spot.
(() => {
const ease = u => 1 - (1 - u) ** 3, clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const bar = (s, kick, ang = 0) => s.turn(0, 0, ang, () => {   // the old look, unchanged
  s.rect(-32 - kick, -6, 64, 12, s.C.sky);
  s.rect(8 - kick, -2, 24, 4, s.C.base, 1, false);
});
const kickOf = since => since < .12 ? 3 * (1 - ease(since / .12)) : 0;
const shift = (s, c, dx, dy) => { c.x += dx; c.by = clamp(c.by + dy, 6, s.h - 6); };   // keep the bar inside the field
const looks = [

{id: 'slide', name: 'Old: Slide', ticket: '271', w: 64, h: 12,
 about: "271's Slide: the old bar on a rail along the loss line, a row up and down from its own (48 units each way, the rail drawn dim at its breech). It slides after the ball at up to 160 units/s, holding still for 0.15 s as it fires, so its shots leave from wherever it is and cut across the rows it can reach. Skids shed dim squares off its breech.",
 update(s, c, dt) {
   const m = c.my;
   if (c.state !== 'set') { m.oy = 0; return; }
   const since = s.clock - c.fireT;
   const want = s.ball ? clamp(s.ball.y - c.y, -48, 48) : c.fireT > 0 ? 0 : 20 * Math.sin(s.clock * 1.4);   // the close-up has no ball: it sweeps, the firing cell holds
   const v = since < .15 ? 0 : clamp((want - (m.oy || 0)) * 8, -160, 160);
   m.oy = (m.oy || 0) + v * dt;
   if (Math.abs(v) > 60 && s.rng() < dt * 30) s.exhaust(c.x - 34, c.by + m.oy, Math.PI + (v > 0 ? -1 : 1) * 1.2);
   shift(s, c, 0, m.oy);
 },
 muzzle: () => [32, 0],
 draw(s, c, p) {
   if (!p.falling) {
     const top = clamp(c.y - 48 - 6, 0, s.h) - c.by, bot = clamp(c.y + 48 + 6, 0, s.h) - c.by;
     s.rect(-39, top, 2, bot - top, s.C.skyDim, 1, false);
     s.rect(-40, -4, 6, 8, s.C.slate, 1, false);   // its shoe on the rail
   }
   bar(s, kickOf(p.since));
 }},

{id: 'bob', name: 'Old: Bob', ticket: '271', w: 64, h: 12,
 about: "271's Bob: the old bar afloat, bobbing up and down and rocking a little while it waits. It snaps level on its row as it fires and eases back into the swell over half a second. The swell sinks with its hits: 5 units at five hits, 2 at its last, so a tired cannon sits stiller.",
 update(s, c, dt) {
   const m = c.my;
   if (c.state !== 'set') { m.oy = 0; m.ang = 0; return; }
   const settle = 1 - Math.exp(-(s.clock - c.fireT) * 4), ph = (c.home ?? c.y) * .07, a = 2 + 3 * (c.hits - 1) / (s.HITS - 1);
   m.oy = a * settle * Math.sin(s.clock * 3.4 + ph);
   m.ang = .05 * settle * Math.cos(s.clock * 3.4 + ph);
   shift(s, c, 0, m.oy);
 },
 muzzle: c => [32 * Math.cos(c.my.ang || 0), 32 * Math.sin(c.my.ang || 0)],
 draw(s, c, p) { bar(s, kickOf(p.since), p.falling ? 0 : c.my.ang || 0); }},

{id: 'roll', name: 'Old: Roll', ticket: '271', w: 64, h: 12,
 about: "271's Roll: the old bar on two square wheels, a field gun. Each shot throws it back along its row, up to 24 units, the wheels turning as it goes; after 0.25 s it creeps forward to its spot again. Hits in quick succession push it back further, up to 40 units, over the loss line.",
 update(s, c, dt) {
   const m = c.my;
   if (c.state !== 'set') { m.ox = 0; m.v = 0; return; }
   if (m.shot !== c.fireT) {   // a shot (the close-up fires without calling fire())
     if (m.shot !== undefined) { m.v = (m.v || 0) - 210; for (let i = 0; i < 2; i++) s.exhaust(c.x - 20 + i * 34, c.by + 11, Math.PI * .8); }
     m.shot = c.fireT;
   }
   m.v = (m.v || 0) * Math.exp(-dt * 9);
   m.ox = clamp((m.ox || 0) + m.v * dt, -40, 0);
   if (s.clock - c.fireT > .25) m.ox += (0 - m.ox) * Math.min(1, dt * 2.5);
   m.roll = (m.roll || 0) + ((m.ox - (m.last ?? m.ox)) / 3);   // a 6-unit wheel turns a radian a 3 units
   m.last = m.ox;
   shift(s, c, m.ox, 0);
 },
 muzzle: () => [32, 0],
 draw(s, c, p) {
   if (!p.falling) for (const wx of [-20, 14]) s.turn(wx, 9, c.my.roll || 0, () => { s.rect(-3.5, -3.5, 7, 7, s.C.base, 1, false); s.rect(-3, -3, 6, 6, s.C.slate, 1, false); s.rect(-1, -3, 2, 2, s.C.slateHi, 1, false); });
   bar(s, kickOf(p.since));
 }},
];
(window.CANNON_LOOKS ??= []).push(...looks);
})();
