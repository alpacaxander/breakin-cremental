// Generates Heavy.dc.html: the paddle K, bold. Run: node gen.mjs <out.html>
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

function playTile(x0, y0, w, h) {
  // dense columns of 14 x 62 bricks on the 16 x 64 grid, a few gaps, a few fire squares
  let s = `<div style="left:${x0}px;top:${y0}px;width:${w}px;height:${h}px;overflow:hidden;background:${BG};outline:2px solid #2a2f4e">`;
  let seed = 7; const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
  for (let c = 0; c * 16 < w; c++) for (let r = -1; r * 64 < h; r++) {
    if (rnd() < 0.14) continue;
    const hp = [1, 1, 2, 2, 3, 4][Math.floor(rnd() * 6)], col = HP[hp], off = (c % 2) * 32 - 16;
    s += `<div style="left:${c * 16 + 1}px;top:${r * 64 + off + 1}px;width:14px;height:62px;background:${col};box-shadow:0 0 6px ${col}66"></div>`;
  }
  const fire = ['#ffc825', '#ffa214', '#ed7614', '#ea323c'];
  for (let i = 0; i < 16; i++) {
    const sz = 3 + Math.floor(rnd() * 4), col = fire[i % 4];
    s += `<div style="left:${Math.floor(rnd() * w)}px;top:${Math.floor(rnd() * h)}px;width:${sz}px;height:${sz}px;background:${col};box-shadow:0 0 0 1px ${BG},0 0 6px ${col}"></div>`;
  }
  const u = 13, ww = 23 * u; // 299 px wide
  s += word(u, Math.round((w - ww) / 2), Math.round((h - 5 * u) / 2), 3);
  return s + '</div>';
}

const lab = (t, x, y) => `<div class="lab" style="left:${x}px;top:${y}px">${t}</div>`;
const body = [
  lab('THE K', 96, 96), K(60, 96, 136),
  lab('IN BREAK', 440, 96), word(24, 440, 136),
  lab('64 / 32', 440, 352), K(12.8, 440, 392), K(6.4, 520, 424),
  lab('ON PLAY', 640, 352), playTile(640, 392, 360, 180),
].join('\n  ');

const html = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Bust Bust Break, the paddle K, heavy stepped trail</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Jersey+10&amp;family=Silkscreen&amp;family=Chakra+Petch:wght@600&amp;display=swap" rel="stylesheet">
<style>body{margin:0}
.root div{position:absolute}
.lab{font-family:Silkscreen,sans-serif;font-size:16px;letter-spacing:2px;color:#92a1b9;white-space:nowrap}
</style>
</helmet>
<div class="root" style="width: 1280px; height: 720px; position: relative; overflow: hidden; background: ${BG}; font-family: 'Jersey 10', sans-serif">
  <div style="left:92px;top:25px">
  ${body}
  </div>
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"$preview":{"width":1280,"height":720}}'>
class Component extends DCLogic { renderVals() { return {}; } }
</script>
</body>
</html>
`;
writeFileSync(process.argv[2], html);
console.log(html.length);
