// Level 10, "Jostle", version 1 (338, "Rack"): the finale. 64 bars at 168 bpm in G major, eight sections of eight.
// Jostle's crates are 1, 2 or 3 bricks a side, racked in strips of small, medium, small, large, small and medium, so
// the lead is made of figures the size of the crates: one beat (small), two (medium) and three (large), laid out in the
// strips' order. A rack is 10 beats, so it runs across the 4/4 bar and lands somewhere new each time: three racks and
// a medium crate's pickup fill a section. The low bass, the kick and the pad's stabs strike on each crate's start, the
// bass pumping octaves between, and the snare keeps a plain backbeat under it: the syncopation is the rack against the bar.
Engine.register("piece", E => {
const { hz } = E, P = E.time(168, 64), { e8: E8, s16: S16, bar: BAR } = P;
const CH = { // the bass root, its scale degree in G major (G = 0), and the chord's three tones around middle C, in semitones from A4
	G: { root: -26, deg: 0, tones: [-14, -10, -7] }, // G2; G3 B3 D4
	Am: { root: -24, deg: 1, tones: [-12, -9, -5] }, // A2; A3 C4 E4
	Bm: { root: -22, deg: 2, tones: [-15, -10, -7] }, // B2; F#3 B3 D4
	C: { root: -21, deg: 3, tones: [-14, -9, -5] }, // C3; G3 C4 E4
	D: { root: -19, deg: 4, tones: [-15, -12, -7] }, // D3; F#3 A3 D4
	Em: { root: -29, deg: 5, tones: [-14, -10, -5] }, // E2; G3 B3 E4
};
// G major from G4, by degree: 0 is G4, 7 is G5. A lead note is a degree counted from its bar's chord root, so steps
// 0, 2, 4 and 7 are chord tones and the rest pass between them.
const SCALE = [0, 2, 4, 5, 7, 9, 11], G4 = -2;
const deg = d => G4 + 12 * Math.floor(d / 7) + SCALE[((d % 7) + 7) % 7];
// The rack, in eighths: small 2, medium 4, small 2, large 6, small 2, medium 4 (10 beats). A section is three racks
// and a medium crate's tail, 64 eighths.
const RACK = ["S", "M", "S", "L", "S", "M"], SIZE = { S: 2, M: 4, L: 6 };
const STARTS = [];
for (let r = 0, e = 0; r < 3; r++) for (const c of RACK) { STARTS.push(e); e += SIZE[c]; }
STARTS.push(60);
// Each kind's figure for each crate size: steps above the chord root, "-" holds, "." rests. `tail` is the last medium
// crate, the pickup into the next section. Each rack lands on new chords, so the same figures vary by themselves.
const KINDS = {
	// The hook: an offbeat jab (small), a climb with a push across the beat (medium), a falling three-beat run from
	// the octave (large).
	rack: { S: [".", 4], M: [0, 2, "-", 4], L: [7, "-", ".", 6, 4, 2], tail: [4, ".", 2, 4] },
	// The same, its jabs answered an octave up.
	rack2: { S: [".", 7], M: [0, 2, "-", 4], L: [7, "-", ".", 6, 4, 2], tail: [4, 5, 6, 7] },
	// Knocks: the crates hit back. Repeated notes and stabs, the large crate's run reaching higher.
	knock: { S: [4, "."], M: [4, 4, ".", 7], L: [9, "-", 7, "-", 4, "."], tail: [2, ".", 4, "."] },
	// The thin section: the field creeps on alone. Only the medium and large crates sound, as long notes.
	slide: { S: [".", "."], M: [2, "-", "-", "."], L: [4, "-", "-", "-", "-", "."], tail: [0, 2, 4, 6] },
	// Spin: the hook turned over, its runs climbing where they fell.
	spin: { S: [".", 0], M: [7, 4, "-", 2], L: [0, "-", ".", 2, 4, 7], tail: [4, 2, 0, "."] },
};
const SECTIONS = [
	{ name: "Rack", kind: "rack", cells: "rack", chords: "G D Em C G D C D" },
	{ name: "Rack 2", kind: "rack", cells: "rack2", chords: "G D Em C G D C D" },
	{ name: "Knock", kind: "knock", cells: "knock", chords: "Em C G D Em C Am D" },
	{ name: "Slide", kind: "slide", cells: "slide", chords: "C C G G Am Am D D" },
	{ name: "Rack 3", kind: "rack", cells: "rack", chords: "G D Em C G D C D", thick: true },
	{ name: "Spin", kind: "spin", cells: "spin", chords: "Em Bm C G Am Em C D" },
	{ name: "Knock 2", kind: "knock", cells: "knock", chords: "Em C G D Em C Am D", thick: true },
	{ name: "Home", kind: "rack", cells: "rack2", chords: "G D Em C G D C D" },
];
// The figure of a section, 64 eighths of steps, rests and holds.
const figure = cells => STARTS.flatMap((e, i) => i === 18 ? cells.tail : cells[RACK[i % 6]]);
const HAT = { // gain of sixteenth s in bar b
	rack: s => s % 2 ? 0 : s % 4 === 2 ? 0.46 : 0.24, // eighths, the offbeat louder
	knock: s => s % 4 === 2 ? 0.48 : s % 2 ? 0.14 : 0.26, // with soft sixteenths between
	slide: s => s % 4 === 2 ? 0.3 : 0, // the offbeats alone
	spin: s => s % 4 === 2 ? 0.44 : s % 2 ? 0.18 : 0.3,
};
const SNARE = { rack: [4, 12], knock: [4, 12], slide: [], spin: [4, 12] }; // sixteenths: a plain backbeat

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind, tok = figure(KINDS[sec.cells]);
	if (tok.length !== 64 || chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	const starts = new Set(STARTS), big = new Set(STARTS.filter((e, i) => i < 18 && RACK[i % 6] === "L"));
	// The lead: each note a degree from the chord of the bar it sounds in.
	for (let i = 0; i < 64;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		let len = 1;
		while (i + len < 64 && tok[i + len] === "-") len++;
		const p = deg(CH[chords[i >> 3]].deg + tok[i]), dur = (len - 0.35) * E8, t = T0 + i * E8;
		lead.push({ t, dur, f: hz(p), n: p, duty: sec.thick ? 0.5 : 0.25, dc: true, k: 1.3 / dur, vib: len >= 3 ? 0.005 : 0, lp: 6000, g: 0.26 });
		// The thick sections double the lead an octave down, leaving the highs to the heat.
		if (sec.thick) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, k: 1.3 / dur, lp: 6000, g: 0.1, wt: 0.5, ghost: true });
		i += len;
	}
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, fill = b === 7 && kind !== "slide";
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones, kind });
		// The bass in octaves: the low root on every crate's start and on beat 1, the octave on the eighths between
		// (softer). In the thin section only the starts, held to the next.
		for (let e = 0; e < 8; e++) {
			const ae = b * 8 + e, hit = starts.has(ae) || e === 0;
			if (kind === "slide") {
				if (!hit) continue;
				let len = 1;
				while (e + len < 8 && !starts.has(ae + len)) len++;
				bed.push({ t: t0 + e * E8, dur: len * E8 * 0.9, f: hz(ch.root), n: ch.root, wave: "tri", k: 1.5, g: 0.46 });
				continue;
			}
			const p = ch.root + (hit ? 0 : 12);
			bed.push({ t: t0 + e * E8, dur: E8 * 0.85, f: hz(p), n: p, wave: "tri", k: 3, g: hit ? 0.5 : 0.3 });
		}
		// The pad: a quiet wash for the bar, and a soft stab of the chord on each crate's start.
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.05, k: 0.5, lp: 1500, g: 0.07, thin: true, wt: 0.5 });
		for (let e = 0; e < 8; e++) if (starts.has(b * 8 + e)) for (const p of ch.tones)
			bed.push({ t: t0 + e * E8, dur: E8 * 1.6, f: hz(p), n: p, wave: "tri", a: 0.008, k: 4, lp: 1500, g: kind === "slide" ? 0.07 : 0.1, thin: true, wt: 0.8 });
		for (let s = 0; s < 16; s++) {
			const g = HAT[kind](s, b);
			if (g) hat.push({ v: "noise", t: t0 + s * S16, dur: 0.04, lp: 12000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.5) });
		}
		// A crash on each new section but the thin one and the one after it.
		if (b === 0 && kind !== "slide" && SECTIONS[si - 1]?.kind !== "slide") drums.push({ v: "noise", t: t0, dur: 0.7, k: 5, lp: 10000, hp: 3000, a: 0.001, g: 0.15, y: 0.85, wt: 0.5 });
		// The kick on each crate's start and on beat 1 (beat 1 alone in the thin section); the knocks add a low tom on
		// each large crate. The fill's half bar is the snare's.
		for (let e = 0; e < 8; e++) {
			const ae = b * 8 + e, t = t0 + e * E8;
			if (fill && e >= 4) continue;
			if (kind === "slide" ? e === 0 : (starts.has(ae) || e === 0)) drums.push({ t, dur: 0.16, f: 150, f1: 44, wave: "sin", a: 0.001, k: 22, g: e === 0 ? 0.5 : 0.4, y: 0.15 });
			if (kind === "knock" && big.has(ae)) drums.push({ t: t + S16, dur: 0.2, f: 130, f1: 80, wave: "sin", a: 0.001, k: 14, g: 0.3, y: 0.3 });
		}
		// The fill: the tail's medium crate as a snare run of sixteenths, growing into the next section.
		const hits = fill ? SNARE[kind].filter(s => s < 8).concat([8, 10, 11, 12, 13, 14, 15]) : SNARE[kind];
		for (const s of hits) {
			const t = t0 + s * S16, g = fill && s >= 8 ? 0.5 + (s - 8) * 0.07 : 1;
			drums.push({ v: "noise", t, dur: 0.12, k: 30, lp: 7000, hp: 1200, a: 0.001, g: 0.35 * g, y: 0.85 });
			drums.push({ t, dur: 0.08, f: 210, f1: 140, wave: "tri", k: 40, g: 0.3 * g, hide: true });
		}
	}
});

return { ...P, name: "Jostle", level: 10, key: "G major", say: "Rack: a driving finale in G major at 168 bpm. Figures one, two and three beats long, the sizes of the crates, set out in the strips' order across the bar, with an octave bass and the kick on every crate.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass in octaves, the root and a pad stab on each crate", events: bed },
		{ name: "Hat", what: "Noise hi-hat in eighths, offbeats up", events: hat },
		{ name: "Drums", what: "Kick on every crate, backbeat snare, a snare run into each section", events: drums },
		{ name: "Lead", what: "Pulse figures sized as the crates, small, medium, small, large, small, medium", events: lead, echo: true },
	] };
});
