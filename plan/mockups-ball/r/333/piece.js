// "Invaders", level 8, version 2 ("Formation"): a military march in D minor at 152 bpm, 64 bars in eight sections of
// eight. Neighbouring squadrons sweep opposite ways, so the lead is two voices in contrary motion: they part from a
// unison, hold at the wall (the squadron steps toward the paddle instead of sweeping), and close again onto the next
// unison, where the whole band hits a stab and a snare roll lands. The same sweep runs at three tick rates: a note a
// beat (the march), a note an eighth (the drill: a thinned squadron ticks quicker) and a note a half (the trio).
Engine.register("piece", E => {
const { hz } = E, P = E.time(152, 64), { e8: E8, s16: S16, bar: BAR } = P;
// E.n reads white notes only; this adds b and #.
const nt = s => { const m = /^([A-G])(b|#)?(\d)$/.exec(s); if (!m) throw new Error("bad note " + s); return E.n(m[1] + m[3]) + (m[2] === "#" ? 1 : m[2] === "b" ? -1 : 0); };
const CH = { // the bass root and the pad's three tones around middle C, in semitones from A4
	Dm: { root: -31, tones: [-16, -12, -7] },
	A: { root: -24, tones: [-17, -12, -8] },
	Gm: { root: -26, tones: [-14, -11, -7] },
	Bb: { root: -23, tones: [-16, -11, -7] },
	C7: { root: -21, tones: [-14, -11, -5] },
	F: { root: -28, tones: [-16, -12, -9] },
};

// THE SWEEPS. Each is eight ticks of two voices over its chords (one chord: a tick an eighth; two: a beat; four: a
// half). Tick 0 is the unison the stab lands on; tick 4 is the wall, where the voices are widest apart and mostly
// hold; ticks 5 to 7 close onto the next sweep's unison. In M1 to M3 the voices part outward and come back; in M4 to
// M6 they cross, the upper voice going down and the lower one up, as two squadrons pass.
const U = {
	M1: { ch: "Dm A", a: "D5 E5 F5 A5 A5 G5 F5 E5", b: "D5 C5 Bb4 A4 A4 A4 Bb4 C#5" },
	M2: { ch: "Gm A", a: "D5 F5 G5 Bb5 A5 G5 F5 E5", b: "D5 C5 Bb4 G4 A4 A4 Bb4 C#5" },
	M3: { ch: "Bb A", a: "D5 F5 G5 Bb5 A5 G5 F5 E5", b: "D5 C5 Bb4 F4 A4 A4 Bb4 C#5" },
	M4: { ch: "Bb C7", a: "D5 C5 Bb4 F4 G4 Bb4 C5 E5", b: "D5 F5 G5 Bb5 C6 Bb5 G5 G5" },
	M5: { ch: "F A", a: "F5 G5 A5 C6 C#6 Bb5 G5 E5", b: "F5 E5 D5 C5 A4 A4 Bb4 C#5" },
	M6: { ch: "Gm A", a: "D5 C5 Bb4 G4 A4 A4 Bb4 C#5", b: "D5 E5 F5 G5 A5 G5 F5 E5" },
	T1: { ch: "Bb Gm F C7", a: "D5 F5 G5 Bb5 A5 A5 Bb5 G5", b: "D5 Bb4 G4 D4 F4 F4 C5 E5" },
	T2: { ch: "F Dm Gm A", a: "F5 A5 D6 D6 Bb5 G5 G5 E5", b: "F5 C5 A4 F4 G4 Bb4 A4 C#5" },
};
U.D1 = { ...U.M1, ch: "Dm" }; // the march's sweeps squeezed into a bar
U.D2 = { ...U.M2, ch: "Gm" };
for (const u of Object.values(U)) { u.ch = u.ch.split(" "); u.a = u.a.split(" ").map(nt); u.b = u.b.split(" ").map(nt); }

// A sweep with "." after it plays only its unison and its wall: the lead says two notes and the stab still lands.
const SECTIONS = [
	{ name: "Muster", plan: "M1 M1. M2 M3" },
	{ name: "Advance", plan: "M4 M5 M4. M5" },
	{ name: "Drill", plan: "D1 D1. D2 D2. D1 D1. D2 D2" },
	{ name: "Trio", plan: "T1 T2" },
	{ name: "Halt", plan: "M1. M2. M1. M3.", calm: true },
	{ name: "Muster 2", plan: "M1 M1 M2 M3" },
	{ name: "Drill 2", plan: "D1 D2 D1 D2 D1 D2 D1 D2" },
	{ name: "Review", plan: "M1 M4 M5 M6", thick: true },
];
const RATE = { 1: "e", 2: "q", 4: "h" }; // a sweep's chords -> its tick rate

// Lay the sweeps out bar by bar, and check that each closes onto the next one's unison (the last onto the first).
const bars = [], sweeps = [];
SECTIONS.forEach((sec, si) => {
	let n = 0;
	for (const w of sec.plan.split(" ")) {
		const u = U[w.replace(".", "")], rate = RATE[u.ch.length];
		if (u.a[0] !== u.b[0]) throw new Error(w + " does not start on a unison");
		sweeps.push({ u, sec, t: bars.length * BAR, ticks: (u.ch.length * BAR) / 8, meetOnly: w.endsWith("."), rate });
		u.ch.forEach((c, i) => bars.push({ sec, si, b: n++, chord: c, rate: sec.calm ? "calm" : rate, stab: i === 0, last: i === u.ch.length - 1 }));
	}
	if (n !== 8) throw new Error(sec.name + " is not eight bars");
});
sweeps.forEach((s, i) => { const nx = sweeps[(i + 1) % sweeps.length].u.a[0];
	if (Math.abs(s.u.a[7] - nx) > 2 || Math.abs(s.u.b[7] - nx) > 2) throw new Error("a sweep does not close onto the next unison"); });

// THE BED, one token an eighth: semitones over the root, "-" holds, "." rests, "a" a half step under the next bar's
// root. Two bars a kind; the march bar is a tuba's root and fifth, with the chord's "pah" on beats 2 and 4.
const BASS = {
	q: ["0 - . . 7 - . .", "0 - . . 7 - . a"],
	e: ["0 . 0 0 7 . 0 0", "0 . 0 0 7 . 7 12"],
	h: ["0 - - - 7 - - -", "0 - - - 7 - . a"],
	calm: ["0 - - - - - . .", "0 - - - 7 - . ."],
};
const PAH = { q: [2, 6], e: [2, 6], h: [], calm: [] };
const HAT = { // gain of each sixteenth
	q: s => s % 4 === 2 ? 0.4 : s % 4 === 0 ? 0.16 : 0,
	e: s => [0.14, 0.07, 0.4, 0.07][s % 4],
	h: s => s === 4 || s === 12 ? 0.32 : 0,
	calm: s => s % 8 === 6 ? 0.22 : 0,
};
const DRUM = { // sixteenths; ghost: quiet snare strokes; drag: a snare hit with two grace notes before it
	q: { kick: [0, 8], snare: [4], drag: [12], ghost: [] },
	e: { kick: [0, 8], snare: [4, 12], drag: [], ghost: [2, 6, 7, 10, 14, 15] },
	h: { kick: [0, 8], snare: [], drag: [12], ghost: [], soft: 0.6 },
	calm: { kick: [0], snare: [], drag: [], ghost: [], soft: 0.5 },
};

const bed = [], hat = [], drums = [], lead = [], chart = [];
const kick = (t, g) => drums.push({ t, dur: 0.16, f: 160, f1: 45, wave: "sin", a: 0.001, k: 22, g: 0.45 * g, y: 0.15 });
const snare = (t, g, hide) => {
	drums.push({ v: "noise", t, dur: 0.13, k: 30, lp: 8000, hp: 1500, a: 0.001, g: 0.35 * g, y: 0.85, wt: Math.max(0.4, Math.min(1, g)) });
	if (!hide) drums.push({ t, dur: 0.08, f: 230, f1: 150, wave: "tri", k: 40, g: 0.3 * g, hide: true });
};
// A buzz roll of 32nds from t for `beats`, growing into the stab.
const roll = (t, beats, g0, g1) => { const N = beats * 8; for (let i = 0; i < N; i++) snare(t + i * S16 / 2, g0 + (g1 - g0) * i / N, true); };

bars.forEach((bb, i) => {
	const ch = CH[bb.chord], nxt = CH[bars[(i + 1) % bars.length].chord], t0 = i * BAR, r = bb.rate, D = DRUM[r], soft = D.soft || 1;
	chart.push({ name: bb.chord, root: ch.root, tones: ch.tones, kind: r });
	const pat = BASS[r][bb.b % 2].split(" ");
	for (let e = 0; e < 8; e++) {
		if (pat[e] === "." || pat[e] === "-") continue;
		if (pat[e] === "a" && nxt.root === ch.root) continue;
		let len = 1;
		while (e + len < 8 && pat[e + len] === "-") len++;
		const p = pat[e] === "a" ? nxt.root - 1 : ch.root + +pat[e];
		bed.push({ t: t0 + e * E8, dur: len * E8 * 0.9, f: hz(p), n: p, wave: "tri", k: len > 1 ? 1.5 : 3.5, g: pat[e] === "12" ? 0.42 : 0.5 });
	}
	for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.05, k: 0.5, lp: 1500, g: 0.11, thin: true, wt: 0.6 });
	for (const e of PAH[r]) for (const p of ch.tones) bed.push({ t: t0 + e * E8, dur: E8 * 0.8, f: hz(p), n: p, wave: "tri", a: 0.004, k: 10, lp: 2200, g: 0.06, thin: true, wt: 0.4 });
	// The stab on the unison: the chord an octave up, short and hard, over the bass's root.
	if (bb.stab) for (const p of ch.tones) bed.push({ t: t0, dur: E8 * 1.4, f: hz(p + 12), n: p + 12, wave: "tri", a: 0.003, k: 6, lp: 3000, g: r === "calm" ? 0.06 : 0.1, thin: true, wt: 0.5 });

	for (let s = 0; s < 16; s++) { const g = HAT[r](s); if (g) hat.push({ v: "noise", t: t0 + s * S16, dur: 0.04, lp: 12000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.4) }); }

	// Drums. On the stab the kick and the snare hit together, with a crash on a new section. Before the next stab a
	// roll: a beat of it (a whole bar's last two beats when the section ends), at the trio and the halt quieter.
	const secEnd = bb.b === 7, rollIn = bars[(i + 1) % bars.length].stab && bb.last && (r !== "e" || bb.b % 2 === 1);
	if (bb.stab) { kick(t0, soft); snare(t0, 1.1 * soft); }
	if (bb.b === 0 && r !== "calm") drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.18, y: 0.85, wt: 0.5 });
	const rollFrom = rollIn ? (secEnd && r !== "calm" ? 8 : 12) : 16;
	for (const s of D.kick) if (!(bb.stab && s === 0) && s < rollFrom) kick(t0 + s * S16, soft * (s ? 0.85 : 1));
	for (const s of D.snare) if (s < rollFrom) snare(t0 + s * S16, soft);
	for (const s of D.ghost) if (s < rollFrom) snare(t0 + s * S16, 0.3, true);
	for (const s of D.drag) if (s < rollFrom) { const t = t0 + s * S16; snare(t - S16 / 2, 0.25, true); snare(t - S16 / 4, 0.3, true); snare(t, 0.9 * soft); }
	if (rollIn) roll(t0 + rollFrom * S16, (16 - rollFrom) / 4, 0.15 * soft, (secEnd ? 0.75 : 0.55) * soft);
});

// THE LEAD: the upper voice a quarter-duty pulse, the lower a narrower, quieter one, so the two can be told apart in
// one stem. The march ticks are short, the drill's shorter still, the trio's sung with vibrato.
for (const s of sweeps) {
	const thick = s.sec.thick, cut = { e: 0.6, q: 0.5, h: 0.9 }[s.rate];
	for (let i = 0; i < 8; i++) {
		if (s.meetOnly && i !== 0 && i !== 4) continue;
		const t = s.t + i * s.ticks, dur = s.ticks * cut, vib = s.rate === "h" ? 0.005 : 0, g = s.sec.calm ? 0.8 : 1;
		const pa = s.u.a[i], pb = s.u.b[i];
		lead.push({ t, dur, f: hz(pa), n: pa, duty: thick ? 0.5 : 0.25, dc: true, k: 1.6 / dur, vib, lp: 7000, g: 0.27 * g });
		lead.push({ t, dur, f: hz(pb), n: pb, duty: 0.125, dc: true, k: 1.6 / dur, vib, lp: 7000, g: 0.21 * g, wt: 0.6 });
		if (thick) lead.push({ t, dur, f: hz(pa - 12), n: pa - 12, duty: 0.25, dc: true, k: 1.6 / dur, lp: 5000, g: 0.09, wt: 0.4, ghost: true });
	}
}

return { ...P, name: "Invaders", level: 8, key: "D minor",
	say: "A military march in D minor at 152 bpm: two voices sweep apart and back in contrary motion, as neighbouring squadrons do, and meet on a unison stab that a snare roll lands on.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle tuba bass on 1 and 3, the chord's pah, a stab on every unison", events: bed },
		{ name: "Hat", what: "Noise hi-hat on the offbeats, sixteenths in the drill", events: hat },
		{ name: "Drums", what: "Bass drum on 1 and 3, drags, a snare roll into every stab", events: drums },
		{ name: "Lead", what: "Two pulse voices in contrary motion, meeting on the stabs, with an echo", events: lead, echo: true },
	] };
});
