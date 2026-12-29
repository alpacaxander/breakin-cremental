// 360: Jostle (level 10), version 2, Braces. plan/briefs/318-backdrops.md.
Backdrop.version({
	ticket: 360, name: "Braces", say: "Each crate's face as the X of a wooden crate, in stepped squares, racked in the strips' order at half size.",
	tint: { name: "olive", background: "#0b0c05", light: "#2a2c12", speck: "#33351a" },
	share: 0.42,
	motif(fill, v) {
		const s = 8; // a brace's step: a square 8 units a side
		// The strips at half size, as the field's: small, medium, small, large, small, medium.
		// side: a crate's side in columns; w: the strip's width in columns; pitch: crate to crate down the strip, in units.
		const strips = [[2, 4, 64], [4, 6, 96], [2, 4, 64], [6, 9, 144], [2, 4, 64], [4, 6, 96]];
		const period = strips.reduce((a, t) => a + t[1], 0);
		const H = v.size[1];
		for (let k = Math.floor(v.off / period) - 1; k * period < v.cols + v.off + period; k++) {
			let c = k * period;
			for (const [side, w, pitch] of strips) {
				const L = side * v.col, n = Math.floor((H - L) / pitch) + 1, y0 = (H - (n - 1) * pitch - L) / 2;
				const x = (c + (w - side) / 2 - v.off) * v.col;
				for (let j = 0; j < n; j++) for (let i = 0; i < L / s; i++) {
					const y = y0 + j * pitch + i * s;
					fill(x + i * s, y, s, s);
					fill(x + L - (i + 1) * s, y, s, s);
				}
				c += w;
			}
		}
	},
});
