// Level 9, "Locks", version 3: Pressure. 56 bars at 146 bpm in E major, seven sections of eight bars.
// The airlocks move in four equal beats (close, move, open, move), so the piece runs on a four-bar cycle: two open
// bars, where a bright hook plays, then two shut ones. A filtered noise swell rises over the second open bar's last
// half into each shut, and eighth-note bursts seal it on the shut bar's first two beats. While the doors are shut the
// pad and the lead are lowpassed, heard from behind them, and the bass holds; the open bar after them lets them out.
Engine.register("piece", E => {
const { hz, n } = E, P = E.time(146, 56), { e8: E8, s16: S16, beat: BEAT, bar: BAR } = P;
// Notes with sharps: "G#5". E.n reads the white note, the sign moves it a semitone.
const N = s => { const m = /^([A-G])([#b]?)(\d)$/.exec(s); if (!m) throw new Error("bad note " + s); return n(m[1] + m[3]) + (m[2] === "#" ? 1 : m[2] === "b" ? -1 : 0); };
const CH = { // the bass root and the chord's three tones around middle C, in semitones from A4
	E: { root: -29, tones: [-17, -13, -10] }, // E2; E3 G#3 B3
	A: { root: -24, tones: [-17, -12, -8] }, // A2; E3 A3 C#4
	"C#m": { root: -20, tones: [-13, -8, -5] }, // C#3; G#3 C#4 E4
	B: { root: -22, tones: [-15, -10, -6] }, // B2; F#3 B3 D#4
	"F#m": { root: -27, tones: [-15, -12, -8] }, // F#2; F#3 A3 C#4
	"G#m": { root: -25, tones: [-13, -10, -6] }, // G#2; G#3 B3 D#4
};
const T = s => s.trim().split(/\s+/);
// The lead, one token an eighth: a note, "-" holds it, "." rests. Each line is one cycle: open, open, shut, shut.
// The hook rises through the open chord and falls back before the swell; the shut bars rest but for a muffled
// pickup in the sealed bar, which leads into the next cycle's open.
const OPEN = T(`B4 E5 G#5 B5 - - G#5 .   A5 - G#5 E5 C#5 - . .   . . . . . . . .   . . . . . . . .
                B4 E5 G#5 B5 - - C#6 B5  A5 - E5 C#5 E5 - . .    . . . . . . . .   . . . . . . F#5 G#5`);
const SEAL = T(`B4 E5 G#5 B5 - - G#5 .   A5 - G#5 E5 C#5 - . .   . . . . . . . .   F#5 . D#5 . B4 - - .
                B4 E5 G#5 B5 - - C#6 B5  A5 - E5 C#5 E5 - . .    . . . . . . . .   D#5 . F#5 . A5 - G#5 F#5`);
// The pressure: the hook from the minor chord, higher, falling through the A chord.
const PRESS = T(`C#5 E5 G#5 - E5 G#5 C#6 -   B5 A5 - E5 . C#5 . .   . . . . . . . .   . . . . F#5 . G#5 .
                 C#5 E5 G#5 - E5 G#5 C#6 -   C#6 - B5 A5 . E5 . .    . . . . . . . .   B4 . D#5 . F#5 . A5 .`);
// The thin section: one long note an open bar, and the pickup a held note in the sealed one.
const SEALED = T(`C#5 - - - - - - -   B4 - - - - - . .   . . . . . . . .   . . . . G#4 - - -
                  C#5 - - - - - - -   E5 - - - - - . .   . . . . . . . .   . . . . D#5 - - -`);
// The hook doubled an octave down (thick), its second bar now climbing on.
const VENT = T(`B4 E5 G#5 B5 - - G#5 .   A5 - B5 C#6 - - B5 .   . . . . . . . .   . . . . F#5 . G#5 .
                B4 E5 G#5 B5 - - C#6 B5  A5 - G#5 F#5 E5 - . .   . . . . . . . .   B4 . D#5 . F#5 . A5 .`);
const PRESS2 = T(`G#5 - E5 C#5 E5 G#5 C#6 -   B5 A5 - E5 . C#5 . .   . . . . . . . .   . . . . F#5 . G#5 .
                  G#5 - E5 C#5 E5 G#5 C#6 -   C#6 - B5 A5 . F#5 . .   . . . . . . . .   . . F#5 . D#5 . . .`);
// Home: the first hook again; its last pickup (D#5) leads into bar 1's E.
const HOME = T(`B4 E5 G#5 B5 - - G#5 .   A5 - G#5 E5 C#5 - . .   . . . . . . . .   F#5 . D#5 . B4 - - .
                B4 E5 G#5 B5 - - C#6 B5  A5 - E5 C#5 E5 - . .    . . . . . . . .   . . . . F#5 . D#5 .`);
const A1 = "E A C#m B E A C#m B", A2 = "E A C#m B E A F#m B", B_CH = "C#m A E B C#m A F#m B";
const SECTIONS = [
	{ name: "Open", kind: "light", chords: A1, lead: OPEN },
	{ name: "Seal", kind: "full", chords: A2, lead: SEAL },
	{ name: "Pressure", kind: "push", chords: B_CH, lead: PRESS },
	{ name: "Sealed", kind: "thin", chords: "A E G#m C#m A E F#m B", lead: SEALED },
	{ name: "Vent", kind: "full", chords: A2, lead: VENT, thick: true },
	{ name: "Pressure 2", kind: "push", chords: B_CH, lead: PRESS2 },
	{ name: "Home", kind: "full", chords: A1, lead: HOME },
];
// The bass: semitones above the root an eighth, by the bar's place in the cycle (open, open into the swell, the seal,
// sealed). The second open bar pulses eighths under the swell; the seal strikes four eighths, then holds.
const BASS = {
	light: ["0 . 7 . 12 . 7 .", "0 . 7 . 0 0 0 0", "0 0 0 0 0 - - -", "0 - - - - - - 12"],
	full: ["0 . 7 . 12 . 7 .", "0 . 7 . 0 0 0 0", "0 0 0 0 0 - - -", "0 - - - - - - 12"],
	push: ["0 0 7 0 12 0 7 0", "0 0 7 0 0 0 0 0", "0 0 0 0 0 - - -", "0 - - - 0 - 12 -"],
	thin: ["0 - - - - - - -", "0 - - - 7 - - -", "0 0 0 0 - - - -", "0 - - - - - - -"],
};
// Hat gain of sixteenth s by the bar's place in the cycle: open bars bright, shut bars muffled (lowpassed below).
const HAT = {
	light: [s => s % 4 === 2 ? 0.3 : 0, s => s % 4 === 2 ? 0.3 : 0, () => 0, s => s === 10 ? 0.2 : 0],
	full: [s => [0.4, 0, 0.22, 0][s % 4], s => [0.4, 0, 0.22, 0][s % 4], s => s % 4 === 2 && s > 6 ? 0.3 : 0, s => s % 4 === 2 ? 0.28 : 0],
	push: [s => [0.45, 0.18, 0.3, 0.18][s % 4], s => [0.45, 0.18, 0.3, 0.18][s % 4], s => s > 6 && s % 2 === 0 ? 0.3 : 0, s => s % 2 === 0 ? 0.28 : 0],
	thin: [s => s === 6 || s === 14 ? 0.2 : 0, s => s === 6 ? 0.2 : 0, () => 0, () => 0],
};
const KICK = { // sixteenths, by the bar's place in the cycle; the seal's own kick is on its first burst
	light: [[0, 8], [0, 8], [0, 8], [0]],
	full: [[0, 8, 10], [0, 8], [0, 8], [0, 14]],
	push: [[0, 4, 8, 12], [0, 4, 8, 12], [0, 8, 12], [0, 12, 14]],
	thin: [[0], [], [0], []],
};
const SNARE = { light: [[12], [12], [12], [8]], full: [[4, 12], [4, 12], [12], [8]], push: [[4, 12], [4, 12], [12], [8]], thin: [[], [], [], []] };
const FILL = [8, 10, 12, 13, 14, 15]; // the sealed bar ending a section, into the next one's open
const SWELL = { light: 0.2, full: 0.24, push: 0.3, thin: 0.13 }; // its loudness at the shut, by section

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind, tok = sec.lead;
	if (tok.length !== 64 || chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (let i = 0; i < 64;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		let len = 1;
		while (i + len < 64 && tok[i + len] === "-") len++;
		const p = N(tok[i]), dur = (len - 0.25) * E8, t = T0 + i * E8, shut = (i >> 3) % 4 >= 2;
		// Behind the shut doors the lead is dark and quieter.
		lead.push({ t, dur, f: hz(p), n: p, duty: 0.25, dc: true, k: 1.1 / dur, vib: len >= 3 ? 0.005 : 0, lp: shut ? 1300 : 6500, g: shut ? 0.24 : 0.3 });
		if (sec.thick) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, k: 1.1 / dur, lp: shut ? 1300 : 5000, g: 0.1, wt: 0.5, ghost: true });
		i += len;
	}
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, c = b % 4, shut = c >= 2, fill = b === 7 && kind !== "thin";
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones });
		const pat = T(BASS[kind][c]);
		for (let e = 0; e < 8; e++) {
			if (pat[e] === "." || pat[e] === "-") continue;
			let len = 1;
			while (e + len < 8 && pat[e + len] === "-") len++;
			const up = +pat[e], p = ch.root + up;
			// The seal's four eighths grow into the hold; a held note is softer, as it rings longer.
			const g = c === 2 && e < 4 ? 0.36 + e * 0.04 : up === 12 ? 0.34 : len > 1 ? 0.4 : 0.48;
			bed.push({ t: t0 + e * E8, dur: len * E8 * 0.9, f: hz(p), n: p, wave: "tri", k: len > 1 ? 1.4 : 3, lp: shut ? 900 : 0, g });
		}
		// The pad: a wash for the whole bar, bright while open and closed down while shut, and the seal's stabs.
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: shut ? 0.02 : 0.08, k: 0.5, lp: shut ? 450 : 2200, g: shut ? 0.11 : 0.075, thin: true, wt: 0.5 });
		if (c === 2) for (let e = 0; e < 4; e++) for (const p of ch.tones)
			bed.push({ t: t0 + e * E8, dur: E8 * 0.7, f: hz(p), n: p, wave: "tri", a: 0.004, k: 8, lp: 1400 - e * 200, g: 0.08 + e * 0.01, thin: true, wt: 0.8 });
		// Hats, and the hiss of the doors opening on the first open bar: a short noise falling dark.
		for (let s = 0; s < 16; s++) {
			const g = HAT[kind][c](s);
			if (g) hat.push({ v: "noise", t: t0 + s * S16, dur: 0.04, lp: shut ? 4000 : 12000, hp: shut ? 2500 : 6000, a: 0.001, g: shut ? g * 0.8 : g, y: 0.5, wt: Math.min(1, g / 0.5) });
		}
		if (c === 0 && kind !== "thin") hat.push({ v: "noise", t: t0, dur: BEAT * 0.75, lp: 9000, lp1: 1500, hp: 2000, a: 0.002, k: 5, g: 0.22, y: 0.5 });
		// The swell: noise rising in loudness and brightness over the last half of the second open bar, cut at the shut.
		if (c === 1) drums.push({ v: "noise", t: t0 + 2 * BEAT, dur: 2 * BEAT, lp: 300, lp1: 7000, hp: 150, a: 2 * BEAT * 0.97, k: 0, g: SWELL[kind], y: 0.85 });
		// The seal: four eighth-note bursts, the doors shutting front to back, each a little darker than the last.
		if (c === 2) for (let e = 0; e < 4; e++) drums.push({ v: "noise", t: t0 + e * E8, dur: 0.07, k: 28, lp: 9000 - e * 1500, hp: 900, a: 0.001, g: (kind === "thin" ? 0.22 : 0.34) + e * 0.02, y: 0.85 });
		if (b === 0 && si > 0 && kind !== "thin") drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.15, y: 0.85, wt: 0.5 });
		for (const s of KICK[kind][c]) if (!(fill && s >= 8)) drums.push({ t: t0 + s * S16, dur: 0.16, f: 140, f1: 45, wave: "sin", a: 0.001, k: 22, g: s % 4 ? 0.36 : 0.5, y: 0.15 });
		const hits = fill ? SNARE[kind][c].filter(s => s < 8).concat(FILL) : SNARE[kind][c];
		for (const s of hits) {
			const t = t0 + s * S16, g = fill && s >= 8 ? 0.5 + (s - 8) * 0.07 : 1; // the fill grows into the next section
			drums.push({ v: "noise", t, dur: 0.12, k: 30, lp: 7000, hp: 1300, a: 0.001, g: 0.33 * g, y: 0.85 });
			drums.push({ t, dur: 0.08, f: 220, f1: 150, wave: "tri", k: 40, g: 0.28 * g, hide: true });
		}
	}
});

return { ...P, name: "Locks", level: 9, key: "E major", say: "Pressure: E major at 146 bpm on a four-bar cycle, two open bars with a bright hook, then a noise swell rising into the shut, eighth-note bursts sealing it, and the bed muffled behind the doors.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass and pad, open bright, shut muffled, four stabs on the seal", events: bed },
		{ name: "Hat", what: "Noise hi-hat, muffled while shut, a hiss as the doors open", events: hat },
		{ name: "Drums", what: "Kick and snare, a noise swell into each shut, eighth bursts sealing it", events: drums },
		{ name: "Lead", what: "Bright pulse hook in the open bars, a muffled pickup behind the doors", events: lead, echo: true },
	] };
});
