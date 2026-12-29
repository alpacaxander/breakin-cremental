// "Bite", a version of level 7's music (Teeth; 329): a hocket. 56 bars at 144 bpm in B minor, seven sections of eight
// bars. The ceiling's comb bites and the floor's follows a moment later, so the high voice plays a riff and the low one
// answers each of its notes a sixteenth later, in the gaps; every four bars the combs trade walls and so do the voices:
// the bass takes the riff an octave or two down and the lead answers it.
Engine.register("piece", E => {
const { hz } = E, P = E.time(144, 56), { s16: S16, bar: BAR } = P;
// Notes with sharps: "F#5" -> semitones from A4 (E.n reads white notes only).
const nn = s => E.n(s[0] + s[s.length - 1]) + (s[1] === "#" ? 1 : s[1] === "b" ? -1 : 0);
const CH = { // the bass root and the chord's three tones around middle C, in semitones from A4
	Bm: { root: -22, tones: [-15, -10, -7] },
	G: { root: -26, tones: [-14, -10, -7] },
	A: { root: -24, tones: [-12, -8, -5] },
	"F#": { root: -27, tones: [-15, -11, -8] }, // major: the A# of harmonic minor, pulling home to B minor
	Em: { root: -29, tones: [-14, -10, -5] },
	D: { root: -31, tones: [-15, -12, -7] },
};

// THE RIFF, four bars a section, one line a bar: sixteenth:note pairs, each note a sixteenth unless it says "~n" for n
// sixteenths. Onsets are at least two sixteenths apart, so the answer a sixteenth after each never meets the riff.
const R = s => s.trim().split("\n").map(l => l.trim().split(/\s+/).map(x => { const [at, rest] = x.split(":"), [note, len] = rest.split("~"); return { s: +at, p: nn(note), len: +(len || 1) }; }));
// The bite: each bar opens up the chord in a 3 + 3 + 2 and closes back down; the fourth bar turns on F# into the B.
const BITE = R(`0:B4 3:D5 6:F#5 8:E5 11:D5 14:C#5
                0:D5 3:B4 6:G5 8:F#5 11:D5 14:B4
                0:C#5 3:E5 6:A5 8:G5 11:E5 14:C#5
                0:A#4 3:C#5 6:F#5 8:E5 10:C#5 12:A#4 14:C#5`);
// The grind: four eighths, then two late ones: the teeth worked against each other.
const GRIND = R(`0:B4 2:E5 4:G5 6:E5 9:B4 11:E5 14:F#5
                 0:C#5 2:E5 4:A5 6:E5 9:C#5 11:E5 14:G5
                 0:F#5 2:D5 4:A4 6:D5 9:F#5 11:A5 14:F#5
                 0:F#5 2:E5 4:C#5 6:A#4 9:C#5 11:E5 14:A#4`);
// The gap, the thin one: two held notes a bar and the answers under them.
const GAP = R(`0:F#5~3 6:D5~2
               0:D5~3 6:B4~2
               0:B4~3 6:E5~2
               0:C#5~3 6:A#4~2 12:C#5~2`);
// The chatter: riff on every even sixteenth, answer on every odd one, the combs closing as fast as they can.
const CHATTER = R(`0:B4 2:D5 4:F#5 6:D5 8:B5 10:F#5 12:D5 14:C#5
                   0:C#5 2:E5 4:A5 6:E5 8:C#5 10:E5 12:A4 14:B4
                   0:B4 2:D5 4:G5 6:D5 8:B4 10:G5 12:F#5 14:E5
                   0:F#5 2:C#5 4:A#4 6:C#5 8:E5 10:C#5 12:A#4 14:C#5`);
// The clench: one hit a beat, climbing, the answer a sixteenth after each, back into the bite.
const CLENCH = R(`0:B4 4:D5 8:G5 12:F#5
                  0:E5 4:C#5 8:A4 12:C#5
                  0:D5 4:F#5 8:B5 12:A5
                  0:A#4 4:C#5 8:E5 12:F#5`);

const SECTIONS = [
	{ name: "Bite", kind: "a", chords: "Bm G A F#", riff: BITE },
	{ name: "Grind", kind: "b", chords: "Em A D F#", riff: GRIND },
	{ name: "Gap", kind: "calm", chords: "Bm G Em F#", riff: GAP },
	{ name: "Bite 2", kind: "a", chords: "Bm G A F#", riff: BITE, thick: true },
	{ name: "Chatter", kind: "c", chords: "Bm A G F#", riff: CHATTER },
	{ name: "Grind 2", kind: "b", chords: "Em A D F#", riff: GRIND, thick: true },
	{ name: "Clench", kind: "d", chords: "G A Bm F#", riff: CLENCH },
];
// The answers, in semitones above the chord's root, taken in turn: root, octave, fifth, octave.
const ANSWER = [0, 12, 7, 12];
// The hat: gain of each sixteenth. An open hat ahead of every fourth bar line marks the trade.
const HAT = {
	a: s => s % 4 === 2 ? 0.45 : s % 4 === 3 ? 0.14 : 0,
	b: s => s % 4 === 2 ? 0.45 : s % 2 ? 0.16 : 0,
	c: s => [0.18, 0.12, 0.45, 0.15][s % 4],
	calm: s => s % 8 === 6 ? 0.26 : 0,
	d: s => s % 4 === 2 ? 0.45 : s % 4 === 0 ? 0.2 : 0,
};
// Drums by sixteenth. The snare is the ceiling's bite; the kick, the floor, answers it a sixteenth later.
const DRUM = {
	a: { kick: [0, 8, 13], snare: [4, 12] },
	b: { kick: [0, 5, 8, 13], snare: [4, 12] },
	c: { kick: [0, 5, 8, 10, 13], snare: [4, 12, 15] },
	calm: { kick: [0], snare: [12] },
	d: { kick: [0, 4, 8, 12], snare: [4, 12] },
};
const FILL = [[4, 1], [12, 0.55], [13, 0.7], [14, 0.85], [15, 1]]; // a section's last bar: the snare runs into the next

const bed = [], hat = [], drums = [], lead = [], chart = [];
// The two voices. High is the ceiling (the lead's pulse), low the floor (the bed's triangle).
const high = (t, len, p, sec, answer) => {
	const dur = len * S16 * 0.8;
	lead.push({ t, dur, f: hz(p), n: p, duty: answer ? 0.125 : sec.thick ? 0.5 : 0.25, dc: true, k: 1.4 / dur, vib: len >= 3 ? 0.005 : 0, lp: 7000, g: answer ? 0.3 : 0.4, wt: answer ? 0.6 : 1 });
	// The thick sections double the riff an octave down; `ghost` keeps it out of the tune.
	if (sec.thick && !answer) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, k: 1.4 / dur, lp: 5000, g: 0.1, wt: 0.4, ghost: true });
};
const low = (t, len, p) => bed.push({ t, dur: len * S16 * 0.85, f: hz(p), n: p, wave: "tri", k: len > 1 ? 2 : 6, g: 0.55 });
// Puts a note in the octave from `lo` up: the lead's answers sit in A4 to G#5.
const into = (p, lo) => { while (p < lo) p += 12; while (p >= lo + 12) p -= 12; return p; };

SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind, calm = kind === "calm", D = DRUM[kind];
	for (let b = 0; b < 8; b++) {
		const name = chords[b % 4], ch = CH[name], t0 = T0 + b * BAR, traded = b >= 4, fill = b === 7;
		chart.push({ name, root: ch.root, tones: ch.tones });
		// The hocket. Bars 1 to 4 the lead has the riff and the bass answers; bars 5 to 8 the bass has it two octaves
		// down (one where that would sink under the root) and the lead answers in its own octave.
		sec.riff[b % 4].forEach((r, i) => {
			const t = t0 + r.s * S16, ta = t + S16, a = ch.root + ANSWER[i % 4];
			if (!traded) { high(t, r.len, r.p, sec, false); low(ta, 1, a); }
			else { low(t, r.len, r.p - 24 < ch.root ? r.p - 12 : r.p - 24); high(ta, 1, into(a, 0), sec, true); }
		});
		// The jaw: a soft low root held under each half bar, so the bed alone keeps its harmony on the Upgrades screen.
		for (const h of calm ? [0] : [0, 8]) bed.push({ t: t0 + h * S16, dur: (calm ? 16 : 8) * S16 * 0.95, f: hz(ch.root), n: ch.root, wave: "tri", a: 0.01, k: 1.2, lp: 600, g: 0.3 });
		// A soft pad held for the bar.
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.05, k: 0.5, lp: 1500, g: 0.12, thin: true, wt: 0.6 });
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * S16, g = HAT[kind](s);
			if (s === 14 && b % 4 === 3 && !calm) hat.push({ v: "noise", t, dur: 0.18, k: 18, lp: 12000, hp: 5000, a: 0.001, g: 0.4, y: 0.5 });
			else if (g) hat.push({ v: "noise", t, dur: 0.04, lp: 12000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.45) });
		}
		if (b === 0 && !calm) drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.18, y: 0.85, wt: 0.5 });
		for (const s of D.kick) if (!(fill && s >= 12)) drums.push({ t: t0 + s * S16, dur: 0.16, f: 160, f1: 45, wave: "sin", a: 0.001, k: 22, g: s % 4 ? 0.32 : 0.45, y: 0.15 });
		const hits = fill ? (calm ? FILL.slice(2).map(([s, g]) => [s, g * 0.7]) : FILL) : D.snare.map(s => [s, calm ? 0.55 : s % 4 ? 0.4 : 1]);
		for (const [s, g] of hits) {
			const t = t0 + s * S16;
			drums.push({ v: "noise", t, dur: 0.13, k: 30, lp: 8000, hp: 1500, a: 0.001, g: 0.35 * g, y: 0.85, wt: Math.max(0.5, g) });
			drums.push({ t, dur: 0.08, f: 230, f1: 150, wave: "tri", k: 40, g: 0.3 * g, hide: true });
		}
	}
});

return { ...P, name: "Teeth", level: 7, key: "B minor", say: "A hocket in B minor at 144 bpm: a high riff bites and the bass answers each note a sixteenth later, and every four bars the two trade walls.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass answering the riff, or taking it, over a held root and a soft pad", events: bed },
		{ name: "Hat", what: "Offbeat noise hi-hat, an open one at every trade", events: hat },
		{ name: "Drums", what: "Snare on the backbeat with the kick a sixteenth behind it, a crash", events: drums },
		{ name: "Lead", what: "Pulse riff, or the answers to the bass's riff, with an echo", events: lead, echo: true },
	] };
});
