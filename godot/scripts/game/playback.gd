class_name Playback
extends Node

## Replays the deterministic event stream produced by CodingSimulator on the
## 3D stage. The simulator already decided the outcome: this node only makes
## it visible, one event at a time, with pause and single-step support.

signal event_applied(event: Dictionary)
signal finished
signal state_changed(playing: bool, index: int, total: int)

var events: Array = []
var index := 0
var playing := false
var speed := 2.6
var builder: WorldBuilder
var cells_moved := 0
var immediate_motion := false
var _accum := 0.0
var _event_duration := 0.30

var _previous_step := Vector2i.ZERO


func _ready() -> void:
	set_process(true)


func load_events(p_events: Array, p_builder: WorldBuilder) -> void:
	events = p_events.duplicate(true)
	index = 0
	cells_moved = 0
	playing = false
	_accum = 0.0
	builder = p_builder
	state_changed.emit(false, index, events.size())


func play() -> void:
	if is_finished():
		return
	playing = true
	_accum = 0.0
	state_changed.emit(true, index, events.size())


func pause() -> void:
	playing = false
	state_changed.emit(false, index, events.size())


func toggle() -> void:
	if playing:
		pause()
	else:
		play()


func discard() -> void:
	events = []
	index = 0
	cells_moved = 0
	_accum = 0.0
	playing = false
	builder = null
	state_changed.emit(false, 0, 0)


func step() -> bool:
	if index >= events.size():
		return false
	playing = false
	_advance()
	return true


func is_finished() -> bool:
	return index >= events.size()


func _process(delta: float) -> void:
	if not playing or index >= events.size():
		return
	_accum += delta * speed
	if _accum < 1.0:
		return
	_accum = 0.0
	_advance()


func _advance() -> void:
	var event: Dictionary = events[index]
	index += 1
	_apply_event(event)
	var done := is_finished()
	if done:
		playing = false
	state_changed.emit(playing, index, events.size())
	if done:
		finished.emit()


func _apply_event(ev: Dictionary) -> void:
	match str(ev.get("kind", "")):
		"start":
			var spawn: Array = ev.get("pos", [0, 0])
			_previous_step = Vector2i(int(spawn[0]), int(spawn[1]))
		"step":
			var coordinates: Array = ev.get("cell", [0, 0])
			var cell := Vector2i(int(coordinates[0]), int(coordinates[1]))
			cells_moved += 1
			if builder != null and builder.nilo != null:
				var heading := int(ev.get("heading", 1))
				# Fit the walk inside the playback beat so a fast replay never cuts
				# a step in half: every command must be visible where it happens.
				var beat: float = 0.9 / maxf(speed, 0.001)
				builder.nilo.move_to_world(builder.cell_to_world(cell, 0.04), heading, minf(_event_duration * 0.9, beat), immediate_motion)
				builder.append_trace_segment(_previous_step, cell)
			_previous_step = cell
		"turn":
			if builder != null and builder.nilo != null:
				builder.nilo.face_heading(int(ev.get("heading", 1)), immediate_motion)
		"raccogli", "attiva", "apri", "accendi", "suona", "foto", "scansiona", "lascia", "deposita":
			var id := str(ev.get("entity", ""))
			if id != "" and builder != null:
				builder.set_entity_state(id, true, not immediate_motion)
			if builder != null and builder.nilo != null and not immediate_motion:
				builder.nilo.celebrate()
		"chiudi":
			pass
		"error":
			if builder != null and builder.nilo != null and not immediate_motion:
				builder.nilo.oops()
	event_applied.emit(ev)
