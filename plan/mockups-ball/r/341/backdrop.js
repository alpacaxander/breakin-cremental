// 341: Scatter's backdrop, version 1 (plan/briefs/318-backdrops.md): faint halftone clouds behind the bricks' clouds.
Backdrop.version({
	ticket: 341, name: "Halftone", say: "Moss halftone clouds, an 8 x 8 Bayer dither of half-column squares over a slow noise, drifting behind Scatter's own.",
	tint: { name: "moss", background: "#08110b", light: "#1d3a23", speck: "#24402a" },
	share: 0.42,
	motif(fill, v) {
		const P = v.col, D = v.col / 2, CELL = 14; // a dot half a column wide on a lattice a column apart; noise cells 14 dots
		const B = [0, 32, 8, 40, 2, 34, 10, 42, 48, 16, 56, 24, 50, 18, 58, 26, 12, 44, 4, 36, 14, 46, 6, 38, 60, 28, 52, 20, 62, 30, 54, 22,
			3, 35, 11, 43, 1, 33, 9, 41, 51, 19, 59, 27, 49, 17, 57, 25, 15, 47, 7, 39, 13, 45, 5, 37, 63, 31, 55, 23, 61, 29, 53, 21];
		const hash = (i, j) => { let h = Math.imul(i, 374761393) + Math.imul(j, 668265263) | 0; h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
		const ease = u => u * u * (3 - 2 * u);
		const noise = (x, y) => { // value noise on a CELL lattice, smoothly eased
			const i = Math.floor(x), j = Math.floor(y), u = ease(x - i), w = ease(y - j);
			const a = hash(i, j) + (hash(i + 1, j) - hash(i, j)) * u, b = hash(i, j + 1) + (hash(i + 1, j + 1) - hash(i, j + 1)) * u;
			return a + (b - a) * w;
		};
		const rows = Math.ceil(v.size[1] / P);
		for (let i = Math.floor(v.off) - 2; i < v.cols + v.off + 2; i++) for (let j = 0; j < rows; j++) {
			const n = 0.7 * noise(i / CELL, j / CELL) + 0.3 * noise(i / (CELL / 2.5) + 31, j / (CELL / 2.5) + 17);
			const density = Math.max(0, Math.min(1, (n - 0.36) * 2.4));
			if (density * 64 > B[((j & 7) << 3) | (i & 7)]) fill((i - v.off) * P + (P - D) / 2, j * P + (P - D) / 2, D, D);
		}
	},
});
