extends SceneTree

## Run with python3 tools/validation/run_godot_tests.py keyboard_editor_test.
## Use real GUI key events instead of invoking Button.pressed directly.

var _main: Node
var _failures := 0


func _initialize() -> void:
	if not preload("res://tests/test_sandbox.gd").is_isolated():
		quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	var settings: Dictionary = root.get_node("GameState").settings
	settings["voice"] = false
	settings["reduce_motion"] = true
	settings["free_worlds"] = true
	_main = load("res://scenes/main.tscn").instantiate()
	root.add_child(_main)

	if await _wait_screen("menu"):
		if _tab_to(func(b: Button): return b.text == "GIOCA", "main menu Play"):
			_key(KEY_ENTER)
			if await _wait_screen("worlds"):
				await _play_first_mission("giardino", "P1-01")

	_main.show_screen("worlds", {"world_id": "officina"})
	if await _wait_screen("worlds"):
		await _play_first_mission("officina", "P2-01")

	for world in MissionRepository.worlds():
		_main.show_screen("hub", {"world_id": world.id})
		if await _wait_screen("hub"):
			_check_hub_tab_order(_main.current.mission_ids())

	root.remove_child(_main)
	_main.queue_free()
	await _check_editor()
	print("KEYBOARD EDITOR: %d failures" % _failures)
	quit(0 if _failures == 0 else 1)


func _play_first_mission(world_id: String, mission_id: String) -> void:
	if not _tab_to(func(b: Button): return b.accessibility_name == "Entra nel mondo: " + str(MissionRepository.world(world_id).title), world_id):
		return
	_key(KEY_ENTER)
	if not await _wait_screen("hub"):
		return
	if not _tab_to(func(b: Button): return b.accessibility_name.begins_with(mission_id + " · "), mission_id):
		return
	_key(KEY_ENTER)
	if not await _wait_screen("mission"):
		return
	var screen = _main.current
	_check(screen.mission_id == mission_id, "keyboard opened " + mission_id)
	for i in range(4):
		if not _tab_to(func(b: Button): return b.accessibility_name == "AVANTI", "AVANTI tile"):
			return
		_key(KEY_ENTER)
	_check(screen.editor.get_source() == "AVANTI\nAVANTI\nAVANTI\nAVANTI", "built " + mission_id + " program using Enter")
	if _tab_to(func(b: Button): return b == screen._run_btn, "Run " + mission_id):
		_key(KEY_ENTER)
		_check(bool(screen.result.get("success", false)), "keyboard solved " + mission_id)


func _check_hub_tab_order(ids: Array) -> void:
	for id in ids:
		var b := root.gui_get_focus_owner() as Button
		_check(b != null and b.accessibility_name.begins_with(str(id) + " · "), "Tab reaches " + str(id))
		if id != ids.back():
			_key(KEY_TAB)
	if ids.size() > 1:
		_key(KEY_TAB, true)
		var b := root.gui_get_focus_owner() as Button
		_check(b != null and b.accessibility_name.begins_with(str(ids[-2]) + " · "), "Shift+Tab moves backwards")


func _check_editor() -> void:
	var editor := ProgramEditor.new()
	root.add_child(editor)
	editor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for id in ["P1-09", "P2-08"]:
		var mission := MissionRepository.mission(id)
		editor.set_mission(mission)
		var original := DSLParser.new().parse(str(mission.starter_program))
		_check(editor.current_tab == "blocks" and not editor.blocks.is_empty(), id + " has preloaded tiles")
		_check(original.ok and editor.blocks.size() == original.program.size(), id + " retains every starter statement")
		var starter := editor.get_source()
		var edit := "Cambia DESTRA in SINISTRA (tessera 2)" if id == "P1-09" else "Cambia SINISTRA in DESTRA (tessera 4)"
		if not _tab_to(func(b: Button): return b.accessibility_name == edit, edit):
			continue
		_key(KEY_ENTER)
		if id == "P2-08" and _tab_to(func(b: Button): return b.accessibility_name == "AVANTI", "append last tile"):
			_key(KEY_ENTER)
		var sim := CodingSimulator.new()
		sim.setup(mission)
		_check(sim.run(editor.get_source()).success, id + " can be solved by editing the preloaded tiles")
		if _tab_to(func(b: Button): return b.text == "Ripristina l’inizio", "restore preloaded tiles"):
			_key(KEY_ENTER)
			_check(editor.get_source() == starter, id + " restore recovers the original tiles")

	editor.set_mission({
		"id": "P1-test",
		"editor": "icons",
		"starter_program": "RIPETI x2 { AVANTI 2; DESTRA; SINISTRA }",
	})
	await process_frame
	if _tab_to(func(b: Button): return b.accessibility_name.begins_with("Aumenta AVANTI"), "nested counter"):
		_key(KEY_SPACE)
		_check(editor.get_source().contains("AVANTI 3"), "Space changes counter value")
		var focused := root.gui_get_focus_owner()
		_check(focused != null and focused.accessibility_name == "Aumenta AVANTI: 3", "counter keeps focus")
	if _tab_to(func(b: Button): return b.accessibility_name.begins_with("Sposta giù: AVANTI"), "nested reorder"):
		_key(KEY_ENTER)
		var focused := root.gui_get_focus_owner()
		_check(focused != null and focused.accessibility_name.begins_with("Sposta giù: AVANTI, posizione 2"), "reorder keeps focus on moved block")
		_check(editor.get_source().contains("DESTRA\n\tAVANTI 3"), "nested block moved down")
	if _tab_to(func(b: Button): return b.accessibility_name.begins_with("Elimina: AVANTI"), "nested delete"):
		_key(KEY_ENTER)
		var focused := root.gui_get_focus_owner()
		_check(focused != null and focused.accessibility_name.begins_with("Elimina: SINISTRA"), "deletion focuses adjacent block")
		_check(not editor.get_source().contains("AVANTI"), "nested block removed")
	if _tab_to(func(b: Button): return b == editor._undo_tiles, "undo last tile change"):
		_key(KEY_ENTER)
		_check(editor.get_source().contains("DESTRA\n\tAVANTI 3"), "undo restores only the deletion")

	var unsupported := "AVANTI\nRIPETI x2 { DESTRA; IMPOSTA variabile = 1 }\nSINISTRA"
	editor.set_source(unsupported)
	_check(editor.current_tab == "text" and editor.get_source() == unsupported, "unsupported nested AST keeps full source")
	var malformed := "AVANTI\nRIPETI x3 {"
	editor.set_source(malformed)
	_check(editor.current_tab == "text" and editor.get_source() == malformed, "invalid source is preserved without truncation")
	editor.queue_free()


func _key(code: Key, shift := false) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		event.shift_pressed = shift
		root.push_input(event, true)


func _tab_to(predicate: Callable, destination: String) -> bool:
	for i in range(100):
		var focus := root.gui_get_focus_owner() as Button
		if focus != null and predicate.call(focus):
			return true
		_key(KEY_TAB)
	_check(false, "Tab reaches " + destination)
	return false


func _wait_screen(screen_name: String) -> bool:
	var deadline := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < deadline:
		if _main.current != null and _main.current_name == screen_name:
			await process_frame
			return true
		await process_frame
	_check(false, "screen opened: " + screen_name)
	return false


func _check(ok: bool, label: String) -> void:
	if not ok:
		_failures += 1
		printerr("FAIL: ", label)
