// 353: Invaders (level 8), version 1, Formation (plan/briefs/318-backdrops.md).
// The squadrons at half size: aliens 1 column by 2 squares (the field's 2 by 4) in files 1.5 columns apart, an alien
// every 3 squares down a file, 4 files a squadron, a squadron every 9 columns (the field's 18), facing the paddle.
// Every other squadron stands lower, with sweep room above it instead of below, as the field's do mid-sweep.
(() => {
const PIX = 4; // a sprite pixel, in units: an alien is 4 by 8 of them
// An invader turned to face the paddle on the left (x = 0 is its front, its legs). Rows top to bottom.
const ALIEN = [".X..", "XXX.", ".XXX", "XX.X", "XX.X", ".XXX", "XXX.", ".X.."];
const FILE = 24, FILES = 4, SQUADRON = 144, PITCH = 48, ROOM = 2 * PITCH, EDGE = 32; // units
Backdrop.version({
	ticket: 353, name: "Formation",
	say: "Squadrons of tiny phosphor-green aliens in their files, half the size and half the pace of the real ones.",
	tint: { name: "phosphor", background: "#04110a", light: "#123d22", speck: "#174529" },
	share: 0.3,
	motif(fill, v) {
		const shift = v.off * v.col, h = v.size[1];
		for (let s = Math.floor(shift / SQUADRON) - 1; s * SQUADRON < v.size[0] + shift + SQUADRON; s++) {
			const low = ((s % 2) + 2) % 2 === 1, top = EDGE + (low ? ROOM : 0), bottom = h - EDGE - (low ? 0 : ROOM);
			for (let f = 0; f < FILES; f++) for (let y0 = top; y0 + 8 * PIX <= bottom; y0 += PITCH)
				ALIEN.forEach((row, j) => { for (let i = 0; i < 4; i++) if (row[i] === "X") fill(s * SQUADRON + f * FILE - shift + i * PIX, y0 + j * PIX, PIX, PIX); });
		}
	},
});
})();
