// Level 10, "Blocks" (on level 6 when 326 wrote it; 379 moved it), version 1 (326, "Freight"): C minor at 100 bpm, 40 bars in five sections of eight.
// Blocks moves as a heavy shove: the boss steps first, then each block's lane back to front, 0.2 s apart, so each
// block lands as if knocked on by the one behind, under a pale warning and a big shake. Here a shove is a cascade of
// three or four low hits a sixteenth apart (three and four by turns, as the blocks are tall and short by turns) landing
// into the bar, then a big low thud and a rumble on beat 1, with a faint noise swell rising into it as the warning.
// The bass is a low square in long notes doubled at the octave, and the lead plays heavy half notes, low, under the
// heat's arps. The shoves come further apart where the piece rests and closer as it hauls.
Engine.register("piece", E => {
const { hz } = E, P = E.time(100, 40), { beat: BEAT, e8: E8, s16: S16, bar: BAR, len: LEN } = P;
// Notes with flats and sharps ("Eb4", "B3"), in semitones from A4.
const NOTE = { C: -9, D: -7, E: -5, F: -4, G: -2, A: 0, B: 2 };
const note = s => { const m = /^([A-G])([b#]?)(-?\d)$/.exec(s); if (!m) throw new Error("bad note " + s); return NOTE[m[1]] + (m[2] === "b" ? -1 : m[2] === "#" ? 1 : 0) + 12 * (+m[3] - 4); };
const CH = { // the bass's root (a low square, octave 1 to 2) and the pad's three tones around middle C
	Cm: { root: -33, tones: [-9, -6, -2] },  // C2; C4 Eb4 G4
	Ab: { root: -37, tones: [-9, -6, -1] },  // Ab1; C4 Eb4 Ab4
	Fm: { root: -28, tones: [-9, -4, -1] },  // F2; C4 F4 Ab4
	G: { root: -26, tones: [-10, -7, -2] },  // G2; B3 D4 G4
	Db: { root: -32, tones: [-8, -4, -1] },  // Db2; Db4 F4 Ab4
	Eb: { root: -30, tones: [-11, -6, -2] }, // Eb2; Bb3 Eb4 G4
};
const T = s => s.trim().split(/[\s|]+/);

// The lead, one token a beat: a note, "-" holds it, "." rests. Eight bars of four. It stays from G3 to C5, under the
// heat's arps, which start around B-flat 4.
// The hook (Coupling's first four bars) is the shove in the tune: C up to G and back down onto E-flat, then the same
// pushed a step on, A-flat to G to E-flat over A-flat. The answer climbs F, A-flat, C over F minor and comes back by
// the leading note B to G.
const YARD = T(`. . . . | . . . . | C4 - Eb4 - | Ab4 - - - | . . . . | F4 - Ab4 - | G4 - - - | . . B3 -`);
const HAUL = T(`C4 - G4 - | Ab4 - Eb4 - | F4 - Ab4 - | G4 - - - | C4 - G4 - | C5 - Ab4 - | Ab4 - F4 - | D4 - B3 -`);
// The thin section: a held note every other bar, falling to the leading note that opens Coupling.
const SIDING = T(`. . . . | Eb4 - - - | . . . . | C4 - - - | . . . . | G4 - - - | . . . . | . . B3 -`);
const COUPLING = T(`C4 - G4 - | Eb4 - C4 - | Ab4 - G4 - | Eb4 - - - | F4 - Ab4 - | C5 - - - | B3 - D4 - | G4 - - -`);
// The last bar's G to B is the dominant that leads back to C minor at bar 1, where the lead rests.
const MAINLINE = T(`C5 - G4 - | Ab4 - C5 - | Ab4 - F4 - | G4 - - - | Eb4 - G4 - | C5 - Ab4 - | F4 - Ab4 - | G4 - B3 -`);

// `kind` picks the drums and hats; `shove` is the bars (of eight) a shove lands on; `bass` "whole" or "half" (root,
// then the fifth); `thick` doubles the lead an octave below.
const SECTIONS = [
	{ name: "Yard", kind: "yard", chords: "Cm Cm Ab Ab Fm Fm G G", lead: YARD, shove: [0, 4], bass: "whole" },
	{ name: "Haul", kind: "haul", chords: "Cm Ab Fm G Cm Ab Db G", lead: HAUL, shove: [0, 2, 4, 6], bass: "half" },
	{ name: "Siding", kind: "calm", chords: "Ab Ab Fm Fm Eb Eb G G", lead: SIDING, shove: [], bass: "whole" },
	{ name: "Coupling", kind: "haul", chords: "Cm Cm Ab Ab Fm Fm G G", lead: COUPLING, shove: [0, 2, 4, 6], bass: "half" },
	{ name: "Mainline", kind: "full", chords: "Cm Ab Fm G Cm Ab Db G", lead: MAINLINE, shove: [0, 1, 2, 3, 4, 5, 6, 7], bass: "half", thick: true },
];
const HAT = { // the gain of each sixteenth
	yard: s => s % 4 === 0 ? 0.3 : 0,
	haul: s => s % 4 === 0 ? 0.42 : s % 4 === 2 ? 0.2 : 0,
	full: s => s % 4 === 0 ? 0.46 : s % 4 === 2 ? 0.24 : 0,
	calm: s => s === 4 || s === 12 ? 0.22 : 0,
};
const KICK = { yard: [0], haul: [0, 8], full: [0, 6, 8], calm: [0] }; // in sixteenths
const SNARE = { yard: [8], haul: [4, 12], full: [4, 12], calm: [] }; // the yard's on beat 3: half time, the heaviest
const GATE = 0.92; // a lead note sounds for most of its slot: heavy, not detached

function read(tok, want, who) {
	if (tok.length !== want) throw new Error(`${who} has ${tok.length} steps, not ${want}`);
	const out = [];
	let last = null;
	tok.forEach((x, at) => {
		if (x === ".") last = null;
		else if (x === "-") { if (!last) throw new Error(`${who}: a hold after a rest at step ${at}`); last.len++; }
		else { last = { at, len: 1, p: note(x) }; out.push(last); }
	});
	return out;
}
const wrap = t => (t + LEN) % LEN; // a shove landing on bar 1 throws its cascade into the last bar

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind;
	if (chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (const x of read(sec.lead, 32, sec.name + "'s lead")) {
		const t = T0 + x.at * BEAT, dur = x.len * BEAT * GATE;
		lead.push({ t, dur, f: hz(x.p), n: x.p, duty: 0.5, k: 0.9 / dur, vib: x.len >= 4 ? 0.004 : 0, lp: 2600, g: 0.3 });
		if (sec.thick) lead.push({ t, dur, f: hz(x.p - 12), n: x.p - 12, duty: 0.3, dc: true, k: 0.9 / dur, lp: 1400, g: 0.1, thin: true, wt: 0.4, ghost: true });
	}
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, shove = sec.shove.includes(b);
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones, kind });
		// The bass: a whole note on the root, or the root and then the fifth for half a bar each; a square, lowpassed
		// warm, with a triangle an octave up doubling it.
		const notes = sec.bass === "whole" ? [[0, 4, ch.root]] : [[0, 2, ch.root], [2, 2, ch.root + 7]];
		for (const [at, beats, p] of notes) {
			const t = t0 + at * BEAT, dur = beats * BEAT * 0.94;
			bed.push({ t, dur, f: hz(p), n: p, duty: 0.5, a: 0.004, k: 0.6, lp: 520, g: at === 0 && shove ? 0.52 : 0.44 });
			bed.push({ t, dur, f: hz(p + 12), n: p + 12, wave: "tri", a: 0.004, k: 0.8, g: 0.2, ghost: true });
		}
		// The pad: the chord swelling in over each bar, behind the bass.
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.2, k: 0.35, lp: 1300, g: 0.12, thin: true, wt: 0.6 });

		for (let s = 0; s < 16; s++) { const g = HAT[kind](s); if (g) hat.push({ v: "noise", t: t0 + s * S16, dur: 0.04, lp: 11000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.46) }); }
		for (const s of KICK[kind]) if (!(shove && s === 0)) drums.push({ t: t0 + s * S16, dur: 0.2, f: 140, f1: 42, wave: "sin", a: 0.001, k: 16, g: s === 0 ? 0.5 : 0.36, y: 0.15 });
		// A shove's cascade takes the place of the snare on beat 4 of the bar before it.
		const next = (si * 8 + b + 1) % P.bars, shoveNext = SECTIONS[Math.floor(next / 8)].shove.includes(next % 8);
		for (const s of SNARE[kind]) if (!(shoveNext && s === 12)) {
			const t = t0 + s * S16;
			drums.push({ v: "noise", t, dur: 0.2, k: 18, lp: 5000, hp: 900, a: 0.001, g: 0.34, y: 0.85 });
			drums.push({ t, dur: 0.1, f: 190, f1: 120, wave: "tri", k: 30, g: 0.32, hide: true });
		}
		if (!shove) continue;
		// The shove: the warning (a faint swell over the two beats before it), the cascade back to front (falling a step
		// a block, each louder, three or four by turns), then the thud and the shake on beat 1.
		const hits = (si * 8 + b) % 2 ? 3 : 4;
		if (kind !== "yard") hat.push({ v: "noise", t: wrap(t0 - 2 * BEAT), dur: 2 * BEAT - S16, a: 2 * BEAT - 2 * S16, k: 0, lp: 1800, lp1: 7000, hp: 2500, g: 0.07, y: 0.5 });
		for (let i = 0; i < hits; i++) {
			const t = wrap(t0 - (hits - i) * S16), g = 0.22 + 0.05 * (i + 4 - hits), f = 165 * Math.pow(2, -(i + 4 - hits) * 2 / 12);
			drums.push({ t, dur: 0.14, f, f1: f * 0.6, wave: "sin", a: 0.001, k: 22, g, y: 0.4 });
			drums.push({ v: "noise", t, dur: 0.07, k: 40, lp: 2200, hp: 200, a: 0.001, g: g * 0.6, y: 0.4, hide: true });
		}
		drums.push({ t: t0, dur: 0.55, f: 110, f1: 30, wave: "sin", a: 0.001, k: 6, g: 0.72, y: 0.1 });
		drums.push({ v: "noise", t: t0, dur: 0.7, k: 5, lp: 320, lp1: 120, a: 0.002, g: 0.38, y: 0.1 });
	}
});

return { ...P, name: "Blocks", level: 10, key: "C minor", say: "A freight train in C minor at 100 bpm: a low square bass in long notes, heavy half notes, and on each shove three or four hits a sixteenth apart landing back to front, then a big low thud.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Low square bass in long notes doubled at the octave, soft chord pad", events: bed },
		{ name: "Hat", what: "Noise hi-hat, and a faint swell warning of each shove", events: hat },
		{ name: "Drums", what: "Heavy kick and snare; each shove a cascade of hits, then a thud", events: drums },
		{ name: "Lead", what: "Pulse-wave half notes, low and heavy, with an echo", events: lead, echo: true },
	] };
});
