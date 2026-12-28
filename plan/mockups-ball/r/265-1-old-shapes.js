// 269 Old shapes: sizes and silhouettes of the old Cannon (art.md at ec2db74) for 265's look switch. Each keeps the lit
// sky bar, the base-colour bore open at the firing end and the old shots; only the bar's size and outline change.
(() => {
const ease = u => 1 - (1 - u) ** 3;
const kick = (p, k, t = .12) => p.since < t ? k * (1 - ease(p.since / t)) : 0;   // the old kick: back k units, easing home over t
const L = window.CANNON_LOOKS ??= [];

L.push({id: 'long', name: 'Old: Long', ticket: '269', w: 76, h: 8,
 about: "269's Long: the old bar stretched long and thin, 76 × 8, with a 2-unit bore down its last 40. It reads as a sniper's barrel: a narrow line along the row. Kicks 4 units back over 0.12 s.",
 draw(s, c, p) {
   const k = kick(p, 4);
   s.rect(-38 - k, -4, 76, 8, s.C.sky);
   s.rect(-2 - k, -1, 40, 2, s.C.base, 1, false);
 }});

L.push({id: 'mortar', name: 'Old: Mortar', ticket: '269', w: 32, h: 20,
 about: "269's Mortar: the old bar cut short and fat, 32 × 20, with a wide 8-unit bore down its last 14, wider than the shot it lets out. Half the old length, so it sits closer to the loss line and leaves more room in front. Kicks 3 units back.",
 draw(s, c, p) {
   const k = kick(p, 3);
   s.rect(-16 - k, -10, 32, 20, s.C.sky);
   s.rect(2 - k, -4, 14, 8, s.C.base, 1, false);
 }});

// the bore that fires at h hits left: the top one on odd h, the bottom on even, so they take turns
const twinY = h => h % 2 ? -6 : 6;
L.push({id: 'twin', name: 'Old: Twin', ticket: '269', w: 64, h: 20,
 about: "269's Twin: two old barrels side by side on one 24-unit breech, 64 × 20 in all, each barrel 8 tall with its own 4-unit bore down the last 24 and a 4-unit gap between them. They take turns: each shot leaves from one bore, 6 units off the row's centre, and only that barrel kicks 3 units back while the other holds.",
 muzzle: c => [32, (c.y - c.by) + twinY(c.hits)],
 draw(s, c, p) {
   const fired = twinY(c.hits + 1), k = kick(p, 3);
   s.rect(-32, -10, 24, 20, s.C.sky);   // the breech
   for (const y of [-6, 6]) {
     const kk = y === fired ? k : 0;
     s.rect(-8 - kk, y - 4, 40, 8, s.C.sky);
     s.rect(8 - kk, y - 2, 24, 4, s.C.base, 1, false);
   }
 }});

// a wedge in 7 steps of 8 units, 6 tall at the breech to 18 at the muzzle; the bore flares 4, 6, 8 down the last three
const WEDGE = [6, 8, 10, 12, 14, 16, 18], FLARE = [4, 6, 8];
L.push({id: 'wedge', name: 'Old: Wedge', ticket: '269', w: 56, h: 18,
 about: "269's Wedge: the old bar widening from 6 units at the breech to 18 at the muzzle in seven 8-unit steps, 56 long. Its bore flares too, 4, 6 and 8 units down the last 24, like a blunderbuss, so the open end is the biggest thing on it. Kicks 3 units back.",
 draw(s, c, p) {
   const k = kick(p, 3);
   WEDGE.forEach((h, i) => s.rect(-28 + 8 * i - k, -h / 2, 8, h, s.C.sky));
   FLARE.forEach((h, i) => s.rect(4 + 8 * i - k, -h / 2, 8, h, s.C.base, 1, false));
 }});

L.push({id: 'step', name: 'Old: Step', ticket: '269', w: 60, h: 16,
 about: "269's Step: the old bar in three 20-unit sections stepping down, 16, 12 and 8 tall, like a telescope, 60 long, with the old 4-unit bore down the last 24. As it fires the sections slide into each other, the tip 5 units, the middle 2, and draw back out over 0.15 s.",
 draw(s, c, p) {
   const t = kick(p, 5, .15), m = kick(p, 2, .15);
   s.rect(-30, -8, 20, 16, s.C.sky);
   s.rect(-10 - m, -6, 20, 12, s.C.sky);
   s.rect(10 - t, -4, 20, 8, s.C.sky);
   s.rect(6 - t, -2, 24, 4, s.C.base, 1, false);
 }});
})();
