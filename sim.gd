# This script inhereits Node -- the simplest Godot object that lives in the scene tree and receives ticks. No physics, no graphics, just existence.
extends Node

# Declares an event named spawn_requested carrying one argument (a 2D position). defining an event type on an EventEmitter. Nothing happens yet -- this is just the announcement channel existing
signal spawn_requested(pos: Vector2)

#Tuning knobs. 120 ticks / 60ticks per sec = a spawn every 2 seconds. The := means "infer the type from the value" -- like Typescript inference.
const SPAWN_INTERVAL_TICKS := 120
const ARENA := Vector2(1024, 600)

# State: the heartbeat counter; a random-number generator instance (you .new() it, like constructing an object in JS); and a typed but ont yet assigned variable for the log file -- var x: Type declares it, value comes later in _ready.
var tick := 0
var rng := RandomNumberGenerator.new()
var log_file: FileAccess

# Runs exactly once when Sim comes alive: seeds the RNG, opens the log file (user:// is Godot's per-app data folder -- on Linux, ~/.local/share/godot/app_userdata/mini-director/), writes the first entry.
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rng.randomize()
	log_file = FileAccess.open("user://director_log.jsonl", FileAccess.WRITE)
	_log("sim_start", {})

# The tick itself. Every 1/60th of a second: count up, and every 120th tick, ask the director for a decision. ( _delta is the elapsed time --unused here, and the leading underscore is the convention for "deliberately unused." % is modulo -- same as JS.)
func _physics_process(_delta: float) -> void:
	tick += 1
	if tick % SPAWN_INTERVAL_TICKS == 0:
		director()

# The v0 brain: pick a random point, write it down, announce it. this function is where all pacing intelligence will ever live -- right now its dumb on purpose.
func director() -> void:
		var pos := Vector2(rng.randf_range(0.0, ARENA.x),rng.randf_range(0.0, ARENA.y))
		_log("spawn", {"x":pos.x, "y": pos.y})
		spawn_requested.emit(pos)

# Build a dictionary, merge in the event-specific data, write one JSON line. flush() forces it to disk immediately so tail -f shows it live instead of buffered
func _log(kind: String, data: Dictionary) -> void:
		var entry := {"tick": tick, "time":Time.get_unix_time_from_system(), "kind": kind}
		entry.merge(data)
		if log_file:
			log_file.store_line(JSON.stringify(entry))
			log_file.flush()
