// "Firestorm": a fire driven by wind, in which the gusts lead. Every second or two a gust heaves the whole fire up
// (rumble, roar and hiss together, with the crackle in a flurry at the top) and lets it fall back to a low rumble and
// stray pops. The gusts come at irregular times and take nothing from the piece's beat; only the biggest cracks and
// the thuds know of it, and step aside from the drums (see aside()).
//   Fire front   from BLAZING: a fire front in wind.
//   Near blaze   from MELTDOWN: a second fire, nearer and bigger, whose gusts come in the first one's lulls, so that
//                no lull is left; on top of it whip-cracks and the thud of timber coming down.
// The pitched half (the two arps) is heats/kindling.js (E.kindling), unchanged.
Engine.register("heat", E => {
const { SR } = E, TAU = Math.PI * 2;
const SEED = 7;    // the fire's dice: another number gives another fire of the same kind
const RISE = 0.4;  // the share of a gust spent rising to its peak; the rest is the fall

// A layer's volume as straight lines through [combo, volume] points, flat before the first and after the last.
// Two points one count apart make a step, which is how a tier arrives.
const through = (...pts) => c => {
	if (c <= pts[0][0]) return pts[0][1];
	for (let i = 1; i < pts.length; i++) if (c <= pts[i][0]) { const [c0, g0] = pts[i - 1], [c1, g1] = pts[i]; return g0 + (g1 - g0) * (c - c0) / (c1 - c0); }
	return pts[pts.length - 1][1];
};

// A random curve from 0 to 1 (heats/bonfire.js's): about `rate` random values a second, spaced evenly round the loop
// and joined by smooth steps. It repeats exactly after `len` seconds. Used for the flutter of the flames.
const wander = (seed, rate, len) => {
	const r = E.rng(seed), K = Math.max(3, Math.round(rate * len)), v = Float32Array.from({ length: K }, () => r());
	return t => { const x = t / len * K, k = Math.floor(x), u = x - k, a = v[k % K], b = v[(k + 1) % K]; return a + (b - a) * u * u * (3 - 2 * u); };
};

// The wind: gusts one after another round the loop, each { t: its start, d: its length, top: its strength }, in
// seconds. A gust lasts 1 to 1.8 s and the lull before it 0.4 to 0.9 s, so from any moment the next gust starts
// within 2 s, and most often within one: a combo this high lasts only seconds, and whenever a layer comes in the
// fire is either up or about to heave. The times are then stretched by a hair so that the last gust ends exactly
// where the loop does.
function wind(seed, len) {
	const r = E.rng(seed), g = [];
	let t = 0;
	while (t < len - 1) { const lull = 0.4 + 0.5 * r(), d = 1 + 0.8 * r(); g.push({ t: t + lull, d, top: 0.85 + 0.15 * r() }); t += lull + d; }
	for (const x of g) { x.t *= len / t; x.d *= len / t; }
	return g;
}
// A second wind out of step with `g`: one gust for each of its lulls, peaking in the middle of the lull.
function lee(g, seed, len) {
	const r = E.rng(seed);
	return g.map((x, i) => { const end = x.t + x.d, lull = (g[(i + 1) % g.length].t - end + len) % len, d = 1.1 + 0.8 * r(); return { t: (end + lull / 2 - RISE * d + len) % len, d, top: 0.85 + 0.15 * r() }; });
}
// A wind as a curve with one value for every 32 samples (M of them): 0 in a lull, a gust's `top` at its peak. A gust
// comes on fast, rounds off into its peak and stays near it, then lets go faster and faster (1 - x * x both ways).
// One that runs past the end of the loop wraps to its start.
function heave(gusts, M) {
	const e = new Float32Array(M), cr = SR / 32;
	for (const g of gusts) for (let k = Math.ceil(g.t * cr), k1 = (g.t + g.d) * cr; k < k1; k++) {
		const u = (k / cr - g.t) / g.d, x = u < RISE ? 1 - u / RISE : (u - RISE) / (1 - RISE), v = g.top * (1 - x * x);
		if (v > e[k % M]) e[k % M] = v;
	}
	return e;
}

// One band of the fire's bed, added into `sum`: white noise between a highpass at `hp` Hz (12 dB an octave) and four
// lowpasses in a row at `lp` Hz (24 dB an octave; together they are 3 dB down at 0.43 of `lp` and 12 dB down at `lp`).
// The filters are fixed: nothing sweeps, so nothing sounds like a riser. The band is brought to an rms of 1 and then
// played at the level lvl[k] for the k-th block of 32 samples, sliding from one block's level to the next. The square
// of the level is added into `pow`, which is how the layer knows its own rms at every sample.
// The noise is a hash of the sample's number and not a running generator, so the filters can be run in over the last
// samples of the loop before sample 0 (PRE): the end of the loop then runs into its start exactly.
function band(sum, pow, seed, hp, lp, lvl) {
	const N = sum.length, M = lvl.length, PRE = 4096, a = Math.exp(-TAU * lp / SR), b = Math.exp(-TAU * hp / SR), stream = Math.imul(seed, 0x9e3779b1);
	// How much of white noise the six filters let through, added up over 2048 frequencies.
	let q = 0;
	for (let m = 0; m < 2048; m++) { const cs = 2 * Math.cos(Math.PI * (m + 0.5) / 2048), l = (1 - a) * (1 - a) / (1 - a * cs + a * a), h = b * b * (2 - cs) / (1 - b * cs + b * b); q += l * l * l * l * h * h; }
	const nrm = Math.sqrt(3 * 2048 / q);
	let g = 0, dg = 0, l1 = 0, l2 = 0, l3 = 0, l4 = 0, h1 = 0, h2 = 0;
	for (let j = -PRE; j < N; j++) {
		const i = j < 0 ? j + N : j;
		if ((j & 31) === 0) dg = (lvl[((i >> 5) + 1) % M] - g) / 32;
		let s = (i + stream) | 0;
		s = Math.imul(s ^ (s >>> 16), 0x85ebca6b); s = Math.imul(s ^ (s >>> 13), 0xc2b2ae35); s = (s ^ (s >>> 16)) / 2147483648; // white noise, -1 to 1
		l1 += (1 - a) * (s - l1); l2 += (1 - a) * (l1 - l2); l3 += (1 - a) * (l2 - l3); l4 += (1 - a) * (l3 - l4);
		s = l4; h1 += (1 - b) * (s - h1); s -= h1; h2 += (1 - b) * (s - h2); s -= h2;
		g += dg;
		if (j >= 0) { sum[i] += s * nrm * g; pow[i] += g * g; }
	}
}

// One burst of crackle at `t` seconds, added into `sum`: the engine's noise voice (e: dur, lp, lp1, hp), scaled so
// that its tallest sample is exactly `peak`. Whether a pop stands clear of the bed depends on its peak, and so does
// the headroom it takes, so the peak is set and not left to the noise. A burst that runs past the end of the loop
// wraps to its start.
function burst(sum, t, peak, e) {
	const N = sum.length, b = new Float32Array(Math.round(e.dur * SR) + 1);
	E.noise(b, { ...e, t: 0 });
	E.normalise([b], [1], peak);
	for (let i = 0, at = Math.round(t * SR) % N; i < b.length; i++) { sum[at] += b[i]; if (++at === N) at = 0; }
}
// The three sizes of crackle by `u`, 0 to 1: a tick (1 to 3 ms, bright), a snap (5 to 15 ms) and a pop with a body
// (20 to 40 ms, its lowpass closing to a "thock").
const tick = u => ({ dur: 0.001 + 0.002 * u, lp: 12000, hp: 3500 });
const snap = u => ({ dur: 0.005 + 0.01 * u, lp: 11000, lp1: 4500, hp: 1500 });
const thock = u => ({ dur: 0.02 + 0.02 * u, lp: 3200, lp1: 700, hp: 300 });

// A layer's ceiling: leaves a sample alone up to `knee` and rounds it off above, so that nothing passes `top`. The bed
// alone never reaches the knee. Only a big burst on a tall moment of the bed does.
const soft = (x, knee, top) => { const m = x < 0 ? -x : x; if (m <= knee) return x; const y = knee + (top - knee) * Math.tanh((m - knee) / (top - knee)); return x < 0 ? -y : y; };

// One fire layer, added into `out`.
//   o.wind       its wind as a curve: see heave()
//   o.bands      its bed: rumble, roar and hiss, each { seed, hp, lp, amp, floor, bend, flap, depth }. A band's rms is
//                about amp at the top of a full gust and amp * floor in a lull; `bend` over 1 keeps it low until the
//                gust is well up. On that sits the flutter of the flames: a random dip of up to `depth`, changing
//                about `flap` times a second, with a faster one (2.6 times as fast) over it.
//   o.pops       its crackle and thuds: bursts { t, peak, e } for burst() and notes for the engine's tone voice
//   o.knee, top  its ceiling: see soft()
// Noise has rare tall peaks and the mix has a limit, so the bed is rounded off with a tanh at 2.6 times its own rms
// of the moment, which is gentle. The crackle is added after that, so it is not squashed with the bed.
function fire(out, p, o) {
	const N = out.length, M = o.wind.length, sum = new Float32Array(N), pow = new Float32Array(N);
	for (const b of o.bands) {
		const slow = wander(b.seed + 1, b.flap, p.len), fast = wander(b.seed + 2, b.flap * 2.6, p.len), lvl = new Float32Array(M);
		for (let k = 0; k < M; k++) { const t = k * 32 / SR; lvl[k] = b.amp * (b.floor + (1 - b.floor) * Math.pow(o.wind[k], b.bend)) * (1 - b.depth * (0.6 * slow(t) + 0.4 * fast(t))); }
		band(sum, pow, b.seed, b.hp, b.lp, lvl);
	}
	for (let i = 0; i < N; i++) { const c = 2.6 * Math.sqrt(pow[i]); sum[i] = c * Math.tanh(sum[i] / c); }
	for (const x of o.pops) if (x.e) burst(sum, x.t, x.peak, x.e); else E.tone(sum, x);
	for (let i = 0; i < N; i++) out[i] += soft(sum[i], o.knee, o.top);
}

return { name: "Firestorm", say: "A fire driven by wind, off the beat: gusts heave it up and let it fall back. At BLAZING (60) a fire front gusts, crackling at each peak. At MELTDOWN (120) a nearer, bigger fire fills the lulls, with whip-cracks and falling timber.",
	// p is the piece playing under the heat. The fire takes its length, and the length of an eighth note for aside().
	// Both fires are planned here, together, so that each knows where the other's gusts and cracks are.
	layers(p) {
		const len = p.len, M = Math.ceil(Math.round(len * SR) / 32), far = wind(SEED, len), near = lee(far, SEED + 1, len);
		const wrap = t => ((t % len) + len) % len, taken = [];
		// The piece is at its loudest in the 80 ms after each eighth note, where its drums land. A big burst that falls
		// there, or has under `room` seconds left before the next one, is moved to a random moment in the rest of its
		// eighth: the mix keeps its headroom and the crack is not lost under a drum. That is all the fire knows of the
		// beat. Its gusts, its bed and its small crackle know nothing of it.
		const aside = (t, r, room) => { const ph = t % p.e8; return ph < 0.08 || ph > p.e8 - room ? t - ph + 0.08 + r() * (p.e8 - 0.08 - room) : t; };
		// One fire's wind as a curve and its crackle as a list, for fire().
		//   o.big, o.loud   a flurry at the top of every gust: `big` to `big` + 2 bursts with a peak of `loud` or a
		//                   little over. These are the ones that stand clear of the fire at its height.
		//   o.small         a sizzle round them: `small` or more ticks and snaps, most of them tiny
		//   o.stray, o.pop  stray pops in the lulls, about 3 * `stray` a second while the fire is down, with a peak of
		//                   `pop` or a little over: enough to stand clear of the low fire there
		//   o.more          (big, at, r, pops) adds what only this fire has, before the rest so that it gets its place;
		//                   at(t) is the fire's wind at t seconds, 0 to 1
		// big(t, peak, e, room) adds one big burst and returns the time it got: it is stepped aside from the drums, and
		// moved on a little while another big one of either fire is within 15 ms, so that each is heard alone and no two
		// stack. After three tries it is dropped (-1).
		// ponytail: each big burst is checked against every one before it, a few thousand in all. Sort them if a fire
		// ever has many more.
		const plan = (gusts, seed, o) => {
			const r = E.rng(seed), pops = [], curve = heave(gusts, M), at = t => curve[Math.floor(t * SR / 32) % M];
			const big = (t, peak, e, room = 0.012) => {
				for (let tries = 3; tries > 0; tries--) {
					t = aside(wrap(t), r, room);
					if (!taken.some(x => Math.abs(x - t) < 0.015)) { taken.push(t); pops.push({ t, peak, e }); return t; }
					t += 0.015 + 0.03 * r();
				}
				return -1;
			};
			if (o.more) o.more(big, at, r, pops);
			for (const g of gusts) {
				const peak = g.t + RISE * g.d, around = w => peak + (r() - 0.55) * w * g.d;
				for (let k = o.big + Math.floor(3 * r()); k > 0; k--) big(around(0.45), o.loud * (1 + 0.08 * r()), r() < 0.7 ? snap(r()) : thock(r()));
				for (let k = o.small + Math.floor(o.small * r()); k > 0; k--) { const u = r(), size = 0.015 + 0.1 * u * u, t = wrap(around(0.6)); pops.push({ t: size > 0.07 ? aside(t, r, 0.012) : t, peak: size, e: r() < 0.6 ? tick(r()) : snap(r()) }); }
			}
			for (let t = 0; t < len; t -= Math.log(1 - r()) / (3 * o.stray)) {
				const calm = 1 - at(t), size = o.pop * (1 + 0.4 * r()), thick = r() < 0.5;
				if (r() < calm * calm * calm) big(t, size, thick ? thock(r()) : snap(r()));
			}
			return { wind: curve, pops };
		};
		const front = plan(far, SEED + 2, { big: 6, loud: 0.335, small: 8, stray: 1, pop: 0.18 });
		const blaze = plan(near, SEED + 3, { big: 7, loud: 0.335, small: 10, stray: 1, pop: 0.18, more(big, at, r, pops) {
			// Timber coming down, every second or two: a dull knock, under it a body (a sine falling from about 95 Hz
			// to 44) and after it a few splinters. The knock goes in as a big burst, so it too keeps off the drums, and
			// nothing else big may land on the thud's first 65 ms.
			for (let t = 2 * r(); t < len; t += 0.8 - 0.8 * Math.log(1 - r())) {
				const t1 = big(t, 0.14, { dur: 0.07, lp: 900, lp1: 250, hp: 60 }, 0.07);
				if (t1 < 0) continue;
				taken.push(t1 + 0.025, t1 + 0.05);
				pops.push({ t: t1, dur: 0.28, f: 85 + 20 * r(), f1: 44, wave: "sin", g: 0.16, a: 0.004, k: 13 });
				for (let k = 2 + Math.floor(3 * r()); k > 0; k--) pops.push({ t: wrap(t1 + 0.06 + 0.3 * r()), peak: 0.03 + 0.03 * r(), e: tick(r()) });
			}
			// Whip-cracks, about one a second and mostly while this fire is up: a loud, very sharp snap, its slap a
			// moment later and a short tail.
			for (let t = r(); t < len; t += 0.2 - 0.25 * Math.log(1 - r())) {
				const w = 0.35 * (1 + 0.05 * r()), t1 = r() < 0.25 + 0.75 * at(t) ? big(t, w, { dur: 0.006, lp: 12000, hp: 2500 }, 0.04) : -1;
				if (t1 < 0) continue;
				pops.push({ t: wrap(t1 + 0.014 + 0.008 * r()), peak: 0.45 * w, e: { dur: 0.012, lp: 9000, lp1: 3000, hp: 1200 } });
				pops.push({ t: wrap(t1 + 0.004), peak: 0.06, e: { dur: 0.09, lp: 5000, lp1: 1000, hp: 500 } });
			}
		} });
		return [
			...E.kindling(p),
			{ name: "Fire front", on: "BLAZING · 60", what: "Rumble, roar and hiss heaving in gusts; crackle bursts on each peak", fire: true,
				gain: through([59, 0], [60, 0.65], [160, 1]), rise: 0.12, fall: 0.6,
				render(out) {
					fire(out, p, { ...front, knee: 0.32, top: 0.39, bands: [
						{ seed: 11, hp: 45, lp: 200, amp: 0.13, floor: 0.5, bend: 1, flap: 11, depth: 0.5 },         // rumble: most of it from 50 to 170 Hz
						{ seed: 21, hp: 300, lp: 1400, amp: 0.036, floor: 0.4, bend: 1, flap: 15, depth: 0.35 },    // roar
						{ seed: 31, hp: 3000, lp: 10000, amp: 0.019, floor: 0.3, bend: 1.5, flap: 21, depth: 0.3 }, // hiss
					] });
				} },
			{ name: "Near blaze", on: "MELTDOWN · 120", what: "A nearer, bigger fire gusting in the lulls; whip-cracks and thuds", fire: true,
				gain: through([119, 0], [120, 0.8], [160, 1]), rise: 0.12, fall: 0.6,
				render(out) {
					fire(out, p, { ...blaze, knee: 0.32, top: 0.4, bands: [
						{ seed: 41, hp: 45, lp: 160, amp: 0.125, floor: 0.5, bend: 1, flap: 9, depth: 0.5 },        // rumble, lower: a bigger fire
						{ seed: 51, hp: 250, lp: 1800, amp: 0.04, floor: 0.4, bend: 1, flap: 14, depth: 0.35 },     // roar, wider and fuller
						{ seed: 61, hp: 3500, lp: 12000, amp: 0.019, floor: 0.3, bend: 1.5, flap: 23, depth: 0.3 }, // hiss, brighter: nearer
					] });
				} },
		];
	} };
});
