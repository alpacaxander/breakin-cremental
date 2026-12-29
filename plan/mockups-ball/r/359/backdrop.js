Backdrop.version({
	ticket: 359, name: "Rack", say: "Hollow crates at half size, racked in strips of one size each, small, medium, small, large, small, medium, in wood brown.",
	tint: { name: "wood", background: "#100b06", light: "#3a2b1b", speck: "#433220" },
	share: 0.45,
	motif(fill, v) {
		// one period of 32 columns: [first column, crate side in columns, vertical pitch in units, start y]
		const STRIPS = [[0, 2, 64, 16], [4, 4, 112, 24], [10, 2, 64, 48], [14, 6, 176, 40], [22, 2, 64, 16], [26, 4, 112, 80]];
		const P = 32, T = 2; // the period in columns; a frame's thickness in units
		for (let p = P * Math.floor(v.off / P) - P; p < v.cols + v.off + P; p += P)
			for (const [c, n, pitch, y0] of STRIPS) {
				const x = (p + c - v.off) * v.col, s = n * v.col;
				for (let y = y0 - pitch; y < v.size[1] + pitch; y += pitch) {
					fill(x, y, s, T); fill(x, y + s - T, s, T);
					fill(x, y + T, T, s - 2 * T); fill(x + s - T, y + T, T, s - 2 * T);
				}
			}
	},
});
