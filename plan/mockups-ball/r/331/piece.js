// Level 7, "Teeth", version 3, "Zipper": 64 bars at 160 bpm in G minor (with D major as its dominant), eight
// sections of eight bars. Two combs, one from the ceiling and one from the floor, bite into the gap between them,
// so the lead is two voices in contrary motion: the ceiling's steps down the scale as the floor's steps up, closing
// to a unison on the bar's last beat, then opening wide again on the next bar's first. In the bite sections the
// floor's voice lands a sixteenth after the ceiling's, as the floor's comb follows the ceiling's, and in the trade
// sections the two voices swap walls each bar, as the combs do half a cycle on. The hats are gated sixteenths that
// thin out as the jaw closes; the kick lands on each closing, twice when the floor lags.
Engine.register("piece", E => {
const { hz } = E, P = E.time(160, 64), { e8: E8, s16: S16, bar: BAR } = P;
// Notes with sharps and flats ("Bb4", "F#5"): E.n reads white notes only.
const PC = { C: -9, D: -7, E: -5, F: -4, G: -2, A: 0, B: 2 };
const nt = s => PC[s[0]] + (s[1] === "b" ? -1 : s[1] === "#" ? 1 : 0) + 12 * (+s[s.length - 1] - 4);
const CH = { // the bass root and the chord's three tones around middle C, in semitones from A4
	Gm: { root: -26, tones: [-14, -11, -7] }, // G2; G3 Bb3 D4
	Eb: { root: -30, tones: [-14, -11, -6] }, // Eb2; G3 Bb3 Eb4
	Cm: { root: -33, tones: [-14, -9, -6] }, // C2; G3 C4 Eb4
	D: { root: -31, tones: [-15, -12, -7] }, // D2; F#3 A3 D4: the dominant, with the leading tone
	F: { root: -28, tones: [-16, -12, -9] }, // F2; F3 A3 C4
	Bb: { root: -23, tones: [-16, -11, -7] }, // Bb2; F3 Bb3 D4
};
// The scale each chord's bar moves in: G natural minor, with F# under D.
const SCALE = { Gm: "G A Bb C D Eb F", Eb: "G A Bb C D Eb F", Cm: "G A Bb C D Eb F", F: "G A Bb C D Eb F", Bb: "G A Bb C D Eb F", D: "G A Bb C D Eb F#" };
const ladder = ch => { // the bar's scale as semitones from A4, every octave from 2 to 6, low to high
	const out = [];
	for (let o = 2; o <= 6; o++) for (const s of SCALE[ch].split(" ")) out.push(nt(s + o));
	return out.sort((x, y) => x - y);
};
// One section: its chords, the unison each bar closes on (one of the chord's tones), and how its two voices move.
// With eighth steps the jaw opens six scale steps each way, so those sections close at C5 or lower, keeping the
// ceiling's voice under the heat's arps.
//   step   eighths a note (2: quarters; 1: eighths, so the jaw opens twice as wide)
//   lag    the floor's voice lands a sixteenth after the ceiling's (the bite)
//   trade  the voices swap walls each bar: the thin pulse comes from below on the odd bars
//   chop   each note cut to a sixteenth: teeth with gaps between them
//   only   the thin section: the voices sound only the closing, the unison, and the bar's first note
//   thick  the unison is doubled an octave down (a ghost), to give the closing weight without the highs
const SECTIONS = [
	{ name: "Zip", kind: "zip", chords: "Gm Eb Cm D Gm Eb F D", meet: "D5 Eb5 Eb5 D5 Bb4 G4 A4 A4", step: 2 },
	{ name: "Bite", kind: "zip", chords: "Gm Eb Cm D Gm Eb F D", meet: "Bb4 G4 C5 A4 G4 Bb4 C5 F#4", step: 1, lag: true },
	{ name: "Trade", kind: "trade", chords: "Bb F Eb D Bb F Cm D", meet: "D5 C5 Bb4 A4 F5 C5 C5 D5", step: 2, trade: true },
	{ name: "Teeth", kind: "teeth", chords: "Cm Gm Eb D Cm Gm F D", meet: "C5 Bb4 Bb4 A4 G4 G4 A4 F#4", step: 1, chop: true },
	{ name: "Gap", kind: "gap", chords: "Gm Gm Eb Eb Cm Cm D D", meet: "D5 Bb4 Bb4 G4 G4 Eb5 D5 F#4", step: 2, only: true },
	{ name: "Bite 2", kind: "zip", chords: "Gm Eb Cm D Gm Eb F D", meet: "G4 Bb4 C5 F#4 Bb4 G4 A4 A4", step: 1, lag: true, thick: true },
	{ name: "Trade 2", kind: "trade", chords: "Bb F Eb D Bb F Cm D", meet: "Bb4 C5 G4 A4 F4 A4 C5 A4", step: 1, trade: true, lag: true },
	{ name: "Home", kind: "zip", chords: "Gm Eb Cm D Gm Eb Cm D", meet: "D5 Eb5 C5 A4 G4 Bb4 Eb5 D5", step: 2 },
];
// The bass: semitones above the root for each eighth ("." rests, "-" holds), by section. The floor rises to the
// octave on the closing; in the trade sections it falls to the root instead, having swapped walls.
const BASS = {
	zip: "0 . 0 7 . 7 12 -", trade: "12 . 12 7 . 7 0 -", teeth: "0 0 . 0 0 . 12 .", gap: "0 - - - - - 12 -",
};
// The hats' gate: which sixteenths sound. It thins as the jaw closes (four, three, two, then one a beat), so the
// closing beat is nearly bare under the kick; the trade sections run it the other way round.
const GATE = { zip: "xxxx xxx. xx.. x...", trade: "x... xx.. xxx. xxxx", teeth: "xx.x xx.x xx.x x...", gap: "..x. ..x. ..x. x..." };
const KICK = { zip: [0, 6], trade: [0, 6], teeth: [0, 3, 6], gap: [0] }; // sixteenths; the closing's kick is added below
const SNARE = { zip: [4, 10], trade: [4, 10], teeth: [4, 10], gap: [8] };
const FILL = [8, 10, 11, 14, 15]; // a section's last bar: snares round the closing, growing into the next section

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), meet = sec.meet.split(" "), T0 = si * 8 * BAR, kind = sec.kind;
	if (chords.length !== 8 || meet.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (let b = 0; b < 8; b++) {
		const name = chords[b], ch = CH[name], t0 = T0 + b * BAR, fill = b === 7;
		if (!ch) throw new Error("no chord " + name);
		chart.push({ name, root: ch.root, tones: ch.tones, kind });

		// The lead. The closing is beat 4 (eighth 6); before it, `count` notes a `step` apart from eighth 0. The ceiling
		// starts `count` steps of the scale above the unison and steps down to it, the floor as far below and steps up.
		const L = ladder(name), u = nt(meet[b]), ui = L.indexOf(u);
		if (ui < 0) throw new Error(`${sec.name} bar ${b + 1}: ${meet[b]} is not in ${name}'s scale`);
		const count = 6 / sec.step, swap = sec.trade && b % 2 === 1;
		const voice = (dir, thin, late) => { // dir -1: the ceiling (from above), 1: the floor
			const duty = thin ? 0.125 : 0.5, g = thin ? 0.2 : 0.14, off = late && sec.lag ? S16 : 0;
			for (let i = 0; i < count; i++) {
				if (sec.only && i > 0) continue;
				const p = L[ui - dir * (count - i)], t = t0 + i * sec.step * E8 + off;
				const dur = sec.chop ? S16 * 0.9 : sec.step * E8 * 0.75;
				lead.push({ t, dur, f: hz(p), n: p, duty, dc: true, k: 1.5 / dur, lp: 5000, g });
			}
			// The unison: held for the closing beat, with a little vibrato.
			const dur = 2 * E8 - off - 0.02;
			lead.push({ t: t0 + 6 * E8 + off, dur, f: hz(u), n: u, duty, dc: true, k: 1 / dur, vib: 0.004, lp: 5000, g });
		};
		voice(-1, !swap, false); // the ceiling: the thin pulse, unless they have traded walls
		voice(1, swap, true); // the floor, a sixteenth late in the bite
		if (sec.thick) lead.push({ t: t0 + 6 * E8, dur: 2 * E8 - 0.02, f: hz(u - 12), n: u - 12, duty: 0.25, dc: true, k: 1.5 / E8, lp: 4000, g: 0.1, wt: 0.5, ghost: true });

		// The bed: the bass, then a soft pad for the bar with a stab on the closing.
		const pat = BASS[kind].split(" ");
		for (let e = 0; e < 8; e++) {
			if (pat[e] === "." || pat[e] === "-") continue;
			let len = 1;
			while (e + len < 8 && pat[e + len] === "-") len++;
			const up = +pat[e], p = ch.root + up, closing = e === 6;
			bed.push({ t: t0 + e * E8, dur: len * E8 * 0.9, f: hz(p), n: p, wave: "tri", k: len > 2 ? 1.2 : 3, g: closing ? 0.5 : up === 0 ? 0.46 : 0.34 });
		}
		for (const p of ch.tones) {
			bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.08, k: 0.8, lp: 1400, g: 0.08, thin: true, wt: 0.5 });
			bed.push({ t: t0 + 6 * E8, dur: E8 * 1.6, f: hz(p), n: p, wave: "tri", a: 0.006, k: 4, lp: 1600, g: 0.1, thin: true, wt: 0.8 });
		}

		// The hats, through the gate. The beat is a little louder than the sixteenths between.
		const gate = GATE[kind].replace(/ /g, "");
		for (let s = 0; s < 16; s++) {
			if (gate[s] !== "x") continue;
			const g = [0.42, 0.18, 0.28, 0.18][s % 4];
			hat.push({ v: "noise", t: t0 + s * S16, dur: 0.035, lp: 12000, hp: 6500, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.42) });
		}
		if (b === 7 && kind !== "gap") hat.push({ v: "noise", t: t0 + 14 * S16, dur: 0.16, k: 18, lp: 12000, hp: 5000, a: 0.001, g: 0.32, y: 0.5 });

		// The drums. A crash on a new section; the kick on beat 1 and on the closing, a second one a sixteenth after it
		// where the floor lags.
		if (b === 0 && kind !== "gap") drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.14, y: 0.85, wt: 0.5 });
		const kicks = KICK[kind].filter(s => !(fill && s >= 8)).concat(sec.lag ? [12, 13] : [12]);
		for (const s of kicks) drums.push({ t: t0 + s * S16, dur: 0.17, f: 150, f1: 44, wave: "sin", a: 0.001, k: 20, g: s === 12 ? 0.5 : s === 13 ? 0.4 : s === 0 ? 0.46 : 0.34, y: 0.15 });
		const hits = fill && kind !== "gap" ? SNARE[kind].filter(s => s < 8).concat(FILL) : SNARE[kind];
		for (const s of hits) {
			const t = t0 + s * S16, g = fill && s >= 8 ? 0.55 + (s - 8) * 0.06 : 1;
			drums.push({ v: "noise", t, dur: 0.12, k: 30, lp: 7000, hp: 1200, a: 0.001, g: 0.32 * g, y: 0.85 });
			drums.push({ t, dur: 0.08, f: 210, f1: 140, wave: "tri", k: 40, g: 0.26 * g, hide: true });
		}
	}
});

return { ...P, name: "Teeth", level: 7, key: "G minor",
	say: "Zipper: G minor at 160 bpm. Two pulse voices in contrary motion, one from above and one from below, close to a unison on every bar's last beat and open again, over gated sixteenth hats and a kick on each closing.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass rising to the octave on each closing, soft pad", events: bed },
		{ name: "Hat", what: "Sixteenth hats through a gate that shuts as the jaw closes", events: hat },
		{ name: "Drums", what: "Kick on each closing, doubled when the floor lags; snare and fills", events: drums },
		{ name: "Lead", what: "Two pulse voices in contrary motion, closing to a unison each bar", events: lead, echo: true },
	] };
});
