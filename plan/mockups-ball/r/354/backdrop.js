// 354: Invaders (level 8), version 2, Sprites (plan/briefs/318-backdrops.md).
(() => {
// The arcade's crab, 11 x 8, in two frames that trade at each step the motif takes, as the cabinet's did.
const FRAMES = [[
	"..X.....X..",
	"...X...X...",
	"..XXXXXXX..",
	".XX.XXX.XX.",
	"XXXXXXXXXXX",
	"X.XXXXXXX.X",
	"X.X.....X.X",
	"...XX.XX...",
], [
	"..X.....X..",
	"X..X...X..X",
	"X.XXXXXXX.X",
	"XXX.XXX.XXX",
	"XXXXXXXXXXX",
	".XXXXXXXXX.",
	"..X.....X..",
	".X.......X.",
]];
// Each frame as runs [x, y, length] in sprite pixels, so a row's run is one fill.
const RUNS = FRAMES.map(f => f.flatMap((line, y) => [...line.matchAll(/X+/g)].map(m => [m.index, y, m[0].length])));
const PX = 4; // a sprite pixel in units: the crab is 44 x 32, under 3 columns by half a square
const PITCH = 7.5; // columns: the squadrons' 15 at half size, a crab to each gap between them
const DOWN = 4; // squares between crabs down a gap, the next gap's set half that lower
const STEP = 2; // columns the motif moves for each 4-column step of the field

Backdrop.version({
	ticket: 354, name: "Sprites",
	say: "Amber arcade crabs, one to each gap between half-size squadrons, flapping their arms at every step.",
	tint: { name: "amber", background: "#140c03", light: "#442c08", speck: "#4a3212" },
	share: 0.34,
	motif(fill, v) {
		const runs = RUNS[((Math.floor(v.off / STEP) % 2) + 2) % 2], w = 11 * PX, h = 8 * PX;
		for (let k = Math.floor(v.off / PITCH) - 1; k * PITCH < v.cols + v.off + PITCH; k++) {
			const x0 = (k * PITCH - v.off) * v.col + (PITCH * v.col - w) / 2;
			for (let j = -1; j * DOWN < v.rows / 2 + DOWN; j++) {
				const y0 = (j * DOWN + (k % 2 ? DOWN / 2 : 0)) * v.sq + (v.sq - h) / 2;
				for (const [x, y, n] of runs) fill(x0 + x * PX, y0 + y * PX, n * PX, PX);
			}
		}
	},
});
})();
