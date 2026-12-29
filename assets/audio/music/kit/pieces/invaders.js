// Level 8, "Invaders", version 3 (334): "Saucer". F minor at 118 bpm, 48 bars in six sections of eight.
// Eerie, a saucer over the squadrons: a pulse lead with deep vibrato, a slow arpeggio in the bed that sweeps up the
// chord over one bar and back down over the next, as a squadron ticks a square at a time up and then down, and a high
// square blip on every beat, the radar. Every fourth bar the harmony drops to C major, the step toward the paddle at
// the wall, and turns back. In the late section the arpeggio ticks in eighths, as a thinned squadron ticks quicker.
Engine.register("piece", E => {
const { hz } = E, P = E.time(118, 48), { e8: E8, s16: S16, bar: BAR, beat: BEAT } = P;
// Notes with flats and sharps: "Ab5", "Db6", "E5"; semitones from A4.
const NAMES = { C: -9, D: -7, E: -5, F: -4, G: -2, A: 0, B: 2 };
const N = s => { const m = /^([A-G])(b|#)?(\d)$/.exec(s); if (!m) throw new Error("bad note " + s); return NAMES[m[1]] + (m[2] === "b" ? -1 : m[2] ? 1 : 0) + 12 * (+m[3] - 4); };
const CH = { // the bass root and the chord's three tones around middle C, in semitones from A4
	Fm: { root: -28, tones: [-16, -13, -9] }, // F2; F3 Ab3 C4
	Db: { root: -32, tones: [-16, -13, -8] }, // Db2; F3 Ab3 Db4: only the top moves from Fm
	Bbm: { root: -23, tones: [-16, -11, -8] }, // Bb2; F3 Bb3 Db4
	C: { root: -33, tones: [-17, -14, -9] }, // C2; E3 G3 C4: the major dominant, the eerie E natural
	Gb: { root: -27, tones: [-15, -11, -8] }, // Gb2; Gb3 Bb3 Db4: the Neapolitan, a half step over F
	Ab: { root: -25, tones: [-13, -9, -6] }, // Ab2; Ab3 C4 Eb4
	Eb: { root: -30, tones: [-14, -11, -6] }, // Eb2; G3 Bb3 Eb4
};
const T = s => s.trim().split(/\s+/);
// The lead, one token an eighth: a note, "-" holds it, "." rests; a "~" after a note droops it a whole step over
// its length, the saucer's swoop. Eight bars of eight.
// The scan: the lead comes in at bar 3, long notes falling onto each chord.
const SCAN = T(`. . . . . . . .  . . . . . . . .  F5 - - - - - Eb5 Db5  C5 - - - - - . .
                Db5 - - - - - C5 Bb4  F5 - - - - - . .  E5 - - - G5 - - -  C5 - - - - - . .`);
// The hook: the F minor chord climbed (C F Ab) and a step back, then the line falls from the top over each phrase.
const HOOK = T(`C5 - F5 - Ab5 - G5 F5  Ab5 - - - F5 - . .  Db6 - - - C6 Bb5 Ab5 -  G5 - - - E5 - - .
                C5 - F5 - Ab5 - C6 -  Db6 - - - C6 - Ab5 -  Bb5 - - - Gb5 - Db5 -  E5 - - - - - . .`);
// The sweep: a run up the chord in quarters, held, and a run back down: the squadron's sweep, in the lead.
const SWEEP = T(`Eb5 - Ab5 - C6 - Eb6 -  - - - - Bb5 - G5 -  F5 - - - Ab5 - C6 -  Db6 - - - - - . .
                 C6 - Ab5 - Eb5 - C5 -  Bb4 - - - Eb5 - G5 -  Gb5 - - - - - F5 Gb5  G5 - - - E5 - - -`);
// The thin section: no drums, the radar and the bed, and three long notes that droop like a saucer passing over.
const CONTACT = T(`. . . . . . . .  C6~ - - - - - - -  . . . . Db6 - - -  Bb5~ - - - - - - -
                   . . . . . . . .  Ab5~ - - - - - - -  . . . . G5 - - -  E5 - - - - - . .`);
// The return: the hook once more, over the scan's chords, closing on C major with E and G, which lead into bar 1's F.
const HOME = T(`C5 - F5 - Ab5 - G5 F5  C6 - - - - - . .  Db6 - C6 - Ab5 - F5 -  Ab5 - - - - - . .
                F5 - Bb5 - Db6 - C6 Bb5  F5 - - - - - . .  E5 - G5 - C6 - Bb5 -  G5 - - - E5 - - .`);
const A_CH = "Fm Fm Db Db Bbm Bbm C C", B_CH = "Fm Db Bbm C Fm Db Gb C";
// `kind` picks the bass, the hats and the drums. `thick` doubles the lead an octave down. `quick` ticks the arpeggio
// in eighths. `flip` turns the arpeggio against the lead's sweep, as neighbouring squadrons sweep opposite ways.
const SECTIONS = [
	{ name: "Scan", kind: "scan", chords: A_CH, lead: SCAN },
	{ name: "Squadron", kind: "main", chords: B_CH, lead: HOOK },
	{ name: "Sweep", kind: "sweep", chords: "Ab Eb Fm Db Ab Eb Gb C", lead: SWEEP, flip: true },
	{ name: "Contact", kind: "thin", chords: "Fm Fm Gb Gb Fm Fm C C", lead: CONTACT },
	{ name: "Invasion", kind: "full", chords: B_CH, lead: HOOK, thick: true, quick: true },
	{ name: "Home", kind: "main", chords: A_CH, lead: HOME },
];
// The bass, semitones above the root by beat ("-" holds, "." rests): long notes, so the bed stays slow.
const BASS = { scan: "0 - - -", thin: "0 - - -", main: "0 - 0 7", sweep: "0 - 7 -", full: "0 12 0 7" };
// The arpeggio's rungs on the chord's ladder (its tones low to high, then an octave up), up over one bar, down the
// next: a quarter a step, or an eighth a step when `quick`.
const ARP = [[0, 1, 2, 3], [4, 3, 2, 1]], ARP8 = [[0, 1, 2, 3, 4, 3, 2, 1], [1, 2, 3, 4, 5, 4, 3, 2]];
const HATS = { // gain of sixteenth s: noise hats under the radar, none in the scan and the thin section
	scan: () => 0, thin: () => 0,
	main: s => s % 4 === 2 ? 0.28 : 0, // the offbeat eighths
	sweep: s => s % 4 === 2 ? 0.3 : s % 4 === 0 ? 0.12 : 0,
	full: s => [0.14, 0.1, 0.32, 0.1][s % 4],
};
const KICK = { scan: [0], thin: [], main: [0, 10], sweep: [0, 6, 8], full: [0, 6, 8, 10] }; // sixteenths
const SNARE = { scan: [], thin: [], main: [12], sweep: [4, 12], full: [4, 12] };
const FILL = [12, 13, 14, 15]; // a section's last bar: four sixteenths growing into the next

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind, tok = sec.lead;
	if (tok.length !== 64 || chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (let i = 0; i < 64;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		let len = 1;
		while (i + len < 64 && tok[i + len] === "-") len++;
		const droop = tok[i].endsWith("~"), p = N(tok[i].replace("~", "")), dur = (len - 0.15) * E8, t = T0 + i * E8;
		// Deep vibrato on anything held a beat or more: the eerie wobble. Short notes stay plain, so the line reads.
		const vib = len >= 2 ? 0.014 : 0.004;
		lead.push({ t, dur, f: hz(p), f1: droop ? hz(p - 2) : undefined, n: p, duty: 0.3, dc: true, a: 0.02, k: 0.7 / dur, vib, lp: 4500, g: 0.17 });
		if (sec.thick) lead.push({ t, dur, f: hz(p - 12), f1: droop ? hz(p - 14) : undefined, n: p - 12, duty: 0.25, dc: true, a: 0.02, k: 0.9 / dur, vib, lp: 3500, g: 0.06, wt: 0.5, ghost: true });
		i += len;
	}
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, fill = b === 7 && kind !== "thin";
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones, kind, kicks: KICK[kind] });
		// The bass: triangle, beat 1 always the root.
		const pat = T(BASS[kind]);
		for (let q = 0; q < 4; q++) {
			if (pat[q] === "." || pat[q] === "-") continue;
			let len = 1;
			while (q + len < 4 && pat[q + len] === "-") len++;
			const up = +pat[q], p = ch.root + up;
			bed.push({ t: t0 + q * BEAT, dur: len * BEAT * 0.92, f: hz(p), n: p, wave: "tri", a: 0.01, k: len > 1 ? 0.9 : 2.2, g: up ? 0.36 : 0.46 });
		}
		// The pad: a soft chord swelling in over each bar.
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: BAR * 0.4, k: 0.3, lp: 1200, g: 0.06, thin: true, wt: 0.5 });
		// The arpeggio: a tick a step, a square at a time up and back down.
		const tones = [...ch.tones].sort((x, y) => x - y), rung = i => tones[i % 3] + 12 * Math.floor(i / 3);
		const up = (b + (sec.flip ? 1 : 0)) % 2, steps = sec.quick ? ARP8[up] : ARP[up], step = BAR / steps.length;
		steps.forEach((r, i) => { const p = rung(r); bed.push({ t: t0 + i * step, dur: step * 1.4, f: hz(p), n: p, wave: "tri", a: 0.006, k: 2.5 / step, lp: 2200, g: sec.quick ? 0.17 : 0.2 }); });
		// The radar: a high square blip on every beat, the first of the bar a little louder with two fading echoes.
		for (let q = 0; q < 4; q++) {
			const t = t0 + q * BEAT, g = q === 0 ? 0.24 : 0.16;
			hat.push({ t, dur: 0.05, f: hz(N("C7")), f1: hz(N("C7") - 0.3), duty: 0.5, a: 0.001, k: 70, lp: 6000, g, y: 0.7 });
			if (q === 0) for (const [d, e] of [[3, 0.45], [6, 0.2]]) hat.push({ t: t + d * S16, dur: 0.05, f: hz(N("C7")), duty: 0.5, a: 0.001, k: 70, lp: 4000, g: g * e, hide: true });
		}
		for (let s = 0; s < 16; s++) { const g = HATS[kind](s); if (g) hat.push({ v: "noise", t: t0 + s * S16, dur: 0.035, lp: 11000, hp: 6500, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.3) }); }
		// A soft wash on a new section's downbeat, but in the thin section and the scan.
		if (b === 0 && kind !== "thin" && kind !== "scan") drums.push({ v: "noise", t: t0, dur: 1.2, k: 3.5, lp: 7000, hp: 2500, a: 0.004, g: 0.12, y: 0.85, wt: 0.5 });
		// A round, soft kick: nothing here lands hard.
		for (const s of KICK[kind]) if (!(fill && s >= 12)) drums.push({ t: t0 + s * S16, dur: 0.22, f: 120, f1: 40, wave: "sin", a: 0.002, k: 16, g: s ? 0.36 : 0.46, y: 0.15 });
		const hits = fill ? SNARE[kind].filter(s => s < 12).concat(FILL) : SNARE[kind];
		for (const s of hits) {
			const t = t0 + s * S16, g = fill && s >= 12 ? 0.45 + (s - 12) * 0.15 : 1;
			drums.push({ v: "noise", t, dur: 0.16, k: 22, lp: 5000, hp: 900, a: 0.002, g: 0.26 * g, y: 0.85 });
			drums.push({ t, dur: 0.08, f: 190, f1: 130, wave: "tri", k: 40, g: 0.22 * g, hide: true });
		}
	}
});

return { ...P, name: "Invaders", level: 8, key: "F minor",
	say: "Saucer: F minor at 118 bpm. A wobbling pulse lead with deep vibrato, a slow arpeggio in the bed that sweeps up a bar and down the next like a squadron, and a radar blip on every beat.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass, a swelling pad, an arpeggio sweeping up and down", events: bed },
		{ name: "Hat", what: "A high square radar blip on every beat, noise hats under it", events: hat },
		{ name: "Drums", what: "Soft round kick, sparse snare, a fill into each section", events: drums },
		{ name: "Lead", what: "Pulse with deep vibrato, long notes that droop, an echo", events: lead, echo: true },
	] };
});
