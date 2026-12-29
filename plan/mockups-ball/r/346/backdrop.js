// 346: Stairs (level 5), version 3, Terraces. Broad steps two brick rows tall, each terrace's band 8 columns on
// from the one above (the stairs' 45° at half size, taken two rows at a time), turning back every second terrace:
// a big zigzag of terraces far behind the bands.
Backdrop.version({
	ticket: 346, name: "Terraces", say: "Wine terraces: broad steps two brick rows tall, zigzagging far behind the stairs.",
	tint: { name: "wine", background: "#12070c", light: "#3b1a2c", speck: "#46202f" },
	share: 0.2,
	motif(fill, v) {
		const P = 32, W = 12, STEP = 8, H = 2 * v.sq; // columns: period, band width, a terrace's offset; units: a terrace's height
		const zig = [0, 1, 2, 1]; // the offset in steps, terrace by terrace
		for (let j = 0; j * H < v.size[1]; j++) {
			const shift = zig[j % zig.length] * STEP;
			for (let k = Math.floor((v.off - shift) / P) - 1; k * P + shift < v.cols + v.off + P; k++)
				fill((k * P + shift - v.off) * v.col, j * H, W * v.col, H);
		}
	},
});
