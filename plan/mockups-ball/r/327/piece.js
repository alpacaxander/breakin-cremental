// Level 6, "Blocks", version 2 (327), "Piston": half-time rock in E flat major at 120 bpm, 48 bars, six sections of
// eight. The blocks are tall and short by turns and come on in a heavy shove every two seconds, so the bed is
// power-chord stabs (root, fifth, octave) that alternate a long one and a short one, the chord changes with each shove
// (every two bars, one bar at 120 bpm being two seconds), and a crash lands on every shove.
Engine.register("piece", E => {
const { hz } = E, P = E.time(120, 48), { e8: E8, s16: S16, bar: BAR } = P;
// Note names with flats and sharps ("Eb5"), in semitones from A4: E.n reads white notes only.
const NM = { C: -9, D: -7, E: -5, F: -4, G: -2, A: 0, B: 2 };
const nn = s => { const m = /^([A-G])([b#]?)(\d)$/.exec(s); if (!m) throw new Error("bad note " + s); return NM[m[1]] + (m[2] === "b" ? -1 : m[2] === "#" ? 1 : 0) + 12 * (+m[3] - 4); };
const CH = { // the bass root (octave 2) and the chord's three tones around middle C
	Eb: { root: nn("Eb2"), tones: ["Eb3", "G3", "Bb3"].map(nn) },
	Ab: { root: nn("Ab2"), tones: ["Ab3", "C4", "Eb4"].map(nn) },
	Bb: { root: nn("Bb2"), tones: ["Bb3", "D4", "F4"].map(nn) },
	Cm: { root: nn("C3"), tones: ["G3", "C4", "Eb4"].map(nn) },
	Db: { root: nn("Db3"), tones: ["Ab3", "Db4", "F4"].map(nn) }, // borrowed: rock's flat seventh
};
const T = s => s.trim().split(/\s+/);
// The lead, one token an eighth: a note, "-" holds it, "." rests. Eight bars of eight.
// The intro: nothing for four bars, then a call and its pickup, twice.
const CALL = T(`. . . . . . . .  . . . . . . . .  . . . . . . . .  . . . . . . . .
                Eb5 - - - - - . .  . . . . Bb4 C5 Eb5 -  F5 - - - - - . .  . . . . D5 Eb5 F5 -`);
// The hook: long, short, long (3 + 1 + 3 eighths), a falling step onto the chord, then a held low note and a
// two-note pickup: the stabs' long and short in the tune.
const HOOK = T(`G5 - - F5 Eb5 - - .  Bb4 - - - - - Eb5 F5  Ab5 - - G5 Eb5 - - .  C5 - - - - - Eb5 F5
                G5 - - F5 Eb5 - - .  C5 - - Eb5 G5 - - .  F5 - - Eb5 D5 - - .  Bb4 - - - C5 D5 F5 -`);
// The climb: the same shape a register up, over the flat-seventh turn.
const CLIMB = T(`C6 - - - Bb5 - G5 -  Eb5 - - - - - G5 Bb5  C6 - - - Bb5 - Ab5 -  Eb5 - - - - - Ab5 C6
                 Db6 - - - C6 - Ab5 -  F5 - - - - - Ab5 Db6  D6 - - - C6 - Bb5 -  F5 - - - D5 - Bb4 -`);
// The thin section: three long notes rising (G, C, D), and a step up into the hook's G.
const IDLE = T(`. . . . . . . .  G5 - - - - - - -  - - - - . . . .  . . . . . . . .
                C6 - - - - - - -  - - - - . . . .  D6 - - - - - - -  - - - - . . F5 -`);
// The way home: the hook's long-short-long falling from higher each time, then a held D and a bar of rest that the
// drums fill back into bar 1.
const HOME = T(`C6 - - Bb5 Ab5 - - .  Eb5 - - - - - Ab5 Bb5  D6 - - C6 Bb5 - - .  F5 - - - - - Bb5 C6
                Eb6 - - D6 C6 - - .  G5 - - - Bb5 - C6 -  D6 - - - - - - -  - - - - . . . .`);
const A_CH = "Eb Eb Ab Ab Cm Cm Bb Bb";
const SECTIONS = [
	{ name: "Load", kind: "load", chords: "Eb Eb Ab Ab Eb Eb Bb Bb", lead: CALL },
	{ name: "Piston", kind: "drive", chords: A_CH, lead: HOOK },
	{ name: "Climb", kind: "drive", chords: "Cm Cm Ab Ab Db Db Bb Bb", lead: CLIMB },
	{ name: "Idle", kind: "idle", chords: "Eb Eb Eb Eb Ab Ab Bb Bb", lead: IDLE },
	{ name: "Piston 2", kind: "drive", chords: A_CH, lead: HOOK, thick: true },
	{ name: "Home", kind: "drive", chords: "Ab Ab Bb Bb Cm Cm Bb Bb", lead: HOME },
];
// The stabs and the bass, one token an eighth: "L" a long stab, "S" a short one, "-" holds, "." rests.
// load: one long and one short a bar; drive: long, short, long, short (3 + 1 + 3 + 1); idle: no stabs, the wash alone.
const STABS = { load: T("L - - - - - S ."), drive: T("L - - S L - - S"), idle: T(". . . . . . . .") };
// The bass under them, in semitones above the root: the shorts jump to the octave. idle holds the root for the bar.
const BASS = { load: T("0 - - - - - 12 ."), drive: T("0 - - 12 0 - - 12"), idle: T("0 - - - - - - -") };
const KICK = { load: [0, 10], drive: [0, 6, 10], idle: [0] }; // sixteenths; the snare is on beat 3 (half time)
const SNARE = { load: [8], drive: [8], idle: [] };
const FILL = [12, 13, 14, 15]; // a section's last bar: the snare runs into the next shove
const span = (tok, i) => { let len = 1; while (i + len < tok.length && tok[i + len] === "-") len++; return len; };

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const chords = T(sec.chords), T0 = si * 8 * BAR, kind = sec.kind, tok = sec.lead;
	if (tok.length !== 64 || chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (let i = 0; i < 64;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		const len = span(tok, i), p = nn(tok[i]), dur = (len - 0.25) * E8, t = T0 + i * E8;
		lead.push({ t, dur, f: hz(p), n: p, duty: 0.25, dc: true, k: 1 / dur, vib: len >= 4 ? 0.006 : 0, lp: 5000, g: 0.22 });
		// The second hook doubles itself an octave down: `ghost`, so a heat version can drop it out of the arps' way.
		if (sec.thick) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, k: 1 / dur, lp: 5000, g: 0.09, wt: 0.5, ghost: true });
		i += len;
	}
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, shove = b % 2 === 0, last = b === 7, r3 = ch.root + 12;
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones, kind });
		// The bass: a triangle, the root long and the octave short, as the stabs.
		const bs = BASS[kind];
		for (let e = 0; e < 8; e++) {
			if (bs[e] === "." || bs[e] === "-") continue;
			const len = span(bs, e), up = +bs[e], p = ch.root + up;
			bed.push({ t: t0 + e * E8, dur: len * E8 * 0.92, f: hz(p), n: p, wave: "tri", k: len > 2 ? 1.2 : 4, g: up ? 0.36 : len > 4 ? 0.42 : 0.52 });
		}
		// The power chord: root, fifth and octave as soft, lowpassed squares. A long stab rings for its three eighths, a
		// short one is clipped: a tall block, then a short one.
		const st = STABS[kind];
		for (let e = 0; e < 8; e++) {
			if (st[e] === "." || st[e] === "-") continue;
			const long = st[e] === "L", len = span(st, e), dur = long ? len * E8 * 0.9 : E8 * 0.55;
			for (const [i, p] of [r3, r3 + 7, r3 + 12].entries())
				bed.push({ t: t0 + e * E8, dur, f: hz(p), n: p, duty: 0.5, a: 0.004, k: long ? 1.6 : 9, lp: long ? 1100 : 1400, g: [0.07, 0.055, 0.04][i], thin: i > 0 });
		}
		// The wash: the chord's own three tones for the whole bar, so its third is heard under the power chord. It is the
		// pad of the thin section.
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.08, k: 0.4, lp: 1300, g: kind === "idle" ? 0.09 : 0.05, thin: true, wt: 0.5 });
		// The hats: straight eighths, the beat a little louder; the thin section has quarters only.
		for (let s = 0; s < 16; s += 2) {
			const on = s % 4 === 0;
			if (kind === "idle" && !on) continue;
			hat.push({ v: "noise", t: t0 + s * S16, dur: 0.05, lp: 12000, hp: 6500, a: 0.001, g: kind === "idle" ? 0.32 : on ? 0.52 : 0.36, y: 0.5 });
		}
		// The shove, every two bars: a crash with the kick, softer in the thin section.
		if (shove) drums.push({ v: "noise", t: t0, dur: 1.4, k: 3, lp: 11000, hp: 3500, a: 0.001, g: kind === "idle" ? 0.08 : 0.17, y: 0.9, wt: 0.6 });
		for (const s of KICK[kind]) drums.push({ t: t0 + s * S16, dur: 0.22, f: 130, f1: 40, wave: "sin", a: 0.001, k: 16, g: s ? 0.4 : 0.55, y: 0.15 });
		const hits = last ? SNARE[kind].concat(FILL) : SNARE[kind];
		for (const s of hits) {
			const g = s > 8 ? 0.5 + (s - 12) * 0.12 : 1; // the fill grows into the next shove
			drums.push({ v: "noise", t: t0 + s * S16, dur: 0.16, k: 24, lp: 6500, hp: 1100, a: 0.001, g: 0.38 * g, y: 0.85 });
			drums.push({ t: t0 + s * S16, dur: 0.09, f: 200, f1: 130, wave: "tri", k: 36, g: 0.3 * g, hide: true });
		}
	}
});

return { ...P, name: "Blocks", level: 6, key: "E♭ major", say: "Piston: half-time rock in E♭ major at 120 bpm. Power-chord stabs alternate a long one and a short one, like the tall and short blocks, a crash lands on every two-bar shove, eighth-note hats, a hook that is long, short, long.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass and power-chord stabs, long and short by turns", events: bed },
		{ name: "Hat", what: "Noise hi-hat in straight eighths", events: hat },
		{ name: "Drums", what: "Half-time kick and snare, a crash on every shove", events: drums },
		{ name: "Lead", what: "Pulse hook, long-short-long, with an echo", events: lead, echo: true },
	] };
});
