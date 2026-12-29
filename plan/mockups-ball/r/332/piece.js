// Level 8, "Invaders", version 1 ("Descent", 332): E minor at 128 bpm, 48 bars in six sections of eight.
// The arcade's four-note bass falls a note a beat, each note a tick of the squadron. The lead sweeps down and up over
// four bars, as a squadron sweeps, and at the wall (the fourth bar's last beat) drops a fourth, the step toward the
// paddle. In the last two sections the ticks double to eighths, as a thinned squadron ticks quicker; the tempo stays.
Engine.register("piece", E => {
const { hz } = E, P = E.time(128, 48), { beat: BEAT, e8: E8, s16: S16, bar: BAR } = P;
// Notes with sharps: "F#5" -> semitones from A4.
const NAMES = { C: -9, D: -7, E: -5, F: -4, G: -2, A: 0, B: 2 };
const n = s => NAMES[s[0]] + (s[1] === "#" ? 1 : 0) + 12 * (+s[s.length - 1] - 4);
// The chord of each bar: its root, the pad's tones around middle C and the bass's four-note fall from the root, whose
// last note steps (or, from B, leaps back up) into the next bar's root.
const CH = {
	Em: { root: -17, tones: [-10, -5, -2], fall: "E3 D3 C3 B2" },
	C: { root: -21, tones: [-9, -5, -2], fall: "C3 B2 A2 G2" },
	Am: { root: -24, tones: [-12, -9, -5], fall: "A2 G2 F#2 E2" },
	B: { root: -22, tones: [-10, -6, -3], fall: "B2 A2 G2 F#2" },
	D: { root: -19, tones: [-12, -7, -3], fall: "D3 C3 B2 A2" },
};
for (const c of Object.values(CH)) { c.fall = c.fall.split(" ").map(n); if ((c.fall[0] - c.root) % 12) throw new Error("a fall that does not start on its root"); }
const T = s => s.trim().split(/\s+/);

// The lead, one token an eighth: a note, "-" holds it, "." rests. Four bars of eight a line.
// The sweep: down B A G F# E onto C, up again from C to the top, B5, held; then the drop of a fourth to F#5 at the wall.
const P1 = `B5 - A5 - G5 - F#5 -  E5 - - - C5 - - -  . . C5 - E5 - A5 -  B5 - - - - - F#5 -`;
// The second sweep starts where the drop left it and swings wider, down to G4 and up from A4, to the same wall.
const P2 = `. . E5 - D5 - B4 -  G4 - - - . . . .  A4 - C5 - E5 - A5 -  B5 - - - - - F#5 -`;
// The first wave: one sweep, then the bass and the ticks alone, and the drop again to lead in.
const WAVE = T(P1 + ` . . . . . . . .  . . . . . . . .  . . . . . . . .  . . . . . . F#5 -`);
const SWEEP = T(P1 + " " + P2);
// The flank: the neighbouring squadron, sweeping the other way, up first and then down, dropping a fourth (B4 to F#4)
// at its wall; its second half climbs out of the bottom into the next section.
const FLANK = T(`. . A4 - C5 - E5 -  G5 - B5 - - - . .  A5 - G5 - E5 - C5 -  D#5 - - - B4 - F#4 -
                 . . A4 - C5 - E5 -  G5 - B5 - - - . .  A5 - F#5 - D5 - A4 -  B4 - - - D#5 - F#5 -`);
// The thin section: a long note every other bar, a chord tone each.
const BUNKER = T(`E5 - - - - - . .  . . . . . . . .  G5 - - - - - . .  . . . . . . . .
                  E5 - - - - - . .  . . . . . . . .  F#5 - - - - - . .  . . . . . . . .`);

const A_CH = "Em C Am B Em C Am B", B_CH = "Am Em C B Am Em D B";
// `kind` picks the hat and drum patterns; `bass` is "q" (the fall in quarters), "h" (root and fifth in halves) or "e"
// (the fall twice, in eighths). `thick` doubles the lead an octave below.
const SECTIONS = [
	{ name: "Wave", kind: "wave", chords: A_CH, lead: WAVE, bass: "q" },
	{ name: "Sweep", kind: "main", chords: A_CH, lead: SWEEP, bass: "q" },
	{ name: "Flank", kind: "main", chords: B_CH, lead: FLANK, bass: "q" },
	{ name: "Bunker", kind: "thin", chords: "Em Em C C Am Am B B", lead: BUNKER, bass: "h" },
	{ name: "Thinning", kind: "fast", chords: B_CH, lead: FLANK, bass: "e" },
	{ name: "Last ones", kind: "fast", chords: A_CH, lead: SWEEP, bass: "e", thick: true },
];
const HAT = { // the gain of each sixteenth
	wave: s => s % 4 === 0 ? 0.32 : 0,
	main: s => s % 4 === 0 ? 0.45 : s % 4 === 2 ? 0.2 : 0,
	thin: s => s % 8 === 4 ? 0.28 : 0,
	fast: s => s % 2 === 0 ? (s % 4 === 0 ? 0.45 : 0.3) : 0.1,
};
const KICK = { wave: [0, 8], main: [0, 8], thin: [0], fast: [0, 4, 8, 12] };
const SNARE = { wave: [12], main: [4, 12], thin: [], fast: [4, 12] };
const GATE = 0.8; // the share of its slot a lead note sounds for: detached, a tick

function read(tok, want, who) {
	if (tok.length !== want) throw new Error(`${who} has ${tok.length} steps, not ${want}`);
	const out = [];
	let last = null;
	tok.forEach((x, at) => {
		if (x === ".") last = null;
		else if (x === "-") { if (!last) throw new Error(`${who}: a hold after a rest at step ${at}`); last.len++; }
		else { last = { at, len: 1, p: n(x) }; if (Number.isNaN(last.p)) throw new Error(`${who}: bad note ${x}`); out.push(last); }
	});
	return out;
}
const tick = (t, len, p, g) => ({ t, dur: len * 0.55, f: hz(p), f1: hz(p) * 0.985, n: p, wave: "tri", k: 3.5 / len, g });

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind;
	if (chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (const x of read(sec.lead, 64, sec.name + "'s lead")) {
		const t = T0 + x.at * E8, dur = x.len * E8 * GATE;
		lead.push({ t, dur, f: hz(x.p), n: x.p, duty: 0.25, dc: true, k: 1.3 / dur, vib: x.len >= 4 ? 0.005 : 0, lp: 6500, g: 0.22 });
		if (sec.thick) lead.push({ t, dur, f: hz(x.p - 12), n: x.p - 12, duty: 0.5, k: 1.3 / dur, lp: 3000, g: 0.08, thin: true, wt: 0.4, ghost: true });
	}
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, fill = b === 7;
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones, kind, kicks: KICK[kind] });
		// The bass: the squadron's ticks, beat 1 always the root.
		if (sec.bass === "q") ch.fall.forEach((p, i) => bed.push(tick(t0 + i * BEAT, BEAT, p, i ? 0.44 : 0.52)));
		else if (sec.bass === "e") for (let i = 0; i < 8; i++) bed.push(tick(t0 + i * E8, E8 * 1.4, ch.fall[i % 4], i % 2 ? 0.34 : i ? 0.46 : 0.52));
		else [ch.root, ch.root + 7 - 12 * (ch.root + 7 > -17)].forEach((p, i) => bed.push({ t: t0 + i * 2 * BEAT, dur: 2 * BEAT * 0.85, f: hz(p), n: p, wave: "tri", k: 1.2, g: 0.5 }));
		// The pad: the chord swelling in over each bar, behind the ticks.
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.15, k: 0.4, lp: 1500, g: 0.13, thin: true, wt: 0.6 });
		for (let s = 0; s < 16; s++) {
			const g = HAT[kind](s);
			if (g) hat.push({ v: "noise", t: t0 + s * S16, dur: 0.04, lp: 12000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.5) });
		}
		if (b === 0 && (kind === "main" || kind === "fast")) drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.16, y: 0.85, wt: 0.5 });
		for (const s of KICK[kind]) if (!(fill && s >= 12)) drums.push({ t: t0 + s * S16, dur: 0.16, f: 160, f1: 45, wave: "sin", a: 0.001, k: 22, g: s % 8 === 4 ? 0.32 : 0.45, y: 0.15 });
		// The wall: on the fourth bar's last beat two toms, the second a fourth below the first, as the squadron steps.
		if (b === 3 && kind !== "thin") [[12, 150], [14, 112]].forEach(([s, f]) => drums.push({ t: t0 + s * S16, dur: 0.2, f, f1: f * 0.8, wave: "tri", a: 0.001, k: 16, g: 0.34, y: 0.4 }));
		const hits = fill ? (kind === "thin" ? [12, 14] : kind === "fast" ? [4, 8, 10, 12, 13, 14, 15] : [4, 12, 13, 14, 15]) : SNARE[kind];
		for (const s of hits) {
			const t = t0 + s * S16, g = fill && s >= 12 && kind !== "thin" ? 0.5 + (s - 12) * 0.17 : kind === "wave" ? 0.6 : 1;
			drums.push({ v: "noise", t, dur: 0.13, k: 30, lp: 8000, hp: 1500, a: 0.001, g: 0.35 * g, y: 0.85 });
			drums.push({ t, dur: 0.08, f: 230, f1: 150, wave: "tri", k: 40, g: 0.3 * g, hide: true });
		}
	}
});

return { ...P, name: "Invaders", level: 8, key: "E minor",
	say: "A descent in E minor at 128 bpm: the arcade's four-note bass falling a tick a beat, a lead that sweeps down and up and drops a fourth at each wall, and ticks that double to eighths as the squadrons thin.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass ticking down four notes a bar, soft chord pad", events: bed },
		{ name: "Hat", what: "Noise hi-hat on the ticks, eighths as they quicken", events: hat },
		{ name: "Drums", what: "Kick, backbeat snare, two toms stepping down at each wall", events: drums },
		{ name: "Lead", what: "Pulse-wave sweeps that drop a fourth at the wall, with an echo", events: lead, echo: true },
	] };
});
