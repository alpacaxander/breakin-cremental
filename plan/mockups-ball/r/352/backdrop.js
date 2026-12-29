// 352: Teeth (level 7), version 3, Battlements (plan/briefs/318-backdrops.md).
Backdrop.version({
	ticket: 352, name: "Battlements", say: "Crenellated bands along the ceiling and the floor, notched at half the teeth's pitch, the floor's merlons between the ceiling's as the combs trade walls.",
	tint: { name: "steel teal", background: "#0a1213", light: "#213b3a", speck: "#29403f" },
	share: 0.34,
	motif(fill, v) {
		// Half the teeth's lane (a 3-column tooth and a 4-column gap): a 1.5-column merlon and a 2-column crenel.
		// The band stands a quarter square off each wall, so it reads as further back than the wall.
		const P = 3.5, MERLON = 1.5, GAP = v.sq * 0.25, BAND = v.sq * 0.375, TOOTH = v.sq * 0.5, [w, h] = v.size, WALL = GAP + BAND;
		fill(-v.col, GAP, w + 2 * v.col, BAND);
		fill(-v.col, h - WALL, w + 2 * v.col, BAND);
		for (let k = Math.floor(v.off / P) - 1; (k - 1) * P < v.cols + v.off; k++) {
			fill((k * P - v.off) * v.col, WALL, MERLON * v.col, TOOTH);
			fill(((k + 0.5) * P - v.off) * v.col, h - WALL - TOOTH, MERLON * v.col, TOOTH);
		}
	},
});
