class_name PlayLog
## The play log: one JSON line per round played, appended to `path`, for a tester to send so real players can be set
## beside the bot's rounds per level. The level screen calls add() once per round: as it ends, or as it is left
## from the pause panel (Retry or Upgrades). A line reads:
##     {"time": 1796000000, "level": 2, "round": 5, "outcome": "line crossed", "score": 1210, "boss": 140,
##      "coins": 980, "combo": 23, "first_clear": false, "bought": ["PaddleSize", "SpareBall"], "owned": [...]}
##   round        the how-manyth round on that level, counted over the whole log (a reset save keeps counting)
##   outcome      cleared (the boss died), else why it ended (Round.End): line crossed or ball lost; or left, from
##                the pause panel (it paid nothing). boss, the boss's HP left
##   coins        what the round paid; combo, the best combo it reached
##   first_clear  true on the round that first cleared the level
##   bought       the copies owned now that the line before did not own, each its web node's name (Progress.copies),
##                so what was bought in the hub since the last round; owned, every copy owned now
## ponytail: a round cut short by closing the window logs nothing; and a missing or unreadable file starts the
## counts again from nothing. Fine for a tester's log.

## Where the log is. A test may point it elsewhere.
static var path := "user://playlog.jsonl"
## Level -> rounds logged on it, and the nodes the last line owned: read from the file on the first add().
static var _rounds := {}
static var _owned: Array = []
static var _read_from := ""


## Appends the line for round `r` on `level`. `first_clear` is whether this round cleared the level for the first time.
static func add(level: int, r: Round, first_clear := false) -> void:
	if _read_from != path:
		_read()
	var outcome := "left"
	if r.over:
		outcome = "cleared" if r.tally.cleared else ["line crossed", "ball lost"][r.reason]
	_rounds[level] = _rounds.get(level, 0) + 1
	var owned := Array(Progress.copies()).map(func(n: StringName) -> String: return String(n))
	var bought := owned.duplicate()
	for n: String in _owned:
		bought.erase(n)  # one copy each: what the line before owned
	var line := {"time": int(Time.get_unix_time_from_system()), "level": level, "round": _rounds[level],
			"outcome": outcome, "score": r.tally.score, "boss": r.boss.hp if r.boss else 0, "coins": r.coins if r.over else 0,
			"combo": r.tally.best_combo, "first_clear": first_clear,
			"bought": bought, "owned": owned}
	_owned = owned
	var f := FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	if f == null:
		push_warning("cannot write the play log to %s: %s" % [path, error_string(FileAccess.get_open_error())])
		return
	f.seek_end()
	f.store_line(JSON.stringify(line, "", false))  # in the order above, not sorted
	f.close()


static func _read() -> void:
	_read_from = path
	_rounds = {}
	_owned = []
	if not FileAccess.file_exists(path):
		return
	for text in FileAccess.get_file_as_string(path).split("\n", false):
		var json := JSON.new()
		if json.parse(text) != OK or not json.data is Dictionary:
			continue
		var level: Variant = json.data.get("level")
		if level is float:
			_rounds[int(level)] = _rounds.get(int(level), 0) + 1
		if json.data.get("owned") is Array:
			_owned = json.data.owned
