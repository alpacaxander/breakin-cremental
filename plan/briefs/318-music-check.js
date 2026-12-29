// 319: a music version's check (plan/briefs/318-music.md, "The check"). From the repo root:
//   nix develop -c node plan/briefs/318-music-check.js plan/mockups-ball/r/<ticket>
// Loads the game's synth (assets/audio/music/kit/engine.js), the picked heat (Kindling's arps and Firestorm) and the
// folder's piece.js, renders it as assets/audio/music/gen.js does (the four stems scaled to peak at 0.5 together, the
// heat made from the piece's chart and tempo) and checks it against the brief's rules. Writes check.json into the
// folder, with gen.js's numbers. Exits 1 if a rule fails.
const fs = require("fs"), path = require("path");
const kit = path.join(__dirname, "../../assets/audio/music/kit"), E = require(path.join(kit, "engine.js"));
global.Engine = E;
for (const f of ["heats/kindling.js", "heats/firestorm.js"]) require(path.join(kit, f));
const { TICKETS } = require("./318-backdrop.js");
const dir = path.resolve(process.argv[2] || "."), ticket = +path.basename(dir), job = TICKETS[ticket];
if (!job || job.medium !== "music") { console.error(`${dir}: not a music ticket's folder (320 to 340)`); process.exit(2); }
const problems = [], fail = s => problems.push(s);
try { require(path.join(dir, "piece.js")); } catch (e) { console.error("piece.js threw: " + e.stack); process.exit(1); }
if (E.pieces.length !== 1) { console.error(`piece.js registered ${E.pieces.length} pieces, not 1`); process.exit(1); }
const p = E.pieces[0], SR = E.SR, ROLES = ["Bed", "Hat", "Drums", "Lead"], COUNTS = [0, 5, 25, 60, 120, 160];
// The demo's three, which a version must not copy: key and mode, and tempo (docs/audio.md, "Music").
const DEMO = [["Columns", "C major", 132], ["March", "D dorian", 148], ["Checkerboard", "E phrygian", 164]];

if (p.name !== job.pattern) fail(`name "${p.name}", not "${job.pattern}"`);
if (p.level !== job.level) fail(`level ${p.level}, not ${job.level}`);
for (const k of ["say", "key"]) if (typeof p[k] !== "string" || !p[k].trim()) fail(`no ${k} line`);
if (!(p.bpm >= 90 && p.bpm <= 190)) fail(`tempo ${p.bpm} bpm is outside 90 to 190`);
if (!(p.bars >= 32 && p.bars <= 96 && p.bars % 8 === 0)) fail(`${p.bars} bars: 32 to 96, a multiple of 8`);
if (!(p.len >= 60 && p.len <= 130)) fail(`${p.len.toFixed(1)} s long: 60 to 130`);
for (const [name, key, bpm] of DEMO) if (p.key && p.key.toLowerCase() === key.toLowerCase() && Math.abs(p.bpm - bpm) < 8) fail(`${p.key} at ${p.bpm} bpm is ${name}'s`);
const secBars = (p.sections || []).reduce((a, s) => a + s.bars, 0);
if (!p.sections || !p.sections.length || p.sections.some(s => !s.name) || secBars !== p.bars) fail(`sections (each a name and bars) must add up to ${p.bars} bars, not ${secBars}`);
if (!Array.isArray(p.chart) || p.chart.length !== p.bars) fail(`chart has ${p.chart ? p.chart.length : 0} bars, not ${p.bars}: one chord a bar, for the heat's arps`);
else p.chart.forEach((c, b) => { if (!c || !Array.isArray(c.tones) || c.tones.length < 3 || c.tones.some(n => !Number.isFinite(n)) || !Number.isFinite(c.root) || !c.name)
	fail(`chart bar ${b + 1}: needs a name, a root and three or more tones, in semitones from A4`); });
if (!Array.isArray(p.stems) || p.stems.map(s => s.name).join() !== ROLES.join()) fail(`stems must be ${ROLES.join(", ")}, in that order`);
else p.stems.forEach(s => { if (!s.what) fail(`stem ${s.name}: no what line`);
	for (const e of s.events || []) if (!(e.t >= 0 && e.t < p.len && e.dur > 0) || [e.f, e.g ?? 1].some(n => n !== undefined && !Number.isFinite(n))) { fail(`stem ${s.name}: an event outside the piece or with a bad number (t ${e.t}, dur ${e.dur})`); break; } });

let out = { ticket, level: job.level, pattern: job.pattern, version: job.version };
if (!problems.length) {
	const t0 = Date.now(), base = p.stems.map((s, i) => E.render(s, p, i));
	E.normalise(base, base.map(() => 1), 0.5);
	const heat = E.heats.find(h => h.name === "Firestorm"), L = heat.layers(p), layers = L.map((l, i) => E.render(l, p, 10 + i));
	const stats = b => { let pk = 0, q = 0; for (const s of b) { if (Number.isNaN(s)) return { peak: NaN, rms: NaN }; const a = Math.abs(s); if (a > pk) pk = a; q += s * s; } return { peak: +pk.toFixed(3), rms: +Math.sqrt(q / b.length).toFixed(3) }; };
	const stems = base.map((b, i) => ({ role: ROLES[i].toLowerCase(), ...stats(b) }));
	for (const s of stems) { if (Number.isNaN(s.peak)) fail(`stem ${s.role}: NaN samples`); else if (s.rms < 0.001) fail(`stem ${s.role} is silent (rms ${s.rms})`); }
	// The Play mix with the heat at each combo (gen.js's mix_peak_by_count); the game stops a piece over 0.9 at 160.
	const mix = {};
	for (const c of COUNTS) { const m = new Float32Array(base[0].length); for (const b of base) for (let s = 0; s < m.length; s++) m[s] += b[s];
		layers.forEach((b, i) => { const g = L[i].gain(c); if (g) for (let s = 0; s < m.length; s++) m[s] += b[s] * g; }); mix[c] = stats(m).peak; }
	if (!(mix[160] <= 0.9)) fail(`the Play mix peaks at ${mix[160]} at full heat, over 0.9`);
	// The balance of the demo's three (bed 0.78 to 0.86 of the mix's rms, lead 0.44 to 0.50): the bed plays alone on the
	// Upgrades screen, so it must hold up alone, and the lead must not drown the combo's bleeps.
	const share = i => stems[i].rms / Math.max(1e-9, Math.sqrt(stems.reduce((a, s) => a + s.rms * s.rms, 0)));
	if (share(0) < 0.55) fail(`the bed is ${share(0).toFixed(2)} of the mix's rms: it plays alone on the Upgrades screen, so give it more`);
	if (share(3) > 0.65) fail(`the lead is ${share(3).toFixed(2)} of the mix's rms: it would drown the combo's bleeps`);
	const seam = Math.max(...base.map(b => Math.abs(b[0] - b[b.length - 1])));
	out = { ...out, name: p.name, say: p.say, key: p.key, bpm: p.bpm, bars: p.bars, seconds: +p.len.toFixed(2),
		sections: p.sections.map(s => s.name), stems, mix_peak_by_count: mix, seam: +seam.toFixed(3), render_ms: Date.now() - t0 };
}
out.ok = problems.length === 0; out.problems = problems;
fs.writeFileSync(path.join(dir, "check.json"), JSON.stringify(out, null, "\t") + "\n");
console.log(`${ticket} ${job.pattern} music ${job.version}: ${p.key || "?"}, ${p.bpm} bpm, ${p.bars} bars, peak at 160: ${out.mix_peak_by_count ? out.mix_peak_by_count[160] : "-"}  ${out.ok ? "ok" : "FAIL"}`);
for (const x of problems) console.log("  " + x);
process.exit(out.ok ? 0 : 1);
