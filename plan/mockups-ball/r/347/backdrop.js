Backdrop.version({
	ticket: 347, name: "Frames", say: "Blocks' tall and short blocks at half size, drawn as thin hollow frames in umber, far behind the field.",
	tint: { name: "umber", background: "#120c07", light: "#3a2817", speck: "#44301d" },
	share: 0.5,
	motif(fill, v) {
		// Blocks at half size: 12 columns wide, a 5-column space, tall and short by turns (a 34-column run), in two
		// bands half the grid's height each. A tall frame leaves half a square at each wall, a short one 1.5 squares.
		const band = v.size[1] / 2, t = 3, run = 34;
		const frame = (x, y, w, h) => { fill(x, y, w, t); fill(x, y + h - t, w, t); fill(x, y + t, t, h - 2 * t); fill(x + w - t, y + t, t, h - 2 * t); };
		for (let k = Math.floor((v.off - 12) / run) - 1; (12 + k * run - v.off) < v.cols + run; k++) {
			const x = (12 + k * run - v.off) * v.col;
			for (let b = 0; b < 2; b++) {
				frame(x, b * band + v.sq / 2, 12 * v.col, band - v.sq);
				frame(x + 17 * v.col, b * band + 1.5 * v.sq, 12 * v.col, band - 3 * v.sq);
			}
		}
	},
});
