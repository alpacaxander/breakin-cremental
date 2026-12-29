// 319: the level backdrop as the game draws it (src/level/arena.gd, BACKDROP; docs/art.md, "Backdrop"), for 318's
// backdrop versions (plan/briefs/318-backdrops.md). The same file runs in Node (318-backdrop-check.js) and in a page
// (<script src>, then the global Backdrop), so a version is drawn the same way by its check and by 362's mockup.
//
//   A version's backdrop.js calls Backdrop.version({ ticket, name, say, tint, share, motif }) once (see the brief).
//   Backdrop.frame(target, field, look, t, show) draws one 1280 x 720 frame at t seconds into the field's recording:
//     target  { rect(x, y, w, h, "#rrggbb", alpha) } in screen pixels; Backdrop.canvas(ctx) makes one of a 2D context
//     field   a level's recording, plan/briefs/318-field/<level>.json (318-field.gd), parsed
//     look    a version (Backdrop.versions[ticket]) or a demo level's own (Backdrop.demo(field))
//     show    { vignette, motif, dust, clusters, field, player }: each true unless set false
// ponytail: the back wall stands at the grid's right edge, not on the boss, and the bricks are drawn flat in their lit
// colour with no bloom, hole, glow or shake; the page adds its own bloom. The backdrop itself follows arena.gd's numbers.
(() => {
"use strict";
const SCREEN = [1280, 720], ORIGIN = [110, 94], GRID = [1140, 608], WALL = 6, LANE_PX = 58 * 1.1875;
const RINGS = 4, RING = 0.09, MOTIF_RATE = 0.5;
const DUST = 260, DUST_GRAIN = 3, DUST_NEAR = [3, 0.6, 8], DUST_FAR = [2, 0.35, 4];
const CLUSTERS = 7, CLUSTER = 4, CROSSING = 16, CLUSTER_RATE = 4, CLUSTER_TURN = 0.3, CLUSTER_SHARE = 0.52, THIN = 128;
const COL = 16, ROW = 32, SQ = 64; // a column's width, a row's height and a brick cell's height (the motif's square), in units
const BRICK = "#ff6afe", PADDLE = "#657392", PLAYER = "#00cdf9", BALL = "#ffffff";
// docs/palette.md, "Level tints": background, light (vignette, motif), speck (dust, clusters, walls).
const TINTS = {
	violet: { name: "violet", background: "#0e071b", light: "#2a2f4e", speck: "#2a2f4e" },
	sea: { name: "sea", background: "#050f1c", light: "#0c2e44", speck: "#123448" },
	rust: { name: "rust", background: "#120909", light: "#391f21", speck: "#44261f" },
};
// The demo's three motifs, as arena.gd's _draw_motif has them, with its MOTIF_SHARE.
const DEMO = {
	columns: { share: 0.2, motif(fill, v) { // a band 1.5 columns wide every 6
		for (let k = 4.5 + 6 * Math.floor(v.off / 6) - 6; k < v.cols + v.off + 6; k += 6) fill((k - v.off) * COL, 0, 1.5 * COL, v.size[1]);
	} },
	pairs: { share: 0.49, motif(fill, v) { // in each empty brick row, two lines 1 unit thick in dashes 3 columns long every 6
		for (let row = 1; row < v.rows / 2; row += 2) for (let d = 6 * Math.floor(v.off / 6) - 6; d < v.cols + v.off + 6; d += 6)
			for (const y of [row * SQ + SQ * 0.3, row * SQ + SQ * 0.7 - 1]) fill((d - v.off) * COL, y, 3 * COL, 1);
	} },
	checker: { share: 0.14, motif(fill, v) { // squares of a square: 4 columns, half the bricks' 8
		for (let k = Math.floor(v.off / 4) - 1; k * 4 < v.cols + v.off; k++) for (let j = 0; j < v.rows / 2; j++)
			if (((k + j) % 2 + 2) % 2 === 0) fill((k * 4 - v.off) * COL, j * SQ, 4 * COL, SQ);
	} },
};
// 318's tickets: music 320 to 340, backdrops 341 to 361, three versions a level in this order.
const LEVELS = [[4, "Scatter"], [5, "Stairs"], [6, "Blocks"], [7, "Teeth"], [8, "Invaders"], [9, "Locks"], [10, "Jostle"]];
const TICKETS = {};
LEVELS.forEach(([level, pattern], i) => { for (let k = 1; k <= 3; k++) {
	TICKETS[320 + 3 * i + k - 1] = { medium: "music", level, pattern, version: k };
	TICKETS[341 + 3 * i + k - 1] = { medium: "backdrop", level, pattern, version: k };
} });

const rng = s => () => { s = (s + 0x6d2b79f5) | 0; let t = Math.imul(s ^ (s >>> 15), 1 | s); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const hex = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));
const lerp = (a, b, u) => "#" + hex(a).map((c, i) => Math.round(c + (hex(b)[i] - c) * u).toString(16).padStart(2, "0")).join("");
const thin = x => Math.max(0, Math.min(1, x / THIN));

const versions = {};
function version(v) {
	if (versions[v.ticket]) throw new Error("ticket " + v.ticket + " registered twice");
	versions[v.ticket] = v;
}
// A demo level's own look: its tint and motif, from its recording (a level 4 to 10 has a tint and no motif today).
const demo = field => ({ name: "today", tint: TINTS[field.tint] || TINTS.violet, ...(DEMO[field.motif] || { share: 0, motif() {} }) });

// The field's recording unpacked once: each frame's bricks by id, and the motif's steps (arena.gd's _stepped).
function unpack(field) {
	if (field._frames) return field;
	let cur = new Map(), stepped = 0, was = field.frames[0][0];
	field._frames = []; field._steps = [];
	field.frames.forEach(([moved, changed, gone, paddle, balls], i) => {
		cur = new Map(cur);
		for (const id of gone) cur.delete(id);
		for (let k = 0; k < changed.length; k += 6) cur.set(changed[k], changed.slice(k + 1, k + 6));
		if (moved !== was) { stepped += moved - was; field._steps.push([i / field.fps, stepped, moved - was]); was = moved; }
		field._frames.push({ bricks: cur, paddle, balls });
	});
	return field;
}
// How many columns toward the paddle the motif is drawn at t: arena.gd's _motif_off.
function motifOff(field, t) {
	const slide = field.move ? field.move.slide : 0;
	let off = 0;
	for (const [at, stepped, by] of field._steps) {
		if (at > t) break;
		off = stepped - (slide > 0 ? Math.max(1 - (t - at) / slide, 0) * by : 0);
	}
	return MOTIF_RATE * off;
}
// The clusters at t: arena.gd's _scatter and _step_clusters, stepped from the start.
function clusters(field, t) {
	const r = rng(field.rows), lines = Math.max(1, field.rows / 2 - 1), w = field.size[0] / CLUSTER, out = [];
	const pick = (a, b) => a + Math.floor(r() * (b - a + 1));
	for (let i = 0; i < CLUSTERS; i++) {
		const head = [pick(0, w - 1), CROSSING * pick(1, lines)], n = pick(3, 5);
		out.push({ trail: Array.from({ length: n }, (_, k) => [head[0] + k, head[1]]), n, dir: 0, left: 0 });
	}
	for (let s = 0; s < Math.floor(t * CLUSTER_RATE); s++) for (const c of out) {
		const head = [...c.trail[0]];
		if (c.dir === 0) {
			head[0] -= 1;
			if (head[0] % CROSSING === 0 && head[0] > 0 && r() < CLUSTER_TURN) {
				const up = head[1] > CROSSING, down = head[1] < lines * CROSSING;
				c.dir = up && (!down || r() < 0.5) ? -1 : down ? 1 : 0; c.left = CROSSING;
			}
		} else { head[1] += c.dir; if (--c.left === 0) c.dir = 0; }
		c.trail.unshift(head);
		if (c.trail.length > c.n) c.trail.pop();
		if (c.trail.every(p => p[0] < -2)) { c.trail = [[Math.floor(w) + CROSSING, CROSSING * pick(1, lines)]]; c.dir = 0; }
	}
	return out;
}

function frame(target, field, look, t, show = {}) {
	unpack(field);
	const on = k => show[k] !== false, tint = look.tint, [W, H] = field.size, z = GRID[0] / W;
	const px = (x, y, w, h, colour, a = 1) => target.rect(ORIGIN[0] + x * z, ORIGIN[1] + y * z, w * z, h * z, colour, a);
	// In grid units, cut to the grid (arena.gd's _fill).
	const cut = (x, y, w, h, colour, a) => {
		const x0 = Math.max(x, 0), y0 = Math.max(y, 0), x1 = Math.min(x + w, W), y1 = Math.min(y + h, H);
		if (x1 > x0 && y1 > y0 && a > 0) px(x0, y0, x1 - x0, y1 - y0, colour, a);
	};
	target.rect(0, 0, SCREEN[0], SCREEN[1], tint.background, 1);
	if (on("vignette")) for (let k = 1; k <= RINGS; k++) cut(SQ * k, SQ * 0.5 * k, W - 2 * SQ * k, H - SQ * k, lerp(tint.background, tint.light, 1 - Math.pow(1 - RING, k)), 1);
	if (on("motif") && look.motif) {
		const v = { cols: field.cols, rows: field.rows, size: field.size, col: COL, row: ROW, sq: SQ, off: motifOff(field, t) };
		look.motif((x, y, w, h, share = look.share) => cut(x, y, w, h, tint.light, Math.max(0, Math.min(1, share))), v);
	}
	if (on("dust")) {
		const r = rng(field.rows * 7919);
		for (let i = 0; i < DUST; i++) {
			const d = i % 2 ? DUST_FAR : DUST_NEAR, x0 = Math.floor(r() * W / DUST_GRAIN) * DUST_GRAIN, y = Math.floor(r() * H / DUST_GRAIN) * DUST_GRAIN;
			const x = ((x0 - Math.floor(t * d[2])) % W + W) % W;
			cut(x, y, d[0], d[0], tint.speck, d[1] * thin(x));
		}
	}
	if (on("clusters")) for (const c of clusters(field, t)) for (const p of c.trail) {
		const x = p[0] * CLUSTER - (CLUSTER * 0.5 - 1), y = p[1] * CLUSTER - (CLUSTER * 0.5 - 1);
		cut(x, y, CLUSTER, CLUSTER, tint.speck, CLUSTER_SHARE * thin(x));
	}
	// The walls: top, bottom and back in the speck colour, the screen's tint behind the back wall.
	const wall = WALL / z, lane = LANE_PX / z;
	px(-lane, -wall, lane + W + wall, wall, tint.speck); px(-lane, H, lane + W + wall, wall, tint.speck); px(W, -wall, wall, H + 2 * wall, tint.speck);
	const fps = field.fps, n = field._frames.length, at = Math.max(0, Math.min(t * fps, n - 1)), i = Math.min(Math.floor(at), n - 1), u = at - i;
	const a = field._frames[i], b = field._frames[Math.min(i + 1, n - 1)];
	if (on("field")) for (const [id, r] of a.bricks) {
		const q = b.bricks.get(id) || r, x = r[0] + (q[0] - r[0]) * u, y = r[1] + (q[1] - r[1]) * u;
		cut(x + 1, y + 1, r[2] - 2, r[3] - 2, BRICK, 1);
	}
	if (on("player")) {
		const p = field.paddle, y = a.paddle + (b.paddle - a.paddle) * u, s = field.ball;
		px(p.x - p.thickness, y - p.length / 2, p.thickness, p.length, PADDLE); // p.x is its face (Round.paddle_face)
		px(p.x - 4, y - p.length / 2, 4, p.length, PLAYER);
		for (let k = 0; k < a.balls.length; k += 2) px(a.balls[k] - s / 2, a.balls[k + 1] - s / 2, s, s, BALL);
	}
}

// A target for a page's canvas 2D context.
const canvas = ctx => ({ rect(x, y, w, h, colour, a) { ctx.globalAlpha = a; ctx.fillStyle = colour; ctx.fillRect(x, y, w, h); ctx.globalAlpha = 1; } });

const api = { SCREEN, ORIGIN, GRID, MOTIF_RATE, TINTS, DEMO, LEVELS, TICKETS, versions, version, demo, frame, canvas, motifOff, unpack };
if (typeof module !== "undefined") module.exports = api; else globalThis.Backdrop = api;
})();
