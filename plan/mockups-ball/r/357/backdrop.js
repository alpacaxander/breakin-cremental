// 357: Locks (level 9), version 2, "Plates" (plan/briefs/318-backdrops.md).
// The airlock's unit at half size: a frame plate and a door plate 3 columns wide each, then a room plate of 6, every 12
// columns. Each slab's seam is a thin line with a row of rivets down each side; the frame and door plates' faces are
// filled faintly by the walls, as the blocks, so the lane between them shows as an open middle panel.
Backdrop.version({
	ticket: 357, name: "Plates", say: "Riveted copper plates, a seam at each slab of the airlocks, half their size and further back.",
	tint: { name: "copper", background: "#110a06", light: "#3b2613", speck: "#46301b" },
	share: 0.34,
	motif(fill, v) {
		const unit = 12, seams = [0, 3, 6], H = v.size[1], seam = 4, rivet = 8, gap = 6, pitch = v.sq / 2;
		for (let k = unit * Math.floor(v.off / unit) - unit; k < v.cols + v.off + unit; k += unit) {
			const x0 = (k - v.off) * v.col;
			for (const y of [0, 0.75 * H]) fill(x0, y, 6 * v.col, 0.25 * H, 0.1); // the frame and door plates' faces by the walls, a further layer
			for (const c of seams) {
				const x = x0 + c * v.col;
				fill(x - seam / 2, 0, seam, H);
				for (let y = pitch / 2 - rivet / 2; y < H; y += pitch) {
					fill(x - seam / 2 - gap - rivet, y, rivet, rivet);
					fill(x + seam / 2 + gap, y, rivet, rivet);
				}
			}
		}
	},
});
