// 342: Scatter (level 4), version 2, Contours (plan/briefs/318-backdrops.md).
Backdrop.version({
	ticket: 342, name: "Contours", say: "Scatter's smooth cloud field drawn as a map: stepped ochre contour lines where it crosses three levels, sliding on at half the field's pace.",
	tint: { name: "ochre", background: "#120d05", light: "#3a2d12", speck: "#43351a" },
	share: 0.48,
	motif(fill, v) {
		const C = 8, LX = 256, LY = 192, CUTS = [0.36, 0.5, 0.64], SHARES = [0.36, 0.48, 0.6];
		// Value noise on hashed lattice points, two octaves: the same field every time for the same place.
		const hash = (i, j) => { let h = Math.imul(i, 374761393) + Math.imul(j, 668265263) | 0; h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
		const s = t => t * t * (3 - 2 * t), mix = (a, b, t) => a + (b - a) * t;
		const noise = (x, y) => { const i = Math.floor(x), j = Math.floor(y), u = s(x - i), w = s(y - j);
			return mix(mix(hash(i, j), hash(i + 1, j), u), mix(hash(i, j + 1), hash(i + 1, j + 1), u), w); };
		const level = (i, j) => { const x = (i + 0.5) * C, y = (j + 0.5) * C, f = 0.68 * noise(x / LX, y / LY) + 0.32 * noise(x / (LX / 2) + 17, y / (LY / 2) + 5);
			let k = 0; for (const c of CUTS) if (f > c) k++; return k; };
		const shift = v.off * v.col, i0 = Math.floor(shift / C) - 2, i1 = Math.ceil((shift + v.size[0]) / C) + 2, j1 = Math.ceil(v.size[1] / C);
		for (let i = i0; i < i1; i++) for (let j = -1; j < j1; j++) {
			const k = level(i, j), r = level(i + 1, j), d = level(i, j + 1), x = i * C - shift, y = j * C;
			if (k !== r) fill(x + C - 1, y, 2, C, SHARES[Math.max(k, r) - 1]);
			if (k !== d) fill(x, y + C - 1, C, 2, SHARES[Math.max(k, d) - 1]);
		}
	},
});
