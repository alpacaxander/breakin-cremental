// "Pairs", the music of level 2: a duet. 64 bars at 148 bpm in D dorian (white keys, home on D minor, with the bright
// G major chord as its colour), eight sections of eight bars. Everything comes in twos: the lead is two voices, one
// calling and one answering; the bass leaps in octaves; the kick, the hats and the chord stabs fall in pairs.
Engine.register("piece", E => {
const { hz, n } = E, P = E.time(148, 64), { e8: E8, s16: S16, bar: BAR } = P;
const CH = { // the bass root and the chord's three tones around middle C, in semitones from A4
	Dm: { root: -31, tones: [-16, -12, -7] },
	G: { root: -26, tones: [-14, -10, -7] },
	F: { root: -28, tones: [-16, -12, -9] },
	C: { root: -21, tones: [-14, -9, -5] },
	Am: { root: -24, tones: [-12, -9, -5] },
};
const T = s => s.trim().split(/\s+/);

// THE LEAD, as two lines of text for each section: the calling voice and the answering voice. One token an eighth:
// a note, "-" holds it, "." rests. Eight bars of eight.
// The theme: a three-note call that bounces up on D minor and falls back on G (its B is the dorian colour), and after
// each call the answer repeats the call's last two notes an octave down, starting off the beat.
const THEME = T(`D5 . A5 D6 . . . .  C6 . B5 G5 . . . .  D5 . A5 D6 . . . .  E6 . D6 B5 . . . .
                 F5 . A5 C6 . . . .  E6 . C6 G5 . . . .  F5 . A5 D6 . . . .  B5 . A5 G5 . . . .`);
const ECHO = T(`. . . . . A4 D5 -  . . . . . B4 G4 -  . . . . . A4 D5 -  . . . . . D5 B4 -
                . . . . . A4 C5 -  . . . . . C5 G4 -  . . . . . A4 D5 -  . . . . . G4 B4 D5`);
// The reply: the call runs up to its top note and its second half turns over; the answer grows to three notes of its
// own, going the way the call went and then against it.
const THEME2 = T(`D5 F5 A5 D6 . . . .  C6 . B5 G5 . . . .  D5 F5 A5 D6 . . . .  E6 . D6 B5 . . . .
                  C6 . A5 F5 . . . .  G5 . C6 E6 . . . .  D6 . A5 F5 . . . .  G5 . B5 D6 - - . .`);
const REPLY = T(`. . . . . A4 D5 F5  . . . . . D5 B4 G4  . . . . . A4 D5 F5  . . . . . G5 D5 B4
                 . . . . . A4 C5 F5  . . . . . E5 C5 G4  . . . . . D5 F5 A5  . . . . . . B4 D5`);
// The lift (F, G, home: the dorian way up to D minor): the call slows to two long notes a bar, the second pushed
// ahead of beat 3, and climbs for three bars; the answer is a pair of eighths at the end of the bar that leads to the
// call's next note, and in the fourth bar the call falls silent and the answer takes the whole bar.
const LIFT = T(`A5 - . C6 - . . .  B5 - . D6 - . . .  D6 - . A5 - . F5 .  . . . . . . . .
                A5 - . C6 - . . .  B5 - . D6 - . . .  E6 - . C6 - . A5 .  B5 - . D6 - - . .`);
const STEP = T(`. . . . . . C5 A4  . . . . . . B4 C5  . . . . . . . .  D5 - . A4 - . F5 G5
                . . . . . . C5 A4  . . . . . . B4 D5  . . . . . . . .  . . . . . . G4 B4`);
const LIFT2 = T(`A5 - . C6 - . . .  B5 - . D6 - . . .  D6 - . F5 - . A5 .  . . . . . . . .
                 C6 - . A5 - . . .  D6 - . B5 - . . .  C6 - . E6 - . C6 .  D6 - . B5 - - . .`);
const STEP2 = T(`. . . . . . C5 A4  . . . . . . B4 C5  . . . . . . . .  A4 - . D5 - . A4 B4
                 . . . . . . A4 C5  . . . . . . D5 B4  . . . . . . . .  . . . . . . G4 B4`);
// The chase (chords stepping down from A minor to home): the call walks down the scale on the beats and the answer
// copies each note an octave below on the offbeat, like a ball bouncing between two walls. Every fourth bar they
// climb back together.
const CHASE = T(`E6 . D6 . C6 . . .  D6 . C6 . B5 . . .  A5 . G5 . F5 . . .  D5 . F5 . A5 . D6 -
                 C6 . D6 . E6 . . .  D6 . C6 . B5 . . .  C6 . B5 . A5 . . .  B5 . D6 . G5 . . .`);
const BOUNCE = T(`. E5 . D5 . C5 . .  . D5 . C5 . B4 . .  . A4 . G4 . F4 . .  . A4 . D5 . F5 . .
                  . C5 . D5 . E5 . .  . D5 . C5 . B4 . .  . C5 . B4 . A4 . .  . B4 . D5 . G4 . .`);
// The last section leaps where the first one walked, and ends on the answer running up A B C into the D that opens
// the theme.
const CHASE2 = T(`E6 . D6 . C6 . . .  D6 . C6 . B5 . . .  A5 . G5 . F5 . . .  D5 . F5 . A5 . D6 -
                  A5 . C6 . E6 . . .  D6 . B5 . G5 . . .  F5 . A5 . C6 . . .  D6 . B5 . . . . .`);
const BOUNCE2 = T(`. E5 . D5 . C5 . .  . D5 . C5 . B4 . .  . A4 . G4 . F4 . .  . A4 . D5 . F5 . .
                   . A4 . C5 . E5 . .  . D5 . B4 . G4 . .  . F4 . A4 . C5 . .  . D5 . B4 . A4 B4 C5`);
// The aside: the section that thins out. One voice says two notes, then waits a bar while the other turns them round.
const ASK = T(`D5 - . A5 - . . .  . . . . . . . .  B5 - . G5 - . . .  . . . . . . . .
               A5 - . C6 - . . .  . . . . . . . .  G5 - . E6 - - - .  . . . . . . . .`);
const TURN = T(`. . . . . . . .  . . A4 - . D5 - .  . . . . . . . .  . . G4 - . B4 - .
                . . . . . . . .  . . C5 - . A4 - .  . . . . . . . .  . . E5 - . G5 - .`);

// The chords stay round D minor so the piece is never taken for C major: the theme and the aside start on it, the
// lift climbs to it (F, G, D minor) and the chase steps down to it (A minor, G, F, D minor). C major is rare.
const A_CH = "Dm G Dm G F C Dm G", B_CH = "F G Dm Dm F G Am G", C_CH = "Am G F Dm Am G F G";
const SECTIONS = [
	{ name: "Call", kind: "a", chords: A_CH, call: THEME, answer: ECHO },
	{ name: "Reply", kind: "a", chords: A_CH, call: THEME2, answer: REPLY },
	{ name: "Skip", kind: "b", chords: B_CH, call: LIFT, answer: STEP },
	{ name: "Chase", kind: "c", chords: C_CH, call: CHASE, answer: BOUNCE },
	{ name: "Aside", kind: "calm", chords: "Dm Dm G G F F C C", call: ASK, answer: TURN },
	{ name: "Call 2", kind: "a", chords: A_CH, call: THEME, answer: ECHO, thick: true },
	{ name: "Skip 2", kind: "b", chords: B_CH, call: LIFT2, answer: STEP2 },
	{ name: "Chase 2", kind: "c", chords: C_CH, call: CHASE2, answer: BOUNCE2 },
];

// THE BASS, one token an eighth: semitones above the chord's root, "-" holds, "." rests. Two bars for each kind of
// section; the second ends on the fifth to turn round. It leaps an octave and the leap lands off the beat.
const BASS = {
	a: ["0 - . 12 . 0 12 .", "0 - . 12 . 0 12 7"],       // low, the octave ahead of beat 3, then a quick low-high pair
	b: ["0 12 . 0 12 . 0 12", "0 12 . 0 12 . 7 12"],     // low-high pairs in threes and a two: 3 + 3 + 2
	c: ["0 - . 12 . 12 0 .", "0 - . 12 . 12 0 7"],       // the octave twice off the beat, under the chase
	calm: ["0 - - - . 12 - .", "0 - - - . 12 - ."],      // one long low note and its octave, off the beat
};
// Soft chord stabs in the bed, by eighth: ahead of beat 3 and ahead of the next bar, where the bass and the call push.
const STAB = { a: [3, 7], b: [3, 7], c: [3, 7], calm: [3] };
// The hat: gain of each sixteenth. Always on the offbeat, and some offbeats get a quiet second tick, so hats pair too.
const HAT = {
	a: s => s % 4 === 2 ? 0.5 : s % 8 === 3 ? 0.2 : 0,
	b: s => [0.14, 0, 0.5, 0.22][s % 4],
	c: s => s % 4 === 2 ? 0.5 : s % 8 === 7 ? 0.2 : s % 8 === 0 ? 0.16 : 0,
	calm: s => s % 4 === 2 ? 0.32 : 0,
};
// Drums by sixteenth. The kick comes as a pair (two eighths, "boom-boom") before the snare; `reply` is where the
// snare answers itself, quieter, on every second bar. The calm kind keeps one kick, a late one and a soft snare.
const DRUM = {
	a: { kick: [0, 2, 10], snare: [4, 12], reply: [14] },
	b: { kick: [0, 2, 8, 10], snare: [4, 12], reply: [7, 14] },
	c: { kick: [0, 7, 8, 15], snare: [4, 12], reply: [13] }, // the pair closes up to a sixteenth: a gallop under the chase
	calm: { kick: [0, 10], snare: [12], reply: [] },
};
const FILL = [[4, 1], [11, 0.55], [12, 0.7], [14, 0.85], [15, 1]]; // a section's last bar: the snare in two pairs, growing

const bed = [], hat = [], drums = [], lead = [], chart = [];
// Turns one line of lead text into notes. A single eighth is cut short so it bounces; a held note sings.
function voice(tok, T0, sec, answer) {
	if (tok.length !== 64) throw new Error("section " + sec.name + " is not eight bars");
	for (let i = 0; i < 64;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		let len = 1;
		while (i + len < 64 && tok[i + len] === "-") len++;
		const p = n(tok[i]), dur = (len - 0.3) * E8, t = T0 + i * E8;
		if (Number.isNaN(p)) throw new Error("bad note " + tok[i]);
		// The answering voice is a narrower pulse and quieter, so the two can be told apart inside one stem.
		if (answer) lead.push({ t, dur, f: hz(p), n: p, duty: 0.125, dc: true, k: 1.2 / dur, vib: len >= 3 ? 0.005 : 0, lp: 7000, g: 0.23, wt: 0.6 });
		else lead.push({ t, dur, f: hz(p), n: p, duty: sec.thick ? 0.5 : 0.25, dc: true, k: 1.2 / dur, vib: len >= 3 ? 0.005 : 0, lp: 7000, g: 0.3 });
		// The thick section doubles the call an octave down. `ghost` tells a heat version that this is not a note of the tune.
		if (sec.thick && !answer) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, k: 1.2 / dur, lp: 5000, g: 0.1, wt: 0.4, ghost: true });
		i += len;
	}
}

SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind, calm = kind === "calm", D = DRUM[kind];
	if (chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	voice(sec.call, T0, sec, false);
	voice(sec.answer, T0, sec, true);
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, fill = b === 7;
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones, kind, kicks: D.kick });
		// The bed: the bass, a soft pad held for the bar, and the stabs an octave over the pad.
		const pat = T(BASS[kind][b % 2]);
		for (let e = 0; e < 8; e++) {
			if (pat[e] === "." || pat[e] === "-") continue;
			let len = 1;
			while (e + len < 8 && pat[e + len] === "-") len++;
			const p = ch.root + +pat[e];
			// The upper octave is a little quieter: it is heard more easily than the low note, and the stabs land with it.
			bed.push({ t: t0 + e * E8, dur: len * E8 * 0.9, f: hz(p), n: p, wave: "tri", k: len > 1 ? 1.5 : 3, g: +pat[e] < 12 ? 0.5 : 0.42 });
		}
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.05, k: 0.5, lp: 1500, g: 0.12, thin: true, wt: 0.6 });
		for (const e of STAB[kind]) for (const p of ch.tones) bed.push({ t: t0 + e * E8, dur: E8 * 0.9, f: hz(p + 12), n: p + 12, wave: "tri", a: 0.004, k: 9, lp: 2500, g: 0.07, thin: true, wt: 0.4 });
		// The hat, with an open one ahead of every fourth bar line.
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * S16, g = HAT[kind](s);
			if (s === 14 && b % 4 === 3 && !calm) hat.push({ v: "noise", t, dur: 0.18, k: 18, lp: 12000, hp: 5000, a: 0.001, g: 0.4, y: 0.5 });
			else if (g) hat.push({ v: "noise", t, dur: 0.04, lp: 12000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.5) });
		}
		// Drums: a crash on a new section, the kick, and the snare with its replies or the fill.
		if (b === 0 && !calm) drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.18, y: 0.85, wt: 0.5 });
		for (const s of D.kick) if (!(fill && s >= 12)) drums.push({ t: t0 + s * S16, dur: 0.16, f: 160, f1: 45, wave: "sin", a: 0.001, k: 22, g: 0.45, y: 0.15 });
		const hits = fill ? (calm ? FILL.slice(2).map(([s, g]) => [s, g * 0.8]) : FILL) : D.snare.map(s => [s, calm ? 0.6 : 1]).concat(b % 2 ? D.reply.map(s => [s, 0.5]) : []);
		for (const [s, g] of hits) {
			const t = t0 + s * S16;
			drums.push({ v: "noise", t, dur: 0.13, k: 30, lp: 8000, hp: 1500, a: 0.001, g: 0.35 * g, y: 0.85, wt: Math.max(0.5, g) });
			drums.push({ t, dur: 0.08, f: 230, f1: 150, wave: "tri", k: 40, g: 0.3 * g, hide: true });
		}
	}
});

return { ...P, name: "Pairs", level: 2, say: "A duet in D dorian at 148 bpm: one voice calls, a quieter one answers an octave below, over a bass that leaps in octaves and lands off the beat.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass in octave leaps, soft pad, offbeat chord stabs", events: bed },
		{ name: "Hat", what: "Offbeat noise hi-hat with a quiet second tick", events: hat },
		{ name: "Drums", what: "Kick in pairs, a snare that answers itself, a crash", events: drums },
		{ name: "Lead", what: "Two pulse voices, a call and its answer, with an echo", events: lead, echo: true },
	] };
});
