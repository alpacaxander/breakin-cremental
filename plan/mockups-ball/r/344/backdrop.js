Backdrop.version({
	ticket: 344, name: "Stripes", say: "The stairs at half size in olive: stepped diagonal bands, each row's two columns right of the one above.",
	tint: { name: "olive", background: "#0c0d06", light: "#30331a", speck: "#36381c" },
	share: 0.14,
	motif(fill, v) { // the painted stairs halved: bands 4 columns wide, channels 4, each grid row (half a brick row) 2 columns right of the one above
		for (let r = 0; r < v.rows; r++)
			for (let k = 8 * Math.floor(v.off / 8) - 8 + (2 * r) % 8; k < v.cols + v.off + 8; k += 8) fill((k - v.off) * v.col, r * v.row, 4 * v.col, v.row);
	},
});
