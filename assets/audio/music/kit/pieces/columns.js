// Level 1, "Columns": a march in C major at 132 bpm, 48 bars in six sections of eight.
// Everything lands on the beat, as the level's columns do: the bass walks a note a beat, the drums are a plain backbeat
// and the tune moves in quarters and halves. The tune rests for whole bars, because this is the level where a new
// player is still learning what the game's own sounds mean.
Engine.register("piece", E => {
const { hz, n } = E, P = E.time(132, 48), { beat: BEAT, e8: E8, s16: S16, bar: BAR } = P;
const CH = { // the bass root and the pad's three tones around middle C, in semitones from A4; each chord's tones step to the next chord's
	C: { root: -21, tones: [-14, -9, -5] },
	F: { root: -28, tones: [-12, -9, -4] },
	G: { root: -26, tones: [-14, -10, -7] },
	Am: { root: -24, tones: [-12, -9, -5] },
	Em: { root: -17, tones: [-14, -10, -5] },
	Dm: { root: -19, tones: [-12, -7, -4] },
};
const T = s => s.trim().split(/\s+/);

// The lead, one token an eighth: a note, "-" holds it, "." rests. Eight bars of eight.
// The hook is "do mi sol, la sol fa": the C chord climbed a note a beat, then a step down onto F. Its second phrase
// answers from the top (C6) and walks down to D over G, and a G4 on the last beat picks the hook up again.
const MARCH = T(`C5 - E5 - G5 - - -  . . . . A5 - G5 -  F5 - - - . . . .  . . . . . . G4 -
                 C5 - E5 - G5 - - -  . . . . C6 - A5 -  G5 - F5 - . . . .  D5 - - - . . G4 -`);
// The variation: the hook's first note becomes a drum cadence (long, short short, long, long), the second phrase starts
// it a third higher, and the last beat steps up a fourth into A minor as the G4 does into C.
const STEP = T(`C5 - C5 C5 E5 - G5 -  . . . . A5 - G5 -  F5 - - - . . . .  . . . . . . G4 -
                E5 - E5 E5 G5 - C6 -  . . . . A5 - G5 -  F5 - E5 - . . . .  D5 - - - . . E5 -`);
// The shade: half notes falling a fourth, then the same a third lower, answered by the hook's climb in D minor.
// Its last two bars are left to the bass and the drum roll.
const SHADE = T(`A5 - - - E5 - - -  G5 - - - . . . .  F5 - - - C5 - - -  E5 - - - . . . .
                 D5 - F5 - A5 - - -  - - . . . . . .  . . . . . . . .  . . . . . . G4 -`);
const PARADE = MARCH.slice(0, 56).concat(T("D5 - - - . . . ."));
// The thin section: the hook's tail (la, sol fa) at half speed, a note every other bar, coming to rest on E over C.
const EASE = T(`A5 - - - - - . .  . . . . . . . .  G5 - - - F5 - - -  . . . . . . . .
                D5 - - - - - . .  . . . . . . . .  E5 - - - - - . .  . . . . . . . .`);
// The closing strain: the hook's climb moved up onto F, closing high on C6, then coming down "mi, re" with the G4
// that leads back to bar 1.
const HOME = T(`F5 - A5 - C6 - - -  . . . . D6 - B5 -  C6 - - - . . . .  . . . . . . . .
                F5 - A5 - C6 - - -  . . . . B5 - G5 -  E5 - - - . . . .  D5 - - - . . G4 -`);

// The bass, one token a beat. Beat 1 is always the chord's root (the code below checks it). The other beats are chord
// tones or steps between them, and beat 4 steps into the next bar's root wherever it can. Two bars walk a scale
// straight through beat 3: bar 2 of WALK_A down from C to F, and the last bar of the piece up from G to C.
const WALK_A = T(`C3 E3 G3 E3  C3 B2 A2 G2  F2 A2 C3 A2  G2 B2 D3 B2
                  C3 G2 C3 B2  A2 C3 A2 G2  F2 A2 C3 A2  G2 B2 D3 B2`);
const WALK_B = T(`A2 C3 E3 D3  E3 B2 G2 E2  F2 G2 A2 B2  C3 E3 G3 E3
                  D3 E3 F3 G3  A3 E3 C3 A2  G2 B2 D3 F3  G3 F3 D3 B2`);
const WALK_EASE = T(`A2 - E3 -  A2 - C3 -  F2 - C3 -  F2 - A2 -
                     G2 - D3 -  G2 - B2 -  C3 - E3 -  C3 - G2 -`);
const WALK_HOME = T(`F2 A2 C3 A2  G2 B2 D3 B2  C3 E3 C3 B2  A2 C3 A2 G2
                     F2 A2 C3 A2  G2 B2 D3 B2  C3 E3 C3 A2  G2 G2 A2 B2`);

const A_CH = "C C F G C Am F G";
// `kind` picks the hat and drum patterns. `thick` doubles the lead an octave below, as a band does.
const SECTIONS = [
	{ name: "March", kind: "a", chords: A_CH, lead: MARCH, bass: WALK_A },
	{ name: "Step", kind: "a", chords: A_CH, lead: STEP, bass: WALK_A },
	{ name: "Shade", kind: "b", chords: "Am Em F C Dm Am G G", lead: SHADE, bass: WALK_B },
	{ name: "Parade", kind: "full", chords: A_CH, lead: PARADE, bass: WALK_A, thick: true },
	{ name: "At ease", kind: "calm", chords: "Am Am F F G G C C", lead: EASE, bass: WALK_EASE },
	{ name: "Home", kind: "full", chords: "F G C Am F G C G", lead: HOME, bass: WALK_HOME, thick: true },
];
// Hats: the gain of each sixteenth. The beat is the loud one, not the "and", so that it marches instead of dancing.
const HAT = {
	a: s => s % 4 === 0 ? 0.5 : s % 4 === 2 ? 0.22 : 0,
	b: s => s % 4 === 0 ? 0.4 : 0,
	full: s => s % 4 === 0 ? 0.5 : s % 4 === 2 ? 0.3 : 0,
	calm: s => s % 8 === 4 ? 0.35 : 0,
};
const KICK = { a: [0, 8], b: [0, 8], full: [0, 4, 8, 12], calm: [0] }; // in sixteenths
const SNARE = { a: [4, 12], b: [4, 12], full: [4, 12], calm: [8] };
const SNARE_G = { a: 1, b: 0.7, full: 1, calm: 0.6 };
const ACCENT = [0.5, 0.4, 0.45, 0.4]; // the bass by beat: left, right, left, right
const GATE = 0.86; // the share of its slot a lead note sounds for: a little detached

// Text to notes: where each one starts and how many steps it lasts.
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

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind;
	if (chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (const x of read(sec.lead, 64, sec.name + "'s lead")) {
		const t = T0 + x.at * E8, dur = x.len * E8 * GATE;
		lead.push({ t, dur, f: hz(x.p), n: x.p, duty: 0.25, dc: true, k: 1.2 / dur, vib: x.len >= 3 ? 0.005 : 0, lp: 7000, g: 0.26 });
		// `ghost` tells a heat version that this is not a note of the tune. It sits under the tune, below the brick break's band.
		if (sec.thick) lead.push({ t, dur, f: hz(x.p - 12), n: x.p - 12, duty: 0.5, k: 1.2 / dur, lp: 3000, g: 0.08, thin: true, wt: 0.4, ghost: true });
	}
	for (const x of read(sec.bass, 32, sec.name + "'s bass")) {
		if (x.at % 4 === 0 && (x.p - CH[chords[x.at / 4]].root) % 12) throw new Error(`${sec.name}'s bass: bar ${x.at / 4 + 1} does not start on its root`);
		bed.push({ t: T0 + x.at * BEAT, dur: x.len * BEAT * 0.9, f: hz(x.p), n: x.p, wave: "tri", k: x.len > 1 ? 1.2 : 1.8, g: ACCENT[x.at % 4] });
	}
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, fill = b === 7;
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones, kind, kicks: KICK[kind] });
		// The pad: the chord swelling in over each bar, soft enough to sit behind the bass.
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.12, k: 0.4, lp: 1500, g: 0.13, thin: true, wt: 0.6 });
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * S16, g = HAT[kind](s);
			// An open hat on the last beat of every fourth bar marks the phrase.
			if (s === 12 && b % 4 === 3 && kind !== "calm") hat.push({ v: "noise", t, dur: 0.18, k: 18, lp: 12000, hp: 5000, a: 0.001, g: 0.4, y: 0.5 });
			else if (g) hat.push({ v: "noise", t, dur: 0.04, lp: 12000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.5) });
		}
		if (b === 0 && kind !== "calm" && kind !== "b") drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.16, y: 0.85, wt: 0.5 });
		for (const s of KICK[kind]) if (!(fill && s >= 12)) drums.push({ t: t0 + s * S16, dur: 0.16, f: 160, f1: 45, wave: "sin", a: 0.001, k: 22, g: s % 8 === 4 ? 0.3 : 0.45, y: 0.15 }); // a kick under the snare is softer
		// Each section ends on a snare roll through its last beat (two taps in the thin one); the fourth bar gets one tap before the bar line.
		const hits = fill ? (kind === "calm" ? [8, 12, 14] : [4, 12, 13, 14, 15]) : b === 3 && kind !== "calm" ? SNARE[kind].concat(14) : SNARE[kind];
		for (const s of hits) {
			const t = t0 + s * S16, g = SNARE_G[kind] * (fill && s >= 12 ? 0.5 + (s - 12) * 0.17 : s === 14 ? 0.5 : 1);
			drums.push({ v: "noise", t, dur: 0.13, k: 30, lp: 8000, hp: 1500, a: 0.001, g: 0.35 * g, y: 0.85 });
			drums.push({ t, dur: 0.08, f: 230, f1: 150, wave: "tri", k: 40, g: 0.3 * g, hide: true });
		}
	}
});

return { ...P, name: "Columns", level: 1, say: "A march in C major at 132 bpm: a bass that walks on every beat, a plain backbeat and one climbing hook, do mi sol, with whole bars of rest.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass walking on every beat, soft chord pad", events: bed },
		{ name: "Hat", what: "Noise hi-hat, loudest on the beat", events: hat },
		{ name: "Drums", what: "Kick, backbeat snare, a roll into each section", events: drums },
		{ name: "Lead", what: "Pulse-wave melody with an echo", events: lead, echo: true },
	] };
});
