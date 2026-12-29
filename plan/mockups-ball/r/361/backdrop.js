// 361: Jostle (level 10), version 3, Shelving (plan/briefs/318-backdrops.md).
Backdrop.version({
	ticket: 361, name: "Shelving", say: "A warehouse rack far behind the crates: shelf beams spaced to each strip's crate size, with uprights between the strips.",
	tint: { name: "ink", background: "#0b0817", light: "#342552", speck: "#2b2145" },
	share: 0.35,
	motif(fill, v) {
		// The strips at half size: small, medium, small, large, small, medium, their crates 2, 4, 2, 6, 2, 4 columns a side
		// (half of 4, 8 and 12). A bay is [its columns, its shelves' pitch in brick rows, its first shelf's]: a crate and a gap
		// apart. The small bays' shelves sit half a brick row off the others', so no shelf runs on through an upright.
		const BAYS = [[3, 1, 0.5], [6, 2, 2], [3, 1, 0.5], [9, 3, 3], [3, 1, 0.5], [6, 2, 2]], PERIOD = 30, SHELF = 5, POST = 8;
		const H = v.size[1];
		for (let p = Math.floor(v.off / PERIOD) - 1; p * PERIOD < v.cols + v.off + PERIOD; p++) {
			let c = p * PERIOD;
			for (const [w, pitch, first] of BAYS) {
				const x = (c - v.off) * v.col;
				fill(x, 0, POST, H, 0.45); // the upright between this strip and the last, a nearer layer
				for (let y = first * v.sq - SHELF; y < H; y += pitch * v.sq) fill(x + POST, y, w * v.col - POST, SHELF);
				c += w;
			}
		}
	},
});
