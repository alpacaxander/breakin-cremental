// Level 4, "Scatter", version 2 (321): Halftone. 56 bars at 136 bpm in G mixolydian (white keys, home on G, with
// F major a whole step below as its colour), seven sections of eight bars.
// Scatter's clouds are smooth noise laid down by a halftone dither, so the music is dithered: each part has an image (a
// tune, a bass line, the chord) on a sixteenth grid and sounds only the steps whose 8 x 8 Bayer threshold its density
// beats. Four bars are one tile of the matrix, so at density d a part sounds d of those 64 steps. As the density
// rises, neighbouring dots of one note join into a line, as halftone dots join into solid tone. A soft four on the
// floor never stops under it: the creep.
Engine.register("piece", E => {
const { hz, n } = E, P = E.time(136, 56), { s16: S16, bar: BAR } = P;
const CH = { // the bass root and the chord's tones around middle C, in semitones from A4
	G: { root: -26, tones: [-14, -10, -7] }, // G2; G3 B3 D4
	F: { root: -28, tones: [-16, -12, -9] }, // F2; F3 A3 C4: the mixolydian bVII
	C: { root: -21, tones: [-14, -9, -5] }, // C3; G3 C4 E4
	Am: { root: -24, tones: [-12, -9, -5] }, // A2; A3 C4 E4
};
const BAYER = [
	[0, 32, 8, 40, 2, 34, 10, 42], [48, 16, 56, 24, 50, 18, 58, 26],
	[12, 44, 4, 36, 14, 46, 6, 38], [60, 28, 52, 20, 62, 30, 54, 22],
	[3, 35, 11, 43, 1, 33, 9, 41], [51, 19, 59, 27, 49, 17, 57, 25],
	[15, 47, 7, 39, 13, 45, 5, 37], [63, 31, 55, 23, 61, 29, 53, 21],
];
// The threshold of sixteenth s in bar b for a part whose tile is shifted by ro rows and co columns. A bar is two rows
// (its halves), so four bars cover the tile once. The shifts keep the parts' dots from landing together.
const thr = (b, s, ro, co) => BAYER[(2 * b + (s >> 3) + ro) & 7][(s + co) & 7];
const T = s => s.trim().split(/\s+/);
// The images, one token an eighth: a note, "-" holds it, "." rests. Eight bars of eight. At full density they would
// play as written; the dither shows only some of their sixteenths.
// A: up the G chord and back, then up the F chord; again, reaching up the C chord to its top E and down the F.
const TUNE_A = T(`D5 - G5 - B5 - - -  A5 G5 - - D5 - - -  C6 - A5 - F5 - - -  G5 - - - . . . .
                  D5 - G5 - B5 - D6 -  C6 B5 A5 - G5 - - -  E5 - G5 - C6 - E6 -  D6 C6 A5 - F5 - - .`);
// B: over C, G, A minor and F, a phrase a pair of bars, climbing at the end back toward the top.
const TUNE_B = T(`E5 - G5 - - - C6 -  B5 - G5 - E5 - - -  D5 - G5 - - - B5 -  A5 - G5 - D5 - - -
                  C6 - - - E5 - A5 -  B5 - A5 - E5 - G5 -  A5 - - - C6 - F5 -  G5 - A5 - C6 - D6 -`);
// The thin section: four long notes, a bar each with a bar of rest after, so the dots are all of one pitch.
const TUNE_H = T(`B5 - - - - - - -  . . . . . . . .  A5 - - - - - - -  . . . . . . . .
                  D6 - - - - - - -  . . . . . . . .  C6 - - - - - - -  . . . . . . . .`);
const A_CH = "G G F G G G C F", B_CH = "C C G G Am Am F F";
// Each part's density at a section's first and last bar, in steps of the 64 a tile holds; it moves a step at a time
// between them. snare: the backbeat's gain.
const SECTIONS = [
	{ name: "Screen", chords: A_CH, tune: TUNE_A, lead: [4, 14], bass: [20, 28], pad: [8, 16], hat: [6, 16], snare: 0 },
	{ name: "Dither", chords: A_CH, tune: TUNE_A, lead: [16, 30], bass: [28, 36], pad: [16, 24], hat: [16, 32], snare: 0.6 },
	{ name: "Tone", chords: B_CH, tune: TUNE_B, lead: [30, 42], bass: [36, 44], pad: [24, 32], hat: [32, 40], snare: 1, crash: true },
	{ name: "Solid", chords: B_CH, tune: TUNE_B, lead: [44, 56], bass: [44, 52], pad: [32, 40], hat: [40, 48], snare: 1, crash: true, thick: true },
	{ name: "Hole", chords: "G G F F G G F F", tune: TUNE_H, lead: [12, 12], bass: [16, 12], pad: [8, 8], hat: [4, 4], snare: 0, wash: true },
	// The grain shifts: the lead's tile moves half a beat, so the same tune comes back as other dots.
	{ name: "Grain", chords: A_CH, tune: TUNE_A, lead: [20, 44], bass: [24, 48], pad: [16, 36], hat: [16, 48], snare: 1, crash: true, shift: 2 },
	{ name: "Fade", chords: B_CH, tune: TUNE_B, lead: [40, 6], bass: [44, 20], pad: [36, 8], hat: [40, 6], snare: 0.6 },
];
// The bass's image, in semitones above the root for each eighth, by the bar's place in its pair. Its downbeat always
// sounds, so every bar's root is there however thin the dither.
const BASS = [T("0 7 12 7 0 7 12 7"), T("0 12 7 12 0 7 12 7")];
const ACC = [1, 0.55, 0.75, 0.55]; // a sixteenth's weight by its place in the beat
// The dither fill on a section's last bar: sixteenth 8 + j sounds once the eight-step Bayer order passes j, so the
// snare fills in as it goes (8, 10, 12, 13, 14, 15).
const ORDER8 = [0, 4, 2, 6, 1, 5, 3, 7];

// Plays an image through the dither: `pitch(s)` is the image's pitch on sixteenth s of the bar (null for a rest) and
// `onset(s)` whether a new note starts there. A revealed sixteenth that follows a revealed one of the same note joins
// it, so the dots grow into lines as the density rises. Returns [start, length in sixteenths, pitch] runs.
const dither = (b, d, ro, co, pitch, onset, force) => {
	const runs = [];
	let last = null;
	for (let s = 0; s < 16; s++) {
		const p = pitch(s), on = p !== null && (thr(b, s, ro, co) < d || (force && s === 0));
		if (!on) { last = null; continue; }
		if (last && last[2] === p && !onset(s)) last[1]++;
		else runs.push(last = [s, 1, p]);
	}
	return runs;
};

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, tok = sec.tune;
	if (tok.length !== 64 || chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	const at = (k, b) => Math.round(sec[k][0] + (sec[k][1] - sec[k][0]) * b / 7); // a part's density on bar b
	// The tune's pitch at each sixteenth of the section, and where its notes start.
	const tp = [], ts = [];
	let held = null;
	for (let i = 0; i < 64; i++) {
		const x = tok[i];
		if (x === ".") held = null;
		else if (x !== "-") { held = n(x); if (Number.isNaN(held)) throw new Error("bad note " + x); }
		for (const h of [0, 1]) { tp.push(held); ts.push(x !== "-" && x !== "." && h === 0); }
	}
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, last = b === 7;
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones });
		// Lead: short pulse dots, longer as they join. The thick section doubles it an octave down, softly.
		for (const [s, len, p] of dither(b, at("lead", b), 0, sec.shift || 0, s => tp[b * 16 + s], s => ts[b * 16 + s])) {
			const dur = (len - 0.35) * S16, t = t0 + s * S16, g = 0.27 * (len > 1 ? 1 : ACC[s % 4]);
			lead.push({ t, dur, f: hz(p), n: p, duty: 0.25, dc: true, k: 1.4 / Math.max(dur, 2 * S16), vib: len >= 6 ? 0.004 : 0, lp: 6000, g });
			if (sec.thick) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, k: 1.4 / Math.max(dur, 2 * S16), lp: 5000, g: 0.1, wt: 0.5, ghost: true });
		}
		// Bed: the bass line dithered on its own rows, the downbeat always there.
		const bl = BASS[b % 2];
		for (const [s, len, p] of dither(b, at("bass", b), 1, 0, s => ch.root + +bl[s >> 1], s => s % 2 === 0, true)) {
			bed.push({ t: t0 + s * S16, dur: len * S16 * 0.92, f: hz(p), n: p, wave: "tri", k: len > 2 ? 2 : 4, g: s === 0 ? 0.5 : p === ch.root ? 0.42 : 0.34 });
		}
		// The pad: a quiet wash for the bar (swelling over it in the thin section), and over it the chord dithered, each
		// dot one of its tones, picked by the dot's threshold.
		for (const p of ch.tones) bed.push(sec.wash
			? { t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: BAR * 0.45, k: 0.8, lp: 1400, g: 0.11, thin: true, wt: 0.5 }
			: { t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.05, k: 0.5, lp: 1500, g: 0.07, thin: true, wt: 0.5 });
		for (let s = 0; s < 16; s++) {
			const th = thr(b, s, 2, 2);
			if (th >= at("pad", b)) continue;
			const p = ch.tones[th % ch.tones.length];
			bed.push({ t: t0 + s * S16, dur: S16 * 1.6, f: hz(p), n: p, wave: "tri", a: 0.006, k: 9, lp: 1800, g: 0.12 * ACC[s % 4], thin: true, wt: 0.8 });
		}
		// Hat: dithered sixteenths, their first dots on the offbeat eighths. An open hat closes the four bars when the grid
		// is full enough.
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * S16;
			if (s === 14 && b % 4 === 3 && at("hat", b) >= 32) hat.push({ v: "noise", t, dur: 0.18, k: 18, lp: 12000, hp: 5000, a: 0.001, g: 0.32, y: 0.5 });
			else if (thr(b, s, 3, 2) < at("hat", b)) hat.push({ v: "noise", t, dur: 0.035, lp: 12000, hp: 6500, a: 0.001, g: 0.5 * ACC[s % 4], y: 0.5, wt: ACC[s % 4] });
		}
		// Drums: the soft four on the floor every bar of the loop, a crash where a full section starts, the backbeat, and
		// the dither fill into the next section.
		if (b === 0 && sec.crash) drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.12, y: 0.85, wt: 0.5 });
		for (let k = 0; k < 4; k++) drums.push({ t: t0 + k * 4 * S16, dur: 0.16, f: 120, f1: 45, wave: "sin", a: 0.002, k: 24, g: 0.38, y: 0.15 });
		const hits = [];
		if (sec.snare) for (const s of [4, 12]) if (!(last && s >= 8)) hits.push([s, sec.snare]);
		if (last) ORDER8.forEach((o, j) => { if (o <= j) hits.push([8 + j, 0.45 + j * 0.06]); });
		for (const [s, g] of hits) {
			const t = t0 + s * S16;
			drums.push({ v: "noise", t, dur: 0.12, k: 32, lp: 7000, hp: 1400, a: 0.001, g: 0.3 * g, y: 0.85 });
			drums.push({ t, dur: 0.07, f: 220, f1: 150, wave: "tri", k: 40, g: 0.24 * g, hide: true });
		}
	}
});

return { ...P, name: "Scatter", level: 4, key: "G mixolydian",
	say: "Halftone: G mixolydian at 136 bpm. Every part is dithered on a sixteenth grid through a Bayer matrix, its dots filling in section by section until they join into lines, then thinning out, over a soft four on the floor that never stops.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass and chord dots through the dither, over a soft wash", events: bed },
		{ name: "Hat", what: "Noise hi-hat sixteenths through the dither", events: hat },
		{ name: "Drums", what: "Soft four on the floor, backbeat, a dithered snare fill", events: drums },
		{ name: "Lead", what: "Pulse dots of a tune that join into lines as the grid fills, with an echo", events: lead, echo: true },
	] };
});
