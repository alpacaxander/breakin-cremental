// Level 6, "Jostle" (on level 10 when 340 wrote it; 379 moved it), version 3 (340): "Pileup". 64 bars at 176 bpm in G# minor, eight sections of eight bars.
// A hit knocks a crate loose and it knocks the crates it hits in turn, so the music is a pileup: tom figures that
// tumble down in pitch, gaps closing as they fall; a bass that lurches on offbeat accents, scooped up from below;
// a lead of short stabs in two voices, one falling and one rising, that collide on the same eighth; a crash every
// eight bars, where the pile lands.
Engine.register("piece", E => {
const { hz } = E, P = E.time(176, 64), { e8: E8, s16: S16, bar: BAR } = P;
// Notes with sharps: "G#5" -> 11 semitones from A4.
const N = s => { const m = /^([A-G])(#?)(\d)$/.exec(s); return m ? E.n(m[1] + m[3]) + (m[2] ? 1 : 0) : NaN; };
const CH = { // the bass root and the chord's three tones around middle C, in semitones from A4
	"G#m": { root: -25, tones: [-13, -10, -6] }, // G#2; G#3 B3 D#4
	E: { root: -29, tones: [-13, -10, -5] }, // E2; G#3 B3 E4
	"F#": { root: -27, tones: [-15, -11, -8] }, // F#2; F#3 A#3 C#4
	"C#m": { root: -20, tones: [-13, -8, -5] }, // C#3; G#3 C#4 E4
	"D#": { root: -30, tones: [-14, -11, -6] }, // D#2; F##3 A#3 D#4: the harmonic minor's dominant, back to G#m
	B: { root: -22, tones: [-15, -10, -6] }, // B2; F#3 B3 D#4
};
const T = s => s.trim().split(/\s+/);
// The lead in cells of two bars, one token an eighth ("." rests): hi falls, lo rises, and where both strike the same
// eighth they collide (a unison or an octave).
const C = (hi, lo) => ({ hi: T(hi), lo: lo ? T(lo) : null });
const CALL = C(`G#5 . G#5 B5 . G#5 . D#5   . . . . . . . .`);
const CALL2 = C(`G#5 . G#5 B5 . G#5 . D#5   . . F#5 . D#5 . B4 .`, `. G#4 . B4 . D#5 G#5 .   . . . . D#5 . . .`);
const HIT = C(`D#6 . . B5 . . G#5 .   . . . . D#5 . . .`, `. G#4 . B4 . D#5 G#5 .   . . . . D#5 . . .`);
const KNOCK = C(`B5 . . G#5 . . E5 .   C#6 . . A#5 . . F#5 .`, `. E4 . G#4 . B4 E5 .   . F#4 . A#4 . C#5 F#5 .`);
const TURN = C(`C#6 . . G#5 . E5 . .   D#6 . . A#5 . G5 . .`, `. . . C#5 . E5 . .   . . . D#5 . G5 . .`); // G5 is F##, into G#
const CLIMB = C(`F#5 . . D#5 . . B4 .   A#5 . . G5 . . D#5 .`, `. B4 . D#5 . F#5 B5 .   . D#5 . G5 . A#5 . .`);
// The thin section: a stab every bar or two, and the space after it.
const S_A = C(`D#5 . . . . . . .   . . . . . . . .`, `G#4 . . . . . . .   . . . . . . . .`);
const S_B = C(`B5 . . . . . . .   . . . G#5 . . . .`);
const S_C = C(`C#6 . . . . . . .   . . . . . . . .`, `E5 . . . . . . .   . . . . . . . .`);
const S_D = C(`A#5 . . . . . . .   . . . . G5 . D#5 .`);
const solo = c => ({ hi: c.hi, lo: null });
const A_CH = "G#m G#m E F# G#m G#m C#m D#", B_CH = "E F# G#m G#m E F# B D#";
const SECTIONS = [
	{ name: "Rack", kind: "rack", chords: A_CH, cells: [CALL, solo(KNOCK), solo(CALL2), solo(TURN)] },
	{ name: "Knock", kind: "knock", chords: A_CH, cells: [HIT, KNOCK, HIT, TURN] },
	{ name: "Tumble", kind: "tumble", chords: B_CH, cells: [solo(KNOCK), CALL, solo(KNOCK), solo(CLIMB)] },
	{ name: "Pileup", kind: "pile", chords: A_CH, cells: [CALL2, KNOCK, HIT, TURN], thick: true },
	{ name: "Settle", kind: "settle", chords: "G#m G#m E E C#m C#m D# D#", cells: [S_A, S_B, S_C, S_D] },
	{ name: "Shove", kind: "knock", chords: B_CH, cells: [KNOCK, HIT, KNOCK, CLIMB] },
	{ name: "Pileup 2", kind: "pile", chords: A_CH, cells: [HIT, KNOCK, CALL2, TURN], thick: true },
	{ name: "Rerack", kind: "rack", chords: A_CH, cells: [CALL, solo(KNOCK), CALL, TURN] },
];
// The bass, a token a sixteenth: semitones above the root, ">" a lurch (an accent off the beat, scooped up a whole
// step), "-" holds, "." rests. Beat 1 is always the root; the weight falls after the beats.
const BASS = {
	rack: ["0 - . 0> . . 12 . 0 - . 7> . . 0> .", "0 - . 0> . . 12 . 0 . 12 0> . . 7> ."],
	pile: ["0 12 . 0> 12 . 0> 12 0 12 . 7> 12 . 0> 12", "0 12 . 0> 12 . 0> 12 0 12 0> . 12 7> . 12"],
	settle: ["0 - - - - - 0> - - - - 7> - - - -", "0 - - - - - 0> - - - - - - - - -"],
};
const BASS_OF = { rack: "rack", knock: "rack", tumble: "rack", pile: "pile", settle: "settle" };
const KICK = { rack: [0, 8, 11], knock: [0, 3, 8, 11], tumble: [0, 8], pile: [0, 3, 6, 8, 11, 14], settle: [0] }; // sixteenths
const SNARE = { rack: [4, 12], knock: [4, 12], tumble: [4, 12], pile: [4, 12], settle: [] };
const HAT = { // gain of sixteenth s
	rack: s => s % 4 === 2 ? 0.45 : s % 4 === 0 ? 0.2 : 0, // eighths, the offbeat up
	knock: s => s % 4 === 2 ? 0.45 : s % 4 === 0 ? 0.2 : s === 15 ? 0.15 : 0,
	tumble: s => s % 4 === 2 ? 0.4 : 0, // offbeats alone, to leave the toms room
	pile: s => [0.36, 0.14, 0.45, 0.14][s % 4], // sixteenths
	settle: s => s % 8 === 6 ? 0.22 : 0,
};
// Which bars tumble: a short figure on beats 3 and 4. Every section's last bar tumbles the whole way down instead.
const SHORT = { rack: b => b % 4 === 3, knock: b => b % 2 === 1, tumble: () => true, pile: () => true, settle: () => false };
const SHORT_AT = [10, 11, 13, 14, 15], LONG_AT = [4, 6, 7, 9, 10, 11, 12, 13, 14, 15]; // gaps closing as it falls

const bed = [], hat = [], drums = [], lead = [], chart = [];
const tom = (t, f, g) => {
	drums.push({ t, dur: 0.26, f, f1: f * 0.6, wave: "sin", a: 0.001, k: 12, g, y: 0.4 });
	drums.push({ v: "noise", t, dur: 0.02, lp: 5000, hp: 800, a: 0.001, g: g * 0.35, hide: true });
};
const tumble = (t0, at, hi, lo, g0, g1) => at.forEach((s, i) => {
	const x = i / (at.length - 1); // falls geometrically from hi to lo Hz, growing louder
	tom(t0 + s * S16, hi * Math.pow(lo / hi, x), g0 + (g1 - g0) * x);
});
SECTIONS.forEach((sec, si) => {
	const chords = sec.chords.split(" "), T0 = si * 8 * BAR, kind = sec.kind, calm = kind === "settle";
	if (chords.length !== 8 || sec.cells.length !== 4) throw new Error("section " + sec.name + " is not eight bars");
	sec.cells.forEach((cell, ci) => {
		for (const [voice, tok] of [["hi", cell.hi], ["lo", cell.lo]]) if (tok) {
			if (tok.length !== 16) throw new Error(sec.name + ": a cell of " + tok.length + " eighths");
			tok.forEach((x, i) => {
				if (x === ".") return;
				const p = N(x), t = T0 + (ci * 16 + i) * E8, dur = E8 * 0.55, other = voice === "hi" ? cell.lo : cell.hi;
				if (Number.isNaN(p)) throw new Error("bad note " + x);
				const hit = other && other[i] !== "."; // the collision: both voices strike at once, harder
				lead.push({ t, dur, f: hz(p), n: p, duty: voice === "hi" ? 0.25 : 0.5, dc: true, k: 2.5 / dur, lp: voice === "hi" ? 5500 : 3200,
					g: (voice === "hi" ? 0.45 : 0.3) * (hit ? 1.2 : 1) });
				// The thick sections double the falling voice an octave down, to leave the highs to the heat.
				if (sec.thick && voice === "hi") lead.push({ t, dur, f: hz(p - 12), n: p - 12, duty: 0.25, dc: true, k: 2.5 / dur, lp: 4000, g: 0.14, wt: 0.5, ghost: true });
			});
		}
	});
	for (let b = 0; b < 8; b++) {
		const ch = CH[chords[b]], t0 = T0 + b * BAR, last = b === 7;
		chart.push({ name: chords[b], root: ch.root, tones: ch.tones, kind, kicks: KICK[kind] });
		const pat = T(BASS[BASS_OF[kind]][b % 2]);
		for (let s = 0; s < 16; s++) {
			if (pat[s] === "." || pat[s] === "-") continue;
			let len = 1;
			while (s + len < 16 && pat[s + len] === "-") len++;
			const lurch = pat[s].endsWith(">"), up = parseInt(pat[s], 10), p = ch.root + up, t = t0 + s * S16;
			const g = lurch ? 0.6 : up === 12 ? 0.3 : len > 1 ? 0.42 : 0.48;
			if (lurch) bed.push({ t, dur: 0.03, f: hz(p - 2), f1: hz(p), n: p, wave: "tri", a: 0.002, k: 0, g: g * 0.6 });
			bed.push({ t: lurch ? t + 0.025 : t, dur: len * S16 * 0.9, f: hz(p), n: p, wave: "tri", k: len > 2 ? 2 : 5, g });
			// The pad knocks with the lurches, softly: the bed's own collisions.
			if (lurch) for (const q of ch.tones) bed.push({ t, dur: S16 * 1.6, f: hz(q), n: q, wave: "tri", a: 0.006, k: 9, lp: 1400, g: 0.09, thin: true, wt: 0.8 });
		}
		// The pad: a wash for the whole bar, swelling slower in the thin section.
		for (const q of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(q), n: q, wave: "tri", a: calm ? 0.3 : 0.05, k: calm ? 0.3 : 0.6, lp: 1500, g: calm ? 0.09 : 0.07, thin: true, wt: 0.5 });
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * S16, g = HAT[kind](s);
			if (s === 14 && b % 2 === 1 && (kind === "knock" || kind === "pile")) hat.push({ v: "noise", t, dur: 0.16, k: 16, lp: 12000, hp: 5000, a: 0.001, g: 0.38, y: 0.5 });
			else if (g) hat.push({ v: "noise", t, dur: 0.04, lp: 12000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.45) });
		}
		// The crash every eight bars, with a heavier kick: the pile lands.
		if (b === 0) drums.push({ v: "noise", t: t0, dur: 1.6, k: 2.6, lp: 10000, hp: 2500, a: 0.001, g: calm ? 0.1 : 0.18, y: 0.85, wt: 0.6 });
		for (const s of KICK[kind]) if (!(last && s >= 4)) drums.push({ t: t0 + s * S16, dur: 0.2, f: 160, f1: 40, wave: "sin", a: 0.001, k: 18, g: s === 0 && b === 0 ? 0.48 : s % 4 ? 0.32 : 0.4, y: 0.15 });
		for (const s of last ? [] : SNARE[kind]) {
			const t = t0 + s * S16;
			drums.push({ v: "noise", t, dur: 0.14, k: 28, lp: 7000, hp: 1200, a: 0.001, g: 0.28, y: 0.85 });
			drums.push({ t, dur: 0.08, f: 220, f1: 150, wave: "tri", k: 40, g: 0.22, hide: true });
		}
		if (last) tumble(t0, LONG_AT, 300, 78, calm ? 0.16 : 0.22, calm ? 0.3 : 0.42);
		else if (SHORT[kind](b)) tumble(t0, SHORT_AT, 230, 110, 0.2, 0.3);
	}
});

return { ...P, name: "Jostle", level: 6, key: "G# minor",
	say: "Pileup: G# minor at 176 bpm. Toms tumbling down in pitch, a bass that lurches on offbeat accents, two voices of short stabs colliding on the same eighth, and a crash every eight bars.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass lurching on offbeat accents, pad knocked with it", events: bed },
		{ name: "Hat", what: "Noise hi-hat on the offbeats, sixteenths in the pileups", events: hat },
		{ name: "Drums", what: "Heavy kick and snare, toms tumbling down in pitch, a crash every eight bars", events: drums },
		{ name: "Lead", what: "Pulse stabs in two voices, falling and rising, colliding, with an echo", events: lead, echo: true },
	] };
});
