extends SceneTree

## Headless UI smoke test: builds every screen, runs a mission and exercises
## the block editor. Run with:
##   python3 tools/validation/run_godot_tests.py ui_smoke

var main: Node
var failures: Array[String] = []


func _initialize() -> void:
	if not preload("res://tests/test_sandbox.gd").is_isolated():
		quit(2)
		return
	call_deferred("_run")


func _run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	if not await _wait_screen("menu"):
		_finish()
		return

	for spec in [
		{"name": "worlds", "args": {}},
		{"name": "hub", "args": {"world_id": "giardino"}},
		{"name": "lab", "args": {}},
		{"name": "settings", "args": {}},
		{"name": "teacher", "args": {}},
		{"name": "credits", "args": {}},
	]:
		main.show_screen(str(spec.name), spec.args)
		if not await _wait_screen(spec.name):
			_finish()
			return
		_check(main.viewport.get_child_count() > 0 or spec.name in ["worlds", "settings", "teacher", "credits"], "screen %s has a stage" % spec.name)

	main.show_screen("mission", {"world_id": "giardino", "mission_id": "P1-01"})
	if not await _wait_screen("mission", "P1-01"):
		_finish()
		return
	var scr = main.current
	_check(scr != null and scr.mission_id == "P1-01", "mission loaded")
	if scr == null:
		_finish()
		return

	_check(scr.editor.is_graphic(), "P1-01 uses the graphic command tray")
	_check(not scr.editor._tabs.visible, "graphic missions hide the text tab")
	_check(not scr._right_open, "elementary mission starts with the help drawer closed")
	_check(scr.editor._palette.get_child_count() >= 7, "graphic tray exposes command tiles")
	scr.editor.blocks = []
	scr.editor._target = scr.editor.blocks
	scr.editor._rebuild()
	scr.editor._palette.get_child(0).pressed.emit()
	_check(scr.editor.blocks.size() == 1, "a command tile appends a block")
	_check(scr.editor.get_source() == "SINISTRA", "the first tile serialises SINISTRA")
	var field_open: float = scr.rig.safe_rect.size.x
	scr._toggle_left_panel()
	await process_frame
	_check(scr.rig.safe_rect.size.x > field_open, "collapsing the program drawer enlarges the field")
	scr._toggle_left_panel()
	await process_frame
	_check(absf(scr.rig.safe_rect.size.x - field_open) < 0.001, "reopening restores the field area")

	scr.editor._switch_tab("text")
	scr.editor.set_source("AVANTI 4")
	var game_state := root.get_node("GameState")
	scr._execute(false)
	scr._on_run()
	_check(scr.playback.playing and scr.playback.index == 0, "Play resumes a prepared run")
	scr._on_run()
	_check(not scr.playback.playing and scr.playback.index == 0, "Pause keeps the next event")
	_step_playback(scr)
	_check(bool(scr.result.get("success", false)), "P1-01 executes through the UI")
	_check(scr.playback.cells_moved == 4 and scr.result.steps == 1, "four cells and one instruction are counted separately")
	var attempts: int = game_state.progress_for("P1-01").attempts
	scr._replay(false)
	_step_playback(scr)
	_check(game_state.progress_for("P1-01").attempts == attempts, "replay does not record another attempt")
	scr.editor.set_source("@")
	scr._execute(false)
	_check(scr.playback.events.is_empty() and not scr.result.parse_error.is_empty(), "syntax error discards earlier playback")

	# Block editor round-trip.
	scr.editor._switch_tab("blocks")
	scr.editor.blocks = []
	scr.editor._target = scr.editor.blocks
	scr.editor._add_block("AVANTI")
	scr.editor._add_block("RIPETI")
	scr.editor._add_block("DESTRA")
	scr.editor._add_block("AVANTI")
	var serialized: String = scr.editor.get_source()
	_check(serialized.contains("RIPETI x3"), "block editor serialises loops")
	_check(serialized.contains("DESTRA"), "block editor serialises turns")

	# Graphic-only path: a child can finish INF-01 without ever seeing text.
	main.show_screen("mission", {"world_id": "savana", "mission_id": "INF-01"})
	if not await _wait_screen("mission", "INF-01"):
		_finish()
		return
	scr = main.current
	scr._set_text_field(true)
	_check(scr._field_state.text.contains("cella (0, 0)"), "text field exposes the initial cell")
	_check(_press_tile(scr.editor, "AVANTI"), "graphic tray exposes AVANTI")
	scr._execute(false)
	_step_playback(scr)
	_check(bool(scr.result.get("success", false)), "INF-01 succeeds with the graphic tray only")
	_check(scr._field_state.text.contains("cella (1, 0)"), "INF-01 can use the text field without 3D")

	main.show_screen("mission", {"world_id": "arcipelago", "mission_id": "S2-02"})
	if not await _wait_screen("mission", "S2-02"):
		_finish()
		return
	scr = main.current
	_check(scr._field_panel.visible and scr._field_state.text.contains("letture"), "data mission initially shows readings")
	scr.editor.set_source("IMPOSTA media = 10")
	scr._execute(false)
	_step_playback(scr)
	_check(scr.result.success, "constant is valid for this single sample")
	var average_attempts: int = game_state.progress_for("S2-02").attempts
	scr._hide_success()
	scr._show_transfer()
	var comparison := scr.get_child(scr.get_child_count() - 1) as AcceptDialog
	_check(comparison != null and comparison.dialog_text.count("Da rivedere") == 2, "transfer checks reject a hard-coded answer on both other samples")
	_check(game_state.progress_for("S2-02").attempts == average_attempts and scr.editor.get_source() == "IMPOSTA media = 10", "transfer checks leave progress and source untouched")
	if comparison != null:
		comparison.queue_free()

	main.show_screen("mission", {"world_id": "cittadella", "mission_id": "S1-01"})
	if not await _wait_screen("mission", "S1-01"):
		_finish()
		return
	scr = main.current
	scr.editor._switch_tab("text")
	scr.editor.set_source(str(scr.mission.get("reference_program", "")))
	scr._execute(false)
	_step_playback(scr)
	_check(bool(scr.result.get("success", false)), "S1-01 reference program succeeds")

	main.show_screen("mission", {"world_id": "isola", "mission_id": "P4-01"})
	if not await _wait_screen("mission", "P4-01"):
		_finish()
		return
	scr = main.current
	scr.editor._switch_tab("text")
	scr._set_text_field(true)
	scr.editor.set_source("IMPOSTA prova = 4\nVAI A (2,1)")
	scr._execute(false)
	scr._on_step()
	_check(not scr._debug_label.text.contains("prova ="), "debugger does not reveal a future assignment")
	scr._on_step()
	_check(scr._debug_label.text.contains("prova = 4"), "debugger shows the assignment after its event")
	_step_playback(scr)
	_check(bool(scr.result.get("success", false)), "P4-01 coordinate program succeeds")
	_check(scr._field_state.text.contains("cella (2, 1)"), "P4-01 exposes final coordinates in text")
	scr._hide_success()
	main.show_screen("mission", {"world_id": "isola", "mission_id": "missing"})
	_check(main.current == scr, "unknown mission never opens another mission")

	main.show_screen("hub", {"world_id": "giardino"})
	if await _wait_screen("hub"):
		var hub = main.current
		await process_frame
		var cards_rect: Rect2 = hub._mission_scroll.get_global_rect()
		_check(cards_rect.end.y <= root.get_visible_rect().end.y, "hub cards stay in the viewport when the recommendation is visible")
		hub._mission_cards["P1-09"].grab_focus()
		await process_frame
		hub._open_mission("P1-09")
		if await _wait_screen("mission", "P1-09"):
			main.current._return_to_hub()
			if await _wait_screen("hub"):
				await process_frame
				_check(root.gui_get_focus_owner() == main.current._mission_cards["P1-09"], "back returns to the selected mission card")
				_check(main.screen_layer.get_child_count() == 1 and main.viewport.get_child_count() == 1, "one screen and stage after returning")
	await _test_draft(game_state)
	await _test_classroom_assignment(game_state)
	await _test_lab_snapshot(game_state)

	_finish()


func _test_draft(game_state: Node) -> void:
	game_state.set_setting("remember_drafts", true)
	main.show_screen("mission", {"world_id": "giardino", "mission_id": "P1-01"})
	if not await _wait_screen("mission", "P1-01"):
		return
	main.current.editor.set_source("AVANTI 2")
	main.current._return_to_hub()
	if not await _wait_screen("hub"):
		return
	main.show_screen("mission", {"world_id": "giardino", "mission_id": "P1-01"})
	if await _wait_screen("mission", "P1-01"):
		_check(main.current.editor.get_source() == "AVANTI 2" and main.current.playback.events.is_empty(),
			"opt-in draft reopens without executing")


func _test_classroom_assignment(game_state: Node) -> void:
	const Activity = preload("res://scripts/core/classroom_activity.gd")
	var sheet := {"app": "ElephantCoding-attivita", "schema_version": 1,
		"title": "Scheda di prova", "target": [2, 1], "example": "VAI A (2,1)"}
	var invalid := sheet.duplicate(true)
	invalid.title = "Da rifiutare"
	invalid.example = "DESTRA"
	_check(not game_state.assign_classroom_activity(invalid), "teacher cannot assign an example that fails")
	_check(game_state.assign_classroom_activity(sheet), "teacher assigns a validated activity")
	game_state.load_state()
	_check(game_state.classroom_assignment().get("title") == sheet.title, "assignment survives reload")
	var dialog = load("res://scripts/ui/classroom_activity_dialog.gd").new()
	root.add_child(dialog)
	var exported := "user://scheda-test.json"
	dialog._file.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	dialog._file_selected(exported)
	dialog._title_edit.text = "Non importata"
	dialog._file.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialog._file_selected(exported)
	_check(dialog._title_edit.text == sheet.title and dialog._example.text == sheet.example,
		"classroom template survives export and import without profile fields")
	dialog.queue_free()
	main.show_screen("mission", {"mission_id": Activity.ID})
	if await _wait_screen("mission", Activity.ID):
		var practice = main.current
		practice.editor.set_source(sheet.example)
		practice._execute(false)
		_step_playback(practice)
		_check(practice.result.success and game_state.progress_for(Activity.ID).attempts == 0,
			"assigned activity is playable without changing curriculum progress")


func _test_lab_snapshot(game_state: Node) -> void:
	main.show_screen("lab")
	if not await _wait_screen("lab"):
		return
	var lab = main.current
	lab.editor.set_source("AVANTI")
	lab._on_run()
	lab.editor.set_source("DESTRA")
	_step_playback(lab)
	var original: Dictionary = game_state.current_profile()
	_check(not original.creations.is_empty() and original.creations.back().source == "AVANTI",
		"lab stores the submitted source even if the editor changes during replay")

	var count: int = original.creations.size()
	lab.editor.set_source("AVANTI 2")
	lab._on_run()
	_check(game_state.new_profile("Profilo di verifica"), "switches to a second synthetic profile")
	_step_playback(lab)
	_check(original.creations.size() == count and game_state.current_profile().creations.is_empty(),
		"changing profiles during a replay does not write to either profile")

	lab.editor.set_source("AVANTI 3")
	lab._on_run()
	main.show_screen("menu")
	if await _wait_screen("menu"):
		_check(game_state.current_profile().creations.is_empty(), "leaving before playback completes does not record a lab creation")


func _wait_screen(screen_name: String, mission_id := "") -> bool:
	var deadline := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < deadline:
		var current = main.current
		if current != null and main.current_name == screen_name:
			if mission_id.is_empty() or current.mission_id == mission_id:
				# Let queued screen/stage cleanup and layout finish.
				await process_frame
				_check(true, "screen %s exists" % screen_name)
				return true
		await process_frame
	_check(false, "screen %s %s did not open" % [screen_name, mission_id])
	return false


func _step_playback(screen) -> void:
	var limit := 200
	while not screen.playback.is_finished() and limit > 0:
		screen.playback.step()
		limit -= 1
	_check(screen.playback.is_finished(), "playback finished within the step budget")


## Presses the graphic command tile with the given caption.
func _press_tile(editor, caption: String) -> bool:
	for i in range(editor._palette.get_child_count()):
		var tile: Button = editor._palette.get_child(i)
		if tile.tooltip_text == caption:
			tile.pressed.emit()
			return true
	return false


func _check(condition: bool, label: String) -> void:
	if condition:
		print("  ok   ", label)
	else:
		failures.append(label)
		printerr("  FAIL ", label)


func _finish() -> void:
	print("\nUI SMOKE: %d failures" % failures.size())
	if failures.is_empty():
		quit(0)
	else:
		for f in failures:
			printerr(" - ", f)
		quit(1)
