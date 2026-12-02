// "Jackpot": the payout as an arcade machine paying out in coins. A ratchet winds up while the numbers grow and rush,
// a heavy clunk strikes a bell on the smash, the bell rings while the number stands (hammered like an alarm at the top
// tiers), coin chimes climb as the number flies, and coins pour into the tray when it lands. It is all events for the
// engine's two voices (sines for the metal and the thumps, pulse for the ticks, short noise for the clunk), and then
// one soft clip over the whole shot.
// Its timing is the cash-out's (src/level/hud.gd's CASH_NUMBER and CASH_LAND): change SMASH, FLY and LAND with them.
Engine.register("payoff", E => {
	const SMASH = 0.45, FLY = 0.85, LAND = 1.45; // seconds from the combo's end: hud.gd's CASH_NUMBER, CASH_FLY, CASH_LAND
	const C6 = E.hz(E.n("C6")); // the bell's note, the same at every tier so that the player learns it
	// The brick break's own scale (C, D, E, G, A) by step, step 0 being C5. Every pitched thing here is on it, so it
	// fits whichever level's music is playing, and a run up it is a ladder and not a tune.
	const pent = k => E.hz(3 + E.CLIMB[((k % 5) + 5) % 5] + 12 * Math.floor(k / 5));

	// A struck piece of metal: one sine for each part, [ratio to the note, loudness, share of the ring], so that each
	// partial dies at its own rate and the high ones go first. `perc` tells the checker that a partial is the metal's
	// own and sits on no key. A partial over 9 kHz, the checker's ceiling, is left out.
	const metal = (t, f, g, ring, parts) => parts.filter(([r]) => f * r <= 9000).map(([r, pg, pr]) => ({ t, f: f * r, dur: ring * pr, wave: "sin", a: 0.001, g: g * pg, perc: r % 0.25 > 0 }));
	// A bell: the note, its octave and the out-of-tune partial of a struck bar. A bigger bell adds one part a tier:
	// the hum an octave under the note, the bar's next partial far above it, the hum two octaves under.
	const BELL = [[1, 1, 1], [2, 0.5, 0.7], [2.76, 0.4, 0.5], [0.5, 0.5, 1.4], [5.4, 0.2, 0.3], [0.25, 0.4, 1.8]];
	// A coin: a short ping of metal on step k, with a pulse tick on its front for the machine's own edge.
	const COIN = [[1, 1, 1], [2.76, 0.4, 0.5]];
	const coin = (t, k, g, ring = 0.1) => [...metal(t, pent(k), g, ring, COIN), { t, f: pent(k), dur: 0.015, duty: 0.25, a: 0, g: 0.3 * g }];

	// i: 0 WARM, 1 HOT, 2 BLAZING, 3 MELTDOWN. Every gain is against the smash's thump at 1, before the shot is scaled.

	// Grow and rush: a ratchet. Each tick is a pulse click that falls a little, with a grain of noise on it. The ticks
	// get closer, higher and louder up to the smash; a higher tier has more of them, over a wider climb. From BLAZING a
	// low pulse swells and rises under them, the reel spinning up.
	const ratchet = i => {
		const n = [5, 8, 12, 18][i], ev = i > 1 ? [{ t: 0, f: 98, f1: 392, dur: SMASH, duty: 0.25, a: 0.4, k: 0, lp: 1500, g: [0.12, 0.2][i - 2] }] : [];
		for (let k = 0; k < n; k++) {
			const x = k / n, t = SMASH * Math.pow(x, 0.6), f = [1400, 1100, 900, 700][i] * Math.pow([1.5, 2.4, 3.5, 5][i], x), g = [0.1, 0.16, 0.18, 0.22][i] * (0.4 + 0.6 * x);
			ev.push({ t, f, f1: 0.7 * f, dur: 0.012, duty: 0.25, a: 0, g }, { v: "noise", t, dur: 0.008, hp: 3000, g: 0.6 * g });
		}
		return ev;
	};

	// The smash: a clunk with the bell struck on top of it. The clunk is a sine thump falling from 150 Hz, longer and
	// deeper each tier, under a short burst of noise that closes as it dies, and from BLAZING a falling pulse, the
	// machine's arm coming down. The bell is bigger and rings longer each tier.
	const smash = i => [
		{ t: SMASH, f: 150, f1: [70, 50, 40, 40][i], dur: [0.08, 0.2, 0.36, 0.62][i], wave: "sin", a: 0.001, k: 4 / [0.08, 0.2, 0.36, 0.62][i], g: [0.55, 0.85, 1, 1][i] },
		{ v: "noise", t: SMASH, dur: [0.03, 0.07, 0.12, 0.2][i], lp: 7000, lp1: 300, g: [0.15, 0.3, 0.45, 0.6][i] },
		...(i > 1 ? [{ t: SMASH, f: 220, f1: 82, dur: 0.04 * i, lp: 2500, g: 0.3 }] : []),
		...metal(SMASH, C6, [0.5, 0.55, 0.6, 0.6][i], [0.5, 0.7, 0.9, 1.3][i], BELL.slice(0, 3 + i)),
	];

	// The number: the struck bell rings on by itself, and from BLAZING a hammer keeps at it like an alarm bell, 14
	// strikes a second and 20 at MELTDOWN, each with the clack of the hammer. The hammering eases as the number
	// settles and stops when it flies, except at MELTDOWN, where it rings on under the flight and through the first
	// of the coins: the jackpot alarm. The gap is a whole number of the note's cycles, so that every strike adds to
	// the ring and none cancels it.
	const alarm = i => {
		const gap = [0, 0, 0.07, 0.05][i], end = [0, 0, FLY, LAND + 0.6][i], T = Math.round(gap * C6) / C6, ev = [];
		for (let t = SMASH + T; gap && t < end; t += T) {
			const g = 0.22 * (t < FLY ? 1 - 0.4 * (t - SMASH) / (FLY - SMASH) : t < LAND ? 0.45 : 0.5 * (1 - (t - LAND) / 0.6));
			ev.push(...metal(t, C6, g, 0.2, BELL.slice(0, 3)), { v: "noise", t, dur: 0.01, hp: 2500, g: 0.4 * g });
		}
		return ev;
	};

	// The flight: coin chimes climbing the scale, one step each, a little closer and louder as they go, so that the
	// step after the last one is the landing's C7. A higher tier starts lower and has more of them, and from BLAZING
	// each has a quieter copy an octave up.
	const run = i => {
		const n = [3, 5, 8, 12][i], ev = [];
		for (let j = 0; j < n; j++) {
			const x = j / n, t = FLY + (LAND - FLY) * Math.pow(x, 0.85), g = [0.16, 0.2, 0.24, 0.28][i] * (0.5 + 0.5 * x);
			ev.push(...coin(t, 10 - n + j, g), ...(i > 1 ? coin(t, 15 - n + j, 0.5 * g) : []));
		}
		return ev;
	};

	// The landing and the tail: the coins pour out. The first lands on the beat, on C7, with a G and then a C stacked
	// over it and the thud of the tray under it as the tiers go up. The rest fall at times drawn from a seeded source,
	// thickest at the landing and thinning evenly to none at the end of the span, each quieter the later it falls,
	// over a wider stretch of the scale each tier. From HOT some bounce: a second, quieter ping a moment later.
	const pour = i => {
		const r = E.rng(40 + i), n = [3, 7, 18, 44][i], span = [0.16, 0.45, 1, 1.9][i], lo = 10 - i, hi = 12 + i;
		const ev = [...coin(LAND, 10, 0.42, 0.14), ...(i ? coin(LAND, 13, 0.25, 0.14) : []), ...(i > 1 ? coin(LAND, 15, 0.2, 0.14) : [])];
		if (i) ev.push({ t: LAND, f: 120, f1: 55, dur: 0.05 + 0.04 * i, wave: "sin", a: 0.001, g: 0.15 + 0.07 * i });
		for (let j = 1; j < n; j++) {
			const x = 1 - Math.sqrt(1 - r()), t = LAND + 0.03 + span * x, g = (0.42 - 0.34 * x) * (0.6 + 0.4 * r()), k = lo + Math.floor(r() * (hi - lo + 1));
			ev.push(...coin(t, k, g));
			if (r() < 0.12 * i) ev.push(...coin(t + 0.035 + 0.04 * r(), k, 0.5 * g, 0.07));
		}
		return ev;
	};

	// The end of a big shower: a chord of sine pairs a hair apart, so that each note beats at its own rate and the
	// chord shimmers as it dies. It is quiet and sits at C7 and over, above most of the next combo's brick breaks.
	const shimmer = (t, dur, ks, g) => ks.flatMap(k => [1, 1.003].map(d => ({ t, f: pent(k) * d, dur, wave: "sin", a: 0.05, k: 3 / dur, g })));

	// The whole shot then goes through a soft clip, driven harder each tier, as the machine's small speaker would
	// take it. The smash is a stack of layers that would otherwise set the peak alone and leave the bell and the
	// coins small beside it; pressed, the stack flattens into one heavy hit and the rest comes up. Quiet parts pass
	// almost unchanged.
	const press = d => out => { for (let j = 0; j < out.length; j++) out[j] = Math.tanh(d * out[j]); };

	const make = i => [...ratchet(i), ...smash(i), ...alarm(i), ...run(i), ...pour(i),
		...(i === 2 ? shimmer(2.25, 0.5, [10, 13], 0.07) : i === 3 ? shimmer(3.05, 0.9, [10, 12, 13, 15], 0.06) : [])];
	return { name: "Jackpot", say: "An arcade machine paying out: a ratchet winds up, a clunk strikes a bell, coin chimes climb and coins pour into the tray. WARM is a ding and three coins; MELTDOWN hammers an alarm bell over a two-second shower of coins.",
		shots: [
			{ what: "Five ticks, a small clunk and a bell, three chimes, three coins", len: 1.8, peak: 0.5, events: make(0), render: press(1) },
			{ what: "A faster ratchet, a real thump under a bigger bell, five chimes, a handful of coins", len: 2.2, peak: 0.65, events: make(1), render: press(1.25) },
			{ what: "A reel spinning up, a heavy clunk, the bell hammered, eight chimes, a second of coins", len: 2.8, peak: 0.8, events: make(2), render: press(1.5) },
			{ what: "The jackpot: the alarm bell rings on over a two-second shower and a shimmering chord", len: 4, peak: 0.8, events: make(3), render: press(1.8) },
		] };
});
