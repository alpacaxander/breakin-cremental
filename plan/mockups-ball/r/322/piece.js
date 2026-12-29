// 322, Level 4, "Scatter", version 3, "Fog": 48 bars at 104 bpm in F lydian (white keys from F, its colour the B
// natural, the raised fourth: G major over the F bass), six sections of eight bars, in half time (the snare on beat 3).
// Scatter's clouds creep on at one slow rate, with no steps and no landing, so nothing here lands: the pad's chords
// swell in and fade over a bar each, the bass plays steady, unaccented eighths that never stop (the creep), the lead is
// slow, far-apart notes with vibrato, and the drums are brushes more than hits.
Engine.register("piece", E => {
const { hz, n } = E, P = E.time(104, 48), { e8: E8, s16: S16, bar: BAR } = P;
const CH = { // the bass root and the chord's tones around middle C, in semitones from A4
	F: { root: -28, tones: [-16, -12, -9, -5] }, // F2; F3 A3 C4 E4, a major seventh
	"G/F": { root: -28, tones: [-14, -10, -7] }, // G3 B3 D4 over the F bass: the lydian colour
	G: { root: -26, tones: [-14, -10, -7] }, // G2; G3 B3 D4
	Am: { root: -24, tones: [-12, -9, -5] }, // A2; A3 C4 E4
	Em: { root: -29, tones: [-17, -14, -10] }, // E2; E3 G3 B3
	C: { root: -21, tones: [-14, -9, -5] }, // C3; G3 C4 E4
	Dm: { root: -31, tones: [-16, -12, -7] }, // D2; F3 A3 D4
};
const SCALE = [-4, -2, 0, 2, 3, 5, 7].map(s => (s + 120) % 12); // F G A B C D E, as pitch classes from A
const T = s => s.trim().split(/\s+/);
// The lead, one token an eighth: a note, "-" holds it, "." rests. Eight bars of eight.
// Fog: two patches of two notes, each a step down onto the lydian colour, with bars of rest around them.
const FOG = T(`. . . . . . . .  . . . . C5 - - -  - - B4 - - - - -  - - - . . . . .
               . . . . . . . .  . . . . E5 - - -  - - D5 - - - - -  - - - . . . . .`);
// Lamp: the tune, a rising sixth and a held step up, twice, the second reaching higher and settling on C.
const LAMP = T(`C5 - - - A5 - - -  - - - - B5 - - -  - - - - G5 - - -  - - - - . . . .
                C5 - - - A5 - - -  - - - - D6 - - -  C6 - - - - - - -  - - - - . . . .`);
// Haze: the minor chords, a falling step after each long note.
const HAZE = T(`. . . . F5 - - -  - - E5 - - - - -  - - . . G5 - - -  - - - - D5 - - -
                - - - . A5 - - -  - - C6 - - - - -  - - B5 - - - - -  - - - - . . . .`);
// Clearing, the thin one: two notes in eight bars.
const CLEAR = T(`. . . . . . . .  . . . . . . . .  B5 - - - - - - -  - - - - . . . .
                 . . . . . . . .  . . . . . . . .  D5 - - - - - - -  - - - - . . . .`);
// Bloom, the fullest: the tune's shape, a note every beat or two, doubled an octave down.
const BLOOM = T(`A5 - - - C6 - - -  B5 - - - - - D6 -  - - - - B5 - G5 -  - - - - E5 - - -
                 F5 - - - A5 - - -  G5 - - - - - E5 -  - - - - D5 - B4 -  D5 - - - - - . .`);
// Settle: down from the top, a step a bar, ending on D over G, which bar 1's rest and the bass's E lead back into F.
const SETTLE = T(`C6 - - - - - - -  B5 - - - - - - -  - - - - A5 - - -  - - - - . . . .
                  . . . . F5 - - -  - - E5 - - - - -  - - - - D5 - - -  - - - - - - . .`);
const SECTIONS = [
	{ name: "Fog", kind: "fog", chords: "F F G/F G/F F F G/F G", lead: FOG },
	{ name: "Lamp", kind: "lamp", chords: "F G Em Am F G C C", lead: LAMP },
	{ name: "Haze", kind: "haze", chords: "Dm Am C G Dm Am Em Em", lead: HAZE },
	{ name: "Clearing", kind: "clear", chords: "F F G/F G/F Am Am G G", lead: CLEAR },
	{ name: "Bloom", kind: "bloom", chords: "F G Em Am Dm C G G", lead: BLOOM, thick: true },
	{ name: "Settle", kind: "lamp", chords: "F G/F F G/F Dm C G G", lead: SETTLE },
];
// The hats are brushes: soft noise with a slow attack, by sixteenth s. Fog and Settle-like sections brush the beats,
// the fuller ones every eighth, Bloom every sixteenth; Clearing has none.
const HAT = {
	fog: s => s % 4 === 0 ? 0.16 : 0,
	lamp: s => s % 2 === 0 ? (s % 4 ? 0.22 : 0.14) : 0,
	haze: s => s % 2 === 0 ? (s % 4 ? 0.22 : 0.14) : 0,
	bloom: s => s % 2 ? 0.1 : s % 4 ? 0.22 : 0.15,
	clear: () => 0,
};
const KICK = { fog: [0], lamp: [0], haze: [0, 10], bloom: [0, 10], clear: [] }; // sixteenths: half time

const bed = [], hat = [], drums = [], lead = [], chart = [];
const flat = SECTIONS.flatMap(s => s.chords.split(" "));
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind, tok = sec.lead;
	if (tok.length !== 64 || chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (let i = 0; i < 64;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		let len = 1;
		while (i + len < 64 && tok[i + len] === "-") len++;
		// A slow swell in and a long ring: no note of the lead starts hard. Vibrato on all of them, deeper on the long ones.
		const p = n(tok[i]), dur = (len - 0.2) * E8, t = T0 + i * E8;
		if (Number.isNaN(p)) throw new Error("bad note " + tok[i]);
		lead.push({ t, dur, f: hz(p), n: p, duty: 0.4, dc: true, a: 0.09, k: 0.9 / dur, vib: len >= 4 ? 0.007 : 0.004, lp: 2800, g: 0.15 });
		// Bloom doubles the lead an octave down, to leave the highs to the heat.
		if (sec.thick) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, a: 0.09, k: 0.9 / dur, lp: 2400, g: 0.055, wt: 0.5, ghost: true });
		i += len;
	}
	for (let b = 0; b < 8; b++) {
		const bi = si * 8 + b, ch = CH[chords[b]], next = CH[flat[(bi + 1) % flat.length]], t0 = T0 + b * BAR, fill = b === 7;
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones, kind, kicks: KICK[kind] });
		// The bass: the root on every eighth, all at one level. The last eighth steps to the scale note just under the
		// next bar's root when the root moves, so the creep slides on rather than jumps.
		let pass = next.root - 1;
		if (!SCALE.includes((pass + 120) % 12)) pass--;
		for (let e = 0; e < 8; e++) {
			const p = e === 7 && next.root !== ch.root ? pass : ch.root;
			bed.push({ t: t0 + e * E8, dur: E8 * 0.82, f: hz(p), n: p, wave: "tri", k: 2.5, g: kind === "clear" ? 0.3 : 0.36 });
		}
		// The pad: each tone swells in over nearly half a bar and fades through the rest, ringing into the next bar's
		// swell. Clearing swells once every two bars, slower and softer.
		if (kind === "clear") {
			if (b % 2 === 0) for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 2.1, f: hz(p), n: p, wave: "tri", a: BAR * 0.9, k: 0.55, lp: 1100, g: 0.16, thin: true, wt: 0.5 });
		} else {
			const tones = kind === "bloom" ? [...ch.tones, ch.tones[1] + 12] : ch.tones;
			for (const p of tones) bed.push({ t: t0, dur: BAR * 1.12, f: hz(p), n: p, wave: "tri", a: BAR * 0.42, k: 1.1, lp: 1400, g: 0.2, thin: true, wt: 0.5 });
		}
		for (let s = 0; s < 16; s++) {
			const g = HAT[kind](s);
			if (g) hat.push({ v: "noise", t: t0 + s * S16, dur: 0.11, a: 0.012, k: 22, lp: 9000, hp: 4500, g, y: 0.5, wt: Math.min(1, g / 0.22) });
		}
		// The drums: a soft, low kick, and a brush swept over beats 1 and 2 into a brushed snare on beat 3. Clearing keeps
		// only the sweep and the snare, softer, every second bar.
		const soft = kind === "clear" ? 0.55 : 1;
		if (kind !== "clear" || b % 2 === 1) {
			drums.push({ v: "noise", t: t0, dur: 2 * P.beat, a: 1.8 * P.beat, k: 0, lp: 2200, lp1: 5000, hp: 1400, g: 0.07 * soft, y: 0.85, wt: 0.3 });
			drums.push({ v: "noise", t: t0 + 8 * S16, dur: 0.32, a: 0.012, k: 12, lp: 4500, hp: 700, g: 0.3 * soft, y: 0.85 });
		}
		for (const s of KICK[kind]) if (!(fill && s >= 8)) drums.push({ t: t0 + s * S16, dur: 0.32, f: 120, f1: 44, wave: "sin", a: 0.004, k: 12, g: s ? 0.28 : 0.42, y: 0.15 });
		// A section's last bar: a soft brush ruff on beat 4 and a cymbal swelling into the next section's first beat.
		if (fill) {
			for (const s of [12, 13, 14, 15]) drums.push({ v: "noise", t: t0 + s * S16, dur: 0.12, a: 0.01, k: 24, lp: 4500, hp: 900, g: (0.1 + (s - 12) * 0.04) * soft, y: 0.85 });
			drums.push({ v: "noise", t: t0 + 2 * P.beat, dur: 2 * P.beat, a: 1.9 * P.beat, k: 0, lp: 6000, lp1: 11000, hp: 4000, g: 0.09 * soft, y: 0.5, wt: 0.4 });
		}
	}
});

return { ...P, name: "Scatter", level: 4, key: "F lydian",
	say: "Fog: F lydian at 104 bpm, in half time. Pad chords swell in and fade over a bar each over steady, unaccented bass eighths, the creep that never stops; slow, far-apart lead notes with vibrato; brushes more than hits.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass in steady eighths, pad chords swelling over a bar", events: bed },
		{ name: "Hat", what: "Brushed noise on the beats, eighths or sixteenths", events: hat },
		{ name: "Drums", what: "Soft kick, a brush sweep into a half-time snare, cymbal swells", events: drums },
		{ name: "Lead", what: "Slow, far-apart pulse notes with vibrato and an echo", events: lead, echo: true },
	] };
});
