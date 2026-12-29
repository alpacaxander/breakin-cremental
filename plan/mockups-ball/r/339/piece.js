// 339: "Billiards", a version of Jostle's music (level 10). 64 bars at 150 bpm in F major, eight sections of eight bars.
// Bouncy: a note struck and left to bounce to rest, each repeat sooner and quieter, as a knocked crate slows by
// friction. The lead, the bass and the knocks (short triangle thuds) all bounce, each at its own place in the bar.
Engine.register("piece", E => {
const { hz } = E, P = E.time(150, 64), { e8: E8, s16: S16, bar: BAR } = P;
// Notes with flats: "Bb5" is B5 a semitone down. A "~" after a note makes it bounce over its held length.
const N = s => { const m = /^([A-G])(b?)(\d)~?$/.exec(s); if (!m) throw new Error("bad note " + s); return E.n(m[1] + m[3]) - (m[2] ? 1 : 0); };
const CH = { // the bass root and the chord's tones around middle C, in semitones from A4
	F: { root: -28, tones: [-16, -12, -9] },
	C: { root: -21, tones: [-14, -9, -5] },
	C7: { root: -21, tones: [-14, -11, -9, -5] },
	Dm: { root: -31, tones: [-16, -12, -7] },
	Bb: { root: -23, tones: [-16, -11, -7] },
	Gm: { root: -26, tones: [-14, -11, -7] },
	Am: { root: -24, tones: [-12, -9, -5] },
};
const T = s => s.trim().split(/\s+/);

// A bounce: a strike at t, then repeats over `span` seconds, each gap 0.65 of the last and each 0.68 as loud.
// Returns [t, dur, gain share] for each hit.
function bounce(t, span) {
	const hits = [];
	let gap = span * 0.4, at = 0, g = 1;
	while (at < span * 0.95 && gap > 0.025) { hits.push([t + at, Math.min(gap * 0.9, at ? 0.15 : gap * 0.9), g]); at += gap; gap *= 0.65; g *= 0.68; }
	return hits;
}

// THE LEAD, one token an eighth: a note, "-" holds it, "." rests. Eight bars of eight.
// The theme: a leap up the chord whose top note is struck and bounces to rest, then a run back down; a step higher
// every other bar, as a crate is knocked on into the next.
const BREAK = T(`C5 . F5 A5 C6~ - - -  . . G5 . E5 G5 C6 .  D5 . F5 A5 D6~ - - -  . . D6 . Bb5 . F5 .
                 C5 . F5 A5 C6~ - - -  . . Bb5 . G5 Bb5 D6 .  C6 . G5 . E5~ - - -  . . G5 . Bb5 . E5 .`);
// The rack: the same climb, but now the low note bounces first and the top note runs.
const RACK = T(`C5~ - - - F5 A5 C6 .  C6 . G5 . E5 . G5 .  D5~ - - - F5 A5 D6 .  D6 . Bb5 . F5 . D5 .
                C5~ - - - F5 A5 C6 .  D6 . Bb5 . G5 . D5 .  E5 . G5 . C6~ - - -  Bb5 . G5 . E5 . C5 .`);
// English (spin): the line turns up the chord and back, a crate spinning, and every fourth bar lets a note bounce out.
const ENGLISH = T(`D5 F5 Bb5 F5 D5 . . .  E5 G5 C6 G5 E5 . . .  C5 E5 A5 E5 C5 . A4 .  D5~ - - - - - . .
                   D5 G5 Bb5 G5 D5 . . .  F5 Bb5 D6 Bb5 F5 . . .  G5 C6 E6 C6 G5 . E5 .  G5~ - - - - - - .`);
// Carom: three notes a bar on a 3 + 3 + 2, thrown from cushion to cushion; every fourth bar one bounces.
const CAROM = T(`A5 . . D5 . . F5 .  E5 . . A5 . . C6 .  D6 . . F5 . . Bb5 .  A5~ - - - C5 . F5 .
                 Bb5 . . D5 . . G5 .  C6 . . E5 . . A5 .  D6 . . Bb5 . . F5 .  E5~ - - - G5 . C6 .`);
// Felt: the thin section. One note every two bars, bouncing for a whole bar, then nothing.
const FELT = T(`C6~ - - - - - - -  . . . . . . . .  D6~ - - - - - - -  . . . . . . . .
                A5~ - - - - - - -  . . . . . . . .  G5~ - - - - - - -  . . . . G5 . E5 .`);
// The kiss: English turned over, each spin down the chord and back.
const KISS = T(`Bb5 F5 D5 F5 Bb5 . . .  C6 G5 E5 G5 C6 . . .  A5 E5 C5 E5 A5 . C6 .  D6~ - - - - - . .
                Bb5 G5 D5 G5 Bb5 . . .  D6 Bb5 F5 Bb5 D6 . . .  C6 G5 E5 G5 C6 . G5 .  E5~ - - - - - - .`);
// The pocket: the carom falling down its chords, and the last bar's E bounces down into the theme's C.
const POCKET = T(`A5 . . F5 . . D5 .  C6 . . A5 . . E5 .  Bb5 . . F5 . . D5 .  C6~ - - - A5 . F5 .
                  D6 . . Bb5 . . G5 .  E5 . . A5 . . C6 .  D6 . . Bb5 . . F5 .  Bb5 . G5 . E5~ - - -`);

const A_CH = "F C Dm Bb F Gm C C7", B_CH = "Bb C Am Dm Gm Bb C C", C_CH = "Dm Am Bb F Gm Am Bb C";
const SECTIONS = [
	{ name: "Break", kind: "a", chords: A_CH, lead: BREAK },
	{ name: "Rack", kind: "a", chords: A_CH, lead: RACK },
	{ name: "English", kind: "b", chords: B_CH, lead: ENGLISH },
	{ name: "Carom", kind: "c", chords: C_CH, lead: CAROM },
	{ name: "Felt", kind: "calm", chords: "F F Bb Bb Dm Dm C C", lead: FELT },
	{ name: "Break 2", kind: "a", chords: A_CH, lead: BREAK, thick: true },
	{ name: "Kiss", kind: "b", chords: B_CH, lead: KISS },
	{ name: "Pocket", kind: "c", chords: "Dm Am Bb F Gm Am Bb C7", lead: POCKET },
];

// THE BASS, one token an eighth: semitones above the chord's root, "~" bounces, "-" holds, "." rests. Two bars for
// each kind; the second lets a note bounce, so the bed alone keeps the piece's idea.
const BASS = {
	a: ["0 . 12 . 7 . 12 .", "0 . 12 0 7~ - - -"],
	b: ["0 . 7 12 . 7 0 .", "0 . 7 12 0~ - - -"],
	c: ["0 . . 12 . . 7 .", "0 . . 12 . . 0~ -"],     // the carom's 3 + 3 + 2
	calm: ["0~ - - - - - - -", "7 - - - . . . ."],   // one bounce a bar under the felt
};
// The hat: gain of each sixteenth.
const HAT = {
	a: s => s % 4 === 2 ? 0.5 : s % 4 === 3 ? 0.14 : 0,
	b: s => [0.22, 0, 0.5, 0][s % 4],
	c: s => [0, 6, 12].includes(s) ? 0.45 : s % 2 === 0 ? 0.16 : 0,
	calm: s => s % 8 === 6 ? 0.3 : 0,
};
// Drums by sixteenth: the kick, the backbeat and the knocks, short triangle thuds. On every second bar a knock
// bounces from beat 3 on: a crate knocked loose and sliding to rest.
const DRUM = {
	a: { kick: [0, 6, 8], snare: [4, 12], knock: [3, 10] },
	b: { kick: [0, 8, 11], snare: [4, 12], knock: [2, 7, 14] },
	c: { kick: [0, 6, 10], snare: [4, 12], knock: [3, 9, 15] },
	calm: { kick: [0], snare: [12], knock: [] },
};

const bed = [], hat = [], drums = [], lead = [], chart = [];
// Walks a line of tokens (`len` of them, `step` seconds each) and calls play(token, t, held length) for each note.
function walk(tok, T0, step, play) {
	for (let i = 0; i < tok.length;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		let len = 1;
		while (i + len < tok.length && tok[i + len] === "-") len++;
		play(tok[i], T0 + i * step, len);
		i += len;
	}
}
const knock = (t, g, f = 330) => drums.push({ t, dur: 0.07, f, f1: f * 0.6, wave: "tri", a: 0.001, k: 45, g: 0.5 * g, y: 0.3 });

SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind, calm = kind === "calm", D = DRUM[kind];
	if (chords.length !== 8 || sec.lead.length !== 64) throw new Error("section " + sec.name + " is not eight bars");
	walk(sec.lead, T0, E8, (tok, t, len) => {
		const p = N(tok), span = len * E8;
		const note = (t, dur, g, q) => {
			lead.push({ t, dur, f: hz(p), n: p, duty: sec.thick ? 0.5 : 0.25, dc: true, k: 1.2 / dur, vib: len >= 3 && !q ? 0.005 : 0, lp: 7000, g: 0.3 * g });
			if (sec.thick) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, k: 1.2 / dur, lp: 5000, g: 0.1 * g, wt: 0.4, ghost: true });
		};
		if (tok.endsWith("~")) for (const [bt, bd, bg] of bounce(t, span)) note(bt, bd, bg, true);
		else note(t, (len - 0.3) * E8, 1, false);
	});
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, fill = b === 7;
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones, kind, kicks: D.kick });
		// The bed: the bass, bouncing where its line says, and a soft pad held for the bar.
		walk(T(BASS[kind][b % 2]), t0, E8, (tok, t, len) => {
			const p = ch.root + parseInt(tok, 10), g = parseInt(tok, 10) < 12 ? 0.5 : 0.42;
			if (tok.endsWith("~")) for (const [bt, bd, bg] of bounce(t, len * E8)) bed.push({ t: bt, dur: bd, f: hz(p), n: p, wave: "tri", k: 3, g: g * bg });
			else bed.push({ t, dur: len * E8 * 0.9, f: hz(p), n: p, wave: "tri", k: len > 1 ? 1.5 : 3, g });
		});
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.05, k: calm ? 1 : 0.5, lp: 1500, g: 0.12, thin: true, wt: 0.6 });
		// The hat, with an open one ahead of every fourth bar line.
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * S16, g = HAT[kind](s);
			if (s === 14 && b % 4 === 3 && !calm) hat.push({ v: "noise", t, dur: 0.18, k: 18, lp: 12000, hp: 5000, a: 0.001, g: 0.4, y: 0.5 });
			else if (g) hat.push({ v: "noise", t, dur: 0.04, lp: 12000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.5) });
		}
		// Drums: a crash on a new section, the kick, the snare, the knocks, and on odd bars the knock's bounce. A
		// section's last bar bounces the knock over its whole second half, then a snare on the last sixteenth.
		if (b === 0 && !calm) drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.18, y: 0.85, wt: 0.5 });
		for (const s of D.kick) if (!(fill && s >= 8)) drums.push({ t: t0 + s * S16, dur: 0.16, f: 160, f1: 45, wave: "sin", a: 0.001, k: 22, g: 0.45, y: 0.15 });
		const snares = fill && !calm ? [[4, 1], [15, 0.8]] : D.snare.map(s => [s, calm ? 0.6 : 1]);
		for (const [s, g] of snares) {
			const t = t0 + s * S16;
			drums.push({ v: "noise", t, dur: 0.13, k: 30, lp: 8000, hp: 1500, a: 0.001, g: 0.35 * g, y: 0.85, wt: Math.max(0.5, g) });
			drums.push({ t, dur: 0.08, f: 230, f1: 150, wave: "tri", k: 40, g: 0.3 * g, hide: true });
		}
		for (const s of D.knock) if (!(b % 2 && s >= 10) && !(fill && s >= 8)) knock(t0 + s * S16, 0.6, 440);
		if (fill) for (const [t, , g] of bounce(t0 + 8 * S16, 7 * S16)) knock(t, g);
		else if (b % 2) for (const [t, , g] of bounce(t0 + 10 * S16, 6 * S16)) knock(t, g * (calm ? 0.7 : 1));
	}
});

return { ...P, name: "Jostle", level: 10, key: "F major", say: "A bouncy piece in F major at 150 bpm: notes are struck and bounce to rest, each repeat sooner and quieter like a crate slowing by friction, over a bass that bounces too and knocks of short triangle thuds.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass that bounces to rest every other bar, soft pad", events: bed },
		{ name: "Hat", what: "Offbeat noise hi-hat, on the carom's 3 + 3 + 2 in its sections", events: hat },
		{ name: "Drums", what: "Kick, backbeat, triangle knocks that bounce to rest, a crash", events: drums },
		{ name: "Lead", what: "Pulse tune whose top notes bounce to rest, with an echo", events: lead, echo: true },
	] };
});
