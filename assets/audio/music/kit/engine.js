// The synth the music is built on (assets/audio/music/gen.js renders it; docs/audio.md, "Music files"). A piece, heat
// or payoff file is one call: Engine.register("piece" | "heat" | "payoff", E => ({ ... })).
const Engine = (() => {
"use strict";
const SR = 44100, TAU = Math.PI * 2;
const hz = n => 440 * Math.pow(2, n / 12); // n: semitones from A4 (A4 = 0, C5 = 3, A3 = -12)
const NAMES = { C: -9, D: -7, E: -5, F: -4, G: -2, A: 0, B: 2 };
const n = s => NAMES[s[0]] + 12 * (+s[1] - 4); // "C5" -> 3. White notes only, as the music is
// A seeded random source of its own: const r = E.rng(7); r() is in [0, 1).
const rng = s => () => { s = (s + 0x6d2b79f5) | 0; let t = Math.imul(s ^ (s >>> 15), 1 | s); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
let rnd = rng(1);
// The lengths of a piece in seconds: 4/4 only.
const time = (bpm, bars) => { const beat = 60 / bpm; return { bpm, bars, beat, e8: beat / 2, s16: beat / 4, bar: 4 * beat, len: bars * 4 * beat }; };

// Adds one note to `out` at e.t seconds: gen.mjs's tone voice, with its 5 ms fade at the end. A note that runs past the
// end of `out` wraps to its start, so a loop's tail lands on its head.
//   t, dur   seconds            f, f1   Hz; f1 glides the pitch to it over the note
//   wave     "sq" (default), "tri" or "sin"; duty 0-1 for the square (0.5); dc: true removes a narrow pulse's offset
//   g        peak amplitude (1) a   attack seconds (0.002)   k   decay per second (6 / dur; 0 sustains)
//   vib      vibrato depth at 6 Hz, as a share of f            lp  one-pole lowpass, Hz
function tone(out, e) {
	const L = out.length, n = Math.round(e.dur * SR), aN = Math.max(1, Math.round((e.a ?? 0.002) * SR)), fN = Math.max(1, Math.min(n, Math.round(0.005 * SR)));
	const w = e.wave === "tri" ? 1 : e.wave === "sin" ? 2 : 0, duty = e.duty ?? 0.5, dc = e.dc ? 2 * duty - 1 : 0;
	const dk = Math.exp(-(e.k ?? 6 / e.dur) / SR), glide = e.f1 ? Math.pow(e.f1 / e.f, 1 / n) : 1, c = e.lp ? 1 - Math.exp(-TAU * e.lp / SR) : 1;
	const vib = e.vib || 0, vw = TAU * 6 / SR;
	let idx = ((Math.round(e.t * SR) % L) + L) % L, ph = 0, fr = e.f / SR, env = e.g ?? 1, y = 0;
	for (let i = 0; i < n; i++) {
		ph += vib ? fr * (1 + vib * Math.sin(vw * i)) : fr;
		if (ph >= 1) ph -= 1;
		const s = w === 0 ? (ph < duty ? 1 : -1) - dc : w === 1 ? 4 * Math.abs(ph - 0.5) - 1 : Math.sin(TAU * ph);
		y += c * (s - y);
		out[idx] += y * env * Math.min(1, i / aN, (n - 1 - i) / fN);
		env *= dk; fr *= glide;
		if (++idx === L) idx = 0;
	}
}

// gen.mjs's noise voice: white noise through a one-pole lowpass (gliding lp -> lp1) and an optional one-pole highpass.
//   t, dur, g, k as for tone; a attack seconds (0); lp (8000), lp1, hp in Hz. Wraps as tone does.
function noise(out, e) {
	const L = out.length, n = Math.round(e.dur * SR), aN = Math.round((e.a || 0) * SR), fN = Math.max(1, Math.min(n, Math.round(0.005 * SR)));
	const lp = e.lp || 8000, lp1 = e.lp1 || lp, dk = Math.exp(-(e.k ?? 6 / e.dur) / SR), r = e.hp ? Math.exp(-TAU * e.hp / SR) : 0;
	let c = 1 - Math.exp(-TAU * lp / SR), idx = ((Math.round(e.t * SR) % L) + L) % L, y = 0, hy = 0, hx = 0, env = e.g ?? 1;
	for (let i = 0; i < n; i++) {
		if (lp1 !== lp && (i & 31) === 0) c = 1 - Math.exp(-TAU * lp * Math.pow(lp1 / lp, i / n) / SR);
		y += c * (rnd() * 2 - 1 - y);
		let s = y;
		if (r) { hy = r * (hy + s - hx); hx = s; s = hy; }
		out[idx] += s * env * Math.min(1, aN ? i / aN : 1, (n - 1 - i) / fN);
		env *= dk;
		if (++idx === L) idx = 0;
	}
}

// One stem or layer as samples, the length of piece `p`. `k` seeds its noise, so every stem gets its own.
// Events first, then the stem's own render(out, p) if it has one, then its echo: two taps, three sixteenths apart.
function render(stem, p, k = 0, out = new Float32Array(Math.round(p.len * SR))) {
	rnd = rng(1000 + k * 7919 + p.bars);
	for (const e of stem.events || []) (e.v === "noise" ? noise : tone)(out, e);
	if (stem.render) stem.render(out, p);
	if (stem.echo) {
		const dry = out.slice(), L = out.length, d = Math.round(3 * p.s16 * SR);
		for (let s = 0; s < L; s++) out[s] += 0.28 * dry[(s - d + L) % L] + 0.12 * dry[(s - 2 * d + L) % L];
	}
	return out;
}

// One payoff sound as samples: a one-shot of s.len seconds, not a loop, so nothing in it may run past its end.
// Events, then s.render(out) if it has one, then it is scaled to peak at s.peak (0.8 unless it asks for less), as
// gen.mjs scales every cue. `k` seeds its noise.
function shot(s, k = 0) {
	const out = new Float32Array(Math.round(s.len * SR));
	rnd = rng(500 + k * 7919);
	for (const e of s.events || []) (e.v === "noise" ? noise : tone)(out, e);
	if (s.render) s.render(out);
	normalise([out], [1], Math.min(0.8, s.peak ?? 0.8));
	return out;
}

// Scales every buffer alike so that the mix of them at `mix` peaks at `peak`.
function normalise(outs, mix, peak) {
	const L = outs[0].length;
	let m = 0;
	for (let s = 0; s < L; s++) {
		let v = 0;
		for (let i = 0; i < outs.length; i++) v += outs[i][s] * mix[i];
		if (v < 0) v = -v;
		if (v > m) m = v;
	}
	const g = peak / (m || 1);
	for (const o of outs) for (let s = 0; s < L; s++) o[s] *= g;
	return g;
}

const pieces = [], heats = [], payoffs = [];
const api = { SR, hz, n, rng, time, tone, noise, render, shot, normalise, pieces, heats, payoffs,
	TIERS: [[5, "WARM"], [25, "HOT"], [60, "BLAZING"], [120, "MELTDOWN"]], // hud.gd's TIERS: the combo count each word starts at
	CLIMB: [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24], // Sfx.CLIMB: the brick break's semitones up, by combo step
	register(kind, make) { ({ piece: pieces, heat: heats, payoff: payoffs })[kind].push(make(api)); } };
return api;
})();
if (typeof module !== "undefined") module.exports = Engine;
