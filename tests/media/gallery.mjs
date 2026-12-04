// Writes docs/business/media/index.html: one page to browse every store asset that exists in this checkout,
// with the descriptions and title slots from docs/business/media/README.md. Open it straight from disk.
//   node tests/media/gallery.mjs   (or: nix develop -c node tests/media/gallery.mjs)
// Rerun it after any script adds or remakes media. The page is git-ignored, since raw/ and video/ are too.
import { readFileSync, readdirSync, statSync, writeFileSync } from 'node:fs'
import { join, relative } from 'node:path'

const root = new URL('../../docs/business/media/', import.meta.url).pathname
const files = []
const walk = (dir) => {
	for (const name of readdirSync(dir).sort()) {
		const path = join(dir, name)
		if (statSync(path).isDirectory()) walk(path)
		else if (/\.(png|gif|mp4|ico)$/.test(name)) files.push(relative(root, path))
	}
}
walk(root)

// README rows start with one or more backticked paths. The description is the next cell (screenshots put their
// source strip first, so it's the one after); a "Slot" cell other than None is the title slot.
const info = {}
let section = ''
for (const line of readFileSync(join(root, 'README.md'), 'utf8').split('\n')) {
	if (line.startsWith('### ')) section = line.slice(4)
	if (!line.startsWith('| `')) continue
	const cells = line.split(/(?<!\\)\|/).slice(1, -1).map((c) => c.trim())
	const shots = section === 'Screenshots'
	const what = cells[shots ? 2 : 1]
	const slot = section === 'Edited video' ? cells[3] : section === 'Brand' ? cells[2] : ''
	for (const [, pattern] of cells[0].matchAll(/`([^`]+)`/g)) {
		const brace = pattern.match(/\{([^}]+)\}/)
		const names = brace ? brace[1].split(',').map((b) => pattern.replace(brace[0], b)) : [pattern]
		for (const name of names) {
			const re = new RegExp('^' + name.replace(/[.]/g, '\\.').replace(/\*/g, '[^/]*') + '$')
			for (const f of files.filter((f) => re.test(f))) info[f] ??= { what, slot: slot && !/^None/.test(slot) ? slot : '' }
		}
	}
}

const groups = [
	['Trailers and edits', (f) => f.startsWith('video/'), 'Not in git: remade by tests/media/trailers.sh and shorts.sh'],
	['GIFs', (f) => f.startsWith('gif/'), 'Committed, each under 5 MB'],
	['Screenshots', (f) => f.startsWith('screenshots/'), '1920 × 1080, in store-page order'],
	['Raw clips', (f) => f.startsWith('raw/'), 'Not in git: 1920 × 1080 masters and creator B-roll, from tests/run.sh clip <name>'],
	['Capsules', (f) => f.startsWith('brand/capsule/') && !f.includes('_zone'), 'Tick "title zone" to see the slot outlined'],
	['4K frames', (f) => f.startsWith('brand/4k/'), '3840 × 2160 sources for the capsules'],
	['Icons, emoji and palette', (f) => /^brand\/(icon|emoji|palette)/.test(f), ''],
	['First batch (720p)', (f) => !f.includes('/'), 'The original store media; 5_level1_early.png is due to be dropped'],
]

const esc = (s) => s.replace(/[&<>"]/g, (c) => `&${{ '&': 'amp', '<': 'lt', '>': 'gt', '"': 'quot' }[c]};`)
const md = (s) => esc(s).replace(/`([^`]+)`/g, '<code>$1</code>')
const mb = (f) => {
	const bytes = statSync(join(root, f)).size
	return bytes > 1e6 ? `${(bytes / 1e6).toFixed(1)} MB` : `${Math.ceil(bytes / 1e3)} KB`
}

const card = (f) => {
	const { what = '', slot = '' } = info[f] ?? {}
	const src = encodeURI(f)
	const zone = f.replace('.png', '_zone.png')
	const media = f.endsWith('.mp4')
		? `<video src="${src}#t=0.5" controls muted loop preload="metadata" playsinline></video>`
		: `<a href="${src}" target="_blank"><img src="${src}" loading="lazy" alt=""></a>`
	const toggle = f.endsWith(".png") && files.includes(zone)
		? `<label class="zone"><input type="checkbox" data-clean="${src}" data-zone="${encodeURI(zone)}"> title zone</label>`
		: ''
	const big = /^brand\/(icon|emoji)\//.test(f) || f === 'brand/icon/icon.ico' ? ' small' : ''
	return `<figure class="card${big}" data-text="${esc((f + ' ' + what + ' ' + slot).toLowerCase())}">
<div class="media">${media}</div>
<figcaption><div class="name"><a href="${src}" target="_blank">${esc(f)}</a><span>${mb(f)}</span></div>
${what ? `<p>${md(what)}</p>` : ''}${slot ? `<p class="slot"><b>Title slot</b> ${md(slot)}</p>` : ''}${toggle}</figcaption></figure>`
}

const body = groups
	.map(([title, test, note]) => {
		const list = files.filter((f) => test(f) && !(f.endsWith('_zone.png')))
		if (!list.length) return ''
		const id = title.toLowerCase().replace(/[^a-z0-9]+/g, '-')
		return `<section id="${id}"><h2>${title} <small>${list.length}</small></h2>${note ? `<p class="note">${esc(note)}</p>` : ''}
<div class="grid">${list.map(card).join('\n')}</div></section>`
	})
	.join('\n')
const nav = groups
	.filter(([, test]) => files.some(test))
	.map(([title]) => `<a href="#${title.toLowerCase().replace(/[^a-z0-9]+/g, '-')}">${title}</a>`)
	.join('')

writeFileSync(
	join(root, 'index.html'),
	`<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Store media</title>
<style>
@font-face { font-family: Silk; src: url(../../../assets/fonts/silkscreen/Silkscreen-Regular.ttf) }
@font-face { font-family: Chakra; src: url(../../../assets/fonts/chakrapetch/ChakraPetch-Regular.ttf) }
:root { --bg: #0e071b; --panel: #1a1932; --wall: #2a2f4e; --border: #424c6e; --dim: #92a1b9; --text: #c7cfdd; --cyan: #0cf1ff; --gold: #ffc825; --orange: #ff5000 }
* { box-sizing: border-box }
body { margin: 0; background: var(--bg); color: var(--text); font: 15px/1.45 Chakra, system-ui, sans-serif }
header { position: sticky; top: 0; z-index: 2; background: var(--bg); border-bottom: 2px solid var(--wall); padding: 12px 16px; display: flex; flex-wrap: wrap; gap: 10px 18px; align-items: center }
h1, h2 { font-family: Silk, monospace; font-weight: normal; margin: 0 }
h1 { color: var(--cyan); font-size: 20px }
nav { display: flex; flex-wrap: wrap; gap: 4px 14px }
nav a, .name a { color: var(--dim); text-decoration: none }
nav a:hover, .name a:hover { color: var(--cyan) }
input[type=search] { background: var(--panel); color: var(--text); border: 2px solid var(--border); padding: 6px 10px; font: inherit; min-width: 220px }
input[type=search]:focus { outline: none; border-color: var(--cyan) }
label { color: var(--dim); cursor: pointer }
main { padding: 0 16px 48px; max-width: 1800px; margin: auto }
section { padding-top: 28px }
h2 { color: var(--text); font-size: 17px }
h2 small { color: var(--dim); font-size: 13px }
.note { color: var(--dim); margin: 4px 0 12px }
.grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(min(100%, 380px), 1fr)); gap: 14px }
.card { margin: 0; background: var(--panel); border: 2px solid var(--wall); display: flex; flex-direction: column }
.card:hover { border-color: var(--border) }
.media { background: #000; aspect-ratio: 16 / 9; position: relative }
.media a { display: contents }
.media img, .media video { position: absolute; inset: 0; width: 100%; height: 100%; object-fit: contain; display: block }
.small .media { background: repeating-conic-gradient(var(--wall) 0 25%, var(--panel) 0 50%) 0 0 / 16px 16px; aspect-ratio: 2 / 1 }
.small .media img { image-rendering: pixelated; inset: 12% 0; height: 76% }
figcaption { padding: 8px 10px 10px }
.name { display: flex; justify-content: space-between; gap: 8px; font-family: Silk, monospace; font-size: 12px }
.name span { color: var(--dim); white-space: nowrap }
figcaption p { margin: 6px 0 0 }
.slot b { color: var(--gold); font-weight: normal; font-family: Silk, monospace; font-size: 12px; margin-right: 4px }
code { color: var(--cyan); font-size: 13px }
.zone { display: inline-block; margin-top: 6px }
.hidden { display: none }
</style>
<header><h1>STORE MEDIA</h1><input type="search" id="q" placeholder="Filter: black hole, vertical, slot…">
<label><input type="checkbox" id="hover" checked> play on hover</label><nav>${nav}</nav></header>
<main>${body}</main>
<script>
const q = document.getElementById('q')
q.oninput = () => {
	const words = q.value.toLowerCase().split(/\\s+/).filter(Boolean)
	for (const c of document.querySelectorAll('.card')) c.classList.toggle('hidden', !words.every((w) => c.dataset.text.includes(w)))
	for (const s of document.querySelectorAll('section')) s.classList.toggle('hidden', !s.querySelector('.card:not(.hidden)'))
}
const hover = document.getElementById('hover')
for (const v of document.querySelectorAll('video')) {
	v.onmouseenter = () => hover.checked && v.paused && v.play()
	v.onmouseleave = () => hover.checked && v.pause()
}
for (const box of document.querySelectorAll('[data-zone]')) {
	box.onchange = () => {
		const card = box.closest('.card')
		const src = box.checked ? box.dataset.zone : box.dataset.clean
		card.querySelector('img').src = src
		for (const a of card.querySelectorAll('a')) if (a.closest('.media')) a.href = src
	}
}
</script>
`,
)
console.log(`${files.length} files, ${Object.keys(info).length} described -> ${join(root, 'index.html')}`)
