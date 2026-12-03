extends SceneTree

## Headless test runner: validates all 90 missions, runs reference and failure programs.
## python3 tools/validation/run_godot_tests.py test_runner

const SimClass := preload("res://scripts/core/simulator.gd")

var failed := 0
var passed := 0
var failures: Array[String] = []


func _initialize() -> void:
	if not preload("res://tests/test_sandbox.gd").is_isolated():
		quit(2)
		return
	var missions := MissionRepository.missions()
	var worlds := MissionRepository.worlds()
	print("ElephantCoding test runner: ", missions.size(), " missions, ", worlds.size(), " worlds")
	if MissionRepository.data_root() != "res://data" or missions.size() < 90 or worlds.size() < 9:
		_fail("catalog", "expected the bundled catalog with at least 90 missions and 9 worlds")
	for mission in missions:
		_test_mission(mission, str(mission.id))
		for variant in mission.get("variants", []):
			var practice := MissionRepository.mission(mission.id, variant.id)
			_test_mission(practice, "%s/%s" % [mission.id, variant.id])
	_test_diagnostics()
	_test_evidence()
	print("\nPASS: ", passed, "  FAIL: ", failed)
	if failed > 0:
		for item in failures:
			printerr("  - ", item)
		quit(1)
	else:
		quit(0)


func _test_mission(m: Dictionary, file: String) -> void:
	var required := ["id", "world", "title", "grid", "spawn", "goal", "reference_program", "hints", "tests"]
	for k in required:
		if not m.has(k):
			_fail(file, "missing field " + k)
			return
	if m.hints.size() != 3:
		_fail(m.id, "expected 3 hints")
	var ref: String = m.reference_program
	var sim = SimClass.new()
	sim.setup(m)
	var res: Dictionary = sim.run(ref)
	if not res.success:
		_fail(m.id, "reference FAILED: " + str(res.failure_reason) + " | " + ref.replace("\n", " ; "))
	else:
		_passed()
	var second = SimClass.new()
	second.setup(m)
	var replay: Dictionary = second.run(ref)
	if replay.events == res.events and replay.state == res.state:
		_passed()
	else:
		_fail(m.id, "reference timeline or state changed between runs")
	for t in m.tests:
		var mm: Dictionary = m.duplicate(true)
		if t.has("override"):
			for key in t.override:
				mm[key] = t.override[key]
		var s2 = SimClass.new()
		s2.setup(mm)
		var r2: Dictionary = s2.run(t.program)
		if bool(r2.success) != bool(t.expect_success):
			_fail(m.id + "/" + t.name, "expected success=" + str(t.expect_success) + " got=" + str(r2.success) + " reason=" + str(r2.failure_reason))
		else:
			_passed()


func _test_diagnostics() -> void:
	var sim := SimClass.new()
	sim.setup({"spawn": {"cell": [0, 0], "heading": "E"}, "goal": {"reach": [1, 0]}})
	var cases := [
		["AVANTI 1\n@", "invalid_character", 2],
		["AVANTI 0.5", "invalid_integer", 1],
		["VAI A (4294967296,0)", "point_out_of_bounds", 1],
		["IMPOSTA n = 1 / 0\nAVANTI", "division_by_zero", 1],
		["IMPOSTA n = [1] + 1", "runtime_error", 1],
		["IMPOSTA c = \"ok\"[8]", "index_out_of_bounds", 1],
		["PROCEDURA p(a) { AVANTI }\np()", "invalid_arity", 2],
		["FINCHÉ VERO { }", "limit_iterations", 1],
		["ASPETTA 5001", "limit_ticks", 1],
		["RIPETI x2000 { DESTRA; SINISTRA; DESTRA }", "limit_events", 1],
		["#".repeat(DSLParser.MAX_SOURCE_CHARS + 1), "limit_source", 1],
	]
	for test in cases:
		var result: Dictionary = sim.run(test[0])
		var problem: Dictionary = result.diagnostic
		if result.success or problem.get("code") != test[1] or problem.get("line") != test[2] \
				or result.events.back().kind != "error" or result.events.size() > SimClass.MAX_EVENTS + 1 \
				or preload("res://scripts/core/mission_advice.gd").for_result(result).is_empty():
			_fail("DSL/" + test[1], "unexpected diagnostic or final event: " + str(problem))
		else:
			_passed()
	var recovered: Dictionary = sim.run("IMPOSTA c = \"ok\"[-1]\nAVANTI")
	if recovered.success and recovered.state.vars.get("c") == "k" and recovered.diagnostic.is_empty():
		_passed()
	else:
		_fail("DSL/recovery", "valid program failed after diagnostics: " + str(recovered.diagnostic))


func _test_evidence() -> void:
	const Evidence = preload("res://scripts/core/learning_evidence.gd")
	var ids := ["P1-01", "P1-02"]
	var now := 2000000000
	var history := {"P1-01": {"completed": true, "attempts": 2, "hints": 1}}
	if Evidence.suggest(ids, history, true, now).get("id") != "P1-02":
		_fail("evidence/legacy", "review must not infer the age of an old record")
	else:
		_passed()
	history["P1-01"]["last_success_epoch"] = now - Evidence.REVIEW_AFTER_SECONDS
	if Evidence.suggest(ids, history, false, now).get("id") != "P1-02" \
			or Evidence.suggest(ids, history, true, now).get("id") != "P1-01":
		_fail("evidence/consent", "a due review should be optional")
	else:
		_passed()


func _fail(id: String, msg: String) -> void:
	failed += 1
	failures.append(id + ": " + msg)


func _passed() -> void:
	passed += 1
