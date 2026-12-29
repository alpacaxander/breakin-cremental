Backdrop.version({
	ticket: 348, name: "Masonry", say: "A running-bond wall of big pine blocks far behind the field, half its blocks' size and spacing.",
	tint: { name: "pine", background: "#07130e", light: "#173a2c", speck: "#1d4232" },
	share: 0.16,
	motif(fill, v) {
		// Faces 12 columns wide (half the field's 24-column blocks) every 17 (half its 34-column pitch), so the head
		// joint is half the field's 10-column space; courses 2 squares tall with half a square's bed joint, each course
		// shifted half a block on the last. Bed joints sit on the walls, so a half joint shows at top and bottom.
		const pitch = 17, face = 12, course = 2 * v.sq, joint = v.sq / 2;
		for (let c = 0; c * course < v.size[1]; c++) {
			const shift = c % 2 ? pitch / 2 : 0;
			for (let k = Math.floor((v.off - shift) / pitch) - 1; (k * pitch + shift - v.off) < v.cols + pitch; k++)
				fill((k * pitch + shift - v.off) * v.col, c * course + joint / 2, face * v.col, course - joint);
		}
	},
});
