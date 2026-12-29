// "Stairs", the music of level 5, version 2 (Canon): 64 bars at 150 bpm in F# minor (natural), eight sections of
// eight bars. The lead is a two-voice canon: the second voice plays the first one's line a bar behind and a diatonic
// third lower, as each row of Stairs lies offset from the one above. The chords move so the canon fits: they fall a
// third (F#m D Bm, E C#m A F#m), and where they don't, the first voice keeps to the notes whose third below is in the
// next bar's chord. Steady eighths in the bass, a plain backbeat, and every fourth bar a run of pitched toms falls down
// the scale onto the next bar's root. The sections step down the stairs, rest on a landing and climb back up.
Engine.register("piece", E => {
const { hz, n } = E, P = E.time(150, 64), { e8: E8, s16: S16, bar: BAR, len: LEN } = P;
const N = s => s[1] === "#" ? n(s[0] + s[2]) + 1 : n(s); // E.n reads white notes; "C#5" is a semitone over "C5"
const CH = { // the bass root and the chord's three tones around middle C, in semitones from A4
	"F#m": { root: -27, tones: [-15, -12, -8] },
	D: { root: -31, tones: [-15, -12, -7] },
	Bm: { root: -22, tones: [-15, -10, -7] },
	"C#m": { root: -20, tones: [-13, -8, -5] },
	E: { root: -29, tones: [-13, -10, -5] },
	A: { root: -24, tones: [-12, -8, -5] },
};
// F# natural minor as pitch classes from A (A = 0): F# G# A B C# D E. `third` takes a note a diatonic third down.
const SCALE = [9, 11, 0, 2, 4, 5, 7], pc = p => ((p % 12) + 12) % 12;
const third = p => { const i = SCALE.indexOf(pc(p)), to = SCALE[(i + 5) % 7]; return p - ((pc(p) - to + 12) % 12); };
const up = (p, k) => { while (k-- > 0) do p++; while (!SCALE.includes(pc(p))); return p; }; // k scale steps up from p
const T = s => s.trim().split(/\s+/);

// THE LEAD's first voice, one token an eighth: a note, "-" holds it, "." rests. Eight bars of eight. The second voice
// is made from it. On the beats it plays the notes of its bar's chord whose third below is in the next bar's chord.
// The theme falls by steps, each bar's figure lower than the last, a row under a row.
const ROW = `C#6 - B5 A5 - - . .   A5 - C#6 - F#5 - . .   A5 - F#5 E5 F#5 - . .   D6 - A5 - F#5 - E5 .
             F#5 - E5 D5 - - . .   B5 - - A5 B5 - . .     G#5 - - E5 - - . .`;
const ROW_HOME = T(ROW + " E5 - G#5 - C#6 - B5 -"); // its last bar runs up into the C# that opens it
const ROW_ON = T(ROW + " C#6 - - - C#5 - - ."); // ... or holds C#, the one note that fits D a third down
// The channel: shorter figures that turn round a chord tone, running down a channel between the bands.
const CHANNEL = T(`F#5 A5 - F#5 A5 - - .   D6 - C#6 A5 F#5 - . .   D6 - - B5 F#5 - - .   B5 - D6 - B5 - A5 .
                   G#5 B5 - G#5 B5 - - .   B5 - G#5 - E5 - - .    E5 G#5 - E5 G#5 - - .  C#6 - B5 - G#5 - E5 .`);
// Down the steps: the line runs in eighths, down and back, over A F#m D E.
const DOWN = `C#6 B5 A5 B5 C#6 - E5 -   E5 F#5 A5 - C#6 - A5 -   C#6 B5 A5 G#5 A5 - C#6 -   A5 G#5 F#5 E5 F#5 - A5 -
              A5 B5 A5 F#5 A5 - F#5 -`;
const STEPS = T(DOWN + ` D6 C#6 B5 A5 D6 - - .   B5 A5 G#5 F#5 G#5 - B5 -   G#5 - E5 - B5 - G#5 -`);
const TOP = T(DOWN + ` D6 C#6 A5 - F#5 - A5 -   B5 - - - B4 - - .   E5 - G#5 - C#6 - B5 -`);
// The landing: one long note a bar, held, and its third below a bar later.
const LANDING = T(`G#5 - - - - - - .   E5 - - - C#6 - - .   C#6 - - - - - - .   A5 - - - - - . .
                   F#5 - - - A5 - - .   D6 - - - - - . .   B5 - - - G#5 - - .   E5 - - - - - . .`);
// Back up: the same chords as the channel, but every bar climbs, bottom to top.
const CLIMB = T(`F#5 G#5 A5 - F#5 - A5 -   F#5 G#5 A5 B5 D6 - - .   D5 E5 F#5 - D6 - - .   B4 C#5 D5 - B5 - - .
                 G#4 A4 B4 - G#5 - B5 -     E5 - G#5 - B5 - - .    E5 - G#5 - G#5 - E5 -   C#5 E5 G#5 - C#6 - - .`);

const A_CH = "F#m F#m D D Bm Bm C#m C#m", B_CH = "D D Bm Bm E E C#m C#m";
// `canon`: the second voice answers this section (its last bar's answer falls on the next section's first bar).
const SECTIONS = [
	{ name: "First row", kind: "a", chords: A_CH, line: ROW_HOME, canon: false },
	{ name: "Second row", kind: "a", chords: A_CH, line: ROW_ON, canon: true },
	{ name: "Channel", kind: "b", chords: B_CH, line: CHANNEL, canon: true },
	{ name: "Down the steps", kind: "c", chords: "A A F#m F#m D D E E", line: STEPS, canon: true },
	{ name: "Landing", kind: "calm", chords: "C#m C#m A A D D E E", line: LANDING, canon: true },
	{ name: "Row on row", kind: "a", chords: A_CH, line: ROW_ON, canon: true, thick: true },
	{ name: "Back up", kind: "b", chords: B_CH, line: CLIMB, canon: true },
	{ name: "Top step", kind: "c", chords: "A A F#m F#m D D Bm C#m", line: TOP, canon: true },
];

// THE BASS: steady eighths, semitones over the chord's root. It never stops, as the shear never does.
const BASS = { a: "0 0 12 0 0 0 12 0", b: "0 12 0 12 0 12 0 12", c: "0 0 7 0 12 0 7 0", calm: "0 0 0 0 0 0 0 0" };
// The hat: gain of each sixteenth.
const HAT = {
	a: s => s % 4 === 2 ? 0.5 : s % 4 === 0 ? 0.18 : 0,
	b: s => s % 4 === 2 ? 0.5 : s % 2 ? 0.12 : 0.2,
	c: s => s % 4 === 2 ? 0.5 : s % 2 ? 0.16 : 0.24,
	calm: s => s % 8 === 4 ? 0.3 : 0,
};

const bed = [], hat = [], drums = [], lead = [], chart = [];
const at = t => ((t % LEN) + LEN) % LEN; // the second voice's last answer wraps onto the loop's first bar
// One line as notes for the first voice, and for the second a bar later and a third lower.
function voice(tok, T0, sec) {
	if (tok.length !== 64) throw new Error("section " + sec.name + " is not eight bars");
	for (let i = 0; i < 64;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		let len = 1;
		while (i + len < 64 && tok[i + len] === "-") len++;
		const p = N(tok[i]), dur = (len - 0.3) * E8, t = T0 + i * E8, vib = len >= 3 ? 0.005 : 0;
		if (Number.isNaN(p)) throw new Error("bad note " + tok[i]);
		lead.push({ t, dur, f: hz(p), n: p, duty: sec.thick ? 0.5 : 0.25, dc: true, k: 1.2 / dur, vib, lp: 7000, g: sec.kind === "calm" ? 0.17 : 0.21 });
		// The second voice is a narrower pulse and quieter, so the two can be told apart inside one stem.
		if (sec.canon) { const q = third(p); lead.push({ t: at(t + BAR), dur, f: hz(q), n: q, duty: 0.125, dc: true, k: 1.2 / dur, vib, lp: 7000, g: 0.155, wt: 0.6 }); }
		i += len;
	}
}

const bars = SECTIONS.flatMap(s => s.chords.split(" "));
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind, calm = kind === "calm";
	if (chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	voice(sec.line, T0, sec);
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, run = b % 4 === 3, next = CH[bars[(si * 8 + b + 1) % 64]];
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones, kind, kicks: run ? [0] : [0, 8] });
		// The bed: the bass in eighths, the upper octave a little quieter, and a soft pad held for the bar.
		T(BASS[kind]).forEach((x, e) => {
			const p = ch.root + +x;
			bed.push({ t: t0 + e * E8, dur: E8 * 0.85, f: hz(p), n: p, wave: "tri", k: 4, g: (+x < 12 ? 0.5 : 0.42) * (calm ? 0.8 : 1) });
		});
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: calm ? 0.4 : 0.05, k: calm ? 0.3 : 0.5, lp: 1500, g: 0.12, thin: true, wt: 0.6 });
		// The hat, with an open one ahead of every fourth bar line.
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * S16, g = HAT[kind](s);
			if (s === 14 && run && !calm) hat.push({ v: "noise", t, dur: 0.18, k: 18, lp: 12000, hp: 5000, a: 0.001, g: 0.4, y: 0.5 });
			else if (g) hat.push({ v: "noise", t, dur: 0.04, lp: 12000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.5) });
		}
		// Drums: a crash on a new section, a plain backbeat (kick on 1 and 3, snare on 2 and 4), and every fourth bar
		// the second half is a run of toms, a sixteenth each, stepping down the scale onto the next bar's root.
		if (b === 0 && !calm) drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.18, y: 0.85, wt: 0.5 });
		const tom = calm ? 0.6 : 1;
		for (const s of run ? [0] : calm ? [0] : [0, 8]) drums.push({ t: t0 + s * S16, dur: 0.16, f: 160, f1: 45, wave: "sin", a: 0.001, k: 22, g: 0.45 * tom, y: 0.15 });
		for (const s of run ? [4] : calm ? [12] : [4, 12]) {
			const t = t0 + s * S16, g = calm ? 0.6 : 1;
			drums.push({ v: "noise", t, dur: 0.13, k: 30, lp: 8000, hp: 1500, a: 0.001, g: 0.35 * g, y: 0.85, wt: Math.max(0.5, g) });
			drums.push({ t, dur: 0.08, f: 230, f1: 150, wave: "tri", k: 40, g: 0.3 * g, hide: true });
		}
		if (run && (!calm || b === 7)) {
			const land = next.root; // the run starts eight steps over the next root and ends a step over it
			for (let s = 8; s < 16; s++) {
				const p = up(land, 16 - s), t = t0 + s * S16;
				drums.push({ t, dur: 0.2, f: hz(p), f1: hz(p) * 0.7, wave: "sin", a: 0.001, k: 16, g: 0.42 * tom * (0.75 + 0.25 * (s - 8) / 7), y: 0.3 });
			}
		}
	}
});

return { ...P, name: "Stairs", level: 5, key: "F# minor",
	say: "A canon in F# minor at 150 bpm: a second voice plays the lead's line a bar behind and a third lower, row under row, over steady eighths, with toms falling down the steps every fourth bar.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass in steady eighths, soft pad", events: bed },
		{ name: "Hat", what: "Eighth-note noise hi-hat, open ahead of each tom run", events: hat },
		{ name: "Drums", what: "Plain backbeat, a crash, toms falling down the scale every fourth bar", events: drums },
		{ name: "Lead", what: "A two-voice canon: the line, and a bar later a third lower, with an echo", events: lead, echo: true },
	] };
});
