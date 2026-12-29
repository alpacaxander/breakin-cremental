// 319: a backdrop version's check (plan/briefs/318-backdrops.md, "The check"). From the repo root:
//   nix develop -c node plan/briefs/318-backdrop-check.js plan/mockups-ball/r/<ticket>
// Loads the folder's backdrop.js into the harness (318-backdrop.js), checks it against the brief's rules, draws it
// over its level's recording (318-field/<level>.json) and writes into the folder:
//   still.png     the frame at 6 s, as Play shows it          backdrop.png  the same frame with no field
//   strip.png     four frames 3 s apart, each at half size    check.json    the numbers below and the problems found
// Exits 1 if a rule fails. The pictures are written either way, to look at.
const fs = require("fs"), path = require("path"), zlib = require("zlib");
const B = require("./318-backdrop.js");
global.Backdrop = B;
const dir = path.resolve(process.argv[2] || "."), ticket = +path.basename(dir), job = B.TICKETS[ticket];
if (!job || job.medium !== "backdrop") { console.error(`${dir}: not a backdrop ticket's folder (341 to 361)`); process.exit(2); }
require(path.join(dir, "backdrop.js"));
const v = B.versions[ticket], problems = [], fail = s => problems.push(s);
const field = JSON.parse(fs.readFileSync(path.join(__dirname, "318-field", job.level + ".json"), "utf8"));
const [W, H] = B.SCREEN;

// A 1280 x 720 picture: rect() blends a colour at alpha a over it, as a canvas does, to whole pixels.
const picture = () => {
	const px = new Float32Array(W * H * 3);
	return { px, rect(x, y, w, h, colour, a) {
		const c = [1, 3, 5].map(i => parseInt(colour.slice(i, i + 2), 16));
		const x0 = Math.max(0, Math.round(x)), x1 = Math.min(W, Math.round(x + w)), y0 = Math.max(0, Math.round(y)), y1 = Math.min(H, Math.round(y + h));
		for (let j = y0; j < y1; j++) for (let i = x0; i < x1; i++) for (let k = 0; k < 3; k++) { const o = (j * W + i) * 3 + k; px[o] += (c[k] - px[o]) * a; }
	} };
};
const png = (file, w, h, rgb) => {
	const raw = Buffer.alloc((w * 3 + 1) * h);
	for (let j = 0; j < h; j++) for (let i = 0; i < w * 3; i++) raw[j * (w * 3 + 1) + 1 + i] = Math.round(rgb[j * w * 3 + i]);
	const chunk = (type, data) => { const b = Buffer.alloc(12 + data.length); b.writeUInt32BE(data.length, 0); b.write(type, 4); data.copy(b, 8); b.writeUInt32BE(zlib.crc32(b.subarray(4, 8 + data.length)), 8 + data.length); return b; };
	const ihdr = Buffer.alloc(13); ihdr.writeUInt32BE(w, 0); ihdr.writeUInt32BE(h, 4); ihdr[8] = 8; ihdr[9] = 2;
	fs.writeFileSync(file, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk("IHDR", ihdr), chunk("IDAT", zlib.deflateSync(raw)), chunk("IEND", Buffer.alloc(0))]));
};
// Relative luminance (WCAG), and hue in degrees (null for a grey).
const rgbOf = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16) / 255);
const lum = h => { const [r, g, b] = rgbOf(h).map(c => c <= 0.03928 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4)); return 0.2126 * r + 0.7152 * g + 0.0722 * b; };
const hue = h => { const [r, g, b] = rgbOf(h), mx = Math.max(r, g, b), mn = Math.min(r, g, b), d = mx - mn; if (d < 0.02) return null;
	const x = mx === r ? ((g - b) / d) % 6 : mx === g ? (b - r) / d + 2 : (r - g) / d + 4; return (x * 60 + 360) % 360; };
const apart = (a, b) => Math.min(Math.abs(a - b), 360 - Math.abs(a - b));

if (!v) { console.error(`${dir}/backdrop.js did not call Backdrop.version({ ticket: ${ticket}, ... })`); process.exit(1); }
for (const k of ["name", "say"]) if (typeof v[k] !== "string" || !v[k].trim()) fail(`no ${k}`);
if (typeof v.motif !== "function") fail("no motif(fill, v)");
if (!(v.share > 0 && v.share <= 0.6)) fail(`share ${v.share} is outside (0, 0.6]`);
const T = v.tint || {}, isHex = c => /^#[0-9a-f]{6}$/i.test(c || "");
if (!["background", "light", "speck"].every(k => isHex(T[k])) || !T.name) fail("tint needs a name and background, light and speck as #rrggbb");
else {
	// Every backdrop colour stays below the slate neutrals, so it never blooms (palette.md, "Level tints").
	if (lum(T.background) > lum("#1a1932")) fail(`background ${T.background} is brighter than the panel fill 1a1932`);
	if (Math.max(...rgbOf(T.background)) < 4 / 255) fail(`background ${T.background} is black: the base is never pure black`);
	for (const k of ["light", "speck"]) if (lum(T[k]) >= lum("#424c6e")) fail(`${k} ${T[k]} is as bright as the slate 424c6e`);
	if (lum(T.light) <= lum(T.background) * 1.3) fail(`light ${T.light} barely differs from background ${T.background}`);
	const h = hue(T.light);
	for (const d of Object.values(B.TINTS)) if (h !== null && hue(d.light) !== null && apart(h, hue(d.light)) < 20 && T.name !== d.name)
		fail(`light ${T.light} is within 20 degrees of the demo's ${d.name} (${d.light}): pick a hue of its own`);
}

// The motif alone, on a mask a unit a pixel: its share of the grid, at several offsets.
const masked = off => {
	const [gw, gh] = field.size.map(Math.round), m = new Uint8Array(gw * gh), calls = [];
	v.motif((x, y, w, h, share = v.share) => {
		calls.push([x, y, w, h, share]);
		for (let j = Math.max(0, Math.floor(y)); j < Math.min(gh, Math.ceil(y + h)); j++) for (let i = Math.max(0, Math.floor(x)); i < Math.min(gw, Math.ceil(x + w)); i++) m[j * gw + i] = 1;
	}, { cols: field.cols, rows: field.rows, size: field.size, col: 16, row: 32, sq: 64, off });
	let on = 0; for (const b of m) on += b;
	return { cover: on / m.length, m, calls };
};
let shares = [];
if (typeof v.motif === "function") {
	try {
		const offs = [0, 0.5, 3, 7.5, 23, 61], runs = offs.map(masked);
		shares = runs.map(r => +r.cover.toFixed(3));
		if (JSON.stringify(masked(3).calls) !== JSON.stringify(runs[2].calls)) fail("the motif is not the same twice at the same offset: no randomness");
		if (runs.some(r => r.calls.some(c => c.some(n => !Number.isFinite(n))))) fail("a fill() with a number that is not finite");
		if (runs.some(r => r.calls.some(c => c[4] <= 0 || c[4] > 0.6))) fail("a fill() share outside (0, 0.6]");
		const lo = Math.min(...shares), hi = Math.max(...shares);
		if (lo < 0.02 || hi > 0.55) fail(`the motif covers ${lo} to ${hi} of the grid: keep it between 0.02 and 0.55`);
		if (hi > lo * 1.5 + 0.01) fail(`the motif's cover changes with the offset (${shares.join(", ")}): it should tile on as it moves`);
		if (runs[0].m.every((b, i) => b === runs[2].m[i])) fail("the motif looks the same at offsets 0 and 3 columns: it does not move with the field");
	} catch (e) { fail("the motif threw: " + e.message); }
}

const draw = (t, show) => { const p = picture(); B.frame(p, field, v, t, show); return p.px; };
try {
	png(path.join(dir, "still.png"), W, H, draw(6));
	png(path.join(dir, "backdrop.png"), W, H, draw(6, { field: false, player: false }));
	const strip = new Float32Array(W * H * 3);
	[1.5, 4.5, 7.5, 10.5].forEach((t, q) => { const f = draw(t), ox = (q % 2) * W / 2, oy = Math.floor(q / 2) * H / 2;
		for (let j = 0; j < H / 2; j++) for (let i = 0; i < W / 2; i++) for (let k = 0; k < 3; k++)
			strip[((oy + j) * W + ox + i) * 3 + k] = (f[(2 * j * W + 2 * i) * 3 + k] + f[(2 * j * W + 2 * i + 1) * 3 + k] + f[((2 * j + 1) * W + 2 * i) * 3 + k] + f[((2 * j + 1) * W + 2 * i + 1) * 3 + k]) / 4; });
	png(path.join(dir, "strip.png"), W, H, strip);
} catch (e) { fail("drawing failed: " + e.message); }

const out = { ticket, level: job.level, pattern: job.pattern, version: job.version, name: v.name, say: v.say, tint: v.tint, share: v.share,
	motif_cover_by_offset: shares, ok: problems.length === 0, problems };
fs.writeFileSync(path.join(dir, "check.json"), JSON.stringify(out, null, "\t") + "\n");
console.log(`${ticket} ${job.pattern} backdrop ${job.version} "${v.name}": cover ${shares.join(" ")}  ${out.ok ? "ok" : "FAIL"}`);
for (const p of problems) console.log("  " + p);
process.exit(out.ok ? 0 : 1);
