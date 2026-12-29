// Level 5, "Stairs", version 3 (325): "Shear". 64 bars at 156 bpm in D major, eight sections of eight.
// Stairs' bricks come on by rows: each cycle the shear rolls over the rows one after another, top to bottom, then
// bottom to top. Here a sixteenth-note ostinato in the bed is turned one sixteenth later against a fixed bass every
// bar, so its accent rolls across the bar: from beat 1 to beat 3 over a section, then back to beat 1 over the next.
// The harmony stays on four chords (D, G, A, Bm, and Em once) so the rolling is what you hear.
Engine.register("piece", E => {
const { hz } = E, P = E.time(156, 64), { e8: E8, s16: S16, bar: BAR } = P;
const NAMES = { C: -9, D: -7, E: -5, F: -4, G: -2, A: 0, B: 2 };
const N = s => NAMES[s[0]] + (s[1] === "#" ? 1 : 0) + 12 * (+s[s.length - 1] - 4); // "F#5" -> 9: D major needs F# and C#
const CH = { // the bass root and the chord's three tones around middle C, in semitones from A4
	D: { root: -31, tones: [-12, -7, -3] }, // D2; A3 D4 F#4
	G: { root: -26, tones: [-10, -7, -2] }, // G2; B3 D4 G4
	A: { root: -24, tones: [-12, -8, -5] }, // A2; A3 C#4 E4
	Bm: { root: -22, tones: [-10, -7, -3] }, // B2; B3 D4 F#4
	Em: { root: -29, tones: [-10, -5, -2] }, // E2; B3 E4 G4
};
const T = s => s.trim().split(/\s+/);
// The lead, one token an eighth: a note, "-" holds it, "." rests. Eight bars of eight. Quarters and halves, with rests,
// so the rolling bed is heard through it.
// The hook: down the D chord from A5, a step up, then the same a third higher over G, coming to rest over A.
const ROLL = T(`A5 - - - F#5 - D5 -  E5 - - - - - . .  B5 - - - A5 - G5 -  D5 - - - - - . .
                A5 - - - F#5 - D5 -  E5 - F#5 - G5 - - -  E5 - - - C#5 - A4 -  . . . . . . . .`);
// The answer climbs up the chord to the top and steps down; its last bar walks down the A chord into D.
const BACK = T(`F#5 - A5 - D6 - - -  B5 - A5 - F#5 - . .  G5 - B5 - D6 - - -  B5 - A5 - G5 - . .
                F#5 - A5 - D6 - - -  E6 - D6 - A5 - . .  C#6 - - - B5 - A5 -  G5 - - - E5 - C#5 -`);
// The climb: the same three-note rise, a chord higher every two bars, each answered by two notes back down. Stairs.
const CLIMB = T(`D5 - F#5 - B5 - - -  A5 - F#5 - . . . .  D5 - G5 - B5 - - -  A5 - G5 - . . . .
                 F#5 - A5 - D6 - - -  C#6 - A5 - . . . .  E5 - A5 - C#6 - - -  B5 - G5 - E5 - C#5 -`);
// The thin section: two long notes and the rolling accent alone under them.
const LAND = T(`F#5 - - - - - - -  - - - - . . . .  . . . . . . . .  . . . . . . . .
                E5 - - - - - - -  - - - - . . . .  . . . . . . . .  . . . . C#5 - E5 -`);
// Steps: a run up to each bar's top note, a step higher every two bars, and down again.
const STEPS = T(`G5 A5 B5 - D6 - . .  B5 - A5 - G5 - . .  A5 B5 C#6 - D6 - . .  A5 - F#5 - D5 - . .
                 B4 C#5 D5 - E5 - . .  G5 - E5 - B4 - . .  A4 C#5 E5 - A5 - . .  G5 - E5 - C#5 - - -`);
// Home: the answer, ending on a climb up the A chord that steps on to bar 1's A5.
const HOME = BACK.slice(0, 56).concat(T("C#5 - E5 - G5 - - -"));
const I = "D D G G D D A A";
// dir: 1 rolls the accent one sixteenth later each bar (0 to 7), -1 rolls it back (8 to 1), so the loop's turns are
// seamless: 7 to 8 at a section's end, 1 to 0 at the loop's.
const SECTIONS = [
	{ name: "Roll", kind: "full", dir: 1, chords: I, lead: ROLL },
	{ name: "Back", kind: "full", dir: -1, chords: I, lead: BACK },
	{ name: "Climb", kind: "drive", dir: 1, chords: "Bm Bm G G D D A A", lead: CLIMB },
	{ name: "Rows", kind: "drive", dir: -1, chords: I, lead: ROLL, thick: true },
	{ name: "Landing", kind: "thin", dir: 1, chords: I, lead: LAND },
	{ name: "Shear", kind: "drive", dir: -1, chords: "Bm Bm G G D D A A", lead: CLIMB, thick: true, blip: true },
	{ name: "Steps", kind: "full", dir: 1, chords: "G G D D Em Em A A", lead: STEPS },
	{ name: "Home", kind: "full", dir: -1, chords: I, lead: HOME, blip: true },
];
// The bass, semitones above the root for each eighth, by the bar's place in its pair. It does not move with the roll:
// the root is always on beat 1 and beat 3, so the ostinato is heard turning against it.
const BASS = {
	full: ["0 - 0 12 0 - 0 12", "0 - 0 12 0 - 7 12"],
	drive: ["0 0 12 0 0 0 12 0", "0 0 12 0 0 12 7 12"],
	thin: ["0 - - - - - - -", "0 - - - 7 - - -"],
};
// The ostinato, one step a sixteenth on the chord's ladder (its tones low to high, then the lowest an octave up).
// Step 0 is the accent, the octave on top; the other fifteen are a soft cell under it. Bar b plays it turned by r
// sixteenths: sixteenth s sounds step (s - r) mod 16, so the accent lands on sixteenth r.
const CELL = [3, 0, 2, 1, 2, 0, 2, 1, 2, 0, 2, 1, 2, 0, 2, 1];
const HAT = { full: [0.22, 0, 0.45, 0], drive: [0.22, 0.12, 0.45, 0.12], thin: [0, 0, 0.22, 0] }; // by sixteenth mod 4
const KICK = { full: [0, 8], drive: [0, 6, 8], thin: [0] }; // sixteenths
const SNARE = { full: [4, 12], drive: [4, 12], thin: [] };
const FILL = [12, 13, 14, 15]; // a section's last bar: four sixteenths rising into the next

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const chords = T(sec.chords), T0 = si * 8 * BAR, kind = sec.kind, tok = sec.lead;
	if (tok.length !== 64 || chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (let i = 0; i < 64;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		let len = 1;
		while (i + len < 64 && tok[i + len] === "-") len++;
		const p = N(tok[i]), dur = (len - 0.25) * E8, t = T0 + i * E8;
		if (Number.isNaN(p)) throw new Error("bad note " + tok[i]);
		lead.push({ t, dur, f: hz(p), n: p, duty: 0.25, dc: true, k: 1.1 / dur, vib: len >= 3 ? 0.005 : 0, lp: 6000, g: 0.2 });
		// The thick sections double the tune an octave down, leaving the top to the heat.
		if (sec.thick) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, k: 1.1 / dur, lp: 5000, g: 0.08, wt: 0.5, ghost: true });
		i += len;
	}
	for (let b = 0; b < 8; b++) {
		const name = chords[b], ch = CH[name], t0 = T0 + b * BAR, last = b === 7;
		const r = sec.dir > 0 ? b : 8 - b; // where the accent lands this bar, in sixteenths
		chart.push({ name, root: ch.root, tones: ch.tones, kind, roll: r });
		const pat = T(BASS[kind][b % 2]);
		for (let e = 0; e < 8; e++) {
			if (pat[e] === "-") continue;
			let len = 1;
			while (e + len < 8 && pat[e + len] === "-") len++;
			const up = +pat[e], p = ch.root + up;
			bed.push({ t: t0 + e * E8, dur: len * E8 * 0.9, f: hz(p), n: p, wave: "tri", k: len > 1 ? 1.5 : 3, g: up === 12 ? 0.32 : len > 1 ? 0.42 : e % 4 === 0 ? 0.5 : 0.4 });
		}
		// A quiet pad for the bar, then the ostinato over it.
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.05, k: 0.6, lp: 1400, g: 0.06, thin: true, wt: 0.5 });
		const rung = i => ch.tones[i % 3] + 12 * Math.floor(i / 3);
		for (let s = 0; s < 16; s++) {
			const step = (s - r + 16) % 16, acc = step === 0, p = rung(CELL[step]);
			if (kind === "thin" && !acc) continue; // the thin section keeps only the accent: the roll laid bare
			bed.push({ t: t0 + s * S16, dur: S16 * (acc ? 1.6 : 0.9), f: hz(p), n: p, wave: "tri", a: 0.003, k: acc ? 9 : 16, lp: acc ? 3200 : 1800, g: acc ? 0.22 : kind === "drive" ? 0.11 : 0.09, thin: true });
			// Where it is marked, the lead clicks on the accent an octave up, so the roll is heard over the drums too.
			if (acc && sec.blip) lead.push({ t: t0 + s * S16, dur: S16 * 0.8, f: hz(p + 12), n: p + 12, duty: 0.125, dc: true, k: 30, lp: 5000, g: 0.1 });
		}
		// The hats stand still on the beat: the grid the roll moves against.
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * S16, g = HAT[kind][s % 4];
			if (s === 14 && b % 4 === 3 && kind !== "thin") hat.push({ v: "noise", t, dur: 0.2, k: 16, lp: 12000, hp: 5000, a: 0.001, g: 0.36, y: 0.5 });
			else if (g) hat.push({ v: "noise", t, dur: 0.04, lp: 12000, hp: 6500, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.45) });
		}
		if (b === 0 && kind !== "thin") drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.14, y: 0.85, wt: 0.5 });
		for (const s of KICK[kind]) drums.push({ t: t0 + s * S16, dur: 0.16, f: 140, f1: 45, wave: "sin", a: 0.001, k: 22, g: s === 6 ? 0.36 : 0.5, y: 0.15 });
		const hits = last && kind !== "thin" ? SNARE[kind].filter(s => s < 12).concat(FILL) : SNARE[kind];
		for (const s of hits) {
			const t = t0 + s * S16, g = last && s >= 12 ? 0.55 + (s - 12) * 0.12 : 1;
			drums.push({ v: "noise", t, dur: 0.12, k: 30, lp: 7000, hp: 1300, a: 0.001, g: 0.33 * g, y: 0.85 });
			drums.push({ t, dur: 0.07, f: 220, f1: 150, wave: "tri", k: 40, g: 0.28 * g, hide: true });
		}
		if (kind === "thin" && b % 2 === 1) drums.push({ t: t0 + 12 * S16, dur: 0.05, f: 900, f1: 700, wave: "tri", k: 60, g: 0.12, y: 0.85 }); // a rim tick
	}
});

return { ...P, name: "Stairs", level: 5, key: "D major", say: "Shear: D major at 156 bpm. A sixteenth ostinato turns one step later against a fixed bass each bar, its accent rolling from beat 1 to beat 3 and back as the shear rolls over the rows.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass on the beat, a sixteenth ostinato whose accent rolls a step a bar", events: bed },
		{ name: "Hat", what: "Noise hi-hat standing still on the beat", events: hat },
		{ name: "Drums", what: "Kick, backbeat snare, a rising fill into each section", events: drums },
		{ name: "Lead", what: "Pulse tune in quarters and halves, clicking on the accent in two sections", events: lead, echo: true },
	] };
});
