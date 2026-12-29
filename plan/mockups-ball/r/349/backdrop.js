// 349: Blocks (level 6), version 3, "Slats" (plan/briefs/318-backdrops.md).
Backdrop.version({
	ticket: 349, name: "Slats", say: "Graphite pallets, horizontal slats in pairs, tall and short by turns behind the blocks.",
	tint: { name: "graphite", background: "#0d0c0c", light: "#2d2b29", speck: "#34322f" },
	share: 0.3,
	motif(fill, v) {
		// The blocks at half size: 12 columns wide, tall and short by turns, a space of 5 between (the field's 24 and 10,
		// from its column 24), so a period of 34 columns. Two stacks a field high, each a half the grid: a tall pallet
		// leaves a row at each end of its half (the field's 2), a short one steps in 2 rows more (the field's 4).
		const half = v.size[1] / 2, BAR = 12, GAP = 8, PITCH = v.sq; // a pair of slats every brick cell's height
		for (let m = Math.floor((v.off - 12) / 34) - 1; 12 + 34 * m < v.cols + v.off + 34; m++) for (const [start, short] of [[12, 0], [29, 1]]) {
			const x = (start + 34 * m - v.off) * v.col, w = 12 * v.col;
			for (let s = 0; s < 2; s++) {
				// The slats' pairs centred in the pallet, the stringers spanning them.
				const room = half - 2 * v.row * (1 + 2 * short), pairs = Math.floor((room - 2 * BAR - GAP) / PITCH) + 1;
				const h = (pairs - 1) * PITCH + 2 * BAR + GAP, top = s * half + (half - h) / 2;
				for (let y = top; y < top + h; y += PITCH) { fill(x, y, w, BAR); fill(x, y + BAR + GAP, w, BAR); }
				// The stringers under the slats, the pallet's three feet, dimmer: a further layer.
				for (const at of [0, 5.5, 11]) fill(x + at * v.col, top, v.col, h, 0.12);
			}
		}
	},
});
