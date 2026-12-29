// 343: Scatter (level 4), version 3, Grain: Scatter's own 8 x 8 Bayer dither at a flat threshold, so the halftone shows without its clouds.
const BAYER = [0, 32, 8, 40, 2, 34, 10, 42, 48, 16, 56, 24, 50, 18, 58, 26, 12, 44, 4, 36, 14, 46, 6, 38, 60, 28, 52, 20, 62, 30, 54, 22,
	3, 35, 11, 43, 1, 33, 9, 41, 51, 19, 59, 27, 49, 17, 57, 25, 15, 47, 7, 39, 13, 45, 5, 37, 63, 31, 55, 23, 61, 29, 53, 21];
Backdrop.version({
	ticket: 343, name: "Grain", say: "An even grain of small ink squares, Scatter's dither with its clouds taken away.",
	tint: { name: "ink", background: "#0b0a1d", light: "#372658", speck: "#2a2448" },
	share: 0.36,
	motif(fill, v) {
		// A lattice half a column square (8 units, 2 a column), a 6-unit square where its Bayer value is under 20 of 64.
		const P = 8, S = 6, k0 = 2 * (Math.floor(v.off) - 8);
		for (let k = k0; k < 2 * (v.cols + v.off + 8); k++) for (let j = 0; j * P < v.size[1]; j++)
			if (BAYER[(j % 8) * 8 + (((k % 8) + 8) % 8)] < 20) fill(k * P - v.off * v.col + (P - S) / 2, j * P + (P - S) / 2, S, S);
	},
});
