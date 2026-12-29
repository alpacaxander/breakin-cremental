// Level 5, "Stairs", version 1 (323): "Escalator", in B flat major at 140 bpm, 56 bars in seven sections of eight.
// Everything climbs by step, as the level's rows do, each lying a step on from the one above. The bass rides each bar
// up the scale a note a beat, then starts the next flight a step higher. The hook is three notes up the scale landing
// on the chord's third ("do re mi"), played again a step higher each bar over chords that climb with it. The first
// three sections climb, each starting higher than the last, to D6 at the top; the thin one rests on the roof; the last
// three come back down with the hook turned over (falling onto the root), and the last bar climbs back into the first.
Engine.register("piece", E => {
const { hz, n } = E, P = E.time(140, 56), { beat: BEAT, e8: E8, s16: S16, bar: BAR } = P;
const T = s => s.trim().split(/\s+/);
// A note name with an optional flat ("Bb4", "Eb5"), in semitones from A4. E.n reads white notes only.
const N = s => n(s[0] + s[s.length - 1]) - (s.length === 3 && s[1] === "b" ? 1 : 0);
// B flat major: a scale step from any note of it, and its chords, each a triad on its scale.
const SC = [0, 2, 4, 5, 7, 9, 11], TONIC = 1; // Bb4 = 1
const deg = p => { const r = p - TONIC, i = SC.indexOf(((r % 12) + 12) % 12); if (i < 0) throw new Error(`${p} is not in B flat major`); return Math.floor(r / 12) * 7 + i; };
const at = d => TONIC + 12 * Math.floor(d / 7) + SC[((d % 7) + 7) % 7];
const step = (p, k) => at(deg(p) + k);
const NAMES = ["Bb", "Cm", "Dm", "Eb", "F", "Gm", "Adim"];
// The pad's tones: the triad folded into Bb3 to A4, so each chord's voicing moves by step to the next.
const fold = p => ((p + 11) % 12 + 12) % 12 - 11;
const chord = root => ({ name: NAMES[((deg(root) % 7) + 7) % 7], root, tones: [0, 2, 4].map(k => fold(step(root, k))).sort((a, b) => a - b) });

// The lead, one token an eighth: a note, "-" holds it, "." rests. Eight bars of eight.
// Ground floor: the hook from Bb4, a step higher each bar for three bars, a bar's rest, then again and on to F.
const GROUND = T(`Bb4 C5 D5 - - - . .  C5 D5 Eb5 - - - . .  D5 Eb5 F5 - - - . .  . . . . . . . .
                  Bb4 C5 D5 - - - . .  C5 D5 Eb5 - - - . .  D5 Eb5 F5 - - - . .  F5 G5 A5 - - - . .`);
// Mezzanine: the hook from a third higher, four steps up to B flat, a bar's rest, then two more and down onto F's tones.
const MEZZ = T(`D5 Eb5 F5 - - - . .  Eb5 F5 G5 - - - . .  F5 G5 A5 - - - . .  G5 A5 Bb5 - - - - -
                . . . . . . . .  Eb5 F5 G5 - - - . .  F5 G5 A5 - - - . .  C6 - - - A5 - - -`);
// Top floor: from E flat up five steps to D6, the top of the stairs, held over the bass's fresh start; then two half
// notes a bar down onto F.
const TOP = T(`Eb5 F5 G5 - - - . .  F5 G5 A5 - - - . .  G5 A5 Bb5 - - - . .  A5 Bb5 C6 - - - . .
               Bb5 C6 D6 - - - - -  - - - - . . . .  Bb5 - - - G5 - - -  A5 - - - F5 - - -`);
// The roof, the thin section: the hook at half speed, a bar of it and a bar of rest.
const ROOF = T(`Bb4 - C5 - D5 - - -  . . . . . . . .  Eb5 - F5 - G5 - - -  . . . . . . . .
                G5 - A5 - Bb5 - - -  . . . . . . . .  F5 - G5 - A5 - - -  . . . . . . . .`);
// Coming down: the hook turned over, three notes down the scale onto the chord's root, a step lower each bar, from D6.
const DOWN = T(`D6 C6 Bb5 - - - . .  C6 Bb5 A5 - - - . .  Bb5 A5 G5 - - - . .  A5 G5 F5 - - - . .
                G5 F5 Eb5 - - - . .  F5 Eb5 D5 - - - . .  Eb5 D5 C5 - - - . .  C5 - - - . . . .`);
// Lower flight: the falling hook every other bar, each answered by two of the next chord's tones.
const LOWER = T(`Bb5 A5 G5 - - - . .  . . . . C6 - A5 -  G5 F5 Eb5 - - - . .  . . . . A5 - F5 -
                 Eb5 D5 C5 - - - . .  . . . . F5 - D5 -  Eb5 - - - G5 - - -  F5 - - - . . . .`);
// Home: down to B flat, three long notes still falling, then F, G, A climbing back to bar 1's B flat.
const HOME = T(`G5 F5 Eb5 - - - . .  F5 Eb5 D5 - - - . .  Eb5 D5 C5 - - - . .  D5 C5 Bb4 - - - - -
                G5 - - - . . . .  F5 - - - . . . .  Eb5 - - - . . . .  . . F4 G4 A4 - - -`);

// The bass: each bar's root (its chord is the diatonic triad on it). `dirs`, a letter a bar: u rides up the scale from
// the root a note a beat, d rides down, c plays the root and the third above as half notes.
const SECTIONS = [
	{ name: "Ground floor", kind: "a", lead: GROUND, roots: "Bb2 C3 D3 Eb3 Bb2 C3 D3 F3", dirs: "uuuuuuuu" },
	{ name: "Mezzanine", kind: "b", lead: MEZZ, roots: "D3 Eb3 F3 G3 D3 Eb3 F3 F3", dirs: "uuuuuuuu" },
	{ name: "Top floor", kind: "full", lead: TOP, roots: "Eb3 F3 G3 A3 Bb2 Bb2 Eb3 F3", dirs: "uuuuuuuu", thick: true },
	{ name: "Roof", kind: "calm", lead: ROOF, roots: "Bb2 Bb2 Eb3 Eb3 G3 G3 F3 F3", dirs: "cccccccc" },
	{ name: "Coming down", kind: "full", lead: DOWN, roots: "Bb3 A3 G3 F3 Eb3 D3 C3 F3", dirs: "dddddddd", thick: true },
	{ name: "Lower flight", kind: "b", lead: LOWER, roots: "G3 F3 Eb3 D3 C3 Bb2 C3 F3", dirs: "dddddddd" },
	{ name: "Home", kind: "a", lead: HOME, roots: "Eb3 D3 C3 Bb2 Eb3 D3 C3 F2", dirs: "dddddddu" },
];
// Hats: the gain of each sixteenth. In the riding sections the eighths swell across the bar, a ramp each bar.
const HAT = {
	a: s => s % 2 === 0 ? 0.18 + 0.03 * (s / 2) : 0,
	b: s => s % 4 === 2 ? 0.32 : 0,
	full: s => s % 2 === 0 ? 0.22 + 0.025 * (s / 2) : 0.12,
	calm: s => s === 4 || s === 12 ? 0.3 : 0,
};
const KICK = { a: [0, 8], b: [0, 10], full: [0, 4, 8, 12], calm: [0] }; // in sixteenths
const SNARE = { a: [4, 12], b: [4, 12], full: [4, 12], calm: [] };
const SNARE_G = { a: 1, b: 0.7, full: 1 };
const ACCENT = [0.5, 0.4, 0.45, 0.4];
const GATE = 0.86;
const TOMS = [110, 130, 155, 185]; // a fill's four toms, low to high: up the steps into an up bar, down them into a down one

function read(tok, want, who) {
	if (tok.length !== want) throw new Error(`${who} has ${tok.length} steps, not ${want}`);
	const out = [];
	let last = null;
	tok.forEach((x, at) => {
		if (x === ".") last = null;
		else if (x === "-") { if (!last) throw new Error(`${who}: a hold after a rest at step ${at}`); last.len++; }
		else { last = { at, len: 1, p: N(x) }; if (Number.isNaN(last.p)) throw new Error(`${who}: bad note ${x}`); out.push(last); }
	});
	return out;
}

const bed = [], hat = [], drums = [], lead = [], chart = [];
SECTIONS.forEach((sec, si) => {
	const roots = T(sec.roots).map(N), T0 = si * 8 * BAR, kind = sec.kind;
	if (roots.length !== 8 || sec.dirs.length !== 8) throw new Error("section " + sec.name + " is not eight bars");
	for (const x of read(sec.lead, 64, sec.name + "'s lead")) {
		const t = T0 + x.at * E8, dur = x.len * E8 * GATE;
		lead.push({ t, dur, f: hz(x.p), n: x.p, duty: 0.25, dc: true, k: 1.2 / dur, vib: x.len >= 3 ? 0.005 : 0, lp: 7000, g: 0.26 });
		if (sec.thick) lead.push({ t, dur, f: hz(x.p - 12), n: x.p - 12, duty: 0.5, k: 1.2 / dur, lp: 3000, g: 0.08, thin: true, wt: 0.4, ghost: true });
	}
	for (let b = 0; b < 8; b++) {
		const r = roots[b], ch = chord(r), t0 = T0 + b * BAR, dir = sec.dirs[b], fill = b === 7;
		chart.push({ name: ch.name, root: r, tones: ch.tones, kind, kicks: KICK[kind] });
		// The bass: beat 1 is always the root.
		const notes = dir === "c" ? [[0, r, 2], [2, step(r, 2), 2]] : [0, 1, 2, 3].map(i => [i, step(r, dir === "u" ? i : -i), 1]);
		for (const [i, p, len] of notes) bed.push({ t: t0 + i * BEAT, dur: len * BEAT * 0.9, f: hz(p), n: p, wave: "tri", k: len > 1 ? 1.2 : 1.8, g: ACCENT[i] });
		// The pad: the chord swelling in over each bar, behind the bass.
		for (const p of ch.tones) bed.push({ t: t0, dur: BAR * 0.98, f: hz(p), n: p, wave: "tri", a: 0.12, k: 0.4, lp: 1500, g: 0.13, thin: true, wt: 0.6 });
		for (let s = 0; s < 16; s++) {
			const t = t0 + s * S16, g = HAT[kind](s);
			if (s === 12 && b % 4 === 3 && kind !== "calm") hat.push({ v: "noise", t, dur: 0.18, k: 18, lp: 12000, hp: 5000, a: 0.001, g: 0.4, y: 0.5 });
			else if (g) hat.push({ v: "noise", t, dur: 0.04, lp: 12000, hp: 6000, a: 0.001, g, y: 0.5, wt: Math.min(1, g / 0.5) });
		}
		if (b === 0 && kind !== "calm" && kind !== "b") drums.push({ v: "noise", t: t0, dur: 0.6, k: 6, lp: 10000, hp: 3000, a: 0.001, g: 0.16, y: 0.85, wt: 0.5 });
		for (const s of KICK[kind]) if (!(fill && s >= 12)) drums.push({ t: t0 + s * S16, dur: 0.16, f: 160, f1: 45, wave: "sin", a: 0.001, k: 22, g: s % 8 === 4 ? 0.3 : 0.45, y: 0.15 });
		for (const s of SNARE[kind]) if (!(fill && s >= 12)) {
			const t = t0 + s * S16, g = SNARE_G[kind];
			drums.push({ v: "noise", t, dur: 0.13, k: 30, lp: 8000, hp: 1500, a: 0.001, g: 0.35 * g, y: 0.85 });
			drums.push({ t, dur: 0.08, f: 230, f1: 150, wave: "tri", k: 40, g: 0.3 * g, hide: true });
		}
		// Each section's last beat is a run of four toms a sixteenth apart, the way the next bar's bass goes.
		if (fill) {
			const up = SECTIONS[(si + 1) % SECTIONS.length].dirs[0] !== "d", soft = kind === "calm" ? 0.6 : 1;
			TOMS.forEach((_, i) => { const f = TOMS[up ? i : 3 - i];
				drums.push({ t: t0 + (12 + i) * S16, dur: 0.14, f, f1: f * 0.7, wave: "sin", a: 0.001, k: 16, g: 0.32 * soft * (0.75 + 0.08 * i), y: 0.4 }); });
		}
	}
});

return { ...P, name: "Stairs", level: 5, key: "B flat major",
	say: "An escalator in B flat major at 140 bpm: a bass that rides up the scale every bar, and a three-note hook climbing a step a bar to the top of the stairs, then coming back down.",
	sections: SECTIONS.map(s => ({ name: s.name, bars: 8 })), chart, stems: [
		{ name: "Bed", what: "Triangle bass riding up the scale a note a beat, soft chord pad", events: bed },
		{ name: "Hat", what: "Noise hi-hat, eighths swelling across each bar", events: hat },
		{ name: "Drums", what: "Kick, backbeat snare, a tom run up or down the steps into each section", events: drums },
		{ name: "Lead", what: "Pulse-wave hook climbing a step a bar, with an echo", events: lead, echo: true },
	] };
});
