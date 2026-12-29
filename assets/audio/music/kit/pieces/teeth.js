// 330, level 7, "Teeth", version 2: "Jaw". A flat major at 126 bpm, 48 bars in six sections of eight.
// The combs open and bite: a held pad and a held lead for a bar and a half, then a sharp staccato chord stab with kick
// and snare together on beat 3 of the second bar, then silence to the bar's end. Two bars a bite, so two bites to
// the pattern's 8 s cycle; the thin section bites every four bars, the cycle itself. From the second section the
// floor's comb follows the ceiling's a sixteenth later (the bass and a tom answering the stab), as in the game it
// follows 0.15 s after, and in "Trade" the two swap order every bite, as the combs trade walls.
Engine.register("piece", E => {
const { hz, n } = E, P = E.time(126, 48), { beat: B, e8: E8, s16: S16, bar: BAR } = P;
const nn = s => n(s[0] + s.slice(-1)) - (s[1] === "b" ? 1 : 0); // "Eb5" -> 6: E.n with flats
const CH = { // the bass root and the chord's three tones around middle C, in semitones from A4
	Ab: { root: -25, tones: [-13, -9, -6] }, // Ab2; Ab3 C4 Eb4
	Fm: { root: -28, tones: [-16, -13, -9] }, // F2; F3 Ab3 C4
	Cm: { root: -21, tones: [-14, -9, -6] }, // C3; G3 C4 Eb4
	Db: { root: -20, tones: [-13, -8, -4] }, // Db3; Ab3 Db4 F4
	Bbm: { root: -23, tones: [-11, -8, -4] }, // Bb2; Bb3 Db4 F4
	Eb: { root: -30, tones: [-14, -11, -6] }, // Eb2; G3 Bb3 Eb4: the dominant that ends the loop into Ab
};
// One chord and one held lead note a bite. `unit`: bars a bite; `floor`: the low answer a sixteenth after the stab;
// `trade`: every other bite the floor bites first; `pulse`: the bass in eighths under the open; `kicks`: soft kicks
// in the open, in beats; `hat`: how the hats fill the open.
const SECTIONS = [
	{ name: "Open", chords: "Ab Fm Db Eb", lead: "C5 C5 Db5 Bb4", unit: 2, kicks: [0], hat: "late" },
	{ name: "Bite", chords: "Ab Cm Db Eb", lead: "Eb5 Eb5 F5 G5", unit: 2, floor: true, kicks: [0], hat: "swell" },
	{ name: "Grind", chords: "Fm Db Bbm Eb", lead: "C5 F5 Db5 Eb5", unit: 2, floor: true, pulse: true, kicks: [0, 2, 4], hat: "eighths" },
	{ name: "Gape", chords: "Db Eb", lead: "F5 G5", unit: 4, kicks: [], hat: "late" }, // the thin one: a bite every 8 s
	{ name: "Trade", chords: "Ab Fm Db Eb", lead: "Eb5 C5 F5 Eb5", unit: 2, floor: true, trade: true, kicks: [0], hat: "swell" },
	{ name: "Clench", chords: "Ab Cm Db Eb", lead: "Eb5 G5 F5 G5", unit: 2, floor: true, thick: true, kicks: [0, 4], hat: "swell" },
];
// The hats in the open: gain of sixteenth s of `of` (the open's sixteenths), and nothing from the bite on.
const HAT = {
	late: (s, of) => s >= of - 8 && s % 2 === 0 ? 0.15 + 0.25 * (s - of + 8) / 8 : 0, // eighths in the two beats before the bite
	swell: (s, of) => (0.06 + 0.36 * s / of) * (s % 2 ? 0.6 : 1), // sixteenths growing into the bite
	eighths: s => s % 4 === 2 ? 0.34 : s % 4 === 0 ? 0.18 : 0, // steady, under the pulsing bass
};

const bed = [], hat = [], drums = [], lead = [], chart = [];
let bar0 = 0;
for (const sec of SECTIONS) {
	const chords = sec.chords.split(" "), notes = sec.lead.split(" ");
	if (chords.length * sec.unit !== 8 || notes.length !== chords.length) throw new Error("section " + sec.name + " is not eight bars");
	chords.forEach((name, u) => {
		const ch = CH[name], t0 = (bar0 + u * sec.unit) * BAR, open = sec.unit * 4 - 2, bite = t0 + open * B; // the bite: beat 3 of the last bar
		const flip = sec.trade && u % 2 === 1, high = bite + (flip ? S16 : 0), low = bite + (sec.floor && !flip ? S16 : 0);
		for (let b = 0; b < sec.unit; b++) chart.push({ name, root: ch.root, tones: ch.tones });
		// The bed. The pad swells in and holds the whole open, then snaps shut on the stab.
		for (const p of ch.tones) {
			bed.push({ t: t0, dur: open * B, f: hz(p), n: p, wave: "tri", a: sec.unit === 4 ? 1.2 : 0.35, k: 0.3, lp: 1500, g: 0.08, thin: true, wt: 0.5 });
			bed.push({ t: high, dur: E8 * 0.6, f: hz(p), n: p, wave: "tri", a: 0.002, k: 14, lp: 3000, g: 0.16, thin: true });
		}
		// The bass: whole notes on the root, the root's octave on the last bar's first half, or eighths in Grind; then a
		// staccato root on the floor's bite.
		if (sec.pulse) for (let e = 0; e < open * 2; e++) bed.push({ t: t0 + e * E8, dur: E8 * 0.8, f: hz(ch.root), n: ch.root, wave: "tri", k: 4, g: e % 2 ? 0.3 : 0.42 });
		else for (let b = 0; b < sec.unit; b++) {
			const last = b === sec.unit - 1, p = ch.root + (last ? 12 : 0);
			bed.push({ t: t0 + b * BAR, dur: (last ? 2 : 4) * B * 0.95, f: hz(p), n: p, wave: "tri", k: 0.8, g: last ? 0.3 : 0.42 });
		}
		bed.push({ t: low, dur: E8 * 0.7, f: hz(ch.root), n: ch.root, wave: "tri", a: 0.002, k: 10, g: 0.55 });
		// The hats fill the open and stop dead on the bite.
		for (let s = 0; s < open * 4; s++) {
			const g = HAT[sec.hat](s, open * 4) * (sec.thick ? 1.15 : 1);
			if (g) hat.push({ v: "noise", t: t0 + s * S16, dur: 0.04, lp: 12000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.5) });
		}
		// The drums: soft kicks in the open, then kick and snare together on the bite, and a low tom on the floor's
		// answer if it comes a sixteenth apart. Clench adds a crash to every bite.
		for (const k of sec.kicks) drums.push({ t: t0 + k * B, dur: 0.18, f: 150, f1: 42, wave: "sin", a: 0.001, k: 20, g: 0.3, y: 0.15 });
		const first = Math.min(high, low);
		drums.push({ t: first, dur: 0.2, f: 160, f1: 40, wave: "sin", a: 0.001, k: 18, g: 0.6, y: 0.15 });
		drums.push({ v: "noise", t: first, dur: 0.14, k: 28, lp: 7000, hp: 1200, a: 0.001, g: 0.4, y: 0.85 });
		drums.push({ t: first, dur: 0.08, f: 210, f1: 140, wave: "tri", k: 40, g: 0.3, hide: true });
		if (high !== low) drums.push({ t: Math.max(high, low), dur: 0.16, f: 120, f1: 75, wave: "tri", a: 0.001, k: 22, g: 0.4, y: 0.3 });
		if (sec.thick) drums.push({ v: "noise", t: first, dur: 0.6, k: 7, lp: 10000, hp: 3000, a: 0.001, g: 0.14, y: 0.85, wt: 0.5 });
		// The lead: a held note through the open, entering softly, then the same note struck short on the high stab.
		const p = nn(notes[u]);
		if (Number.isNaN(p)) throw new Error("bad note " + notes[u]);
		const held = open * B - E8 * 0.5;
		lead.push({ t: t0, dur: held, f: hz(p), n: p, duty: 0.25, dc: true, a: 0.08, k: 0.35, vib: sec.unit === 4 ? 0.006 : 0.004, lp: 4000, g: 0.14 });
		lead.push({ t: high, dur: E8 * 0.5, f: hz(p), n: p, duty: 0.5, dc: true, k: 12, lp: 6000, g: 0.24 });
		// Clench doubles the held note an octave down, to leave the highs to the heat.
		if (sec.thick) lead.push({ t: t0, dur: held, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, a: 0.08, k: 0.35, lp: 4000, g: 0.05, wt: 0.5, ghost: true });
	});
	bar0 += 8;
}

return { ...P, name: "Teeth", level: 7, key: "A flat major",
	say: "Jaw: A flat major at 126 bpm. A held pad and lead open for a bar and a half, then a staccato chord stab with kick and snare on the bite, then silence; the floor answers a sixteenth later, and the two trade order.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass and pad held open, snapping shut on the bite", events: bed },
		{ name: "Hat", what: "Noise hi-hats filling the open, cut dead on the bite", events: hat },
		{ name: "Drums", what: "Kick and snare together on the bite, a tom for the floor's answer", events: drums },
		{ name: "Lead", what: "Held pulse notes, struck short on the bite, with an echo", events: lead, echo: true },
	] };
});
