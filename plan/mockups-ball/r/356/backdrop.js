// 356: Locks (level 9), version 1, Bulkheads (plan/briefs/318-backdrops.md).
Backdrop.version({
	ticket: 356, name: "Bulkheads", say: "The airlocks at half size, far behind: a frame and its door in graphite, every 12 columns, open at mid-height for the lane.",
	tint: { name: "graphite", background: "#0e0e0d", light: "#34332e", speck: "#3a3934" },
	share: 0.32,
	motif(fill, v) {
		// The unit at half size: a frame 3 columns, a door 3 (a half-column seam between), a room 6, so 12 columns.
		// The lane at half size too, a quarter of the height, open at mid-height; the bands run to the walls.
		const P = 12, H = v.size[1], top = H * 0.375, low = H * 0.625;
		for (let k = P * Math.floor(v.off / P) - P; k < v.cols + v.off + P; k += P) {
			const x = (k - v.off) * v.col;
			for (const [y, h] of [[0, top], [low, H - low]]) {
				fill(x, y, 3 * v.col, h); // the frame
				fill(x + 3.5 * v.col, y, 2.5 * v.col, h, 0.2); // the door, a step further
			}
		}
	},
});
