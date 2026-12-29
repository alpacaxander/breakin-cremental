// 355: Invaders (level 8), version 3, "Tracks" (plan/briefs/318-backdrops.md).
Backdrop.version({
	ticket: 355, name: "Tracks", say: "Dashed rails at half the aliens' row pitch, a dash to each squadron, so the sweeps read as tracks far behind.",
	tint: { name: "indigo", background: "#080a22", light: "#30205a", speck: "#2c2352" },
	share: 0.4,
	motif(fill, v) {
		// Half size: aliens every 6 squares (96 units) down a file -> a rail every 48; a squadron every 15 columns
		// (4 files, 11 columns wide) -> a dash 5.5 columns long every 7.5, with a stop at each end.
		const pitch = v.sq * 0.75, every = 7.5, dash = 5.5, line = 4, stop = 8;
		for (let y = pitch / 2; y < v.size[1]; y += pitch)
			for (let k = every * (Math.floor(v.off / every) - 1); k < v.cols + v.off + every; k += every) {
				const x = (k - v.off) * v.col, w = dash * v.col;
				fill(x, y - line / 2, w, line);
				fill(x, y - stop / 2, stop, stop, 0.55); fill(x + w - stop, y - stop / 2, stop, stop, 0.55);
			}
	},
});
