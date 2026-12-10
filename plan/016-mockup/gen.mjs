import { writeFileSync } from 'node:fs';
const BG = '#0e071b', BODY = '#657392', CYAN = '#0cf1ff';
const HP = { 1: '#ff6afe', 2: '#dd40ff', 3: '#fd8fff', 4: '#7d09ff' };
const LOGO_HP = [4, 3, 2, 1, 1];
const LETTERS = { B: '###./#..#/###./#..#/###.', R: '###./#..#/###./#.#./#..#', E: '###/#../##./#../###', A: '.##./#..#/####/#..#/#..#' };
const f = (n) => +n.toFixed(2);
const white = (a) => { // white at alpha a over the base, as an opaque colour so overlaps don't stack
  const c = [14, 7, 27].map((v) => Math.round(v + (255 - v) * a).toString(16).padStart(2, '0'));
  return '#' + c.join('');
};

// The K on a 4 x 5 cell grid, as the brick letters. Stem = paddle, 1 cell wide, full height.
// Path, newest first: ball at the foot of the lower arm, back up it to the bounce at the stripe
// (just under the middle, so the paddle sends it down), then up the upper arm to the oldest square.
const PATH = [];
const lower = [[3.42, 4.42], [3.0, 4.0], [2.5, 3.5], [2.0, 3.0], [1.5, 2.5]];
const upper = [[2.0, 2.0], [2.5, 1.5], [3.0, 1.0], [3.5, 0.5]];
const pts = [...lower, ...upper];
pts.forEach(([x, y], i) => {
  const t = i / (pts.length - 1); // 0 ball .. 1 oldest
  PATH.push({ x, y, s: i === 0 ? 1.15 : 1.06 - 0.16 * t, a: i === 0 ? 1 : 0.92 - 0.38 * t });
});

function K(u, x0, y0, { rim = Math.max(1, u * 0.09), glow = 1 } = {}) {
  const r = f(rim), out = [];
  const d = (x, y, w, h, st) => out.push(`<div style="left:${f(x0 + x * u)}px;top:${f(y0 + y * u)}px;width:${f(w * u)}px;height:${f(h * u)}px;${st}"></div>`);
  const m = 0.05; // the brick letters' inset
  // rim + glow layer under everything, so the silhouette gets one outer rim
  d(m, m, 1 - m, 5 - 2 * m, `background:${BG};box-shadow:0 0 0 ${r}px ${BG},0 0 ${f(u * 0.5 * glow)}px ${f(u * 0.06)}px ${CYAN}55`);
  for (const p of PATH) d(p.x - p.s / 2, p.y - p.s / 2, p.s, p.s, `background:${BG};box-shadow:0 0 0 ${r}px ${BG},0 0 ${f(u * 0.45 * glow)}px #ffffff${p.a > 0.95 ? '99' : '30'}`);
  // paddle: body, then the 1/3 stripe on its board face, flaring where the ball struck
  d(m, m, 1 - m, 5 - 2 * m, `background:${BODY}`);
  d(1 - 1 / 3, m, 1 / 3, 5 - 2 * m, `background:${CYAN}`);
  d(1 - 1 / 3, 1.9, 1 / 3 + 0.04, 1.2, `background:#c8fcff;box-shadow:0 0 ${f(u * 0.6 * glow)}px ${f(u * 0.1)}px ${CYAN}cc`);
  // trail, oldest first so the newer squares sit on top; the ball last
  for (const p of [...PATH].reverse()) {
    const ball = p.a === 1;
    d(p.x - p.s / 2, p.y - p.s / 2, p.s, p.s, `background:${white(p.a)}${ball ? `;box-shadow:0 0 ${f(u * 0.7 * glow)}px ${f(u * 0.12)}px #ffffffaa` : ''}`);
  }
  return `<div class="k">${out.join('')}</div>`;
}

function brickLetter(L, u, x0, y0, rim) {
  const rows = LETTERS[L].split('/'), out = [];
  rows.forEach((row, r) => [...row].forEach((ch, c) => {
    if (ch !== '#') return;
    const col = HP[LOGO_HP[r]];
    out.push(`<div style="left:${f(x0 + (c + 0.05) * u)}px;top:${f(y0 + (r + 0.05) * u)}px;width:${f(u * 0.9)}px;height:${f(u * 0.9)}px;background:${col};box-shadow:0 0 0 ${f(rim)}px ${BG},0 0 ${f(u * 0.45)}px ${col}66"></div>`);
  }));
  return { html: out.join(''), w: rows[0].length };
}


function word(u, x0, y0, rim = Math.max(1, u * 0.09)) {
  let x = x0, html = '';
  for (const L of 'BREA') { const b = brickLetter(L, u, x, y0, rim); html += b.html; x += (b.w + 1) * u; }
  return html + K(u, x, y0, { rim });
}

// ---- FloorFire: everything below is new; everything above is the locked K, copied from locked-k/heavy-k.mjs ----
// The menu's K, I and N grids, plus C, M, U, S and T in the same style.
Object.assign(LETTERS, { K: '#..#/#.#./##../#.#./#..#', I: '###/.#./.#./.#./###', C: '###/#../#../#../###',
  M: '#...#/##.##/#.#.#/#...#/#...#', U: '#..#/#..#/#..#/#..#/.##.', S: '###/#../###/..#/###', T: '###/.#./.#./.#./.#.' });
const FIRE = ['#ffc825', '#ffa214', '#ed7614', '#ea323c']; // Palette.HEAT: gold core .. red tips
const DIM = '#8a4836';
const wOf = (L) => LETTERS[L].split('/')[0].length;
const textW = (s) => [...s].reduce((a, L, i) => a + (L === ' ' ? 2 : wOf(L) + (i < s.length - 1 && s[i + 1] !== ' ' ? 1 : 0)), 0);
function text(s, u, x0, y0, rim = Math.max(1, u * 0.09)) { // plain brick letters; returns html
  let x = x0, html = '';
  for (const L of s) { if (L === ' ') { x += 2 * u; continue; } const b = brickLetter(L, u, x, y0, rim); html += b.html; x += (b.w + 1) * u; }
  return html;
}

// Over busy art: a dark letter-shaped underlay, every brick's cell filled and rimmed, with a soft dark edge.
function under(s, u, x0, y0, rim) {
  let x = x0; const cells = [];
  for (const L of s) {
    if (L === ' ') { x += 2 * u; continue; }
    LETTERS[L].split('/').forEach((row, r) => [...row].forEach((ch, c) => { if (ch === '#') cells.push([x + c * u, y0 + r * u]); }));
    x += (wOf(L) + 1) * u;
  }
  // one div, each cell a shadow (the div sits off to the left, so none is clipped by its own box)
  const R = f(u), ox = Math.min(...cells.map((p) => p[0])) - 2 * u;
  const sh = (b) => cells.map(([cx, cy]) => `${f(cx - ox)}px ${f(cy - y0)}px ${b}`).join(',');
  return `<div style="left:${f(ox)}px;top:${f(y0)}px;width:${R}px;height:${R}px;box-shadow:${sh(`0 ${f(rim)}px ${BG}`)},${sh(`${f(rim * 2)}px 0 ${BG}cc`)}"></div>`;
}

// The combo fire's automaton (src/level/fx/fire.gd): each step every cell takes the one under it (or, half the
// time, one to the side) less a random cooling; the bottom row burns. Break flames are 3 x 5 blocks at FLAME.
function burn({ cols, rows, cool, steps, flames, seed, floor }) {
  let s = seed; const rnd = () => ((s = (s * 16807) % 2147483647) / 2147483647);
  let v = new Float32Array(cols * rows);
  for (let t = 0; t < steps; t++) {
    const n = new Float32Array(cols * rows);
    for (let y = 0; y < rows - 1; y++) for (let x = 1; x < cols - 1; x++) {
      const sx = rnd() < 0.5 ? x + (rnd() < 0.5 ? -1 : 1) : x;
      n[y * cols + x] = Math.max(0, v[(y + 1) * cols + sx] - rnd() * cool);
    }
    if (floor) for (let x = 0; x < cols; x++) n[(rows - 1) * cols + x] = 0.76 + 0.24 * rnd() * (0.6 + 0.4 * Math.sin(x * 0.5 + t * 0.2));
    for (const f of flames) if (f.t === t) for (let y = f.y - 2; y <= f.y + 2; y++) for (let x = f.x - 1; x <= f.x + 1; x++)
      if (y >= 0 && y < rows && x >= 0 && x < cols) n[y * cols + x] = Math.max(n[y * cols + x], 0.9);
    v = n;
  }
  return v;
}

// One div per colour, each square a box-shadow at currentColor; the element sits just left of the grid so no
// square overlaps it (an outer shadow is clipped inside its own box). A rim div of bigger dark squares goes under.
function squares(list, x0, y0, sq, rim, glow) {
  const groups = {};
  for (const p of list) (groups[p.c] ||= []).push(p);
  const r = f(rim), R = f(sq + 2 * rim);
  let out = `<div style="left:${f(x0 - R)}px;top:${f(y0)}px;width:${R}px;height:${R}px;color:${BG};box-shadow:${list.map((p) => `${Math.round(p.x - rim + R)}px ${Math.round(p.y - rim)}px`).join(',')}"></div>`;
  for (const [c, ps] of Object.entries(groups)) {
    const lit = FIRE.includes(c);
    out += `<div style="left:${f(x0 - sq)}px;top:${f(y0)}px;width:${f(sq)}px;height:${f(sq)}px;color:${c};box-shadow:${ps.map((p) => `${Math.round(p.x + sq)}px ${Math.round(p.y)}px`).join(',')}${lit && glow ? `;filter:drop-shadow(0 0 ${f(glow)}px ${c}aa)` : ''}"></div>`;
  }
  return out;
}

// Fire over a box W x H (px) at x0,y0, its floor at the bottom. `top` (px from y0): nothing burns above it.
// `gaps`: x (px) of the gaps between BREAK's letters, where break flames go up.
function fire({ x0, y0, W, H, cell, top, gaps, cool, flameCool, seed, masks = [], sparks = 0, glow = 0, fill = 0.45 }) {
  const cols = Math.floor(W / cell), rows = Math.floor(H / cell);
  const ox = x0 + (W - cols * cell) / 2, oy = y0 + H - rows * cell;
  const flames = [];
  let s = seed * 7 + 3; const rnd = () => ((s = (s * 48271) % 2147483647) / 2147483647);
  const steps = rows * 3 + 30;
  // breaks keep coming at BLAZING: a flame goes up each gap every few steps
  for (const gx of gaps) for (let t = steps - 1 - Math.floor(rnd() * 3); t > 0; t -= 3 + Math.floor(rnd() * 4))
    flames.push({ x: Math.round((gx - ox) / cell - 0.5), y: rows - 3 - Math.floor(rnd() * 2), t });
  // two grids, as in the game: the floor fire, and the break flames over nothing
  const g = burn({ cols, rows, cool, steps, flames: [], seed, floor: true });
  const fl = burn({ cols, rows, cool: flameCool, steps, flames, seed: seed + 99, floor: false });
  const v = g.map((e, i) => Math.max(e, fl[i]));
  const sq = Math.max(1, cell * fill), list = [];
  for (let y = 0; y < rows; y++) for (let x = 0; x < cols; x++) {
    const e = v[y * cols + x], py = oy + y * cell + (cell - sq) / 2;
    const px = ox + x * cell + (cell - sq) / 2 - x0;
    if (e < 0.05 || py - y0 < top || masks.some(([a, b, c, d]) => px + sq > a && px < c && py - y0 + sq > b && py - y0 < d)) continue;
    let c;
    if (e >= 0.24) c = FIRE[Math.round((1 - (e - 0.24) / 0.76) * 3)];
    else { const a = (e - 0.05) / 0.19; if (a < 0.3) continue; c = DIM + (a > 0.7 ? '' : 'aa'); }
    list.push({ x: px, y: py - y0, c });
  }
  let html = squares(list, x0, y0, sq, Math.max(1, sq * 0.3), glow);
  // sparks: squares of 2 and 4 fire units (a cell is 6) off the floor fire
  const sp = [];
  for (let i = 0; i < sparks; i++) {
    const big = rnd() < 0.3, z = Math.max(1.5, cell * (big ? 4 : 2) / 6);
    const x = rnd() * (W - z), y = top + 2 + rnd() * (H - top - z - cell * 3);
    sp.push(`<div style="left:${f(x0 + x)}px;top:${f(y0 + y)}px;width:${f(z)}px;height:${f(z)}px;background:${FIRE[Math.floor(rnd() * 4)]};box-shadow:0 0 0 1px ${BG}"></div>`);
  }
  return html + sp.join('');
}

// ---- Swap: BRICK MUST as brick-pixel letters in their HP rows; BREAK as 16.2's all-lit cyan neon tubes,
// ending in the locked K. Neon letters on an 11-unit-tall grid, tubes 2 units thick, rectangles only.
const NEON = {
  B: [9, [[0,0,2,11],[0,0,8,2],[6,0,2,6.5],[0,4.5,9,2],[7,4.5,2,6.5],[0,9,9,2]]],
  R: [9, [[0,0,2,11],[0,0,8,2],[6,0,2,6.5],[0,4.5,8,2],[5,6.5,2,2.4],[7,8.6,2,2.4]]],
  E: [8, [[0,0,2,11],[0,0,8,2],[0,4.5,6.5,2],[0,9,8,2]]],
  A: [9, [[0,0,2,11],[7,0,2,11],[0,0,9,2],[0,4.5,9,2]]],
};
const NH = 11, NGAP = 2.5;
const KU = NH / 4.9; // the K's cell, in neon units: its lit 4.9 cells span the neon cap height
// BREAK's letters as [x0, x1] in neon units: B R E A from the tubes, then the K's lit part (0.05 .. 4 cells)
const NB = []; { let x = 0; for (const L of 'BREA') { NB.push([x, x + NEON[L][0]]); x += NEON[L][0] + NGAP; } NB.push([x, x + 3.95 * KU]); }
const NW = NB[4][1]; // 53.9 units
function neon(s, n, x0, y0) {
  const rects = []; let x = 0;
  for (const L of s) { for (const [a, b, w, h] of NEON[L][1]) rects.push([x + a, b, w, h]); x += NEON[L][0] + NGAP; }
  const d = (cls, [a, b, w, h]) => `<div class="${cls}" style="left:${f(a)}em;top:${f(b)}em;width:${f(w)}em;height:${f(h)}em"></div>`;
  return `<div class="nl" style="left:${f(x0)}px;top:${f(y0)}px;font-size:${f(n)}px">` + rects.map((r) => d('nr', r)).join('') + rects.map((r) => d('nt', r)).join('') + '</div>';
}
// BREAK at n px per unit: neon B R E A, then the locked K at the same cap height, baseline and spacing.
function breakWord(n, x0, y0) {
  const u = KU * n;
  return neon('BREA', n, x0, y0) + K(u, x0 + NB[4][0] * n - 0.05 * u, y0 - 0.05 * u, { rim: Math.max(1, u * 0.09) });
}
const nGaps = (n, bx) => NB.slice(1).map(([a], i) => bx + (NB[i][1] + a) / 2 * n);
const nBoxes = (n, bx, by, pad) => NB.map(([a, b]) => [bx + a * n - pad, by - pad, bx + b * n + pad, by + NH * n + pad]);

// Small brick letters: at a few px a cell, a 1 px seam instead of the 10% inset and per-cell rim
// (the rim comes from under()), so the strokes stay solid.
function textSolid(s, u, x0, y0) {
  let x = x0, html = '';
  for (const L of s) {
    if (L === ' ') { x += 2 * u; continue; }
    LETTERS[L].split('/').forEach((row, r) => [...row].forEach((ch, c) => {
      if (ch !== '#') return; const col = HP[LOGO_HP[r]];
      html += `<div style="left:${f(x + c * u)}px;top:${f(y0 + r * u)}px;width:${f(u - 1)}px;height:${f(u - 1)}px;background:${col};box-shadow:0 0 ${f(u * 0.4)}px ${col}55"></div>`;
    }));
    x += (wOf(L) + 1) * u;
  }
  return html;
}
const top = (s, c, x, y, solid, rim) => solid ? under(s, c, x, y, rim) + textSolid(s, c, x, y) : text(s, c, x, y, rim);

// Primary: BRICK MUST in bricks at c = 1.23 n over neon BREAK, the floor fire under both.
function primary(n, x0, y0, { seed = 1, sparks = 14, cellF = 1 / 3, glow, solid = false, halo = false, rim } = {}) {
  const U = 2.2 * n, c = 1.23 * n, W = NW * n, tw = textW('BRICK MUST') * c, ty = 0.8 * n, by = ty + 5 * c + 1.7 * n, H = by + NH * n + 4 * n;
  rim ??= Math.max(1, c * 0.09);
  let h = fire({ x0, y0, W, H, cell: U * cellF, top: by - 0.6 * n, gaps: nGaps(n, 0), cool: 1.6 / (2.2 * U / (U * cellF)), flameCool: 1.5 / (6.5 * U / (U * cellF)),
    masks: nBoxes(n, 0, by, Math.max(2, 0.9 * n)), seed, sparks, glow: glow ?? U * 0.15 });
  if (halo && !solid) h += under('BRICK MUST', c, x0 + (W - tw) / 2, y0 + ty, rim);
  h += top('BRICK MUST', c, x0 + (W - tw) / 2, y0 + ty, solid, rim);
  h += breakWord(n, x0, y0 + by);
  return { html: h, w: W, h: H };
}

// Wide: BRICK over MUST in bricks at c = n (the stack is BREAK's cap height), left of neon BREAK.
function wide(n, x0, y0, { seed = 2, sparks = 8 } = {}) {
  const U = 2.2 * n, c = n * 0.97, T = 2.6 * n, bx = 22 * c + 3 * n, W = bx + NW * n, H = T + NH * n + 4.2 * n, cell = U / 3;
  let h = fire({ x0, y0, W, H, cell, top: 0.2 * n, gaps: nGaps(n, bx), cool: 1.6 / (2.2 * 3), flameCool: 1.5 / (6.5 * 3),
    masks: [...nBoxes(n, bx, T, Math.max(2, 0.9 * n)), [-9, T - n, 22 * c + n, T + 11 * c + n]], seed, sparks, glow: U * 0.15 });
  h += top('BRICK', c, x0, y0 + T, true, 1.5) + top('MUST', c, x0, y0 + T + 6 * c, true, 1.5);
  h += breakWord(n, x0 + bx, y0 + T);
  return { html: h, w: W, h: H };
}


function playTile2(x0, y0, w, h) {
  let s = `<div style="left:${x0}px;top:${y0}px;width:${w}px;height:${h}px;overflow:hidden;background:${BG};outline:2px solid #2a2f4e">`;
  let seed = 7; const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
  for (let c = 0; c * 16 < w; c++) for (let r = -1; r * 64 < h; r++) {
    if (rnd() < 0.14) continue;
    const hp = [1, 1, 2, 2, 3, 4][Math.floor(rnd() * 6)], col = HP[hp], off = (c % 2) * 32 - 16;
    s += `<div style="left:${c * 16 + 1}px;top:${r * 64 + off + 1}px;width:14px;height:62px;background:${col};box-shadow:0 0 6px ${col}66"></div>`;
  }
  for (let i = 0; i < 16; i++) {
    const sz = 3 + Math.floor(rnd() * 4), col = FIRE[i % 4];
    s += `<div style="left:${Math.floor(rnd() * w)}px;top:${Math.floor(rnd() * h)}px;width:${sz}px;height:${sz}px;background:${col};box-shadow:0 0 0 1px ${BG},0 0 6px ${col}"></div>`;
  }
  const L = primary(6.68, 0, 0, { seed: 4, sparks: 6, solid: true, rim: 3 });
  s += `<div style="left:${f((w - L.w) / 2)}px;top:${f((h - L.h) / 2)}px">${L.html}</div>`;
  return s + '</div>';
}

const lab = (t, x, y) => `<div class="lab" style="left:${x}px;top:${y}px">${t}</div>`;
const place = (L, x, y) => `<div style="left:${f(x)}px;top:${f(y)}px">${L.html}</div>`;
const HERO = primary(11.87, 0, 0, { seed: 1 });
const WIDE = wide(5.45, 0, 0, { seed: 2 });
const SMALL = primary(3.7, 0, 0, { cellF: 1 / 2, seed: 3, sparks: 3, glow: 1.5, solid: true });
const body = [
  lab('PRIMARY', 56, 92), place(HERO, 56, 136),
  lab('WIDE 430×110', 794, 92), `<div style="left:794px;top:136px;width:430px;height:110px;outline:1px solid #2a2f4e"></div>`,
  place(WIDE, 794 + (430 - WIDE.w) / 2, 136 + (110 - WIDE.h) / 2),
  lab('SMALL', 56, 488), place(SMALL, 56, 526),
  lab('ON PLAY', 794, 296), playTile2(794, 334, 420, 220),
].join('\n  ');
console.error('hero', f(HERO.w), f(HERO.h), f(HERO.w / HERO.h), 'wide', f(WIDE.w), f(WIDE.h), f(WIDE.w / WIDE.h), 'small', f(SMALL.w), f(SMALL.h));

const html = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Brick Must Break logo, neon BREAK, swapped colours</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Jersey+10&amp;family=Silkscreen&amp;family=Chakra+Petch:wght@600&amp;display=swap" rel="stylesheet">
<style>body{margin:0}
.root div{position:absolute}
.nl>div{position:absolute}
.nr{background:${BG};box-shadow:0 0 0 max(1.5px,.8em) ${BG}}
.nt{background:${CYAN};box-shadow:0 0 max(2px,.7em) #0cf1ffdd,0 0 2.4em #0cf1ff80}
.lab{font-family:Silkscreen,sans-serif;font-size:16px;letter-spacing:2px;color:#92a1b9;white-space:nowrap}
</style>
</helmet>
<div class="root" style="width: 1280px; height: 720px; position: relative; overflow: hidden; background: ${BG}; font-family: 'Jersey 10', sans-serif">
  ${body}
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"$preview":{"width":1280,"height":720}}'>
class Component extends DCLogic { renderVals() { return {}; } }
</script>
</body>
</html>
`;
// Shrink: a style's non-position part that repeats becomes a class.
function classify(h) {
  const rest = (st) => st.split(';').filter((p) => !/^(left|top|width|height):/.test(p)).join(';');
  const count = {};
  h.replace(/<div style="([^"]*)"><\/div>/g, (m, st) => { const r = rest(st); if (r) count[r] = (count[r] || 0) + 1; });
  const names = {}; let css = '', n = 0;
  for (const [r, k] of Object.entries(count)) if (k >= 3 && r.length > 12) { names[r] = 'c' + (n++).toString(36); css += `.${names[r]}{${r}}\n`; }
  h = h.replace(/<div style="([^"]*)"><\/div>/g, (m, st) => { const r = rest(st); if (!names[r]) return m; const pos = st.split(';').filter((p) => /^(left|top|width|height):/.test(p)).join(';'); return `<div class="${names[r]}" style="${pos}"></div>`; });
  return h.replace('</style>', css + '</style>');
}
const out = classify(html);
writeFileSync(process.argv[2], out);
console.log(out.length);
