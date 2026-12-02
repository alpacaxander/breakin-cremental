// Level 3, "Checkerboard": the fast, dark, mechanical one. 64 bars at 164 bpm in E phrygian (white keys, home on E
// minor, with F major a half step above as its colour), eight sections of eight bars.
// The board is on and off, so the music is gated: the bass jumps in octaves on a 3+3+2 accent, the pad and the hats
// sound in blocks that swap places every bar, and the lead is short riffs with gaps instead of a tune.
Engine.register("piece", E => {
const { hz, n } = E, P = E.time(164, 64), { e8: E8, s16: S16, bar: BAR } = P;
const CH = { // the bass root and the chord's three tones around middle C, in semitones from A4
	Em: { root: -29, tones: [-17, -14, -10] }, // E2; E3 G3 B3
	F: { root: -28, tones: [-16, -12, -9] }, // the same shape a half step up: the phrygian colour
	G: { root: -26, tones: [-14, -10, -7] },
	Am: { root: -24, tones: [-12, -9, -5] },
	C: { root: -21, tones: [-17, -14, -9] }, // over E3, so only one voice moves from Em
};
const T = s => s.trim().split(/\s+/);
// The lead, one token an eighth: a note, "-" holds it, "." rests. Eight bars of eight.
// The riff: a figure on the 3+3+2 accents (bar 1), a two-note tail and a gap (bar 2), then the same a half step up.
const RIFF = T(`E5 . B4 E5 . B4 G5 -  F5 E5 . . . . . .    F5 . C5 F5 . C5 A5 -  G5 E5 . . B4 . . .
                E5 . B4 E5 . B4 G5 -  F5 E5 . D5 E5 . . .  D5 . B4 D5 . G5 B5 -  A5 . F5 . C5 - . .`);
// The same riff with a high stab answering in each gap.
const RIFF2 = T(`E5 . B4 E5 . B4 G5 -  F5 E5 . . B5 - . .    F5 . C5 F5 . C5 A5 -  G5 E5 . . E6 - . .
                 E5 . B4 E5 . B4 G5 -  F5 E5 . D5 E5 . B5 -  D5 . B4 D5 . G5 B5 -  C6 . A5 . F5 - . .`);
// The last time the figure climbs instead of turning back, and its last note (F) falls a half step into bar 1's E.
const RIFF3 = T(`E5 . B4 E5 . G5 B5 -  C6 B5 . . G5 E5 . .      F5 . C5 F5 . A5 C6 -  B5 G5 . . E6 - . .
                 E5 . B4 E5 . G5 B5 -  C6 B5 . G5 E5 . D5 E5  D5 . G5 B5 . D6 B5 -  C6 . A5 . F5 . F5 .`);
// The push: a snap up a fourth, twice, and a held top note, stepping down with the chords (Am G F Em) to land on
// the riff's tail.
const PUSH = T(`E5 A5 . E5 A5 . C6 -  D5 G5 . D5 G5 . B5 -  C5 F5 . C5 F5 . A5 -  B4 E5 . . F5 E5 . .
                E5 A5 . E5 A5 . C6 -  D5 G5 . D5 G5 . D6 -  C6 . A5 C6 . A5 F5 -  A5 . F5 . C5 . . .`);
// The second push answers itself a third higher.
const PUSH2 = T(`E5 A5 . E5 A5 . C6 -  D5 G5 . D5 G5 . B5 -  C5 F5 . C5 F5 . A5 -  G5 B5 . . E6 - . .
                 A5 C6 . A5 C6 . E6 -  G5 B5 . G5 B5 . D6 -  F5 A5 . F5 A5 . C6 -  A5 . F5 . C5 F5 . .`);
// The contrast: long high notes in a slow arch (B, C, E, A), each reached by a two-note pickup.
const HOLD = T(`B5 - - - - - - -  - . . . . . G5 A5  C6 - - - - - - -  - . . . . . C6 D6
                E6 - - - - - - -  - . . . . . D6 C6  A5 - - - - - - -  - . . . F5 A5 C6 .`);
// The thin section: a call up a fifth, answered by the riff's two-note tail (the step above the root, then the
// root), then the same a half step up; the last bar climbs back in.
const GAP = T(`E5 B5 - - . . . .    . . . . F5 E5 . .  F5 C6 - - . . . .    . . . . G5 F5 . .
               E5 B5 - - . . G5 E5  . . . . B4 E5 . .  F5 C6 - - . . A5 F5  G5 . B5 . D6 - . .`);
const A_CH = "Em Em F Em Em Em G F", B_CH = "Am G F Em Am G F F";
const SECTIONS = [
	{ name: "Gate", kind: "gate", chords: A_CH, lead: RIFF },
	{ name: "Gate 2", kind: "gate", chords: A_CH, lead: RIFF2 },
	{ name: "Push", kind: "push", chords: B_CH, lead: PUSH },
	{ name: "Hold", kind: "hold", chords: "Em Em C C Am Am F F", lead: HOLD },
	{ name: "Gate", kind: "gate", chords: A_CH, lead: RIFF, thick: true },
	{ name: "Gap", kind: "gap", chords: "Em Em F F Em Em F G", lead: GAP },
	{ name: "Push 2", kind: "push", chords: B_CH, lead: PUSH2 },
	{ name: "Gate 3", kind: "gate", chords: A_CH, lead: RIFF3 },
];
// The bass: semitones above the root for each eighth ("." rests, "-" holds), by the bar's place in its pair.
// The root lands on eighths 0, 3 and 6 (3+3+2) and the octave jumps in around it.
const BASS = {
	gate: ["0 . 12 0 . 12 0 12", "0 . 12 0 . 12 7 12"], // gated: a rest after the first two accents
	push: ["0 12 . 0 12 . 0 12", "0 12 . 0 12 . 0 12"], // the lead's snap rhythm, in step with it
	hold: ["0 12 12 0 12 12 0 12", "0 12 12 0 12 12 7 12"], // the busier bed: every eighth
	gap: ["0 - - 0 - - 0 -", "0 - - 0 - - 0 -"], // the accents alone, held
};
// The pad's gate: which of the chord's tones are struck on eighth e of bar b. Two eighths on, two off, and the
// blocks swap places every bar, like the squares of the board.
const board = (e, b, tones) => ((e >> 1) + b) % 2 ? [] : tones;
const STAB = { gate: board, push: board, gap: () => [],
	hold: (e, b, tones) => e % 2 ? tones.slice(2) : tones.slice(0, 2) }; // busier: the chord rocks on every eighth
const BEAT = [0.5, 0.2, 0.36, 0.2];
const HAT = { // gain of sixteenth s in bar b: blocks of hats, on where the pad's gate is off
	gate: (s, b) => ((s >> 2) + b) % 2 ? BEAT[s % 4] : 0, // a beat on, a beat off
	push: (s, b) => ((s >> 1) + b) % 2 ? 0 : [0.5, 0.24][s % 2], // half a beat on, half off: twice as fast
	hold: s => s % 4 === 2 ? 0.5 : s % 4 === 0 ? 0.22 : 0, // steady eighths, under the long notes
	gap: (s, b) => (s >> 2) === (b % 2 ? 3 : 1) ? BEAT[s % 4] * 0.8 : 0, // one block a bar
};
const KICK = { gate: [0, 6, 8, 14], push: [0, 4, 8, 12, 14], hold: [0, 6, 12], gap: [0, 6] }; // sixteenths
const SNARE = { gate: [4, 12], push: [4, 12], hold: [8], gap: [] }; // hold is half time
const FILL = [8, 11, 14, 15]; // the last bar of a section: the bass's 3+3+2 at twice the speed

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind, tok = sec.lead;
	if (tok.length !== 64 || chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (let i = 0; i < 64;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		let len = 1;
		while (i + len < 64 && tok[i + len] === "-") len++;
		// Every note stops 0.3 of an eighth early, long or short: the gate that makes the riffs terse.
		const p = n(tok[i]), dur = (len - 0.3) * E8, t = T0 + i * E8;
		if (Number.isNaN(p)) throw new Error("bad note " + tok[i]);
		lead.push({ t, dur, f: hz(p), n: p, duty: sec.thick ? 0.5 : 0.25, dc: true, k: 1.2 / dur, vib: len >= 3 ? 0.005 : 0, lp: 6000, g: 0.3 });
		// The thick section doubles the lead an octave down, to leave the highs to the heat layers. `ghost` tells a heat
		// version that this is not a note of the tune.
		if (sec.thick) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, k: 1.2 / dur, lp: 6000, g: 0.1, wt: 0.5, ghost: true });
		i += len;
	}
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, fill = b === 7;
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones, kind, kicks: KICK[kind] });
		const pat = T(BASS[kind][b % 2]);
		for (let e = 0; e < 8; e++) {
			if (pat[e] === "." || pat[e] === "-") continue;
			let len = 1;
			while (e + len < 8 && pat[e + len] === "-") len++;
			const up = +pat[e], p = ch.root + up;
			// The octave is softer than the root, so the 3+3+2 is heard as an accent. A held note rings longer, so it is
			// softer too: the thin section's bed must not be the loudest.
			bed.push({ t: t0 + e * E8, dur: len * E8 * 0.9, f: hz(p), n: p, wave: "tri", k: len > 1 ? 1.5 : 3, g: up === 12 ? 0.34 : len > 1 ? 0.4 : 0.5 });
		}
		// The pad: a quiet wash for the whole bar, and the gate's soft stabs over it.
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.05, k: 0.5, lp: 1500, g: 0.07, thin: true, wt: 0.5 });
		for (let e = 0; e < 8; e++) for (const p of STAB[kind](e, b, ch.tones)) bed.push({ t: t0 + e * E8, dur: E8 * 0.8, f: hz(p), n: p, wave: "tri", a: 0.008, k: 6, lp: 1500, g: 0.1, thin: true, wt: 0.8 });
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * S16, g = HAT[kind](s, b);
			if (s === 14 && b % 4 === 3 && kind !== "gap") hat.push({ v: "noise", t, dur: 0.18, k: 18, lp: 12000, hp: 5000, a: 0.001, g: 0.4, y: 0.5 });
			else if (g) hat.push({ v: "noise", t, dur: 0.04, lp: 12000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.5) });
		}
		if (b === 0 && kind !== "gap") drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.15, y: 0.85, wt: 0.5 });
		// The kick is a little longer and lower than the first piece's, and there are more of them: this level's drive.
		// The pickup on sixteenth 14 is softer.
		for (const s of KICK[kind]) if (!(fill && s >= 8)) drums.push({ t: t0 + s * S16, dur: 0.18, f: 150, f1: 42, wave: "sin", a: 0.001, k: 20, g: s === 14 ? 0.36 : 0.5, y: 0.15 });
		const hits = fill ? SNARE[kind].filter(s => s < 8).concat(FILL) : SNARE[kind];
		for (const s of hits) {
			const t = t0 + s * S16, g = fill && s >= 8 ? 0.55 + (s - 8) * 0.065 : 1; // the fill grows into the next section
			drums.push({ v: "noise", t, dur: 0.13, k: 30, lp: 7000, hp: 1200, a: 0.001, g: 0.35 * g, y: 0.85 });
			drums.push({ t, dur: 0.08, f: 210, f1: 140, wave: "tri", k: 40, g: 0.3 * g, hide: true });
		}
	}
});

return { ...P, name: "Checkerboard", level: 3, say: "Machine: E phrygian at 164 bpm. An octave bass on a 3+3+2 accent, pad and hats gated in blocks that swap every bar, terse riffs with gaps, one section of long notes.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass in octaves on 3+3+2, gated pad", events: bed },
		{ name: "Hat", what: "Noise hi-hat in on and off blocks", events: hat },
		{ name: "Drums", what: "Driving kick, snare, a 3+3+2 fill, a crash on a new section", events: drums },
		{ name: "Lead", what: "Pulse riffs with gaps and an echo, one section of long notes", events: lead, echo: true },
	] };
});
