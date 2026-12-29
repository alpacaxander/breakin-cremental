// Level 9, "Locks", version 1 (335): Airlock. B flat minor at 132 bpm, 56 bars in seven sections of eight.
// The field moves in four equal beats, close, move, open, move, so the piece runs on a four-bar cycle: bar 1 a falling
// arpeggio (the doors shutting front to back) that lands on a hard unison stab, bar 2 a heavy step hit, bar 3 the
// arpeggio rising (the doors opening back to front) with a hiss of air, bar 4 a step hit. The bed's lowpass closes as
// the doors shut and stays shut while the rooms are sealed, then opens with them.
Engine.register("piece", E => {
const { hz } = E, P = E.time(132, 56), { beat: BEAT, e8: E8, s16: S16, bar: BAR } = P;
// Notes with flats: a letter, an optional "b", an octave. "Bb4" -> 1.
const NAMES = { C: -9, D: -7, E: -5, F: -4, G: -2, A: 0, B: 2 };
const nf = s => NAMES[s[0]] - (s[1] === "b" ? 1 : 0) + 12 * (+s[s.length - 1] - 4);
const CH = { // the bass root and the chord's three tones around middle C, in semitones from A4
	Bbm: { root: -23, tones: [-11, -8, -4] }, // Bb2; Bb3 Db4 F4
	Gb: { root: -27, tones: [-11, -8, -3] }, // Gb2; Bb3 Db4 Gb4
	Ab: { root: -25, tones: [-13, -9, -6] }, // Ab2; Ab3 C4 Eb4
	Ebm: { root: -30, tones: [-11, -6, -3] }, // Eb2; Bb3 Eb4 Gb4
	F: { root: -28, tones: [-12, -9, -4] }, // F2; A3 C4 F4: the dominant, with the leading tone
	Db: { root: -32, tones: [-13, -8, -4] }, // Db2; Ab3 Db4 F4
};
const T = s => s.trim().split(/\s+/);
const CYCLE = ["close", "shut", "open", "step"]; // the bar's place in the four-bar cycle
// The lead's own lines, one token an eighth ("-" holds, "." rests). In the arpeggio sections the close and open bars
// are left to the arpeggio and only the move bars (2 and 4 of each cycle) are written.
const REST = T(". . . . . . . .  ".repeat(8));
// Tags in the move bars: a held tense note while sealed, a short figure on the step.
const TAG = T(`. . . . . . . .  . . Db5 - - - C5 -   . . . . . . . .  Eb5 - . C5 Eb5 - . .
               . . . . . . . .  . . Db5 - - - Eb5 -  . . . . . . . .  C5 - . A4 C5 - . .`);
const TAG2 = T(`. . . . . . . .  F5 - - - Gb5 - F5 -  . . . . . . . .  A4 - C5 - Eb5 - C5 -
                . . . . . . . .  Gb5 - - - F5 - Db5 - . . . . . . . .  C5 - A4 - C5 - F5 -`);
// The corridor's tune, long notes over the open field while the doors move in the bed.
const TUNE = T(`Bb4 - - - Db5 - - -  Gb5 - - - - - F5 Eb5  F5 - - - - - . .  Eb5 - - C5 Ab4 - - .
                Gb4 - - - Bb4 - - -  Eb5 - - - - - Db5 -  C5 - - - A4 - - -  C5 - Eb5 - - - . .`);
const TUNE2 = T(`Db5 - - - Gb5 - - -  Bb5 - - - - - Ab5 Gb5  Ab5 - - - F5 - - .  Eb5 - - - C5 - Eb5 -
                 Gb5 - - - - - F5 Eb5  Bb4 - - - Eb5 - - -  F5 - - - Eb5 - C5 -  A4 - - - C5 - . .`);
// The thin section: only the stabs and, in each open bar, one long note.
const LONG = T(`. . . . . . . .  . . . . . . . .  Db5 - - - - - - .  . . . . . . . .
                . . . . . . . .  . . . . . . . .  C5 - - - - - - .   . . . . . . . .`);
const A_CH = "Bbm Bbm Gb Ab Bbm Bbm Ebm F", B_CH = "Gb Gb Db Ab Ebm Ebm F F";
const SECTIONS = [
	{ name: "Close", drums: "light", hats: "light", arp: true, line: REST },
	{ name: "Airlock", drums: "full", hats: "full", arp: true, line: TAG },
	{ name: "Corridor", drums: "half", hats: "full", bedArp: true, line: TUNE },
	{ name: "Sealed", drums: "thin", hats: "none", stab: true, line: LONG, pedal: true },
	{ name: "Pressure", drums: "full", hats: "busy", arp: true, thick: true, line: TAG2, chords: "Bbm Bbm Ebm F Gb Gb Ab F" },
	{ name: "Corridor 2", drums: "full", hats: "full", bedArp: true, line: TUNE2 },
	{ name: "Airlock", drums: "full", hats: "full", arp: true, line: TAG },
];
const CHORDS = ["", "", B_CH, "Bbm Bbm Gb Gb Ebm Ebm F F"]; // sections 1, 2 and 7 play A_CH, 4 its own
// The bass: semitones above the root for each eighth, by the bar's place in the cycle. The close bar's root on eighth 6
// is the stab; the shut bar holds (the rooms are sealed); the open bar climbs; the step bar lands and pushes on.
const BASS = { close: "0 - . 0 . 12 0 .", shut: "0 - - - - - 0 .", open: "0 . 7 . 12 . 7 .", step: "0 - - . 0 . 7 ." };
// The pad's lowpass on each beat: closing with the doors, shut while sealed, opening with them, open on the step.
const LP = { close: [2400, 1400, 800, 450], shut: [420, 420, 420, 420], open: [450, 800, 1400, 2400], step: [2400, 2400, 2400, 2400] };
const STAB = 12; // the stab's sixteenth in the close bar: beat 4
const KICK = { // sixteenths, by drum style and the bar's place in the cycle; the step bars' beat 1 is the step hit
	light: { close: [0], shut: [], open: [0], step: [] },
	full: { close: [0, 6], shut: [10], open: [0, 8], step: [10, 14] },
	half: { close: [0], shut: [10], open: [0, 10], step: [] },
	thin: { close: [], shut: [], open: [], step: [] },
};
const SNARE = {
	light: { close: [], shut: [12], open: [], step: [12] },
	full: { close: [4], shut: [4, 12], open: [4, 12], step: [4, 12] },
	half: { close: [], shut: [8], open: [8], step: [8] },
	thin: { close: [], shut: [], open: [], step: [] },
};
const FILL = [10, 12, 13, 14, 15]; // the section's last bar (a step bar) rolls into the next
const STEP_G = { light: 0.8, full: 1, half: 0.9, thin: 0.6 };
const ladder = tones => { const t = [...tones].sort((x, y) => x - y); return [0, 1, 2, 3, 4, 5].map(i => t[i % 3] + 12 * Math.floor(i / 3)); };
const stabPitch = root => (((root + 3) % 12) + 12) % 12 - 3; // the root's note from Gb4 to F5

const bed = [], hat = [], drums = [], lead = [], chart = [];
const snare = (t, g) => {
	drums.push({ v: "noise", t, dur: 0.13, k: 30, lp: 7000, hp: 1200, a: 0.001, g: 0.35 * g, y: 0.85 });
	drums.push({ t, dur: 0.08, f: 200, f1: 130, wave: "tri", k: 40, g: 0.3 * g, hide: true });
};
const kick = (t, g) => drums.push({ t, dur: 0.18, f: 150, f1: 44, wave: "sin", a: 0.001, k: 20, g: 0.5 * g, y: 0.15 });
SECTIONS.forEach((sec, si) => {
	const chords = (sec.chords || CHORDS[si] || A_CH).split(" "), T0 = si * 8 * BAR, tok = sec.line;
	if (tok.length !== 64 || chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (let i = 0; i < 64;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		let len = 1;
		while (i + len < 64 && tok[i + len] === "-") len++;
		const p = nf(tok[i]), dur = (len - 0.25) * E8, t = T0 + i * E8;
		if (Number.isNaN(p)) throw new Error("bad note " + tok[i]);
		lead.push({ t, dur, f: hz(p), n: p, duty: 0.25, dc: true, k: 1.1 / dur, vib: len >= 4 ? 0.005 : 0, lp: 5000, g: 0.19 });
		i += len;
	}
	for (let b = 0; b < 8; b++) {
		const name = chords[b], ch = CH[name], t0 = T0 + b * BAR, kind = CYCLE[b % 4], fill = b === 7, stab = t0 + STAB * S16;
		if (!ch) throw new Error("bad chord " + name);
		chart.push({ name, root: ch.root, tones: ch.tones, kind });
		const rungs = ladder(ch.tones), sp = stabPitch(ch.root);
		// The doors: six notes falling front to back, then the stab; or six rising back to front, the top note held.
		if ((sec.arp || sec.bedArp) && (kind === "close" || kind === "open")) {
			const seq = kind === "close" ? rungs.slice().reverse() : rungs;
			seq.forEach((p, e) => {
				const t = t0 + e * E8, len = kind === "open" && e === 5 ? 3 : 1, dur = (len - 0.25) * E8;
				if (sec.arp) {
					lead.push({ t, dur, f: hz(p), n: p, duty: sec.thick ? 0.5 : 0.25, dc: true, k: 1.4 / dur, lp: 5000, g: 0.17 });
					if (sec.thick) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, k: 1.4 / dur, lp: 3000, g: 0.065, wt: 0.5, ghost: true });
				} else bed.push({ t, dur, f: hz(p), n: p, wave: "tri", a: 0.004, k: 1.6 / dur, lp: 2400, g: 0.16, thin: true, wt: 0.6 });
			});
		}
		// The stab: every voice on the root at once, as the last door meets in the middle.
		if (kind === "close" && (sec.arp || sec.stab)) {
			const g = sec.stab ? 0.6 : 1;
			lead.push({ t: stab, dur: E8 * 0.9, f: hz(sp), n: sp, duty: 0.5, k: 7, lp: 4000, g: 0.23 * g });
			lead.push({ t: stab, dur: E8 * 0.9, f: hz(sp - 12), n: sp - 12, duty: 0.25, dc: true, k: 7, lp: 3000, g: 0.09 * g, ghost: true });
		}
		// The bass.
		const pat = T(sec.pedal ? "0 - - - - - - -" : BASS[kind]);
		for (let e = 0; e < 8; e++) {
			if (pat[e] === "." || pat[e] === "-") continue;
			let len = 1;
			while (e + len < 8 && pat[e + len] === "-") len++;
			const up = +pat[e], p = ch.root + up, accent = kind === "close" && e === 6;
			bed.push({ t: t0 + e * E8, dur: len * E8 * 0.9, f: hz(p), n: p, wave: "tri", k: len > 2 ? 1.2 : 3, g: accent ? 0.56 : up ? 0.34 : len > 2 ? 0.4 : 0.48 });
		}
		// The pad: the chord on each beat, through the doors' lowpass. On the stab it narrows to the root.
		LP[kind].forEach((lp, q) => {
			const tones = kind === "close" && q === 3 ? [sp - 12] : ch.tones, top = sec.pedal ? Math.min(lp, 1600) : lp;
			for (const p of tones) bed.push({ t: t0 + q * BEAT, dur: BEAT * 1.05, f: hz(p), n: p, wave: "tri", a: 0.03, k: 1.4, lp: top, g: tones.length === 1 ? 0.16 : 0.1, thin: true, wt: 0.5 });
		});
		// Hats: muffled while the rooms are sealed; sixteenths there in Pressure; a hiss of air as the doors open.
		if (kind === "open") hat.push({ v: "noise", t: t0, dur: BAR * 0.5, a: 0.02, k: 4, lp: 9000, lp1: 2500, hp: 1500, g: sec.hats === "none" ? 0.14 : 0.22, y: 0.5 });
		for (let s = 0; s < 16 && sec.hats !== "none"; s++) {
			const t = t0 + s * S16, sealed = kind === "shut";
			let g = 0;
			if (sec.hats === "light") g = s % 4 === 2 ? 0.4 : 0;
			else if (sec.hats === "busy" && sealed) g = [0.45, 0.2, 0.32, 0.2][s % 4];
			else g = s % 4 === 2 ? 0.5 : s % 4 === 0 ? 0.26 : 0;
			if (g) hat.push({ v: "noise", t, dur: 0.04, lp: sealed ? 5000 : 12000, hp: 6000, a: 0.001, g: sealed ? g * 0.8 : g, y: 0.5, wt: Math.min(1, g / 0.5) });
		}
		// Drums.
		const ds = sec.drums;
		if (b === 0 && ds !== "light" && ds !== "thin") drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.15, y: 0.85, wt: 0.5 });
		if (kind === "shut" || kind === "step") { // the step hit: the field moving two columns
			const g = STEP_G[ds];
			drums.push({ t: t0, dur: 0.4, f: 130, f1: 36, wave: "sin", a: 0.001, k: 9, g: 0.62 * g, y: 0.15 });
			drums.push({ t: t0, dur: 0.22, f: 62, f1: 41, duty: 0.5, a: 0.001, k: 14, lp: 320, g: 0.3 * g, y: 0.2 });
			drums.push({ v: "noise", t: t0, dur: 0.18, k: 22, lp: 1100, a: 0.001, g: 0.3 * g, y: 0.4 });
		}
		if (kind === "close") { const g = ds === "thin" ? 0.6 : 1; kick(stab, 1.1 * g); snare(stab, 1.1 * g); }
		for (const s of KICK[ds][kind]) if (!(fill && s >= 10)) kick(t0 + s * S16, s % 4 ? 0.7 : 1);
		const hits = fill ? SNARE[ds][kind].filter(s => s < 10).concat(FILL) : SNARE[ds][kind];
		for (const s of hits) snare(t0 + s * S16, fill && s >= 10 ? (ds === "thin" ? 0.4 : 0.55) + (s - 10) * 0.08 : 1);
	}
});

return { ...P, name: "Locks", level: 9, key: "B♭ minor", say: "Airlock: B♭ minor at 132 bpm, on a four-bar cycle: an arpeggio falls as the doors shut and lands on a unison stab, a heavy step, the arpeggio rises as they open, another step, the pad's filter closing while the rooms are sealed.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass, a pad whose filter shuts with the doors, door arpeggios in the corridor", events: bed },
		{ name: "Hat", what: "Noise hi-hat, muffled while sealed, a hiss of air as the doors open", events: hat },
		{ name: "Drums", what: "A heavy step hit every other bar, kick and snare on the stab, a roll into each section", events: drums },
		{ name: "Lead", what: "Pulse arpeggios falling and rising through the doors, unison stabs, a long-note tune", events: lead, echo: true },
	] };
});
