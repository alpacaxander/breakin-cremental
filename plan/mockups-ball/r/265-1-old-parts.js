// 270 Old parts: three variations of the old Cannon (art.md at ec2db74: a 64 x 12 lit bar, a 4-unit bore down the
// 24 units at its firing end) for 265's look switch, each with a moving part or two that works as it fires.
(() => {
const ease = u => 1 - (1 - u) ** 3, clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const kick = p => p.since < .12 ? 3 * (1 - ease(p.since / .12)) : 0;   // the old 3-unit kick, easing home over 0.12 s
const out = (u, t0, t1, d) => u < t0 ? d * ease(u / t0) : u < t1 ? d * (1 - ease((u - t0) / (t1 - t0))) : 0;   // out in t0, home by t1
const L = window.CANNON_LOOKS ??= [];

L.push({id: 'breech', name: 'Breech', ticket: '270', w: 64, h: 12,
 about: "270's Breech: the old bar cut in two at a 1-unit seam, an 18-unit breech block behind a 44-unit barrel with the old bore. As it fires the block slams 8 units back along a slate rod, the next round, a sky square, drops into the open chamber, and the block runs home over 0.2 s, closing on it. The whole bar kicks 3 units as the old one did.",
 draw(s, c, p) {
   const C = s.C, k = kick(p), b = out(p.since, .05, .25, 8), x0 = -13 - k;   // x0: the barrel's back end
   s.rect(x0, -6, 45, 12, C.sky);                     // the barrel
   s.rect(8 - k, -2, 24, 4, C.base, 1, false);        // its bore, open at the muzzle
   if (b > .5) s.rect(x0 - b - 1, -1, b + 1, 2, C.slate, 1, false);   // the rod the block rides
   if (b > 4) {                                       // the next round, dropping into the open chamber
     const r = clamp((p.since - .02) / .06, 0, 1);
     s.rect(x0 - 1 - b / 2 - 2, -2 - 8 * (1 - ease(r)), 4, 4, C.sky);
   }
   s.rect(x0 - 1 - b - 18, -6, 18, 12, C.sky);        // the block
   s.rect(x0 - 1 - b - 14, -2, 2, 4, C.base, 1, false);   // its grip, so it reads as a part of its own
 }});

L.push({id: 'rails', name: 'Rails', ticket: '270', w: 64, h: 12,
 about: "270's Rails: the two lit rails either side of the old bore are parts of their own, a 1-unit seam from the body. As it fires they spread 3 units apart in 0.04 s and close over 0.16 s, the bore lit pale between them and that light running out of the muzzle as they close. The bar kicks 3 units as the old one did.",
 draw(s, c, p) {
   const C = s.C, k = kick(p), o = out(p.since, .04, .2, 3), u = clamp(p.since / .2, 0, 1);
   s.rect(-32 - k, -6, 40, 12, C.sky);                // the body, the old bar's solid 40 units
   s.rect(8 - k, -2, 24, 4, C.base, 1, false);        // the bore
   if (u < 1) { const f = 8 + 24 * ease(u); s.rect(f - k, -2 - o, 32 - f, 4 + 2 * o, C.hot, 1 - u * .5); }   // the charge, running out
   for (const y of [-6 - o, 2 + o]) { s.rect(8 - k, y, 1, 4, C.base, 1, false); s.rect(9 - k, y, 23, 4, C.sky); }   // the rails
 }});

L.push({id: 'magazine', name: 'Magazine', ticket: '270', w: 64, h: 12,
 about: "270's Magazine: the old bar with a dark track down its solid end holding up to five rounds, sky squares, one for each hit left. As it fires the front round slides into the bore and out as the shot, and the rest step one place forward over 0.12 s, so the track empties from the back. The bar kicks 3 units as the old one did.",
 draw(s, c, p) {
   const C = s.C, k = kick(p), n = Math.min(c.hits, s.HITS), slot = i => -29 + i * 7 - k;   // slot 4 is the front, next to the bore
   s.rect(-32 - k, -6, 64, 12, C.sky);
   s.rect(8 - k, -2, 24, 4, C.base, 1, false);
   s.rect(slot(0) - 1, -3, 35, 6, C.base, 1, false);   // the magazine track
   const step = p.falling ? 1 : ease(clamp(p.since / .12, 0, 1));
   for (let j = 0; j < n; j++) { const i = s.HITS - 1 - j; s.rect(slot(i) + 1 - 7 * (1 - step), -2, 4, 4, C.sky); }   // each from the window behind
   if (!p.falling && p.since < .06) s.rect(slot(4) + 1 + (27 - slot(4)) * (p.since / .06), -2, 4, 4, C.hot);   // the front round, out as the shot
 }});
})();
