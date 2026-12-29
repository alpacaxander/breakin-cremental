// Level 4, "Scatter", version 1, "Drift": A minor at 116 bpm, 48 bars in six sections of eight (318's brief, 320).
// Scatter's field is clouds of bricks with holes between them, creeping on at one slow rate with no steps. So nothing
// lands hard: the bass glides into every note, the kick is soft and sparse, the hats are a wash whose density follows
// a smooth noise, and the lead comes in patches: a cluster of quick notes, a long note, then bars of rest.
Engine.register("piece", E => {
const { hz, n } = E, P = E.time(116, 48), { beat: BEAT, s16: S16, bar: BAR } = P;
const CH = { // the bass root and the pad's tones around middle C, in semitones from A4
	Am: { root: -24, tones: [-12, -9, -5] },
	F: { root: -28, tones: [-12, -9, -4] },
	C: { root: -21, tones: [-14, -9, -5] },
	G: { root: -26, tones: [-14, -10, -7] },
	Dm: { root: -19, tones: [-12, -7, -4] },
	Em: { root: -29, tones: [-14, -10, -5] },
};
const SCALE = [0, 2, 3, 5, 7, 8, 10]; // A natural minor, from A
const T = s => s.trim().split(/\s+/);

// The lead, one token a sixteenth, a line a bar: a note, "-" holds it, "." rests.
// The patch: "la do mi" climbed quick, then a long note hung off it, then nothing.
const HAZE = T(`.  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .
                .  .  .  .  .  .  .  .  E5 G5 A5 .  C6 -  -  -
                -  -  -  -  -  -  -  -  .  .  .  .  .  .  .  .
                .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .
                .  .  .  .  .  .  .  .  E5 G5 A5 .  E6 -  -  -
                -  -  -  -  D6 -  -  -  C6 -  -  -  -  -  -  -
                .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .
                .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .`);
const DRIFT = T(`A5 C6 E6 .  .  .  D6 -  -  -  -  -  C6 -  -  -
                 -  -  -  -  .  .  .  .  .  .  .  .  .  .  .  .
                 G5 A5 C6 .  E6 -  -  -  -  -  -  -  D6 -  -  -
                 -  -  -  -  -  -  -  -  .  .  .  .  .  .  .  .
                 E6 D6 C6 A5 .  .  .  .  E5 -  -  -  -  -  -  -
                 -  -  -  -  .  .  .  .  F5 A5 C6 .  A5 -  -  -
                 -  -  -  -  -  -  -  -  .  .  .  .  .  .  .  .
                 .  .  .  .  G5 -  -  -  -  -  -  -  B5 -  -  -`);
// The thin section: the holes. Two long notes and one falling cluster in eight bars.
const HOLES = T(`.  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .
                 .  .  .  .  .  .  .  .  .  .  .  .  A5 -  -  -
                 -  -  -  -  -  -  -  -  -  -  -  -  .  .  .  .
                 .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .
                 .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .
                 .  .  .  .  .  .  .  .  C6 A5 F5 .  .  .  .  .
                 .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .
                 .  .  .  .  .  .  .  .  G5 -  -  -  -  -  -  -`);
// The thick cloud: the patches closer together, two clusters a bar where the drift had one.
const BANK = T(`A5 C6 E6 .  C6 E6 .  .  D6 -  -  -  -  -  C6 -
                -  -  -  -  .  .  .  .  F5 A5 C6 .  A5 -  -  -
                G5 A5 C6 .  E6 -  -  -  -  -  -  -  D6 C6 B5 .
                D6 -  -  -  -  -  -  -  .  .  .  .  G5 B5 D6 .
                E6 D6 C6 A5 .  .  .  .  E5 -  -  -  -  -  -  -
                -  -  -  -  .  .  .  .  F5 A5 C6 .  E6 -  -  -
                D6 -  -  -  -  -  -  -  .  .  .  .  .  .  .  .
                .  .  .  .  G5 B5 .  .  E6 -  -  -  -  -  -  -`);
// The clearing: no clusters but one, only long notes, the sky between the clouds.
const CLEAR = T(`C6 -  -  -  -  -  -  -  -  -  -  -  A5 -  -  -
                 G5 -  -  -  -  -  -  -  .  .  .  .  .  .  .  .
                 B5 -  -  -  -  -  -  -  D6 -  -  -  -  -  -  -
                 C6 -  -  -  -  -  -  -  .  .  .  .  E5 G5 A5 .
                 C6 -  -  -  -  -  -  -  -  -  -  -  A5 -  -  -
                 E6 -  -  -  -  -  -  -  D6 -  -  -  C6 -  -  -
                 D6 -  -  -  -  -  -  -  -  -  -  -  .  .  .  .
                 .  .  .  .  .  .  .  .  B5 -  -  -  -  -  -  -`);
// The drift again, its end left to the bass, which glides G up to A into bar 1.
const CREEP = T(`A5 C6 E6 .  .  .  D6 -  -  -  -  -  C6 -  -  -
                 -  -  -  -  .  .  .  .  .  .  .  .  .  .  .  .
                 G5 A5 C6 .  E6 -  -  -  -  -  -  -  D6 -  -  -
                 -  -  -  -  -  -  -  -  .  .  .  .  B5 C6 D6 .
                 D6 -  -  -  -  -  -  -  C6 -  -  -  A5 -  -  -
                 -  -  -  -  .  .  .  .  E5 G5 A5 .  C6 -  -  -
                 -  -  -  -  -  -  -  -  .  .  .  .  .  .  .  .
                 .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .`);

// The bass, by beat, as chord degrees: R the root, 5 its fifth, 8 its octave, 3 its third, N a scale step beside the
// next bar's root (from the side the bass is coming from), "-" holds. Beat 1 is always the root.
const BASS = {
	haze: ["R - - -", "R - 5 N"], drift: ["R - 5 -", "R - 3 N"], holes: ["R - - -", "R - - -"],
	bank: ["R - 5 8", "R - 5 N"], clear: ["R - - 5", "R - 3 N"],
};
const SECTIONS = [
	{ name: "Haze", kind: "haze", chords: "Am Am F F Am Am G G", lead: HAZE },
	{ name: "Drift", kind: "drift", chords: "Am F C G Am F Dm Em", lead: DRIFT },
	{ name: "Holes", kind: "holes", chords: "F F Am Am F F Em Em", lead: HOLES },
	{ name: "Cloudbank", kind: "bank", chords: "Am F C G Am F Dm Em", lead: BANK, thick: true },
	{ name: "Clearing", kind: "clear", chords: "F C G Am F C Dm Em", lead: CLEAR },
	{ name: "Creep", kind: "bank", chords: "Am F C G Dm Am F G", lead: CREEP, thick: true },
];
// The hats' density, low and high, by section: a smooth noise moves it between them, as Scatter's clouds are laid.
const HAT_RANGE = { haze: [0.15, 0.55], drift: [0.3, 0.85], holes: [0, 0.3], bank: [0.5, 1], clear: [0.2, 0.6] };
const KICK = { haze: b => b % 2 ? [] : [0], drift: b => b % 2 ? [0, 10] : [0], holes: b => b % 4 ? [] : [0], bank: () => [0, 10], clear: () => [0] };
const BRUSH = { haze: () => false, drift: b => b % 4 === 3, holes: () => false, bank: () => true, clear: b => b % 2 === 1 };
const GLIDE = 0.1; // seconds the bass takes to slide into a new note

function read(tok, want, who) {
	if (tok.length !== want) throw new Error(`${who} has ${tok.length} steps, not ${want}`);
	const out = [];
	let last = null;
	tok.forEach((x, at) => {
		if (x === ".") last = null;
		else if (x === "-") { if (!last) throw new Error(`${who}: a hold after a rest at step ${at}`); last.len++; }
		else { last = { at, len: 1, p: n(x) }; if (Number.isNaN(last.p)) throw new Error(`${who}: bad note ${x}`); out.push(last); }
	});
	return out;
}
const pc = x => ((x % 12) + 12) % 12;
const step = (x, dir) => { // the next A minor scale tone above (dir 1) or below (-1) x
	for (let d = 1; d < 3; d++) if (SCALE.includes(pc(x + d * dir))) return x + d * dir;
	return x + 2 * dir;
};
// A smooth noise, one knot a bar, eased between knots; the last knot is the first, so the loop has no seam.
const r = E.rng(48), KNOT = Array.from({ length: P.bars }, () => r());
const cloud = t => { const u = t / BAR, i = Math.floor(u) % P.bars, f = u - Math.floor(u), w = (1 - Math.cos(Math.PI * f)) / 2; return KNOT[i] * (1 - w) + KNOT[(i + 1) % P.bars] * w; };

const chords = SECTIONS.flatMap(s => { const c = s.chords.split(" "); if (c.length !== 8) throw new Error(s.name + " is not eight bars"); return c; });
// The bass line first, over the whole piece, so each note knows the one before it to glide from (bar 1's from the last).
const bassNotes = [];
SECTIONS.forEach((sec, si) => {
	for (let b = 0; b < 8; b++) {
		const bar = si * 8 + b, ch = CH[chords[bar]], next = CH[chords[(bar + 1) % P.bars]], third = chords[bar].endsWith("m") ? 3 : 4;
		const deg = { R: 0, 5: 7, 8: 12, 3: third };
		T(BASS[sec.kind][b % 2]).forEach((d, beat) => {
			if (d === "-") { bassNotes[bassNotes.length - 1].len++; return; }
			const p = d === "N" ? (next.root === ch.root ? ch.root + 7 : step(next.root, next.root < ch.root ? 1 : -1)) : ch.root + deg[d];
			bassNotes.push({ t: (bar * 4 + beat) * BEAT, len: 1, p });
		});
	}
});
const bed = [], hat = [], drums = [], lead = [], chart = [];
bassNotes.forEach((x, i) => {
	const prev = bassNotes[(i - 1 + bassNotes.length) % bassNotes.length].p, dur = x.len * BEAT * 0.97, g = x.t % BAR === 0 ? 0.46 : 0.38;
	if (x.t % BAR === 0 && pc(x.p - CH[chords[Math.round(x.t / BAR)]].root)) throw new Error(`bass bar ${Math.round(x.t / BAR) + 1} does not start on its root`);
	// The slide: a short triangle from the last note to this one, ending as this one swells in.
	if (prev !== x.p) bed.push({ t: (x.t - GLIDE + P.len) % P.len, dur: GLIDE + 0.015, f: hz(prev), f1: hz(x.p), n: x.p, wave: "tri", a: 0.01, k: 0, g: g * 0.8 });
	bed.push({ t: x.t, dur, f: hz(x.p), n: x.p, wave: "tri", a: prev !== x.p ? 0.012 : 0.04, k: 0.5, g });
});

SECTIONS.forEach((sec, si) => {
	const T0 = si * 8 * BAR, kind = sec.kind, sc = chords.slice(si * 8, si * 8 + 8), [lo, hi] = HAT_RANGE[kind];
	for (const x of read(sec.lead, 128, sec.name + "'s lead")) {
		const t = T0 + x.at * S16, dur = x.len * S16 * 0.9, long = x.len >= 6;
		lead.push({ t, dur, f: hz(x.p), n: x.p, duty: 0.3, dc: true, a: long ? 0.04 : 0.006, k: (long ? 0.9 : 1.6) / dur, vib: long ? 0.004 : 0, lp: 5000, g: long ? 0.26 : 0.24 });
		if (sec.thick) lead.push({ t, dur, f: hz(x.p - 12), n: x.p - 12, duty: 0.5, a: 0.02, k: 1.2 / dur, lp: 2400, g: 0.07, thin: true, wt: 0.4, ghost: true });
	}
	// The pad: one swell for each run of bars on the same chord, fading a little as it holds.
	for (let b = 0; b < 8;) {
		let e = b + 1;
		while (e < 8 && sc[e] === sc[b]) e++;
		const dur = (e - b) * BAR * 0.99;
		for (const p of CH[sc[b]].tones) bed.push({ t: T0 + b * BAR, dur, f: hz(p), n: p, wave: "tri", a: 0.45, k: 0.5 / (e - b), lp: 1300, g: kind === "holes" ? 0.08 : 0.11, thin: true, wt: 0.6 });
		b = e;
	}
	for (let b = 0; b < 8; b++) {
		const t0 = T0 + b * BAR, fill = b === 7 && kind !== "holes";
		chart.push({ name: sc[b], root: CH[sc[b]].root, tones: CH[sc[b]].tones, kind, kicks: KICK[kind](b) });
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * S16, c = lo + (hi - lo) * cloud(t);
			// Eighths always but where the cloud is thinnest; sixteenths only where it is thick.
			const g = s % 2 === 0 ? (s % 4 === 2 && c < 0.15 ? 0 : 0.12 + 0.3 * c) : c > 0.55 ? 0.08 + 0.28 * (c - 0.55) / 0.45 : 0;
			if (g) hat.push({ v: "noise", t, dur: 0.06, k: 30, lp: 11000, hp: 6500, a: 0.003, g, y: 0.5, wt: Math.min(1, g / 0.42) });
		}
		// A breath of open noise on the last beat of every fourth bar, swelling rather than struck.
		if (b % 4 === 3 && kind !== "holes") hat.push({ v: "noise", t: t0 + 12 * S16, dur: 0.45, k: 4, lp: 9000, hp: 4000, a: 0.3, g: 0.16, y: 0.5 });
		if (b === 0 && kind === "bank") drums.push({ v: "noise", t: t0, dur: 1.4, k: 2.5, lp: 8000, hp: 3500, a: 0.02, g: 0.07, y: 0.85, wt: 0.4 });
		for (const s of KICK[kind](b)) drums.push({ t: t0 + s * S16, dur: 0.22, f: 110, f1: 42, wave: "sin", a: 0.004, k: 14, g: s ? 0.24 : 0.34, y: 0.15 });
		// A brush on beat 3, and into each section (but out of the holes) a swirl and three soft taps.
		if (BRUSH[kind](b) && !fill) drums.push({ v: "noise", t: t0 + 8 * S16, dur: 0.22, k: 12, lp: 5000, hp: 900, a: 0.012, g: 0.13, y: 0.85 });
		if (fill) {
			drums.push({ v: "noise", t: t0 + 8 * S16, dur: 2 * BEAT, k: 1, lp: 1800, lp1: 6000, hp: 700, a: 0.5, g: 0.09, y: 0.85, wt: 0.5 });
			for (const [s, g] of [[12, 0.07], [14, 0.09], [15, 0.11]]) drums.push({ v: "noise", t: t0 + s * S16, dur: 0.14, k: 18, lp: 5000, hp: 900, a: 0.008, g, y: 0.85 });
		}
	}
});

return { ...P, name: "Scatter", level: 4, key: "A minor",
	say: "A drift in A minor at 116 bpm: a bass that glides into every note, a soft and sparse kick, hats that thin and thicken like clouds, and a lead in patches of quick notes, long notes and rests.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass gliding into every note, slow-swelling chord pad", events: bed },
		{ name: "Hat", what: "Noise hat wash that thins and thickens on a smooth noise", events: hat },
		{ name: "Drums", what: "Soft sparse kick, brushes, a swirl into each section", events: drums },
		{ name: "Lead", what: "Pulse-wave patches: quick clusters, long notes, rests, with an echo", events: lead, echo: true },
	] };
});
