// "Kindling": the pitched half of the heat, an arp from the bar's chord that swells from WARM (5), and its bright
// fast copy an octave up from HOT (25). Firestorm takes its two layers as they are (E.kindling). They were the first
// two layers of the unpicked Wildfire heat (its Smoulder and Flame), moved here unchanged when the rest of it was left out.
// Load it before heats/firestorm.js.
(() => {
const E = Engine, { hz } = E;
// The line, as steps on the bar's chord ladder (its tones from low to high, then the same again an octave up), one
// for each sixteenth. Even bars play the first row and odd bars the second. The high arp plays every step and the low
// one every second step (so it is the same line at half speed, an octave down).
const LINE = [
	[0, 2, 1, 3, 2, 3, 1, 2, 0, 2, 1, 3, 2, 3, 1, 2],
	[0, 1, 2, 3, 1, 2, 3, 2, 0, 1, 2, 3, 1, 2, 3, 1],
];
// A layer's volume by combo count: straight lines between [combo, gain] points, silent below the first point and
// holding after the last. Each layer's first point is its tier word.
const curve = (...pts) => c => {
	if (c < pts[0][0]) return 0;
	for (let i = 1; i < pts.length; i++) if (c < pts[i][0]) { const [c0, g0] = pts[i - 1], [c1, g1] = pts[i]; return g0 + (g1 - g0) * (c - c0) / (c1 - c0); }
	return pts[pts.length - 1][1];
};

// p is the piece playing under the heat: its tempo and its chord for every bar. Returns the two layers.
E.kindling = p => {
	const low = [], high = [], dS = p.e8 * 1.8, dF = p.s16 * 0.9;
	p.chart.forEach((ch, b) => {
		const t0 = b * p.bar, tones = [...ch.tones].sort((x, y) => x - y), line = LINE[b % 2];
		const rung = i => tones[i % tones.length] + 12 * Math.floor(i / tones.length);
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * p.s16, x = rung(line[s]);
			// Arp: soft triangle eighths around A4, lowpassed hard, each ringing into the next. The slow attack keeps it
			// soft, and keeps its loudest moment off the beat's own.
			if (s % 2 === 0) low.push({ t, dur: dS, f: hz(x + 12), n: x + 12, wave: "tri", a: 0.045, k: 2 / dS, lp: 900, g: 0.15 });
			// Arp high: pulse sixteenths an octave above. The beat is a little louder than the steps between. A duty of
			// 0.75 sounds the same as 0.25 but its narrow part points down, so it does not stack on a lead's, which points
			// up. Under it a triangle a little flat drifts into step with the pulse, so each note starts thin and fills
			// out: the flicker. A triangle, because it peaks where the pulse does not.
			const acc = [1, 0.7, 0.85, 0.7][s % 4];
			high.push({ t, dur: dF, f: hz(x + 24), n: x + 24, duty: 0.75, dc: true, k: 1.1 / dF, lp: 7000, g: 0.095 * acc });
			high.push({ t, dur: dF, f: hz(x + 24) * 0.994, wave: "tri", k: 1.1 / dF, g: 0.065 * acc, hide: true });
		}
	});
	return [
		{ name: "Arp", on: "WARM · 5", what: "A dark, soft triangle arp in eighths, low", gain: curve([5, 0.18], [25, 0.85], [60, 1]), events: low, fall: 0.4 },
		{ name: "Arp high", on: "HOT · 25", what: "The same arp in pulse sixteenths, an octave up, two voices, echo", gain: curve([25, 0.16], [60, 0.7], [120, 0.9], [160, 1]), events: high, echo: true },
	];
};
})();
