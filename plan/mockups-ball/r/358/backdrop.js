// 358: Locks (level 9), version 3, Hazard (plan/briefs/318-backdrops.md).
Backdrop.version({
	ticket: 358, name: "Hazard", say: "Sea-green hazard stripes along the top and bottom walls, as deep as the airlock frames, leaning toward the lane like the markings on a door.",
	tint: { name: "sea green", background: "#04120e", light: "#0f3a2e", speck: "#14402f" },
	share: 0.34,
	motif(fill, v) {
		// Two bands, each the frames' 25% of the height, against the top and bottom walls. In each, stripes 3 columns
		// wide every 6 (half the slabs' 6 and 12), stepped at 45 degrees a column at a time; the bottom band's
		// lean mirrors the top's, so the two point to the lane as a door's halves meet there.
		const W = v.size[0], H = v.size[1], step = v.col, band = Math.round(H * 0.25 / step) * step, P = 6 * v.col, w = 3 * v.col;
		const shift = v.off * v.col, k0 = Math.floor((shift - band) / P) - 1, k1 = Math.ceil((shift + W + band) / P) + 1;
		for (let j = 0; j < band / step; j++) for (let k = k0; k <= k1; k++) {
			fill(k * P + j * step - shift, j * step, w, step); // top: leans right going down
			fill(k * P + j * step - shift, H - (j + 1) * step, w, step); // bottom: leans right going up
		}
	},
});
