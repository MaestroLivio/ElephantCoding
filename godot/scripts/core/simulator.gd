class_name CodingSimulator
extends RefCounted

## Deterministic, headless simulation core.
## The 3D renderer only projects this state: it never decides success.

const DIRS = [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]
const DIR_NAMES = ["N", "E", "S", "W"]
## Work units cover dispatch, iterations, expression evaluation, movement, ticks,
## and size-dependent DSL operations; steps retains its legacy dispatch meaning.
const MAX_BUDGET = 30000
const MAX_LOOP = 2000
const MAX_DEPTH = 24
const MAX_ACTIVE_EXPRESSIONS = 64 # Across call frames, not just a single AST.
const MAX_TICKS = 5000
const MAX_EVENTS = 4096 # Normal replay events, including start; one diagnostic may follow.
const MAX_LIST_ITEMS = 512
const MAX_STRING_CHARS = 4096
const MAX_VALUE_DEPTH = 16
const MAX_VALUE_WEIGHT = 2048 # Nodes plus one unit per 16 characters of text.
const MAX_EXACT_NUMBER = 9007199254740991

var mission: Dictionary = {}
const ParserClass = preload("res://scripts/core/dsl_parser.gd")
var parser = ParserClass.new()

var pos = Vector2i.ZERO
var heading = 1
var vars: Dictionary = {}
var sensor_values: Dictionary = {}
var entities: Array = []
var obstacles: Dictionary = {}
var collected: Array = []
var activated: Array = []
var photos: Array = []
var trace: Array = []
var visited: Array = []
var events: Array = []
var inventory: Dictionary = {}
var ticks := 0
var steps = 0
var error_message = ""
var parse_error: Dictionary = {}
var diagnostic: Dictionary = {}
var success = false
var checks: Dictionary = {}
var failed_check = ""
var failure_reason = ""

var _budget = MAX_BUDGET
var _token: Dictionary = {}
var _has_run := false
var _active_expressions := 0
var _procs: Dictionary = {}
var _funcs: Dictionary = {}
var _timers: Array = []


func setup(p_mission: Dictionary) -> void:
	mission = p_mission
	pos = Vector2i(int(mission.get("spawn", {}).get("cell", [0, 0])[0]), int(mission.get("spawn", {}).get("cell", [0, 0])[1]))
	heading = DIR_NAMES.find(mission.get("spawn", {}).get("heading", "E"))
	if heading < 0:
		heading = 1
	vars = mission.get("initial_vars", {}).duplicate(true)
	sensor_values = mission.get("sensors", {}).duplicate(true)
	for k in sensor_values:
		vars[k] = sensor_values[k]
	entities = mission.get("entities", []).duplicate(true)
	obstacles.clear()
	for c in mission.get("obstacles", []):
		obstacles[Vector2i(int(c[0]), int(c[1]))] = true
	collected = []
	activated = []
	photos = []
	trace = [[pos.x, pos.y]]
	visited = [pos]
	events = []
	inventory = {}
	ticks = 0
	steps = 0
	error_message = ""
	parse_error = {}
	diagnostic = {}
	success = false
	checks = {}
	failed_check = ""
	failure_reason = ""
	_budget = MAX_BUDGET
	_token = {}
	_has_run = false
	_active_expressions = 0
	_procs = {}
	_funcs = {}
	_timers = mission.get("timers", []).duplicate(true)
	_emit({"kind": "start", "pos": [pos.x, pos.y], "heading": heading})


func run(source: String) -> Dictionary:
	if mission.is_empty():
		_fail("Nessuna missione caricata.", "missing_mission")
		return _result(false)
	if _has_run:
		setup(mission)
	_has_run = true
	var parsed: Dictionary = parser.parse(source)
	if not parsed.ok:
		parse_error = parsed.diagnostic
		_record_diagnostic(parse_error)
		return _result(false)
	for d in parsed.definitions:
		if d.kind == "procedura":
			_procs[d.name] = d
		else:
			_funcs[d.name] = d
	var flow: Dictionary = _exec_block(parsed.program, {}, 0)
	if flow.get("error", false):
		return _result(false)
	if not diagnostic.is_empty():
		return _result(false)
	_evaluate_goal()
	return _result(success)


func _result(ok: bool) -> Dictionary:
	return {
		"ok": ok,
		"success": success,
		"error": error_message,
		"parse_error": parse_error,
		"diagnostic": diagnostic,
		"failure_reason": failure_reason,
		"checks": checks,
		"failed_check": failed_check,
		"events": events,
		"state": snapshot(),
		"steps": steps,
		"ticks": ticks,
		"work": MAX_BUDGET - _budget,
	}


func snapshot() -> Dictionary:
	return {
		"pos": [pos.x, pos.y],
		"heading": heading,
		"heading_name": DIR_NAMES[heading],
		"vars": vars.duplicate(true),
		"collected": collected.duplicate(),
		"activated": activated.duplicate(),
		"photos": photos.duplicate(),
		"inventory": inventory.duplicate(true),
		"trace": trace.duplicate(),
		"visited": visited.duplicate(),
		"ticks": ticks,
		"steps": steps,
	}


func _emit(ev: Dictionary) -> void:
	if not _can_emit():
		return
	_append_event(ev)


func _append_event(ev: Dictionary) -> void:
	ev["pos"] = [pos.x, pos.y]
	ev["heading"] = heading
	ev["tick"] = ticks
	events.append(ev)


func _can_emit() -> bool:
	if not diagnostic.is_empty():
		return false
	if events.size() >= MAX_EVENTS:
		_fail("Il programma può produrre al massimo %d eventi. Riduci comandi, movimenti o ripetizioni." % MAX_EVENTS, "limit_events")
		return false
	return true


func _charge(units := 1) -> bool:
	if not diagnostic.is_empty():
		return false
	if units > _budget:
		_fail("Il programma supera il limite di %d operazioni. Riduci le ripetizioni o semplifica i calcoli." % MAX_BUDGET, "limit_work")
		return false
	_budget -= units
	return true


func _fail(message: String, code := "runtime_error") -> void:
	if diagnostic.is_empty():
		_record_diagnostic(ParserClass.make_diagnostic("runtime", code, message, _token))


func _record_diagnostic(value: Dictionary) -> void:
	diagnostic = value
	success = false
	error_message = "Riga %d, colonna %d: %s" % [value.line, value.column, value.message]
	failure_reason = error_message
	_append_event({"kind": "error", "message": error_message, "diagnostic": diagnostic})


# ---------------------------------------------------------------------------
# Execution
# ---------------------------------------------------------------------------
func _exec_block(block: Array, scope: Dictionary, depth: int) -> Dictionary:
	if depth > MAX_DEPTH:
		_fail("Troppi blocchi o chiamate annidati: il limite è %d." % MAX_DEPTH, "limit_execution_depth")
		return {"error": true}
	for stmt in block:
		var flow: Dictionary = _exec(stmt, scope, depth)
		if flow.get("error", false) or flow.get("returned", false):
			return flow
		if not diagnostic.is_empty():
			return {"error": true}
	return {}


func _exec(stmt: Dictionary, scope: Dictionary, depth: int) -> Dictionary:
	var previous_token := _token
	_token = stmt.token
	var flow := _exec_statement(stmt, scope, depth)
	_token = previous_token
	return flow


func _exec_statement(stmt: Dictionary, scope: Dictionary, depth: int) -> Dictionary:
	if not _charge():
		return {"error": true}
	steps += 1
	var rep: int = stmt.get("repeat", 1)
	if rep > MAX_LOOP:
		_fail("Il suffisso xN consente al massimo %d ripetizioni." % MAX_LOOP, "limit_iterations")
		return {"error": true}
	for _r in range(rep):
		if not _charge():
			return {"error": true}
		var res: Dictionary = _exec_once(stmt, scope, depth)
		if res.get("error", false) or res.get("returned", false):
			return res
	return {}


func _exec_once(stmt: Dictionary, scope: Dictionary, depth: int) -> Dictionary:
	match stmt.type:
		"forward":
			var n = 1
			if stmt.steps != null:
				n = _integer(_eval(stmt.steps, scope, depth), "AVANTI")
			if not diagnostic.is_empty():
				return {"error": true}
			if not _move_forward(n):
				return {"error": true}
		"turn":
			if not _can_emit():
				return {"error": true}
			heading = (heading + int(stmt.dir) + 4) % 4
			_emit({"kind": "turn", "dir": stmt.dir, "heading": heading})
		"go_to":
			var target = _resolve_point(stmt.args, scope, depth)
			if target == null:
				return {"error": true}
			if not _go_to(target):
				return {"error": true}
		"move_axis":
			var amount = _integer(_eval(stmt.value, scope, depth), "MUOVI")
			if not diagnostic.is_empty():
				return {"error": true}
			if not _move_axis(stmt.axis, amount):
				return {"error": true}
		"trace":
			var target2 = _resolve_point(stmt.args, scope, depth)
			if target2 == null:
				return {"error": true}
			if not _go_to(target2):
				return {"error": true}
			_emit({"kind": "trace", "cell": [target2.x, target2.y]})
		"action":
			# Parentheses permit a user-defined call even when the name is
			# also a command (e.g. the historical procedure apri(x)).
			var name: String = stmt.action.to_lower()
			if stmt.args != null and (_procs.has(name) or _funcs.has(name)):
				return _call_procedure(name, stmt.args, scope, depth)
			return _do_action(stmt.action, stmt.target, scope, depth)
		"amount_action":
			return _do_amount_action(stmt.action, stmt.amount, scope, depth)
		"assign":
			var value = _eval(stmt.value, scope, depth)
			if not diagnostic.is_empty() or not _can_emit() or not _charge_value(value):
				return {"error": true}
			vars[stmt.name] = value
			if scope.has(stmt.name):
				scope[stmt.name] = value
			_emit({"kind": "variable_change", "name": stmt.name, "value": _copy_value(value)})
		"if":
			var cond = _truthy(_eval(stmt.cond, scope, depth))
			if not diagnostic.is_empty():
				return {"error": true}
			if cond:
				return _exec_block(stmt.then, scope, depth + 1)
			elif not stmt.else.is_empty():
				return _exec_block(stmt.else, scope, depth + 1)
		"repeat":
			var count = _integer(_eval(stmt.count, scope, depth), "RIPETI")
			if not diagnostic.is_empty():
				return {"error": true}
			if count < 0:
				_fail("Le ripetizioni non possono essere negative.", "invalid_count")
				return {"error": true}
			if count > MAX_LOOP:
				_fail("RIPETI supera il limite di %d ripetizioni." % MAX_LOOP, "limit_iterations")
				return {"error": true}
			for _i in range(count):
				if not _charge():
					return {"error": true}
				var r: Dictionary = _exec_block(stmt.body, scope, depth + 1)
				if r.get("error", false) or r.get("returned", false):
					return r
		"while":
			var iterations = 0
			while _truthy(_eval(stmt.cond, scope, depth)):
				iterations += 1
				if iterations > MAX_LOOP:
					_fail("Il ciclo FINCHÉ non termina: dopo %d giri la condizione è ancora vera." % MAX_LOOP, "limit_iterations")
					return {"error": true}
				if not _charge():
					return {"error": true}
				var wr: Dictionary = _exec_block(stmt.body, scope, depth + 1)
				if wr.get("error", false) or wr.get("returned", false):
					return wr
			if not diagnostic.is_empty():
				return {"error": true}
		"for_range":
			var a := _integer(_eval(stmt.start, scope, depth), "PER DA")
			var b := _integer(_eval(stmt.stop, scope, depth), "PER A")
			if not diagnostic.is_empty():
				return {"error": true}
			var count := absi(b - a) + 1
			if count > MAX_LOOP:
				_fail("Il ciclo PER consente al massimo %d ripetizioni." % MAX_LOOP, "limit_iterations")
				return {"error": true}
			var increment := 1 if b >= a else -1
			for i in range(count):
				if not _charge():
					return {"error": true}
				scope[stmt.var] = a + i * increment
				var fr: Dictionary = _exec_block(stmt.body, scope, depth + 1)
				if fr.get("error", false) or fr.get("returned", false):
					return fr
		"for_each":
			var it = _eval(stmt.iterable, scope, depth)
			if not diagnostic.is_empty():
				return {"error": true}
			if not (it is Array) and not (it is PackedStringArray):
				_fail("PER OGNI richiede una lista, ma hai dato: %s." % _describe(it), "invalid_type")
				return {"error": true}
			if it.size() > MAX_LOOP:
				_fail("PER OGNI consente al massimo %d elementi." % MAX_LOOP, "limit_iterations")
				return {"error": true}
			# Snapshot membership: changes to the original list do not extend the loop.
			if not _charge(it.size()):
				return {"error": true}
			for item in it.duplicate():
				if not _charge_value(item):
					return {"error": true}
				scope[stmt.var] = _copy_value(item)
				var er: Dictionary = _exec_block(stmt.body, scope, depth + 1)
				if er.get("error", false) or er.get("returned", false):
					return er
		"call":
			return _call_procedure(stmt.name, stmt.args, scope, depth)
		"return":
			var rv = null
			if stmt.value != null:
				rv = _eval(stmt.value, scope, depth)
				if not diagnostic.is_empty():
					return {"error": true}
			return {"returned": true, "value": rv}
		_:
			_fail("Comando non supportato: %s." % str(stmt.get("type", "?")))
			return {"error": true}
	return {}


func _call_procedure(name: String, arg_nodes: Array, scope: Dictionary, depth: int) -> Dictionary:
	if not _procs.has(name):
		# Statement call to a builtin or a user function: evaluate it for its side effect.
		var call_node := {"type": "call_expr", "name": name, "args": arg_nodes}
		_call_function(call_node, scope, depth)
		if not diagnostic.is_empty():
			return {"error": true}
		return {}
	var proc: Dictionary = _procs[name]
	if arg_nodes.size() != proc.params.size():
		_fail("La procedura «%s» vuole %d valori, ne hai passati %d." % [name, proc.params.size(), arg_nodes.size()], "invalid_arity")
		return {"error": true}
	if not _charge(scope.size() + arg_nodes.size()):
		return {"error": true}
	var args: Array = []
	for a in arg_nodes:
		args.append(_eval(a, scope, depth))
		if not diagnostic.is_empty():
			return {"error": true}
	var local = scope.duplicate()
	for i in range(proc.params.size()):
		local[proc.params[i]] = args[i]
	var flow := _exec_block(proc.body, local, depth + 1)
	return flow if flow.get("error", false) else {}


# ---------------------------------------------------------------------------
# Movement and actions
# ---------------------------------------------------------------------------
func _in_bounds(cell: Vector2i) -> bool:
	var g: Dictionary = mission.get("grid", {})
	return cell.x >= int(g.get("min_x", 0)) and cell.x <= int(g.get("max_x", 9)) \
		and cell.y >= int(g.get("min_y", 0)) and cell.y <= int(g.get("max_y", 7))


func _move_forward(n: int) -> bool:
	if n < 0:
		_fail("AVANTI richiede un numero di passi non negativo. Hai scritto %d." % n, "invalid_count")
		return false
	for _i in range(n):
		if not _move_one(pos + DIRS[heading]):
			return false
	return true


func _move_axis(axis: String, amount: int) -> bool:
	var d = Vector2i(1, 0) if axis == "x" else Vector2i(0, 1)
	var step = 1 if amount >= 0 else -1
	for _i in range(absi(amount)):
		if not _move_one(pos + d * step):
			return false
	return true


func _go_to(target: Vector2i) -> bool:
	if not _in_bounds(target):
		_fail("La destinazione %s è fuori dal campo." % _cell_text(target), "point_out_of_bounds")
		return false
	if obstacles.has(target):
		_fail("La destinazione %s è occupata da un ostacolo." % _cell_text(target), "blocked_path")
		return false
	# Orthogonal path: X first, then Y (documented behaviour).
	while pos.x != target.x:
		var step_x = 1 if target.x > pos.x else -1
		if not _move_one(Vector2i(pos.x + step_x, pos.y)):
			return false
	while pos.y != target.y:
		var step_y = 1 if target.y > pos.y else -1
		if not _move_one(Vector2i(pos.x, pos.y + step_y)):
			return false
	return true


func _move_one(next: Vector2i) -> bool:
	if not _charge() or not _can_emit():
		return false
	if not _in_bounds(next):
		_fail("Nilo uscirebbe dal campo in %s. Fermati prima del bordo." % _cell_text(next), "point_out_of_bounds")
		return false
	if obstacles.has(next):
		_fail("Nilo ha incontrato un ostacolo in %s. Fermati prima della collisione." % _cell_text(next), "blocked_path")
		return false
	pos = next
	visited.append(pos)
	trace.append([pos.x, pos.y])
	_emit({"kind": "step", "cell": [pos.x, pos.y]})
	return true


func _resolve_point(args: Dictionary, scope: Dictionary, depth: int):
	if args.kind == "pair":
		var xa := _integer(_eval(args.a, scope, depth), "La coordinata x")
		var ya := _integer(_eval(args.b, scope, depth), "La coordinata y")
		if not diagnostic.is_empty():
			return null
		return _point(xa, ya)
	var v = _eval(args.a, scope, depth)
	if not diagnostic.is_empty():
		return null
	if v is Vector2i:
		return v
	if v is Array and v.size() >= 2:
		return _point(v[0], v[1])
	if v is Dictionary and v.has("x") and v.has("y"):
		return _point(v.x, v.y)
	_fail("Atteso un punto (x,y), trovato: %s." % _describe(v), "invalid_point")
	return null


func _point(x_value, y_value):
	var x := _integer(x_value, "La coordinata x")
	var y := _integer(y_value, "La coordinata y")
	if not diagnostic.is_empty():
		return null
	# Check before narrowing to Vector2i (32-bit components).
	if x < -2147483648 or y < -2147483648 or x > 2147483647 or y > 2147483647:
		_fail("Il punto (%d,%d) è fuori dal campo." % [x, y], "point_out_of_bounds")
		return null
	return Vector2i(x, y)


func _do_action(action: String, target, scope: Dictionary, depth: int) -> Dictionary:
	var cell = pos
	if target != null:
		if target.kind == "invalid_arity":
			_fail("%s accetta un punto o una coppia di coordinate." % action, "invalid_arity")
			return {"error": true}
		var t = _resolve_point(target, scope, depth)
		if t == null:
			return {"error": true}
		cell = t
		if not _in_bounds(cell):
			_fail("Il bersaglio %s è fuori dal campo." % _cell_text(cell), "point_out_of_bounds")
			return {"error": true}
	if not _can_emit():
		return {"error": true}
	match action:
		"RACCOGLI", "PRENDI":
			var e = _entity_at(cell, ["collect"])
			if e.is_empty():
				_emit({"kind": "no_effect", "action": action, "cell": [cell.x, cell.y], "message": "Qui non c'è nulla da raccogliere."})
				return {}
			_collect(e, cell)
		"TOCCA", "ATTIVA", "APRI", "ACCENDI", "SUONA":
			var e2 = _entity_at(cell, ["activate", "target"])
			if e2.is_empty():
				_emit({"kind": "no_effect", "action": action, "cell": [cell.x, cell.y], "message": "Qui non c'è un meccanismo da attivare."})
				return {}
			_activate(e2, action, cell)
		"FOTO", "SCANSIONA":
			var e3 = _entity_at(cell, ["photo"])
			if e3.is_empty():
				_emit({"kind": "no_effect", "action": action, "cell": [cell.x, cell.y], "message": "Qui non c'è un reperto da fotografare."})
				return {}
			if not photos.has(e3.id):
				photos.append(e3.id)
				_emit({"kind": action.to_lower(), "entity": e3.id, "label": e3.label, "cell": [cell.x, cell.y]})
			else:
				_emit({"kind": "no_effect", "action": action, "message": "Questo reperto è già stato registrato."})
		"DEPOSITA":
			if inventory.is_empty():
				_fail("DEPOSITA richiede un oggetto raccolto prima. Non hai nulla nello zaino.", "empty_inventory")
				return {"error": true}
			var e4 = _entity_at(cell, ["target", "activate"])
			if e4.is_empty():
				_emit({"kind": "no_effect", "action": action, "cell": [cell.x, cell.y], "message": "Qui non c'è un deposito."})
				return {}
			if str(e4.get("action", "DEPOSITA")) != "DEPOSITA":
				_emit({"kind": "no_effect", "action": action, "cell": [cell.x, cell.y], "message": "Qui non c'è un deposito."})
				return {}
			inventory.clear()
			_activate(e4, action, cell)
		"LASCIA":
			var e5 = _entity_at(cell, ["target", "activate"])
			if not e5.is_empty():
				_activate(e5, action, cell)
			else:
				_emit({"kind": "lascia", "cell": [cell.x, cell.y]})
		"SALUTA", "PAUSA":
			_emit({"kind": action.to_lower(), "cell": [cell.x, cell.y]})
		"ATTRAVERSA":
			_emit({"kind": "attraversa", "cell": [cell.x, cell.y]})
		"RICARICA":
			vars["batteria"] = 100
			vars["ricarica"] = true
			_emit({"kind": "ricarica", "value": 100, "vars_changed": {"batteria": 100, "ricarica": true}})
		"SEGNALA":
			_emit({"kind": "segnala", "cell": [cell.x, cell.y]})
		"CHIUDI":
			return _close_trace()
		_:
			_emit({"kind": "no_effect", "action": action})
	return {}


func _do_amount_action(action: String, amount_node, scope: Dictionary, depth: int) -> Dictionary:
	var amount := 1
	if amount_node != null:
		amount = _integer(_eval(amount_node, scope, depth), action)
	if not diagnostic.is_empty() or not _can_emit():
		return {"error": true}
	match action:
		"VERSA":
			if amount < 0:
				_fail("VERSA richiede una quantità non negativa.", "invalid_count")
				return {"error": true}
			var total := _integer(vars.get("acqua", 0), "Il valore di acqua") + amount
			if not diagnostic.is_empty() or _checked_number(total) == null:
				return {"error": true}
			vars["acqua"] = total
			_emit({"kind": "versa", "amount": amount, "value": total, "vars_changed": {"acqua": total}})
		"ASPETTA":
			if amount < 0:
				_fail("ASPETTA richiede un numero di tick non negativo.", "invalid_count")
				return {"error": true}
			if amount > MAX_TICKS - ticks:
				_fail("Il programma può aspettare al massimo %d tick in totale." % MAX_TICKS, "limit_ticks")
				return {"error": true}
			for _t in range(amount):
				if not _charge(1 + _timers.size()) or not _advance_tick():
					return {"error": true}
			_emit({"kind": "aspetta", "amount": amount, "tick": ticks})
		"SU":
			_emit({"kind": "su", "amount": amount})
		_:
			_emit({"kind": action.to_lower(), "amount": amount})
	return {}


func _close_trace() -> Dictionary:
	if trace.size() < 3:
		_fail("Non c'è abbastanza traccia da chiudere: disegna almeno tre punti.", "incomplete_trace")
		return {"error": true}
	var first = Vector2i(int(trace[0][0]), int(trace[0][1]))
	if first != pos:
		if not _go_to(first):
			return {"error": true}
	_emit({"kind": "chiudi", "cell": [pos.x, pos.y]})
	return {}


func _collect(e: Dictionary, cell: Vector2i) -> void:
	if collected.has(e.id):
		_emit({"kind": "no_effect", "action": "RACCOGLI", "message": "Oggetto già raccolto."})
		return
	collected.append(e.id)
	inventory[e.id] = e.get("label", "Oggetto")
	_emit({"kind": "raccogli", "entity": e.id, "label": e.get("label", "Oggetto"), "cell": [cell.x, cell.y]})


func _activate(e: Dictionary, action: String, cell: Vector2i) -> void:
	var required_action := str(e.get("action", ""))
	if not required_action.is_empty() and action != required_action:
		_emit({"kind": "no_effect", "action": action, "cell": [cell.x, cell.y], "message": "Usa %s su %s." % [required_action, e.label]})
		return
	if activated.has(e.id):
		_emit({"kind": "no_effect", "action": action, "message": "Meccanismo già attivato."})
		return
	activated.append(e.id)
	_emit({"kind": action.to_lower(), "entity": e.id, "label": e.get("label", "Meccanismo"), "cell": [cell.x, cell.y]})


func _entity_at(cell: Vector2i, kinds: Array) -> Dictionary:
	if not _charge(entities.size()):
		return {}
	for e in entities:
		var ec = e.get("cell", [0, 0])
		if int(ec[0]) == cell.x and int(ec[1]) == cell.y and kinds.has(e.get("kind", "")):
			return e
	return {}


func _advance_tick() -> bool:
	var next_tick := ticks + 1
	var changes: Dictionary = {}
	for t in _timers:
		var every = int(t.get("every", 1))
		if every <= 0:
			every = 1
		if next_tick % every == 0:
			var name: String = t.get("var", "")
			if name == "":
				continue
			if t.get("mode", "toggle") == "toggle":
				changes[name] = not _truthy(changes.get(name, vars.get(name, false)))
			else:
				var value := _integer(changes.get(name, vars.get(name, 0)), "Il valore di %s" % name) + int(t.get("amount", 1))
				if not diagnostic.is_empty() or _checked_number(value) == null:
					return false
				changes[name] = value
	if not changes.is_empty() and not _can_emit():
		return false
	vars.merge(changes, true)
	ticks = next_tick
	if not changes.is_empty():
		_emit({"kind": "timer", "vars_changed": changes})
	return true


# ---------------------------------------------------------------------------
# Expressions
# ---------------------------------------------------------------------------
func _eval(node, scope: Dictionary, depth: int):
	if node == null or not _charge():
		return null
	var previous_token := _token
	_token = node.get("token", _token)
	if _active_expressions >= MAX_ACTIVE_EXPRESSIONS:
		_fail("Ci sono troppe espressioni o chiamate annidate.", "limit_expression_depth")
		_token = previous_token
		return null
	_active_expressions += 1
	var value = _eval_expression(node, scope, depth)
	_active_expressions -= 1
	_token = previous_token
	return value


func _eval_expression(node: Dictionary, scope: Dictionary, depth: int):
	match node.type:
		"literal":
			return node.value
		"variable":
			var n: String = node.name
			if scope.has(n):
				return scope[n]
			if vars.has(n):
				return vars[n]
			_fail("La variabile «%s» non esiste ancora. Assegna un valore con IMPOSTA." % n, "unknown_variable")
			return null
		"list":
			var arr: Array = []
			for it in node.items:
				arr.append(_eval(it, scope, depth))
				if not diagnostic.is_empty():
					return null
			return arr if _charge_value(arr) else null
		"unary":
			var v = _eval(node.value, scope, depth)
			if not diagnostic.is_empty():
				return null
			if node.op == "-":
				return _checked_number(-_num(v))
			if node.op == "not":
				return not _truthy(v)
			return v
		"binary":
			return _binary(node, scope, depth)
		"index":
			var target = _eval(node.target, scope, depth)
			var idx = _eval(node.index, scope, depth)
			if not diagnostic.is_empty():
				return null
			if target is Array or target is String or target is PackedStringArray:
				var i := _integer(idx, "L'indice")
				if not diagnostic.is_empty():
					return null
				var length: int = target.length() if target is String else target.size()
				if i < 0:
					i += length
				if i < 0 or i >= length:
					_fail("Indice %s fuori intervallo: ci sono %d elementi." % [str(idx), length], "index_out_of_bounds")
					return null
				return target[i]
			if target is Dictionary:
				return target.get(str(idx), null)
			_fail("Non posso usare le parentesi quadre su %s." % _describe(target))
			return null
		"property":
			var target2 = _eval(node.target, scope, depth)
			if not diagnostic.is_empty():
				return null
			if target2 is Dictionary:
				return target2.get(node.name, null)
			if target2 is Array and target2.size() >= 2:
				if node.name == "x":
					return target2[0]
				if node.name == "y":
					return target2[1]
			_fail("La proprietà «%s» non esiste su %s." % [node.name, _describe(target2)])
			return null
		"call_expr":
			return _call_function(node, scope, depth)
		_:
			_fail("Espressione non supportata: %s." % str(node.get("type", "?")))
			return null


func _binary(node: Dictionary, scope: Dictionary, depth: int):
	var a = _eval(node.left, scope, depth)
	if not diagnostic.is_empty():
		return null
	var op: String = node.op
	if op == "and":
		if not _truthy(a):
			return false
		return _truthy(_eval(node.right, scope, depth))
	if op == "or":
		if _truthy(a):
			return true
		return _truthy(_eval(node.right, scope, depth))
	var b = _eval(node.right, scope, depth)
	if not diagnostic.is_empty():
		return null
	match op:
		"+":
			if a is String and b is String or a is Array and b is Array:
				if not _charge_value(a) or not _charge_value(b):
					return null
				var joined = a + b
				return joined if _charge_value(joined) else null
			return _checked_number(_num(a) + _num(b))
		"-":
			return _checked_number(_num(a) - _num(b))
		"*":
			return _checked_number(_num(a) * _num(b))
		"/":
			var d = _num(b)
			if d == 0.0:
				_fail("Divisione per zero: controlla il denominatore.", "division_by_zero")
				return null
			return _checked_number(_num(a) / d)
		"%":
			var numerator := _integer(a, "Il dividendo")
			var d2 := _integer(b, "Il divisore")
			if not diagnostic.is_empty():
				return null
			if d2 == 0:
				_fail("Modulo per zero: controlla il divisore.", "division_by_zero")
				return null
			return numerator % d2
		"==":
			return _charge_value(a) and _charge_value(b) and _values_equal(a, b)
		"!=":
			return _charge_value(a) and _charge_value(b) and not _values_equal(a, b)
		"<":
			return _num(a) < _num(b)
		"<=":
			return _num(a) <= _num(b)
		">":
			return _num(a) > _num(b)
		">=":
			return _num(a) >= _num(b)
	_fail("Operatore sconosciuto: %s." % op)
	return null


func _call_function(node: Dictionary, scope: Dictionary, depth: int):
	var name: String = node.name
	var args: Array = []
	for a in node.args:
		args.append(_eval(a, scope, depth))
		if not diagnostic.is_empty():
			return null
	if _funcs.has(name):
		var fn: Dictionary = _funcs[name]
		if args.size() != fn.params.size():
			_fail("La funzione «%s» vuole %d valori, ne hai passati %d." % [name, fn.params.size(), args.size()], "invalid_arity")
			return null
		if not _charge(scope.size() + args.size()):
			return null
		var local = scope.duplicate()
		for i in range(fn.params.size()):
			local[fn.params[i]] = args[i]
		var flow: Dictionary = _exec_block(fn.body, local, depth + 1)
		if flow.get("error", false):
			return null
		return flow.get("value", null)
	match name:
		"lunghezza":
			if args.size() != 1:
				return _builtin_error("LUNGHEZZA vuole un solo valore.")
			if not (args[0] is Array or args[0] is String):
				return _builtin_error("LUNGHEZZA funziona su liste e testi.")
			return args[0].length() if args[0] is String else args[0].size()
		"ass", "abs":
			if args.size() != 1:
				return _builtin_error("ASS vuole un solo numero.")
			return abs(_num(args[0]))
		"min":
			if args.is_empty():
				return _builtin_error("MIN vuole almeno un numero.")
			var m = _num(args[0])
			for v in args:
				m = min(m, _num(v))
			return m
		"max":
			if args.is_empty():
				return _builtin_error("MAX vuole almeno un numero.")
			var m2 = _num(args[0])
			for v2 in args:
				m2 = max(m2, _num(v2))
			return m2
		"aggiungi":
			if args.size() != 2 or not (args[0] is Array):
				return _builtin_error("AGGIUNGI(lista, valore) vuole una lista e un valore.")
			if not _charge_value(args[0]) or not _charge_value(args[1]):
				return null
			# Copy before inserting: AGGIUNGI(lista, lista) cannot create a cycle.
			args[0].append(_copy_value(args[1]))
			if not _charge_value(args[0]):
				args[0].pop_back()
				return null
			return args[0]
		"estrai":
			if args.size() != 1 or not (args[0] is Array):
				return _builtin_error("ESTRAI(lista) vuole una lista.")
			if args[0].is_empty():
				return _builtin_error("ESTRAI non può svuotare una lista già vuota.")
			if not _charge(args[0].size()):
				return null
			return args[0].pop_front()
		"contiene":
			if args.size() != 2:
				return _builtin_error("CONTIENE(lista, valore) vuole due valori.")
			if not _charge_value(args[0]) or not _charge_value(args[1]):
				return null
			if args[0] is Array:
				return args[0].has(args[1])
			if args[0] is String:
				return args[0].contains(str(args[1]))
			return false
		"vuota":
			if args.size() != 1:
				return _builtin_error("VUOTA(lista) vuole un valore.")
			if args[0] is Array or args[0] is String:
				return args[0].is_empty()
			return false
		"arrotonda":
			if args.size() != 1:
				return _builtin_error("ARROTONDA vuole un numero.")
			return round(_num(args[0]))
		"scambia":
			if args.size() != 3 or not (args[0] is Array):
				return _builtin_error("SCAMBIA(lista, i, j) vuole una lista e due indici.")
			var arr2: Array = args[0]
			var i1 := _integer(args[1], "Il primo indice")
			var j1 := _integer(args[2], "Il secondo indice")
			if not diagnostic.is_empty():
				return null
			if i1 < 0 or j1 < 0 or i1 >= arr2.size() or j1 >= arr2.size():
				return _builtin_error("SCAMBIA: indice fuori intervallo.")
			var tmp = arr2[i1]
			arr2[i1] = arr2[j1]
			arr2[j1] = tmp
			return arr2
	_fail("Funzione sconosciuta: «%s»." % name)
	return null


func _builtin_error(message: String):
	_fail(message)
	return null


func _num(v) -> float:
	if v is bool:
		return 1.0 if v else 0.0
	if v is int or v is float:
		return float(v)
	_fail("Atteso un numero, trovato: %s." % _describe(v))
	return 0.0


func _checked_number(value):
	if not diagnostic.is_empty():
		return null
	if not is_finite(float(value)) or absf(float(value)) > MAX_EXACT_NUMBER:
		_fail("Il numero è troppo grande. Usa un valore più piccolo.", "limit_number")
		return null
	return value


func _integer(value, context: String) -> int:
	if not diagnostic.is_empty():
		return 0
	if (value is int or value is float) and _checked_number(value) != null:
		if value == floor(float(value)):
			return int(value)
	_fail("%s richiede un numero intero." % context, "invalid_integer")
	return 0


func _charge_value(value) -> bool:
	var weight := _value_weight(value, 0, MAX_VALUE_WEIGHT)
	if weight < 0:
		_fail("La lista o il testo è troppo grande o annidato. Usa valori più semplici.", "limit_value")
		return false
	return _charge(weight)


func _value_weight(value, depth: int, remaining: int) -> int:
	if depth > MAX_VALUE_DEPTH or remaining < 1:
		return -1
	if value is String:
		var weight := 1 + ceili(value.length() / 16.0)
		return weight if value.length() <= MAX_STRING_CHARS and weight <= remaining else -1
	var total := 1
	if value is Array or value is Dictionary or value is PackedStringArray:
		if value.size() > MAX_LIST_ITEMS:
			return -1
		for key in value:
			var item = value[key] if value is Dictionary else key
			var weight := _value_weight(item, depth + 1, remaining - total)
			if weight < 0:
				return -1
			total += weight
	return total


func _copy_value(value):
	if value is Array or value is Dictionary:
		return value.duplicate(true)
	return value


func _truthy(v) -> bool:
	if v == null:
		return false
	if v is bool:
		return v
	if v is int or v is float:
		return v != 0
	if v is String:
		return v != ""
	if v is Array:
		return not v.is_empty()
	return true


func _describe(v) -> String:
	if v == null:
		return "NULLO"
	if v is bool:
		return "VERO" if v else "FALSO"
	if v is float:
		return str(v)
	if v is Array:
		return "lista"
	if v is Dictionary:
		return "dizionario"
	return "«%s»" % str(v)


func _cell_text(c: Vector2i) -> String:
	return "(%d,%d)" % [c.x, c.y]


# ---------------------------------------------------------------------------
# Goal evaluation
# ---------------------------------------------------------------------------
func _evaluate_goal() -> void:
	var goal: Dictionary = mission.get("goal", {})
	checks.clear()
	failed_check = ""
	success = true
	if goal.has("reach"):
		var r = Vector2i(int(goal.reach[0]), int(goal.reach[1]))
		var ok = pos == r
		checks["reach"] = ok
		if not ok:
			success = false
			failed_check = "reach"
			if failure_reason == "":
				failure_reason = "Nilo è in %s, ma la meta è %s." % [_cell_text(pos), _cell_text(r)]
	if goal.has("collect_all"):
		var missing: Array = []
		for id in goal.collect_all:
			if not collected.has(id):
				missing.append(_entity_label(id))
		checks["collect_all"] = missing.is_empty()
		if not missing.is_empty():
			success = false
			if failed_check == "":
				failed_check = "collect_all"
				failure_reason = "Mancano ancora: %s." % ", ".join(missing)
	if goal.has("activate_all"):
		var missing2: Array = []
		for id in goal.activate_all:
			if not activated.has(id):
				missing2.append(_entity_label(id))
		checks["activate_all"] = missing2.is_empty()
		if not missing2.is_empty():
			success = false
			if failed_check == "":
				failed_check = "activate_all"
				failure_reason = "Confronta le targhe e controlla quale porta hai aperto." if goal.has("keep_inactive") \
					else "Meccanismi non attivati: %s." % ", ".join(missing2)
	if goal.has("keep_inactive"):
		var unopened := true
		for id in goal.keep_inactive:
			if activated.has(id):
				unopened = false
				break
		checks["keep_inactive"] = unopened
		if not unopened:
			if success:
				failed_check = "keep_inactive"
				failure_reason = "Hai aperto anche una porta che doveva rimanere chiusa."
			success = false
	if goal.has("photo_all"):
		var missing3: Array = []
		for id in goal.photo_all:
			if not photos.has(id):
				missing3.append(_entity_label(id))
		checks["photo_all"] = missing3.is_empty()
		if not missing3.is_empty():
			success = false
			if failed_check == "":
				failed_check = "photo_all"
				failure_reason = "Reperti non registrati: %s." % ", ".join(missing3)
	if goal.has("visit_order"):
		var order_ok = _order_present(goal.visit_order)
		checks["visit_order"] = order_ok
		if not order_ok:
			success = false
			if failed_check == "":
				failed_check = "visit_order"
				failure_reason = "Le tappe non sono state visitate nell'ordine richiesto."
	if goal.get("trace_closed", false):
		var closed = trace.size() >= 3 and int(trace[0][0]) == pos.x and int(trace[0][1]) == pos.y
		checks["trace_closed"] = closed
		if not closed:
			success = false
			if failed_check == "":
				failed_check = "trace_closed"
				failure_reason = "La traccia non è chiusa: torna al primo punto del disegno."
	if goal.has("square_side"):
		var is_square := _is_square_trace(int(goal.square_side))
		checks["square_side"] = is_square
		if not is_square:
			success = false
			if failed_check == "":
				failed_check = "square_side"
				failure_reason = "Controlla se la traccia ha quattro lati uguali e quattro angoli retti."
	if goal.has("vars"):
		for k in goal.vars:
			var ok2 = _values_equal(vars.get(k), goal.vars[k])
			checks["var_" + k] = ok2
			if not ok2:
				success = false
				if failed_check == "":
					failed_check = "var_" + k
					failure_reason = "La variabile «%s» vale %s, ma dovrebbe valere %s." % [k, _describe(vars.get(k)), _describe(goal.vars[k])]
	if goal.has("min_vars"):
		for k2 in goal.min_vars:
			var actual = vars.get(k2)
			var ok3 = (actual is int or actual is float) and actual >= goal.min_vars[k2]
			checks["min_" + k2] = ok3
			if not ok3:
				success = false
				if failed_check == "":
					failed_check = "min_" + k2
					failure_reason = "La variabile «%s» deve essere almeno %s." % [k2, str(goal.min_vars[k2])]
	if goal.has("event_counts"):
		for kind in goal.event_counts:
			var got = 0
			for ev in events:
				if ev.get("kind", "") == kind:
					got += 1
			var ok4 = got >= int(goal.event_counts[kind])
			checks["event_" + kind] = ok4
			if not ok4:
				success = false
				if failed_check == "":
					failed_check = "event_" + kind
					failure_reason = "L'evento «%s» è avvenuto %d volte, ne servono %d." % [kind, got, int(goal.event_counts[kind])]
	if not success and failure_reason == "":
		failure_reason = "Il programma è valido, ma l'obiettivo non è ancora soddisfatto."


func _is_square_trace(side: int) -> bool:
	if side < 1 or trace.size() != 4 * side + 1 or trace.front() != trace.back():
		return false
	var first := Vector2i(trace[0][0], trace[0][1])
	var direction := Vector2i(trace[1][0], trace[1][1]) - first
	if absi(direction.x) + absi(direction.y) != 1:
		return false
	var corner := Vector2i(trace[side][0], trace[side][1])
	var next := Vector2i(trace[side + 1][0], trace[side + 1][1]) - corner
	if absi(next.x) + absi(next.y) != 1 or direction.x * next.x + direction.y * next.y != 0:
		return false
	var directions := [direction, next, -direction, -next]
	var index := 1
	for leg in directions:
		for step in range(side):
			first += leg
			if Vector2i(trace[index][0], trace[index][1]) != first:
				return false
			index += 1
	return true


func _order_present(required: Array) -> bool:
	var idx = 0
	for p in visited:
		if idx >= required.size():
			break
		if int(p.x) == int(required[idx][0]) and int(p.y) == int(required[idx][1]):
			idx += 1
	return idx >= required.size()


func _entity_label(id: String) -> String:
	for e in entities:
		if e.get("id", "") == id:
			return e.get("label", id)
	return id


func _values_equal(a, b) -> bool:
	if a is int or a is float:
		if b is int or b is float:
			return abs(float(a) - float(b)) < 0.001
	if a is Array and b is Array:
		if a.size() != b.size():
			return false
		for i in range(a.size()):
			if not _values_equal(a[i], b[i]):
				return false
		return true
	if a is bool or b is bool:
		return _truthy(a) == _truthy(b)
	return a == b
