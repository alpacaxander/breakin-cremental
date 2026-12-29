// The level music, the combo heat and the combo payoff (docs/audio.md, "Music files"). Renders the ten level pieces
// (kit/pieces/), the Firestorm heat (kit/heats/) and the Jackpot payoff (kit/payoffs/) with kit/engine.js, encodes
// each to Ogg Vorbis beside this file, and writes manifest.json, which holds every number the game needs to play them.
// Run from the repo root: nix develop -c node assets/audio/music/gen.js   (Node and oggenc; about 35 s)
// A piece's four stems are scaled together so that all four at once peak at 0.5; a heat layer and a payoff are written
// as their files make them. The .import files (loop on for a stem, off for a payoff) are left alone by a regen.
// tests/cases/audio.gd checks the files against the manifest.
const fs = require("fs"), path = require("path"), { execFileSync } = require("child_process"), E = require("./kit/engine.js");
global.Engine = E;
// The pieces in level order, as Sfx reads manifest.levels by position; each piece names its level.
for (const f of ["pieces/columns.js", "pieces/pairs.js", "pieces/checkerboard.js", "pieces/scatter.js", "pieces/stairs.js", "pieces/jostle.js",
	"pieces/teeth.js", "pieces/invaders.js", "pieces/locks.js", "pieces/blocks.js", "heats/kindling.js", "heats/firestorm.js", "payoffs/jackpot.js"]) require(path.join(__dirname, "kit", f));
E.pieces.forEach((p, i) => { if (p.level !== i + 1) throw new Error(`${p.name} says level ${p.level} but loads as level ${i + 1}`); });
const out = __dirname, SR = E.SR;
const QUALITY = "3"; // oggenc -q: from about 16 kbit/s (a hat) to 90 (a lead); 54 MB in all
// A payoff's hits are all transient, and at q3 Vorbis lifts their peaks by up to 0.15 (Meltdown's 0.80 decodes at 0.95);
// at q10 by under 0.03, for 0.3 MB more. A stem's peaks move too (Near blaze's noise 0.40 to 0.55) but its mix stays under PEAK.
const PAYOFF_QUALITY = "10";
const PEAK = 0.9;    // the most the Play mix with the heat at full may peak at (the kit's checker's rule)

// assets/audio/gen.mjs's wav(): 44.1 kHz, mono, 16-bit. It goes to oggenc on stdin; Vorbis keeps the exact sample count.
function wav(buf) {
	const b = Buffer.alloc(44 + buf.length * 2);
	b.write("RIFF", 0); b.writeUInt32LE(36 + buf.length * 2, 4); b.write("WAVE", 8);
	b.write("fmt ", 12); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22);
	b.writeUInt32LE(SR, 24); b.writeUInt32LE(SR * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34);
	b.write("data", 36); b.writeUInt32LE(buf.length * 2, 40);
	for (let i = 0; i < buf.length; i++) b.writeInt16LE(Math.round(Math.max(-1, Math.min(1, buf[i])) * 32767), 44 + i * 2);
	return b;
}
const stats = b => { let p = 0, q = 0; for (const s of b) { if (Number.isNaN(s)) throw new Error("NaN sample"); const a = s < 0 ? -s : s; if (a > p) p = a; q += s * s; } return { peak: p, rms: Math.sqrt(q / b.length) }; };
const slug = s => s.toLowerCase().replace(/[^a-z0-9]+/g, "_"), r3 = x => +x.toFixed(3), mb = n => (n / 1e6).toFixed(1) + " MB";
const ROLES = ["bed", "hat", "drums", "lead"], COUNTS = [0, 5, 25, 60, 120, 160];
const heat = E.heats.find(h => h.name === "Firestorm"), pay = E.payoffs.find(y => y.name === "Jackpot");
let bytes = 0, serial = 0;
const save = (name, buf, q = QUALITY, sn = serial + 1) => {
	const f = name + ".ogg", file = path.join(out, f), s = stats(buf);
	// A fixed serial number, so that a regen of the same samples writes the same bytes: one a file in turn, or `sn`
	// (a payoff keeps the one it had when there were three levels, so its bytes stayed).
	execFileSync("oggenc", ["-Q", "-q", q, "-s", String(sn), "-o", file, "-"], { input: wav(buf) });
	serial++;
	const n = fs.statSync(file).size; bytes += n;
	console.log(`  ${f.padEnd(30)} ${(buf.length / SR).toFixed(2).padStart(7)} s  peak ${s.peak.toFixed(3)}  rms ${s.rms.toFixed(3)}  seam ${Math.abs(buf[0] - buf[buf.length - 1]).toFixed(3)}  ${mb(n)}`);
	return { file: f, peak: r3(s.peak), rms: r3(s.rms) };
};

const manifest = {
	about: "Made by assets/audio/music/gen.js. Volumes are linear, 0 to 1; a count is the round's combo count. See docs/audio.md.",
	sample_rate: SR,
	// Which of a piece's four stems sound on each screen, in the order bed, hat, drums, lead.
	screens: { upgrades: [1, 0, 0, 0], calm: [1, 1, 0, 0], play: [1, 1, 1, 1], summary: [1, 1, 0, 0] },
	stem_follow_seconds: 0.12, // a base stem's volume follows its target with this time constant
	levels: [], heat: null, payoff: null,
};
for (const p of E.pieces) {
	console.log(`level ${p.level}, "${p.name}": ${p.bpm} bpm, ${p.bars} bars`);
	const base = p.stems.map((s, i) => E.render(s, p, i));
	E.normalise(base, base.map(() => 1), 0.5);
	const L = heat.layers(p), layers = L.map((l, i) => E.render(l, p, 10 + i));
	if ([...base, ...layers].some(b => b.length !== base[0].length)) throw new Error("the stems of " + p.name + " differ in length");
	const gains = L.map(l => ({ name: l.name, slug: slug(l.name), on: l.on, what: l.what, rise_seconds: l.rise ?? 0.08, fall_seconds: l.fall ?? 0.25, gain_by_count: Array.from({ length: 161 }, (_, c) => +l.gain(c).toFixed(4)) }));
	L.forEach(l => { if (l.gain(400) !== l.gain(160) || l.gain(0) !== 0) throw new Error(l.name + ": its gain does not hold past 160 or is not 0 at 0"); });
	if (manifest.heat && JSON.stringify(manifest.heat.layers) !== JSON.stringify(gains)) throw new Error("the heat's gains differ between levels");
	manifest.heat = { name: heat.name, say: heat.say, note: "gain_by_count[c] is a layer's volume at a combo count of c; past 160 use the last value. A layer is silent outside Play.", layers: gains };
	const id = "music_" + p.level + "_";
	const level = { level: p.level, name: p.name, say: p.say, bpm: p.bpm, bars: p.bars, seconds: +p.len.toFixed(4), samples: base[0].length,
		stems: base.map((b, i) => ({ role: ROLES[i], what: p.stems[i].what, ...save(id + ROLES[i], b) })),
		heat: layers.map((b, i) => ({ layer: gains[i].slug, ...save(id + gains[i].slug, b) })) };
	// The Play mix with the heat on it, at each combo: the kit's checker's numbers (0.757, 0.813, 0.808 at 160).
	level.mix_peak_by_count = {};
	for (const c of COUNTS) { const m = new Float32Array(base[0].length); for (const b of base) for (let s = 0; s < m.length; s++) m[s] += b[s]; layers.forEach((b, i) => { const g = L[i].gain(c); if (g) for (let s = 0; s < m.length; s++) m[s] += b[s] * g; }); level.mix_peak_by_count[c] = r3(stats(m).peak); }
	console.log("  Play mix peak by combo: " + COUNTS.map(c => c + ": " + level.mix_peak_by_count[c].toFixed(3)).join("  "));
	if (level.mix_peak_by_count[160] > PEAK) throw new Error(`${p.name}: the Play mix peaks at ${level.mix_peak_by_count[160]} at full heat, over ${PEAK}`);
	manifest.levels.push(level);
}
console.log(`payoff "${pay.name}"`);
manifest.payoff = { name: pay.name, say: pay.say, note: "Played once, from the moment a combo that reached x2 ends; picked by the count it ended at.",
	cash_out_seconds: { smash: 0.45, fly: 0.85, land: 1.45 },
	tiers: pay.shots.map((s, i) => ({ tier: E.TIERS[i][1], from_count: E.TIERS[i][0], seconds: s.len, what: s.what, ...save("payoff_" + E.TIERS[i][1].toLowerCase(), E.shot(s, i), PAYOFF_QUALITY, 25 + i) })) };
fs.writeFileSync(path.join(out, "manifest.json"), JSON.stringify(manifest, null, "\t").replace(/\[\n\t+([\d.,\s-]+?)\n\t+\]/g, (m, a) => "[" + a.replace(/\s+/g, " ") + "]") + "\n");
console.log(`wrote ${serial} files, ${mb(bytes)}, and manifest.json to ${out}`);
