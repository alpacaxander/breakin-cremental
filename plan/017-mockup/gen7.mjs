// Marketing mockups of Bust the Brick, option C (combo mark) or E (milestone). One board per format, at its real size. Run: OPT=C|E node gen7.mjs
const OPT = process.env.OPT ?? 'C', PRE = OPT === 'C' ? 'Mk' : 'Mk' + OPT;
import { writeFileSync } from 'node:fs';
import { BG, CYAN, PINK, GOLD, FIRE, f, rng, div, chip, ring, spray, K, glowTxt, CAP } from './gen6.mjs';
const TXT = '#c7cfdd', SEC = '#92a1b9', SLATE = '#657392', WALL = '#2a2f4e', GRID = '#1a1932';
const HP = ['#ff6afe', '#dd40ff', '#fd8fff', '#7d09ff'];

// option C, with the debris scaled to the K so it holds at every size
const comboAt = (back) => ({ u, P, r }) => ({
  brick: div(0, 0, u, 5 * u, `background:${PINK};box-shadow:0 0 ${f(u * 0.9 * 1.2)}px ${PINK}cc,0 0 ${f(u * 2.4)}px ${PINK}66`),
  front: ring(P.x, P.y, 5.2 * u, Math.max(2, f(u * 0.3)), FIRE[1]) + spray(r, 8, P.x, P.y, back, 1.2, 2.6 * u, 5.5 * u, [PINK], 0.45 * u, 0.62 * u) + spray(r, 10, P.x, P.y, back, 2, 3.5 * u, 8 * u, FIRE.slice(0, 3), 0.4 * u, 0.6 * u),
});
// the icon: the ring and a short burst that stays inside the square
let iconFx = ({ u, P, r }) => ({ ...comboAt(0)({ u, P, r }), front: ring(P.x, P.y, 5.2 * u, Math.max(2, f(u * 0.3)), FIRE[1]) + spray(r, 7, P.x + 0.4 * u, P.y - 0.4 * u, -Math.PI * 0.2, 0.8, 2.4 * u, 3.4 * u, [PINK, FIRE[0], PINK, FIRE[1]], 0.5 * u, 0.7 * u) });
const monoFx = ({ u }) => ({ brick: div(0, 0, u, 5 * u, `background:${TXT}`) });
let comboFx = comboAt(-Math.PI * 0.4), comboStack = comboAt(-Math.PI * 0.16), MARK = { u: 0.115, cx: 1.6, cy: 2.3 };
const plainFx = () => ({});
// option E, the milestone: two square shockwaves behind the word, the break's squares, fire thrown all round
const flare = (u) => div(0, 0, u, 5 * u, `background:${PINK};box-shadow:0 0 ${f(u * 1.3)}px ${PINK}cc,0 0 ${f(u * 2.8)}px ${PINK}66`);
const waves = (u, P, k = 1) => ring(P.x, P.y, 9.2 * u * k, Math.max(2, f(u * 0.24)), FIRE[2], 'opacity:.6;z-index:-1') + ring(P.x, P.y, 6.5 * u * k, Math.max(2, f(u * 0.32)), FIRE[1], 'opacity:.85;z-index:-1');
const milestoneAt = (back, reach = 6) => ({ u, P, r }) => ({
  behind: waves(u, P), brick: flare(u),
  front: spray(r, 8, P.x, P.y, back, 1.2, 2.6 * u, 5.5 * u, [PINK], 0.45 * u, 0.62 * u) + spray(r, 14, P.x, P.y, 0, 6.28, 3.6 * u, reach * u, FIRE, 0.4 * u, 0.6 * u),
});
if (OPT === 'E') {
  comboFx = milestoneAt(-Math.PI * 0.4); comboStack = milestoneAt(-Math.PI * 0.16);
  iconFx = ({ u, P, r }) => ({ behind: waves(u, P), brick: flare(u), front: spray(r, 10, P.x + 0.5 * u, P.y, 0, 6.28, 3.3 * u, 4.2 * u, FIRE, 0.5 * u, 0.7 * u) });
  MARK = { u: 0.085, cx: 0.6, cy: 2.5 };
}
const font = (fs) => `font-family:'Jersey 10',sans-serif;font-size:${f(fs)}px;line-height:1;white-space:nowrap;letter-spacing:${f(fs * 0.02)}px`;
const at = (cx, cy, inner, extra = '') => `<div style="position:absolute;left:${f(cx)}px;top:${f(cy)}px;transform:translate(-50%,-50%) skewX(-10deg);${extra}">${inner}</div>`;
const col = (c, rim) => rim ? `color:${c};text-shadow:-3px 0 ${BG},3px 0 ${BG},0 -3px ${BG},0 3px ${BG},0 0 14px ${c}88` : glowTxt(c);
// one line: BUST THE BRICK
const line = (fs, cx, cy, o = {}) => at(cx, cy, `<div style="${font(fs)}"><span style="${col(o.a ?? CYAN, o.rim)}">BUST THE </span><span style="${col(o.b ?? PINK, o.rim)}">BRIC</span>${K(fs, o.fx ?? comboFx)}</div>`);
// stacked: BUST THE over BRICK, the two lines about as wide
const stack = (fs, cx, cy, o = {}) => at(cx, cy, `<div style="${font(fs * 0.54)};${col(o.a ?? CYAN, o.rim)};margin-left:${f(fs * 0.05)}px">BUST THE</div><div style="${font(fs)};margin-top:${f(-fs * 0.27)}px"><span style="${col(o.b ?? PINK, o.rim)}">BRIC</span>${K(fs, o.fx ?? comboStack)}</div>`, 'text-align:left');
// the K alone, centred in a square of side s
const mark = (s, fx = iconFx, bg = BG) => { const ringed = fx !== plainFx, u = s * (ringed ? MARK.u : 0.17), fs = 5 * u / CAP; return `<div style="position:relative;width:${s}px;height:${s}px;background:${bg};overflow:hidden;flex:none;outline:1px solid ${WALL}"><div style="position:absolute;left:${f(s / 2 - (ringed ? MARK.cx : 2.0) * u)}px;top:${f(s / 2 - (ringed ? MARK.cy : 2.5) * u)}px;transform:skewX(-10deg);line-height:0">${K(fs, fx)}</div></div>`; };

// the arena behind: grid, walls, columns of bricks, the paddle on the left, the ball and its trail heading right, one combo break
function arena(w, h, s, o = {}) {
  const r = rng(o.seed ?? 3), cw = 16 * s, ch = 32 * s, out = [];
  out.push(`<div style="position:absolute;inset:0;background:${BG};background-image:linear-gradient(${GRID} 1px,transparent 1px),linear-gradient(90deg,${GRID} 1px,transparent 1px);background-size:${f(cw)}px ${f(ch)}px"></div>`);
  const x0 = o.x0 ?? w * 0.55, top = 8 * s, bot = h - 8 * s;
  for (let x = Math.ceil(x0 / cw) * cw; x < w - 12 * s - cw; x += cw) {
    const c = Math.round(x / cw); if (c % 4 === 3) continue; // a gap every fourth column, like level 1
    const hp = Math.min(3, Math.floor((x - x0) / (w - x0) * 4.2));
    for (let y = top + (c % 2) * ch; y + 2 * ch <= bot; y += 2 * ch) {
      if (r() < (o.holes ?? 0.12)) continue;
      const c2 = HP[hp];
      out.push(div(x + s, y + s, 14 * s, 62 * s, `background:${c2};box-shadow:0 0 ${f(6 * s)}px ${c2}77;opacity:${o.dim ?? 0.45}`));
    }
  }
  out.push(div(0, 0, w, 8 * s, `background:${WALL}`), div(0, h - 8 * s, w, 8 * s, `background:${WALL}`), div(w - 12 * s, 0, 12 * s, h, `background:${WALL}`));
  const py = o.paddleY ?? h * 0.55;
  out.push(div(24 * s, py - 48 * s, 10 * s, 96 * s, `background:${SLATE}`), div(34 * s, py - 48 * s, 3 * s, 96 * s, `background:${CYAN};box-shadow:0 0 ${f(8 * s)}px ${CYAN}`));
  if (o.ball) { // trail of 7 squares behind the ball, then the ball
    const [bx, by, dx, dy] = o.ball;
    for (let i = 7; i >= 1; i--) { const z = 10 * s * (1 - i * 0.08), a = 0.75 - i * 0.09; out.push(div(bx - dx * i * 14 * s - z / 2, by - dy * i * 14 * s - z / 2, z, z, `background:#fff;opacity:${f(a)}`)); }
    out.push(div(bx - 5 * s, by - 5 * s, 10 * s, 10 * s, `background:#fff;box-shadow:0 0 ${f(10 * s)}px ${f(2 * s)}px #ffffffaa`));
  }
  if (o.burst && OPT === 'E') { const [bx, by] = o.burst, rr = rng(11); out.push(ring(bx, by, 150 * s, 3 * s, FIRE[2], 'transform:none;opacity:.6'), ring(bx, by, 100 * s, 4 * s, FIRE[1], 'transform:none;opacity:.85'), spray(rr, 8, bx, by, Math.PI, 1.6, 20 * s, 60 * s, [PINK], 6 * s, 10 * s), spray(rr, 16, bx, by, 0, 6.28, 50 * s, 110 * s, FIRE, 6 * s, 10 * s)); }
  else if (o.burst) { const [bx, by] = o.burst, rr = rng(11); out.push(ring(bx, by, 70 * s, 3 * s, FIRE[1], 'transform:none'), spray(rr, 8, bx, by, Math.PI, 1.6, 20 * s, 60 * s, [PINK], 6 * s, 10 * s), spray(rr, 10, bx, by, Math.PI, 2.4, 30 * s, 96 * s, FIRE.slice(0, 3), 6 * s, 10 * s)); }
  return out.join('');
}
const scrim = (cx, cy, rx, ry, a = 'ee') => `<div style="position:absolute;left:${f(cx - rx)}px;top:${f(cy - ry)}px;width:${f(2 * rx)}px;height:${f(2 * ry)}px;background:radial-gradient(closest-side,${BG}${a},${BG}cc 55%,${BG}00)"></div>`;
const combo = (fs, x, y, n = 24) => `<div style="position:absolute;left:${x}px;top:${y}px;transform:skewX(-10deg);${font(fs)};color:#f99414;text-shadow:0 0 12px #ffa21488">×${n}<span style="font-family:Silkscreen,monospace;font-size:${f(fs * 0.28)}px;letter-spacing:2px;margin-left:${f(fs * 0.1)}px;color:#ffa214">COMBO</span></div>`;
const lab = (t, x, y, c = SEC, fs = 14) => `<div style="position:absolute;left:${x}px;top:${y}px;font-family:Silkscreen,monospace;font-size:${fs}px;letter-spacing:2px;color:${c};white-space:nowrap">${t}</div>`;
const box = (x, y, w, h, inner, bg = BG) => `<div style="position:absolute;left:${x}px;top:${y}px;width:${w}px;height:${h}px;overflow:hidden;background:${bg};outline:1px solid #2a2f4e">${inner}</div>`;
const checker = 'background:#2b2b3a;background-image:linear-gradient(45deg,#353548 25%,transparent 25%,transparent 75%,#353548 75%),linear-gradient(45deg,#353548 25%,transparent 25%,transparent 75%,#353548 75%);background-size:32px 32px;background-position:0 0,16px 16px';

const BOARDS = {
  MkHeader: ['Header capsule · 920 × 430', 920, 430, () =>
    arena(920, 430, 1.1, { x0: 560, ball: [430, 300, 1, -0.45], paddleY: 300 }) + scrim(400, 200, 420, 150) + line(118, 440, 215)],
  MkMain: ['Main capsule · 1232 × 706', 1232, 706, () =>
    arena(1232, 706, 1.4, { x0: 720, ball: [560, 500, 1, -0.5], paddleY: 470 }) + scrim(560, 330, 560, 260) + stack(260, 560, 330) + combo(64, 820, 560)],
  MkVertical: ['Vertical capsule · 748 × 896', 748, 896, () =>
    arena(748, 896, 1.2, { x0: 420, ball: [300, 700, 1, -0.4], paddleY: 690 }) + scrim(374, 300, 380, 240) + stack(250, 374, 300)],
  MkLibrary: ['Library capsule · 600 × 900', 600, 900, () =>
    arena(600, 900, 1.1, { x0: 330, ball: [230, 720, 1, -0.4], paddleY: 700 }) + scrim(300, 300, 320, 220) + stack(196, 300, 300)],
  MkHero: ['Library hero · 3840 × 1240, no text', 3840, 1240, () =>
    arena(3840, 1240, 2.4, { dim: 0.8, x0: 1900, ball: [1500, 760, 1, -0.4], burst: [1980, 640], paddleY: 760 }) + combo(150, 2800, 120)],
  MkLibLogo: ['Library logo · 1280 × 720, transparent, sits over the hero', 1280, 720, () =>
    `<div style="position:absolute;inset:0;${checker}"></div>` + stack(300, 640, 380)],
  MkTitle: ['Title screen · 1280 × 720', 1280, 720, () =>
    arena(1280, 720, 1, { x0: 900, dim: 0.35, holes: 0.25, ball: [600, 620, 1, -0.3] }) + scrim(640, 250, 700, 220) + line(150, 640, 230) +
    `<div style="position:absolute;left:540px;top:400px;width:200px;height:48px;border:2px solid ${CYAN};box-shadow:0 0 12px ${CYAN}88;display:flex;align-items:center;justify-content:center;font-family:Silkscreen,monospace;font-size:20px;letter-spacing:3px;color:${CYAN}">PLAY</div>` +
    lab('SETTINGS', 584, 476, TXT, 18) + lab('QUIT', 612, 516, TXT, 18) + lab('DEMO', 1200, 690, SEC, 12)],
  MkEndCard: ['Trailer end card · 1920 × 1080 shown at 1280 × 720', 1280, 720, () =>
    `<div style="position:absolute;inset:0;background:${BG}"></div>` + stack(270, 640, 300) +
    `<div style="position:absolute;left:430px;top:520px;width:420px;height:64px;border:2px solid ${CYAN};box-shadow:0 0 16px ${CYAN}88;display:flex;align-items:center;justify-content:center;font-family:Silkscreen,monospace;font-size:24px;letter-spacing:4px;color:${CYAN}">WISHLIST ON STEAM</div>`],
  MkSocial: ['Social banner · 1500 × 500', 1500, 500, () =>
    arena(1500, 500, 1.1, { x0: 1180, ball: [900, 380, 1, -0.4], paddleY: 360 }) + scrim(760, 230, 560, 170) + line(140, 760, 240) +
    lab('PROFILE PICTURE COVERS THIS CORNER', 40, 460, '#424c6e', 12)],
  MkSmall: ['Small sizes · small capsule, demo badge, icons', 1280, 720, () =>
    lab('SMALL CAPSULE 462 × 174 · STACKED', 40, 30) + box(40, 56, 462, 174, arena(462, 174, 0.6, { x0: 330, holes: 0.2, dim: 0.6 }) + scrim(190, 87, 230, 90) + stack(96, 200, 90)) +
    lab('SMALL CAPSULE · ONE LINE', 560, 30) + box(560, 56, 462, 174, arena(462, 174, 0.6, { x0: 400, holes: 0.2, dim: 0.6 }) + scrim(220, 87, 230, 80) + line(64, 222, 92)) +
    lab('IN A LIST · 231 × 87', 1020, 30) + box(1020, 56, 231, 87, `<div style="transform:scale(.5);transform-origin:0 0;width:462px;height:174px;position:relative">${arena(462, 174, 0.6, { x0: 330, holes: 0.2, dim: 0.6 }) + scrim(190, 87, 230, 90) + stack(96, 200, 90)}</div>`) +
    lab('DEMO / FESTIVAL BADGE', 40, 268) + box(40, 294, 462, 174, arena(462, 174, 0.6, { x0: 330, holes: 0.2, dim: 0.6 }) + scrim(190, 87, 230, 90) + stack(96, 200, 84) +
      `<div style="position:absolute;right:0;bottom:0;padding:6px 14px;background:${CYAN};font-family:Silkscreen,monospace;font-size:16px;letter-spacing:3px;color:${BG}">FREE DEMO</div>`) +
    lab('ICON · THE K · 256 / 128 / 64 · 32 AND 16 WITHOUT THE RING', 40, 506) +
    `<div style="position:absolute;left:40px;top:532px;display:flex;gap:24px;align-items:flex-end">${[[256, iconFx], [128, iconFx], [64, iconFx], [32, plainFx], [16, plainFx]].map(([s, fx]) => mark(s * (s > 128 ? 0.66 : 1), fx)).join('')}</div>` +
    lab('256 SHOWN AT 2/3', 40, 700, '#424c6e', 10)],
  MkPress: ['Press kit · logo on dark, on light, one colour, the mark', 1280, 720, () =>
    box(40, 40, 580, 300, stack(150, 290, 160)) + lab('ON DARK', 40, 350) +
    box(660, 40, 580, 300, stack(150, 950 - 660, 160, { rim: true }), TXT) + lab('ON LIGHT · BASE-COLOUR RIM', 660, 350) +
    box(40, 390, 580, 290, stack(150, 290, 150, { a: TXT, b: TXT, fx: monoFx })) + lab('ONE COLOUR', 40, 690) +
    box(660, 390, 290, 290, `<div style="position:absolute;left:17px;top:17px">${mark(256)}</div>`) + box(970, 390, 270, 290, `<div style="position:absolute;left:7px;top:17px">${mark(256, iconFx, '#1a1932')}</div>`) + lab('THE MARK', 660, 690)],
};

const page = (title, w, h, inner) => `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Bust the Brick · ${title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Jersey+10&amp;family=Silkscreen&amp;display=swap" rel="stylesheet">
<style>body{margin:0}</style>
</helmet>
<div style="width:${w}px;height:${h}px;position:relative;overflow:hidden;background:${BG}">
<h1 style="position:absolute;left:-9999px">Bust the Brick · ${title}</h1>
${inner}
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"$preview":{"width":${w},"height":${h}}}'>
class Component extends DCLogic { renderVals() { return {}; } }
</script>
</body>
</html>
`;
export const SIZES = {};
for (const [name, [title, w, h, fn]] of Object.entries(BOARDS)) { const n = name.replace(/^Mk/, PRE), t = `${OPT} · ${title}`; writeFileSync(`project/${n}.dc.html`, page(t, w, h, fn())); SIZES[n] = [t, w, h]; }
writeFileSync(`sizes7${OPT}.json`, JSON.stringify(SIZES));
