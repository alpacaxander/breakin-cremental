Backdrop.version({
	ticket: 345, name: "Treads", say: "The stairs at half size in outline: a thin line along each tread and riser, the bands' front edges nearer than their backs, on teal green.",
	tint: { name: "teal", background: "#03110f", light: "#0f3832", speck: "#123e36" },
	share: 0.45,
	motif(fill, v) {
		// Half the bricks' stairs: bands 4 columns wide every 8, each row (half a brick row) 2 columns right of the one above,
		// so 45° as the field's. Only each band's two edges are drawn, the front nearer (0.45) than the back (0.22): a riser down each row, then a tread over to the next.
		const T = 2, W = 4, PERIOD = 8, SHIFT = 2;
		for (let j = 0; j < v.rows; j++) {
			const y = j * v.row, first = PERIOD * Math.floor((v.off - SHIFT * j) / PERIOD) - PERIOD + SHIFT * j;
			for (let k = first; k < v.cols + v.off + PERIOD; k += PERIOD)
				for (const [e, s] of [[k, 0.45], [k + W, 0.22]]) {
					const x = (e - v.off) * v.col;
					fill(x, y, T, v.row, s);                       // riser
					fill(x, y + v.row - T, SHIFT * v.col + T, T, s); // tread, to the next row's riser
				}
		}
	},
});
