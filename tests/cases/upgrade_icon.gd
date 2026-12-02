extends RefCounted
## Every upgrade in data/upgrades has an icon in UpgradeIcon.


func run(t: Node) -> void:
	for u in Progress.upgrades():
		t.check(UpgradeIcon.has(u.id), "%s has an icon" % u.id)
	t.check(not UpgradeIcon.has(&"nope"), "an unknown id has no icon")
