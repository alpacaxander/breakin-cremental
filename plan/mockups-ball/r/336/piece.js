// Level 9, "Locks", version 2: Vault (336). 48 bars at 112 bpm in E flat minor, six sections of eight bars.
// The field moves in four equal beats, close, move, open, move, and here each beat is a bar: a four-bar cycle. In the
// close bar the doors shut front to back, a clank each, the last (the seal) on the next bar's one with the field's
// step; the bass then holds a pedal E flat while the rooms are sealed, the pad muffled over it, until the doors open
// back to front in the open bar, quiet far clanks first; then the bass walks again through the move bar.
Engine.register("piece", E => {
const { hz } = E, P = E.time(112, 48), { e8: E8, s16: S16, beat: BEAT, bar: BAR } = P;
// Notes with flats and sharps: "Eb5" is E.n("E5") less one.
const nt = s => E.n(s[0] + s.slice(-1)) + (s[1] === "b" ? -1 : s[1] === "#" ? 1 : 0);
const CH = { // the bass root and the chord's tones around middle C, in semitones from A4
	Ebm: { root: -30, tones: [-18, -15, -11] }, // Eb2; Eb3 Gb3 Bb3
	Cb: { root: -34, tones: [-18, -15, -10] }, // B1; Eb3 Gb3 Cb4: one voice moves from Ebm
	Fb: { root: -29, tones: [-17, -13, -10] }, // E2; Fb3 Ab3 Cb4: the half step above home, rubbing on the pedal
	Abm: { root: -37, tones: [-18, -13, -10] }, // Ab1; Eb3 Ab3 Cb4
	Bb: { root: -35, tones: [-19, -16, -11] }, // Bb1; D3 F3 Bb3: the harmonic minor's V, leading home
	Db: { root: -32, tones: [-20, -16, -13] }, // Db2; Db3 F3 Ab3
	Gb: { root: -27, tones: [-20, -15, -11] }, // Gb2; Db3 Gb3 Bb3
};
const PEDAL = -30; // Eb2, held from the seal to the open
const T = s => s.trim().split(/\s+/);
// The lead, one token an eighth: a note, "-" holds it, "." rests. Eight bars of eight, a bar a beat of the cycle
// (close, sealed, open, move). Long held notes that rub against the pedal and the chord, then give way a step.
const LEAD = {
	// Nothing for five bars: the doors and the pedal alone. Then one note held over the seal, a tritone over the
	// open bar's chord, falling a half step home.
	lockdown: `. . . . . . . .  . . . . . . . .  . . . . . . . .  . . . . . . . .
	           . . . . . . . .  Bb4 - - - - - - -  - - - - Cb5 - - -  Cb5 - Bb4 - - - . .`,
	tumblers: `Gb5 - - - - - . .  F5 - - - - - - -  - - - - Gb5 - - -  F5 - - - D5 - - -
	           Eb5 - - - - - . .  D5 - - - - - - -  - - - - Fb5 - - -  F5 - - - D5 - - -`,
	strongroom: `Bb5 - - - - - . .  Ab5 - - - - - - -  - - - - Gb5 - - -  F5 - - - Ab5 - - -
	             Cb6 - - - - - . .  Bb5 - - - - - - -  - - - - Ab5 - - -  F5 - - - D5 - Bb4 -`,
	sealed: `. . . . . . . .  Gb5 - - - - - - -  - - - - F5 - - -  Eb5 - - - . . . .
	         . . . . . . . .  D5 - - - - - - -  - - - - Eb5 - - -  D5 - - - F5 - - -`,
	breach: `Cb6 - - - - - . .  Bb5 - - - - - - -  - - - - Gb5 - - -  Ab5 - - - F5 - - -
	         Bb5 - - - - - . .  Cb6 - - - - - - -  - - - - Ab5 - - -  F5 - - - D5 - - -`,
	release: `Gb5 - - - - - . .  F5 - - - - - - -  - - - - Eb5 - - -  D5 - - - - - . .
	          Cb5 - - - - - . .  Bb4 - - - - - - -  - - - - Cb5 - - -  Bb4 - - - D5 - - -`,
};
const SECTIONS = [
	{ name: "Lockdown", kind: "low", chords: "Ebm Ebm Cb Bb Abm Ebm Fb Bb", lead: "lockdown" },
	{ name: "Tumblers", kind: "tick", chords: "Ebm Ebm Cb Bb Abm Ebm Fb Bb", lead: "tumblers" },
	{ name: "Strongroom", kind: "full", chords: "Gb Ebm Cb Db Abm Ebm Fb Bb", lead: "strongroom" },
	{ name: "Sealed", kind: "thin", chords: "Ebm Ebm Fb Ebm Ebm Ebm Fb Bb", lead: "sealed" },
	{ name: "Breach", kind: "full", chords: "Abm Ebm Cb Db Gb Ebm Fb Bb", lead: "breach", thick: true },
	{ name: "Release", kind: "tick", chords: "Ebm Ebm Cb Bb Abm Ebm Fb Bb", lead: "release" },
];
const CLOSE = 0, SEALED = 1, OPEN = 2, MOVE = 3; // a bar's place in the four-bar cycle

const bed = [], hat = [], drums = [], lead = [], chart = [];
// A door's clank: a noise burst over a low square. `g` is how near the door is.
const clank = (t, g, pitch, bright) => {
	drums.push({ v: "noise", t, dur: 0.14, k: 22, lp: bright ? 5000 : 2600, lp1: 700, hp: bright ? 900 : 300, a: 0.001, g: 0.42 * g, y: 0.6 });
	drums.push({ t, dur: 0.15, f: hz(pitch), duty: 0.5, lp: 500, k: 24, g: 0.34 * g, y: 0.25 });
};
// The field's step: a heavy low thud, longer than a kick.
const step = (t, g) => drums.push({ t, dur: 0.45, f: 120, f1: 36, wave: "sin", a: 0.001, k: 8, g: 0.6 * g, y: 0.1 });
const kick = (t, g) => drums.push({ t, dur: 0.18, f: 140, f1: 44, wave: "sin", a: 0.001, k: 20, g: 0.45 * g, y: 0.15 });
const snare = (t, g) => {
	drums.push({ v: "noise", t, dur: 0.16, k: 26, lp: 5000, hp: 900, a: 0.001, g: 0.32 * g, y: 0.85 });
	drums.push({ t, dur: 0.08, f: 180, f1: 120, wave: "tri", k: 40, g: 0.28 * g, hide: true });
};
const tick = (t, g, muffled) => hat.push({ v: "noise", t, dur: 0.035, lp: muffled ? 3500 : 11000, hp: muffled ? 1500 : 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.5) });

SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind, tok = T(LEAD[sec.lead]);
	if (tok.length !== 64 || chords.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (let i = 0; i < 64;) {
		if (tok[i] === "." || tok[i] === "-") { i++; continue; }
		let len = 1;
		while (i + len < 64 && tok[i + len] === "-") len++;
		const p = nt(tok[i]), dur = (len - 0.2) * E8, t = T0 + i * E8;
		if (Number.isNaN(p)) throw new Error("bad note " + tok[i]);
		// Held and dark: a slow attack, a slow decay, a narrow pulse lowpassed, vibrato on the long ones.
		lead.push({ t, dur, f: hz(p), n: p, duty: 0.25, dc: true, a: 0.03, k: 0.9 / dur, vib: len >= 4 ? 0.006 : 0, lp: 3200, g: 0.2 });
		if (sec.thick) lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, a: 0.03, k: 0.9 / dur, lp: 3200, g: 0.07, wt: 0.5, ghost: true });
		i += len;
	}
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, at = b % 4, last = b === 7;
		chart.push({ name: chords[b], root: at === SEALED ? PEDAL : ch.root, tones: ch.tones, kind });
		const bass = (s, up, len, g) => { const p = ch.root + up; bed.push({ t: t0 + s * S16, dur: len * S16 * 0.92, f: hz(p), n: p, wave: "tri", k: 2.5, g }); };
		const pad = (t, dur, a, k, lp, g) => { for (const p of ch.tones) bed.push({ t, dur, f: hz(p), n: p, wave: "tri", a, k, lp, g, thin: true, wt: 0.5 }); };
		const thin = kind === "thin";
		if (at === CLOSE) {
			// The root held while the doors shut, then the fifth below the pedal on beat 4, leading into the seal.
			bass(0, 0, 12, 0.5);
			bed.push({ t: t0 + 12 * S16, dur: BEAT * 0.92, f: hz(-35), n: -35, wave: "tri", k: 2.5, g: 0.42 });
			if (!thin) pad(t0, BAR / 2, 0.02, 2, 1400, 0.08); // struck, then cut: the doors speak
			// Front to back: each door farther, so quieter and a step lower. The last shuts on the next bar's one.
			[8, 10, 12].forEach((s, d) => clank(t0 + s * S16, 1 - d * 0.18, -30 - d * 2, false));
		} else if (at === SEALED) {
			// The seal: the last door, the field's step and the pedal all at once. The pedal holds to the open bar's middle.
			clank(t0, 1.15, -37, false);
			step(t0, 1);
			bed.push({ t: t0, dur: BAR * 1.5, f: hz(PEDAL), n: PEDAL, wave: "tri", a: 0.004, k: 0.35, g: 0.52 });
			pad(t0, BAR * 0.98, 0.25, 0.5, 650, 0.1); // muffled: the rooms are shut
		} else if (at === OPEN) {
			// Back to front: the far doors unlatch first, quiet and bright, then the near ones. The bass moves again at
			// the middle of the bar, under the pedal's tail.
			[0, 2, 4, 6].forEach((s, d) => clank(t0 + s * S16, 0.45 + d * 0.15, -18 + d, true));
			bass(8, 0, 4, 0.46);
			bass(12, 12, 4, 0.34);
			pad(t0, BAR * 0.98, 0.8, 0.3, 1800, 0.085); // swells in as the doors open
		} else {
			// The move: a note a beat, root, root, fifth, octave, and the field's step on the one.
			[0, 0, 7, 12].forEach((up, q) => bass(q * 4, up, 4, [0.5, 0.42, 0.42, 0.34][q]));
			step(t0, 0.8);
			if (!thin) for (let q = 0; q < 4; q++) pad(t0 + q * BEAT, BEAT * 0.6, 0.01, 5, 1400, 0.075);
		}
		// The hats: a mechanism ticking. Muffled while the rooms are sealed; the thin section keeps only that.
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * S16, sealed = at === SEALED;
			if (kind === "low") { if (!sealed && s % 4 === 2) tick(t, 0.3, false); }
			else if (kind === "thin") { if ((sealed || at === OPEN) && s % 4 === 0) tick(t, 0.28, true); }
			else if (s % 2 === 0) tick(t, s % 4 === 0 ? 0.5 : 0.28, sealed);
			else if (kind === "full" && at === MOVE) tick(t, 0.17, false); // the move bar's sixteenths in the full ones
		}
		// A crash on a section's first bar, but the thin one's.
		if (b === 0 && !thin) drums.push({ v: "noise", t: t0, dur: 0.8, k: 5, lp: 9000, hp: 2500, a: 0.001, g: 0.13, y: 0.85, wt: 0.5 });
		if (kind === "tick" || kind === "full") {
			// A heavy half-time groove under the doors: kicks on the close and open bars' one, the snare on beat 3 of the
			// sealed and move bars; the full sections add a kick on the and of 2.
			if (at === CLOSE || at === OPEN) kick(t0, 1);
			if (kind === "full") kick(t0 + 6 * S16, 0.7);
			if (at === SEALED || (at === MOVE && !last)) snare(t0 + 8 * S16, 1);
			if (last) [8, 12, 13, 14, 15].forEach((s, i) => snare(t0 + s * S16, 0.55 + i * 0.1)); // into the next close
		} else if (kind === "low" && at === CLOSE) kick(t0, 0.8);
	}
});

return { ...P, name: "Locks", level: 9, key: "E flat minor", say: "Vault: E flat minor at 112 bpm. A clank for each door as they shut front to back and open back to front, a pedal bass that holds while the rooms are sealed, a sparse lead of tense held notes.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle pedal held while sealed, a walk between, pad muffled shut", events: bed },
		{ name: "Hat", what: "Noise ticks like a mechanism, muffled while the rooms are sealed", events: hat },
		{ name: "Drums", what: "A clank for each door, the field's heavy step, a half-time snare", events: drums },
		{ name: "Lead", what: "Pulse notes held long against the pedal, with an echo", events: lead, echo: true },
	] };
});
