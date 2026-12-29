Backdrop.version({
	ticket: 350, name: "Comb", say: "Thin wine teeth at half size, from floor and ceiling by turns in two stacked combs on a shared gum, biting far behind the field.",
	tint: { name: "wine", background: "#15070f", light: "#3d1a31", speck: "#441c2f" },
	share: 0.3,
	motif(fill, v) {
		// The field's lane is a tooth 3 columns wide and a 4-column gap (7 columns), floor and ceiling by turns.
		// At half size: a lane every 3.5 columns, a tooth 1 column wide (thinner than half, to sit further back),
		// in two combs stacked, each half the height with its teeth 7/12 of it long, so the tips overlap.
		const pitch = 3.5, band = v.size[1] / 2, len = band * 7 / 12;
		for (let k = 2 * Math.floor(v.off / (2 * pitch)) - 2; k * pitch < v.cols + v.off + 2 * pitch; k++)
			for (let j = 0; j < 2; j++) fill((k * pitch - v.off) * v.col, j * band + (k % 2 === 0 ? band - len : 0), v.col, len);
		fill(-2 * v.col, band - 1, (v.cols + 4) * v.col, 2); // the gum the two combs share at mid-height, so the teeth read as combs
	},
});
