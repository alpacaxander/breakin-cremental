// Level 6, "Blocks", version 3 (328, "Stacks"): low and dark. 48 bars at 108 bpm in C# minor, six sections of eight.
// The blocks are shoved on one after another, each knocked on by the one behind, so the music stacks and topples:
// the bass steps down in fourths (E, B, F#, C#) over four bars and lands on the tonic, and a domino fill, its hits
// closing up and falling in pitch, runs into every fourth bar and lands there with a heavy thud. Over it the lead is
// one stark motif of two notes, a half step falling (A to G#, E to D#).
Engine.register("piece", E => {
const { hz, n } = E, P = E.time(108, 48), { e8: E8, s16: S16, bar: BAR, beat: BEAT } = P;
// Notes with sharps: "G#4" is G4 a half step up. E.n reads white notes only.
const N = s => n(s[0] + s[s.length - 1]) + (s.length === 3 ? 1 : 0);
const CH = { // the bass root and the chord's three tones around middle C, in semitones from A4
	E: { root: -17, tones: [-17, -13, -10] }, // E3; E3 G#3 B3
	B: { root: -22, tones: [-18, -15, -10] }, // B2; D#3 F#3 B3
	"F#m": { root: -27, tones: [-15, -12, -8] }, // F#2; F#3 A3 C#4
	"C#m": { root: -32, tones: [-17, -13, -8] }, // C#2, the landing; E3 G#3 C#4
	A: { root: -12, tones: [-17, -12, -8] }, // A3, the top of the second chain; E3 A3 C#4
	"G#": { root: -25, tones: [-18, -13, -9] }, // G#2, the dominant; D#3 G#3 B#3
};
const T = s => s.trim().split(/\s+/);
// The lead, one token an eighth: a note, "-" holds it, "." rests. Eight bars of eight.
// The motif: A held over F#m, falling to G# on the landing bar, as the thud lands.
const BARE = T(`.  . . . . . . .   .  . . . . . . .   A4 - - - - - . .   G#4 - - - - - . .
                .  . . . . . . .   .  . . . . . . .   A4 - - - - - . .   G#4 - - - - - - .`);
// The same with its first half: E falling to D# over E to B.
const BOTH = T(`E5 - - - - - . .   D#5 - - - - - . .  A4 - - - - - . .   G#4 - - - - - . .
                E5 - - - - - . .   D#5 - - - - - . .  A4 - - - - - . .   G#4 - - - - - - .`);
// The second chain (A, E, B, F#m): the half step held as a pedal on top, ending on G#'s fifth.
const LEAN = T(`E5 - - - - - - -   E5 - - - D#5 - - -  D#5 - - - - - . .  C#5 - - - - - . .
                E5 - - - - - - -   E5 - - - D#5 - - -  D#5 - - - - - - -  D#5 - - - - - . .`);
// The thin section: the motif's landing note once.
const RUBBLE = T(`. . . . . . . .   . . . . . . . .   . . . . . . . .   . . . . . . . .
                  . . . . . . . .   . . . . . . . .   A4 - - - - - . .   G#4 - - - - - - .`);
// The last section walks the motif down the chain: E-D#, D#-C#, E-D#, A-G#, and so into bar 1.
const SETTLE = T(`E5 - - - - - . .   D#5 - - - - - . .  D#5 - - - - - . .  C#5 - - - - - . .
                  E5 - - - - - . .   D#5 - - - - - . .  A4 - - - - - . .   G#4 - - - - - . .`);
const CHAIN = "E B F#m C#m E B F#m C#m";
// bass: "whole" or "half" (each bar's second half steps on to the next bar's root, a fourth down; a landing bar is whole).
// pad: "wash" (a swell for the whole bar), "stab" (half notes struck), "hold" (brighter, sustained), "thin" (two tones).
const SECTIONS = [
	{ name: "Stacks", chords: CHAIN, lead: BARE, bass: "whole", pad: "wash", hat: "quarter", drums: "half" },
	{ name: "Shove", chords: CHAIN, lead: BOTH, bass: "half", pad: "stab", hat: "eighth", drums: "push" },
	{ name: "Lean", chords: "A E B F#m A E B G#", lead: LEAN, bass: "half", pad: "hold", hat: "off", drums: "half" },
	{ name: "Rubble", chords: CHAIN, lead: RUBBLE, bass: "whole", pad: "thin", hat: "sparse", drums: "none" },
	{ name: "Topple", chords: CHAIN, lead: BOTH, bass: "half", pad: "stab", hat: "eighth", drums: "push", thick: true },
	{ name: "Settle", chords: "A E B F#m E B F#m C#m", lead: SETTLE, bass: "whole", pad: "wash", hat: "quarter", drums: "half" },
];
const HAT = { // gain of sixteenth s
	quarter: s => s % 4 === 0 ? 0.45 : 0,
	eighth: s => s % 2 === 0 ? (s % 4 === 0 ? 0.5 : 0.3) : 0,
	off: s => s % 4 === 2 ? 0.48 : 0,
	sparse: s => s === 14 ? 0.34 : 0,
};
const KICK = { half: [0], push: [0, 6, 10], none: [] }, SNARE = { half: [8], push: [8], none: [] }; // sixteenths
// The domino fill: from beat 3, hits a ratio R apart closing up, falling in pitch, landing on the next downbeat.
const R = 0.72, HITS = 6;

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, tok = sec.lead;
	if (tok.length !== 64 || chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (let i = 0; i < 64;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		let len = 1;
		while (i + len < 64 && tok[i + len] === "-") len++;
		const p = N(tok[i]), dur = (len - 0.2) * E8, t = T0 + i * E8;
		if (Number.isNaN(p)) throw new Error("bad note " + tok[i]);
		// A square, low-passed dark, decaying slowly so it hangs: each note a block set down.
		lead.push({ t, dur, f: hz(p), n: p, duty: 0.5, k: 0.9 / dur, vib: len >= 4 ? 0.004 : 0, lp: 2400, g: 0.2 });
		// The last full section doubles it an octave down, leaving the top to the heat.
		if (sec.thick) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, k: 0.9 / dur, lp: 2400, g: 0.08, wt: 0.5, ghost: true });
		i += len;
	}
	for (let b = 0; b < 8; b++) {
		const name = chords[b], ch = CH[name], t0 = T0 + b * BAR, land = b % 4 === 3, fill = b % 4 === 2;
		chart.push({ name, root: ch.root, tones: ch.tones });
		// The bass: a triangle, with a soft octave above the lowest roots so they carry on small speakers.
		const next = CH[chords[(b + 1) % 8]].root, notes = sec.bass === "half" && !land ? [[0, ch.root], [BAR / 2, next]] : [[0, ch.root]];
		for (const [dt, p] of notes) {
			const dur = (BAR / notes.length) * 0.94;
			bed.push({ t: t0 + dt, dur, f: hz(p), n: p, wave: "tri", k: 1.6 / dur, g: land && !dt ? 0.6 : 0.5 });
			if (p < -24) bed.push({ t: t0 + dt, dur, f: hz(p + 12), n: p + 12, wave: "tri", k: 1.6 / dur, g: 0.14, wt: 0.5, ghost: true });
		}
		// The pad. On a C#m bar its G# is first held a half step up, on A: the lead's motif, in the bed.
		const sus = name === "C#m" && sec.pad !== "thin";
		const tones = sec.pad === "thin" ? ch.tones.slice(0, 2) : ch.tones;
		for (const p of tones) {
			const parts = sus && p === -13 ? [[0, -12, 0.5], [0.5, -13, 0.5]] : [[0, p, 1]];
			for (const [at, q, share] of parts) {
				const t = t0 + at * BAR, d = share * BAR * 0.98;
				if (sec.pad === "stab") for (const h of at ? [0.5] : share < 1 ? [0] : [0, 0.5]) bed.push({ t: t0 + h * BAR, dur: BAR * 0.48, f: hz(q), n: q, wave: "tri", a: 0.01, k: 2.2, lp: 1400, g: 0.13, thin: true, wt: 0.8 });
				else bed.push({ t, dur: d, f: hz(q), n: q, wave: "tri", a: at ? 0.02 : 0.35, k: sec.pad === "hold" ? 0.3 : 0.7, lp: sec.pad === "hold" ? 2000 : 1200, g: sec.pad === "thin" ? 0.07 : 0.09, thin: true, wt: 0.5 });
			}
		}
		for (let s = 0; s < 16; s++) {
			const g = HAT[sec.hat](s);
			if (g) hat.push({ v: "noise", t: t0 + s * S16, dur: 0.04, lp: 11000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.36) });
		}
		// Kick and a half-time snare on beat 3; a landing bar's downbeat takes the thud, a fill bar's beat 3 the dominoes.
		for (const s of KICK[sec.drums]) if (!(land && s === 0) && !(fill && s >= 8))
			drums.push({ t: t0 + s * S16, dur: 0.25, f: 120, f1: 40, wave: "sin", a: 0.001, k: 14, g: s ? 0.38 : 0.5, y: 0.15 });
		if (!fill) for (const s of SNARE[sec.drums]) {
			drums.push({ v: "noise", t: t0 + s * S16, dur: 0.2, k: 18, lp: 5000, hp: 900, a: 0.001, g: 0.34, y: 0.85 });
			drums.push({ t: t0 + s * S16, dur: 0.1, f: 180, f1: 120, wave: "tri", k: 30, g: 0.28, hide: true });
		}
		const soft = sec.drums === "none" ? 0.6 : 1;
		if (fill) { // the dominoes: gaps g, gR, gR^2 ... adding up to the half bar, so the last falls onto the downbeat
			let t = t0 + 2 * BEAT, gap = 2 * BEAT * (1 - R) / (1 - Math.pow(R, HITS));
			for (let h = 0; h < HITS; h++, t += gap, gap *= R) {
				const f = 230 * Math.pow(0.86, h), g = soft * (0.3 + 0.04 * h);
				drums.push({ t, dur: 0.14, f, f1: f * 0.62, wave: "tri", a: 0.001, k: 22, g, y: 0.3 });
				drums.push({ v: "noise", t, dur: 0.03, lp: 4000, hp: 1500, a: 0.001, g: g * 0.5, y: 0.85, hide: true });
			}
		}
		if (land) { // the thud: the block lands
			drums.push({ t: t0, dur: 0.6, f: 105, f1: 32, wave: "sin", a: 0.001, k: 6, g: 0.75 * soft, y: 0.15 });
			drums.push({ v: "noise", t: t0, dur: 0.35, k: 10, lp: 420, a: 0.001, g: 0.4 * soft, y: 0.3 });
		}
	}
});

return { ...P, name: "Blocks", level: 6, key: "C# minor", say: "Stacks: C# minor at 108 bpm. A bass that steps down in fourths to land every fourth bar, a domino fill falling into each landing with a heavy thud, a stark two-note motif.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass stepping down in fourths, a dark pad that sighs A to G#", events: bed },
		{ name: "Hat", what: "Noise hi-hat, quarters to eighths, sparse in the thin section", events: hat },
		{ name: "Drums", what: "Half-time kick and snare, a domino fill into every fourth bar, a landing thud", events: drums },
		{ name: "Lead", what: "A stark two-note motif, a half step falling, with an echo", events: lead, echo: true },
	] };
});
