Backdrop.version({
	ticket: 351, name: "Saw", say: "The bite line: a stepped sawtooth a square thick at mid-height, where the combs' tips overlap.",
	tint: { name: "lime moss", background: "#0a0f05", light: "#2c3a12", speck: "#34421a" },
	share: 0.4,
	motif(fill, v) {
		// The teeth's pitch at half size: a floor tooth and a ceiling tooth every 16 columns, so a tooth every 4 here.
		const half = 4, rise = v.sq / 2, mid = v.size[1] / 2 - v.sq / 2 - rise * half / 2;
		for (let k = Math.floor(v.off) - 2; k < v.cols + v.off + 2; k++) {
			const p = ((k % (2 * half)) + 2 * half) % (2 * half);
			fill((k - v.off) * v.col, mid + rise * Math.min(p, 2 * half - p), v.col, v.sq);
		}
	},
});
