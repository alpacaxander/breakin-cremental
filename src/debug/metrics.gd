extends Node
## Playtest metrics (docs/devtools.md): how the game is played from the project, one JSON line an event appended
## to `path`, a git-ignored file in the repo. Main adds it in debug builds; it records only when the game is run
## from the project (an editor build, OS feature "editor", which no export has) with Main as the scene run and a
## window, so tests, shots, clips, renders, the bot and `tests/run.sh boot` write nothing. Every line has:
##     time     unix seconds;  t, seconds since the session began;  session, the session's id;  event, one of:
##   start    the session began: tester ($PLAYTESTER, else $USER), and the save as found: unlocked, coins, gold, owned
##   buy      a copy was bought on the web, undo one undone: upgrade (its id), rank (now), coins and gold (after)
##   round    a round ended or was left: level, outcome (cleared, line crossed, ball lost; left, from the pause
##            panel or by closing the game), phase (1 the boss took under REACHED of its HP, 2 at least that,
##            3 killed), seconds (the round's clock), coins and gold (what it paid), boss (the share of its HP
##            taken), combo (the best), first_clear
##   hint     an onboarding hint came up: id
##   end      the session closed
## ponytail: an Admin panel edit of the ranks reads as buys and undos; the owner's own sessions, not a tester's.

const LEVEL := "res://src/level/level.tscn"
## The share of the boss's HP a round must take for phase 2 (tests/balance.gd, REACHED).
const REACHED := 0.25

## Where the lines go. A test points it elsewhere.
var path := "res://playtest.jsonl"
var session := ""
var _began := 0
## Upgrade id -> rank, as last seen: tells a buy from an undo.
var _ranks := {}
var _level: Node
var _round: Round
var _level_number := 0
var _unlocked_before := 0
var _logged := true


func _ready() -> void:
	set_process(false)
	if OS.has_feature("editor") and get_tree().current_scene == get_parent() and DisplayServer.get_name() != "headless":
		begin()


func begin() -> void:
	session = "%d-%04x" % [Time.get_unix_time_from_system(), randi() & 0xffff]
	_began = Time.get_ticks_msec()
	_ranks = Progress.ranks.duplicate()
	Progress.rank_changed.connect(_on_rank)
	Hints.changed.connect(_on_hint)
	get_tree().node_added.connect(_on_node)
	set_process(true)
	var tester := OS.get_environment("PLAYTESTER")
	add(&"start", {tester = tester if tester else OS.get_environment("USER"), unlocked = Progress.unlocked,
			coins = Progress.coins, gold = Progress.gold, owned = Progress.owned_count()})


func _exit_tree() -> void:
	if session:
		_end_round()
		add(&"end")


## Appends one line: `event` and `data`, after the time and the session.
func add(event: StringName, data := {}) -> void:
	var line := {time = int(Time.get_unix_time_from_system()), t = snappedf((Time.get_ticks_msec() - _began) / 1000.0, 0.1),
			session = session, event = event}
	line.merge(data)
	var f := FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	if f == null:
		push_warning("cannot write the playtest metrics to %s: %s" % [path, error_string(FileAccess.get_open_error())])
		return
	f.seek_end()
	f.store_line(JSON.stringify(line, "", false))
	f.close()


## Follows round `r` on `level` till it ends or is left; the round before, if still going, was left.
func watch(level: int, r: Round) -> void:
	_end_round()
	_round = r
	_level_number = level
	_unlocked_before = Progress.unlocked
	_logged = false
	r.ended.connect(_end_round.unbind(1))


## ponytail: polls the level screen for a new round (Retry builds one in the same screen), as no signal announces it.
func _process(_delta: float) -> void:
	if is_instance_valid(_level) and _level.round != _round and _level.round:
		watch(_level.level, _level.round)


func _on_node(n: Node) -> void:
	if n.scene_file_path == LEVEL:
		_level = n
		n.tree_exiting.connect(_end_round)


## Logs the round being followed, once.
func _end_round() -> void:
	if _logged:
		return
	_logged = true
	var r := _round
	var taken := 1.0 - r.boss.hp / r.boss.max_hp if r.boss else 0.0
	add(&"round", {level = _level_number,
			outcome = ("cleared" if r.tally.cleared else ["line crossed", "ball lost"][r.reason]) if r.over else "left",
			phase = 3 if r.tally.cleared else 2 if taken >= REACHED else 1, seconds = snappedf(r.clock, 0.1),
			coins = r.coins if r.over else 0, gold = r.tally.gold if r.over else 0, boss = snappedf(taken, 0.01),
			combo = r.tally.best_combo, first_clear = Progress.unlocked > _unlocked_before})


func _on_rank(u: Upgrade) -> void:
	var was: int = _ranks.get(u.id, 0)
	var now := Progress.rank(u)
	_ranks[u.id] = now
	add(&"buy" if now > was else &"undo", {upgrade = u.id, rank = now, coins = Progress.coins, gold = Progress.gold})


func _on_hint(place: StringName) -> void:
	var id := Hints.showing(place)
	if id != &"":
		add(&"hint", {id = id})
