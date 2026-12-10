// The brick K: the stem is a brick, the arms the ball's bounce off it; six break effects. Run: node gen5.mjs
import { writeFileSync, readFileSync } from 'node:fs';
export const BG = '#0e071b', CYAN = '#0cf1ff', SEC = '#92a1b9', PINK = '#ff6afe', GOLD = '#ffc825';
export const FIRE = ['#ffc825', '#ffa214', '#ed7614', '#ea323c'];
export const f = (n) => +n.toFixed(2), CAP = 0.536; // Jersey 10: the I is 0.107 em wide, 0.536 em tall (2 × 10 font pixels), so the stem is 1u × 5u
export const rng = (s) => () => ((s = (s * 16807) % 2147483647) / 2147483647);
const white = (a) => '#' + [14, 7, 27].map((v) => Math.round(v + (255 - v) * a).toString(16).padStart(2, '0')).join('');
const pts = [[3.42, 4.42], [3.0, 4.0], [2.5, 3.5], [2.0, 3.0], [1.5, 2.5], [2.0, 2.0], [2.5, 1.5], [3.0, 1.0], [3.5, 0.5]];
const PATH = pts.map(([x, y], i) => { const t = i / (pts.length - 1); return { x, y, s: i === 0 ? 1.15 : 1.06 - 0.16 * t, a: i === 0 ? 1 : 0.95 - 0.3 * t }; });
export const div = (x, y, w, h, st) => `<div style="position:absolute;left:${f(x)}px;top:${f(y)}px;width:${f(w)}px;height:${f(h)}px;${st}"></div>`;
// a square of debris with the game's 1 px base-colour rim
export const chip = (x, y, z, col, glow = 1) => div(x - z / 2, y - z / 2, z, z, `background:${col};box-shadow:0 0 0 1px ${BG},0 0 ${f(z * glow)}px ${col}`);
export const ring = (cx, cy, size, line, col, extra = '') => div(cx - size / 2, cy - size / 2, size, size, `box-sizing:border-box;border:${line}px solid ${col};box-shadow:0 0 8px ${col}aa,inset 0 0 8px ${col}55;transform:skewX(10deg);${extra}`);
// throw n squares from (x, y) along angle a (radians, 0 = right, up is negative) within a spread, distances d0..d1
export function spray(r, n, x, y, a, spread, d0, d1, cols, z0 = 6, z1 = 9) {
  let s = '';
  for (let i = 0; i < n; i++) { const t = a + (r() - 0.5) * spread, d = d0 + r() * (d1 - d0); s += chip(x + Math.cos(t) * d, y + Math.sin(t) * d, z0 + r() * (z1 - z0), cols[i % cols.length]); }
  return s;
}
export function K(fs, effect) {
  const u = fs * CAP / 5, P = { x: u, y: 2.5 * u }, r = rng(7), back = -Math.PI * 0.4; // the ball came in from up and right
  const e = effect({ u, P, r, back });
  const out = [];
  if (e.behind) out.push(e.behind);
  out.push(e.brick ?? div(0, 0, u, 5 * u, `background:${PINK};box-shadow:0 0 ${f(u * 0.5)}px ${PINK}88`));
  for (const p of [...PATH].reverse()) out.push(div((p.x - p.s / 2) * u, (p.y - p.s / 2) * u, p.s * u, p.s * u, `background:${white(p.a)}${p.a === 1 ? `;box-shadow:0 0 ${f(u * 0.7)}px ${f(u * 0.12)}px #ffffffaa` : ''}`));
  if (e.front) out.push(e.front);
  return `<span style="display:inline-block;position:relative;vertical-align:baseline;width:${f(4.1 * u)}px;height:${f(5 * u)}px;margin:0 ${f(u * 0.35)}px 0 0">${out.join('')}</span>`;
}
export const glowTxt = (c) => `color:${c};text-shadow:0 0 6px ${c}aa,0 0 20px ${c}55`;
const logo = (fs, cx, cy, effect) => `<div style="position:absolute;left:${cx}px;top:${cy}px;transform:translate(-50%,-50%) skewX(-10deg);font-family:'Jersey 10',sans-serif;font-size:${fs}px;line-height:1;white-space:nowrap;letter-spacing:${f(fs * 0.02)}px"><span style="${glowTxt(CYAN)}">BUST THE </span><span style="${glowTxt(PINK)}">BRIC</span>${K(fs, effect)}</div>`;

// brick drawn swollen (filled once more) by px, brighter bloom
// ponytail: the swell is shown as bloom only, so the stem keeps the I's exact size
const swollen = (u, px, k = 1) => div(0, 0, u, 5 * u, `background:${PINK};box-shadow:0 0 ${f(u * 0.9 * k)}px ${PINK}cc,0 0 ${f(u * 2 * k)}px ${PINK}66`);
const EFFECTS = {
  'HIT THAT HOLDS · THE BRICK FLARES, 6 CHIPS OFF THE FACE': ({ u, P, r }) => ({ brick: swollen(u, 6), front: spray(r, 6, P.x + 2, P.y - u, -Math.PI * 0.45, 1.3, 2 * u, 4.5 * u, [PINK]) }),
  'BREAK · THE BRICK FLARES, 8 SQUARES THROWN BACK THE WAY THE BALL CAME': ({ u, P, r, back }) => ({ brick: swollen(u, 8, 1.4), front: spray(r, 8, P.x, P.y, back, 1.2, 2.6 * u, 6 * u, [PINK]) }),
  'COMBO MARK · A RING OF FIRE AND SQUARES THROWN 1.6× AS FAR': ({ u, P, r, back }) => ({
    brick: swollen(u, 8, 1.2),
    front: ring(P.x, P.y, 5.2 * u, 4, FIRE[1]) + spray(r, 8, P.x, P.y, back, 1.2, 2.6 * u, 5.5 * u, [PINK]) + spray(r, 10, P.x, P.y, back, 2, 3.5 * u, 8 * u, FIRE.slice(0, 3)),
  }),
  'COIN POP-UP · A BREAK THAT PAYS': ({ u, P, r, back }) => ({
    brick: swollen(u, 8, 1.2),
    front: spray(r, 8, P.x, P.y, back, 1.2, 2.6 * u, 5.5 * u, [PINK]) +
      `<div style="position:absolute;left:${f(1.6 * u)}px;top:${f(-1.9 * u)}px;font-size:${f(u * 2.4)}px;line-height:1;transform:skewX(10deg);color:${GOLD};text-shadow:0 0 0 ${BG},-3px 0 ${BG},3px 0 ${BG},0 -3px ${BG},0 3px ${BG},0 0 14px ${GOLD}aa">+128</div>`,
  }),
  'MILESTONE · A SQUARE SHOCKWAVE BEHIND THE WORD': ({ u, P, r, back }) => ({
    behind: ring(P.x, P.y, 9.2 * u, 3, FIRE[2], 'opacity:.6;z-index:-1') + ring(P.x, P.y, 6.5 * u, 4, FIRE[1], 'opacity:.85;z-index:-1'),
    brick: swollen(u, 8, 1.4),
    front: spray(r, 8, P.x, P.y, back, 1.2, 2.6 * u, 5.5 * u, [PINK]) + spray(r, 14, P.x, P.y, 0, 6.28, 3.6 * u, 6 * u, FIRE),
  }),
  'BUSTED · THE BRICK IS GONE, ITS OUTLINE LEFT, TWICE THE SQUARES': ({ u, P, r, back }) => ({
    brick: div(0, 0, u, 5 * u, `box-sizing:border-box;border:2px dashed ${PINK}99`) + div(0, 0, u, 5 * u, `background:#622461;opacity:.6`),
    front: spray(r, 16, P.x, P.y, back, 1.5, 2 * u, 5.5 * u, [PINK, '#dd40ff']) + spray(r, 8, 0.5 * u, 2.5 * u, Math.PI, 2.2, 1.5 * u, 4 * u, [PINK], 8, 12),
  }),
};

const lab = (t, x, y) => `<div style="position:absolute;left:${x}px;top:${y}px;font-family:Silkscreen,monospace;font-size:16px;letter-spacing:2px;color:${SEC};white-space:nowrap">${t}</div>`;
const tile = (x, y, w, h, inner) => `<div style="position:absolute;left:${x}px;top:${y}px;width:${w}px;height:${h}px;overflow:hidden;background:${BG};background-image:linear-gradient(#1a1932 1px,transparent 1px),linear-gradient(90deg,#1a1932 1px,transparent 1px);background-size:16px 32px;outline:2px solid #2a2f4e">${inner}</div>`;
const H = 1560, body = [lab('BUST THE BRICK · THE STEM IS A BRICK THE SIZE OF THE I, THE ARMS THE BALL BOUNCING OFF IT · DEBRIS AT 2×', 64, 40)];
Object.entries(EFFECTS).forEach(([name, fx], i) => {
  const y = 96 + i * 244;
  body.push(lab(`${String.fromCharCode(65 + i)} · ${name}`, 64, y), tile(64, y + 32, 1152, 196, logo(128, 560, 118, fx)));
});
if (process.argv[1].endsWith('gen6.mjs')) writeFileSync('project/BustTheBrick.dc.html', `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Bust the Brick, the brick K</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Jersey+10&amp;family=Silkscreen&amp;display=swap" rel="stylesheet">
<style>body{margin:0}</style>
</helmet>
<div style="width:1280px;height:${H}px;position:relative;overflow:hidden;background:${BG}">
<h1 style="position:absolute;left:-9999px">Bust the Brick with the brick K</h1>
${body.join('\n')}
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"$preview":{"width":1280,"height":${H}}}'>
class Component extends DCLogic { renderVals() { return {}; } }
</script>
</body>
</html>
`);
