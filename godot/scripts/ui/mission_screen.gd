extends AppScreen

## Mission view. The deterministic simulator decides the outcome; this screen
## projects it on the 3D stage, animates the event stream and shows goals,
## hints, variables and step-by-step playback.

var mission: Dictionary = {}
var world: Dictionary = {}
var mission_id := ""
var builder: WorldBuilder
var rig: CameraRig
var sim: CodingSimulator
var playback: Playback
var result: Dictionary = {}
var editor: ProgramEditor

var _touch_area: Control
var _top_bar: PanelContainer
var _left_panel: PanelContainer
var _right_panel: PanelContainer
var _left_toggle: Button
var _right_toggle: Button
var _right_icon: GameIcon
var _run_btn: Button
var _run_icon: GameIcon
var _run_label: Label
var _step_btn: Button
var _status: Label
var _status_icon: GameIcon
var _steps_label: Label
var _goal_box: VBoxContainer
var _hint_box: VBoxContainer
var _hint_button: Button
var _advice_button: Button
var _advice_label: Label
var _reflection: Label
var _debug_label: Label
var _camera_btn: Button
var _camera_label: Label
var _voice_btn: Button
var _voice_icon: GameIcon
var _zoom_buttons: Array[Button] = []
var _subtitle_panel: PanelContainer
var _subtitle_label: Label
var _subtitle_token := 0
var _success_dialog: AcceptDialog
var _hint_level := 0
var _press_pos := Vector2.ZERO
var _dragging := false
var _camera_mode := 0
var _graphic := false
var _left_open := true
var _right_open := true
var _left_width := 520.0
var _right_width := 340.0
var _goal_state := 0  # -1 failed, 0 pending, 1 complete
var _submitted_source := ""
var _pending_profile: Dictionary = {}
var _run_hint_level := 0
var _visible_variables: Dictionary = {}
var _visible_ticks := 0
var _field_button: Button
var _field_panel: PanelContainer
var _field_state: Label
var _field_is_text := false
var _editing_profile: Dictionary = {}
var _draft_baseline := ""
var _starter_source := ""
var _practice_only := false
var _custom_activity := false


func build() -> void:
	mission_id = str(args.get("mission_id", ""))
	var variant_id := str(args.get("variant_id", ""))
	_custom_activity = mission_id == preload("res://scripts/core/classroom_activity.gd").ID
	_practice_only = _custom_activity or not variant_id.is_empty()
	mission = app.find_mission(args)
	world = MissionRepository.world(str(mission.get("world", args.get("world_id", ""))))
	_camera_mode = maxi(0, ["fixed", "chase", "first"].find(str(GameState.get_setting("camera_mode", "fixed"))))
	_graphic = str(mission.get("editor", "text")) in ["icons", "beads"]
	_field_is_text = mission.get("presentation") == "data"
	_compute_widths()
	_apply_layout_defaults()
	_build_ui()
	_build_stage()
	if _field_is_text:
		_set_text_field(true)
	_update_layout()
	editor.set_mission(mission)
	_starter_source = editor.get_source()
	_editing_profile = GameState.current_profile()
	if not _practice_only and bool(GameState.get_setting("remember_drafts", false)):
		var draft = GameState.draft_for(mission_id)
		if draft is String:
			editor.set_source(draft)
	_draft_baseline = editor.get_source()
	_refresh_goals({}, false)
	_update_debug()
	_populate_hints()
	_set_status("Tocca un comando, poi GIOCA." if _graphic else "Pronto. Componi il programma e premi ESEGUI.", Palette.MUTED)
	var narration := str(mission.get("narration_line", mission.get("narrative", "")))
	Narration.subtitle.connect(_on_narration_subtitle)
	if narration != "":
		Narration.speak(mission_id.to_lower(), narration, 8.0)
	if not get_viewport().size_changed.is_connected(_on_viewport_resized):
		get_viewport().size_changed.connect(_on_viewport_resized)


func leave() -> void:
	if not _practice_only and bool(GameState.get_setting("remember_drafts", false)) and is_same(_editing_profile, GameState.current_profile()):
		var source := editor.get_source()
		if source != _draft_baseline and not GameState.remember_draft(mission_id, null if source == _starter_source else source):
			toast("La bozza non è stata salvata. " + GameState.storage_error, 5.0, Palette.CORAL)
	if playback != null:
		playback.discard()
	_pending_profile = {}
	_subtitle_token += 1
	if Narration.subtitle.is_connected(_on_narration_subtitle):
		Narration.subtitle.disconnect(_on_narration_subtitle)
	if get_viewport().size_changed.is_connected(_on_viewport_resized):
		get_viewport().size_changed.disconnect(_on_viewport_resized)
	Narration.stop()


# ---------------------------------------------------------------------------
# Stage
# ---------------------------------------------------------------------------
func _build_stage() -> void:
	builder = WorldBuilder.new()
	var out := builder.build_mission(mission)
	use_stage(out.root)
	rig = CameraRig.new()
	rig.name = "CameraRig"
	out.root.add_child(rig)
	var bounds: Rect2 = out.get("bounds", Rect2(-5, -4, 10, 8))
	if minf(bounds.size.x, bounds.size.y) <= 4.0:
		bounds = bounds.grow(0.65)
	rig.fov = 32.0
	rig.safe_rect = _safe_rect()
	rig.setup_for_bounds(bounds, builder.nilo)
	# set_mode snaps the chosen view straight away: assigning `mode` would leave
	# the first frame composed with the fixed-field frustum.
	rig.set_mode(_camera_mode)
	rig.zoom = 1.0
	rig.current = true
	if _field_is_text:
		app.viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_describe_field_state()


func _rebuild_stage() -> void:
	if playback != null:
		playback.builder = null
	_build_stage()
	if playback != null:
		playback.builder = builder


# ---------------------------------------------------------------------------
# UI
# ---------------------------------------------------------------------------
func _build_ui() -> void:
	_touch_area = Control.new()
	_touch_area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_touch_area.mouse_filter = Control.MOUSE_FILTER_STOP
	_touch_area.gui_input.connect(_on_stage_touch)
	add_child(_touch_area)

	_build_top_bar()
	_build_left_panel()
	_build_right_panel()
	_build_text_field()
	_build_subtitle()

	playback = Playback.new()
	playback.name = "Playback"
	playback.immediate_motion = bool(GameState.get_setting("reduce_motion", false))
	playback.speed = 3.0
	playback.event_applied.connect(_on_event)
	playback.finished.connect(_on_playback_finished)
	playback.state_changed.connect(_on_playback_state)
	add_child(playback)


func _build_top_bar() -> void:
	_top_bar = PanelContainer.new()
	_top_bar.add_theme_stylebox_override("panel", _bar_style())
	_top_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	add_child(_top_bar)

	var h := Palette.hbox(8)
	_top_bar.add_child(h)

	var back := Palette.icon_button("chevron_left", "MENU" if _custom_activity else "MONDO", Palette.CARD_LIGHT, 13, Vector2(116, 44), 18)
	back.tooltip_text = "Torna al menu" if _custom_activity else "Torna al mondo"
	back.pressed.connect(_return_to_hub)
	h.add_child(back)

	_left_toggle = Palette.icon_button("code", "", Palette.CARD_LIGHT, 13, Vector2(44, 44), 20)
	_left_toggle.pressed.connect(_toggle_left_panel)
	h.add_child(_left_toggle)

	var titles := Palette.vbox(0)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(titles)
	titles.add_child(Palette.label(mission_id + " · " + str(world.get("title", str(mission.get("world", "")))), 10, Palette.MUTED))
	var title := Palette.label(str(mission.get("title", "Missione")), 17, Palette.CREAM)
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.max_lines_visible = 1
	title.clip_text = true
	titles.add_child(title)

	_steps_label = Palette.label("passi 0", 12, Palette.MUTED)
	_steps_label.custom_minimum_size = Vector2(70, 0)
	_steps_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(_steps_label)

	_right_toggle = Palette.icon_button("target", "", Palette.CARD_LIGHT, 13, Vector2(44, 44), 20)
	_right_toggle.pressed.connect(_toggle_right_panel)
	h.add_child(_right_toggle)
	_right_icon = _find_icon(_right_toggle)

	_field_button = Palette.ghost_button("Campo testuale", 12)
	_field_button.pressed.connect(func(): _set_text_field(not _field_is_text))
	h.add_child(_field_button)

	_camera_btn = Palette.icon_button("view", "FISSA", Palette.CARD_LIGHT, 12, Vector2(118, 44), 18)
	_camera_btn.tooltip_text = "Cambia vista 3D"
	_camera_btn.pressed.connect(_cycle_camera)
	h.add_child(_camera_btn)
	_camera_label = _find_label(_camera_btn)
	_update_camera_button()

	var zoom_in := Palette.icon_button("zoom_in", "", Palette.CARD_LIGHT, 13, Vector2(44, 44), 20)
	zoom_in.tooltip_text = "Avvicina la vista"
	zoom_in.pressed.connect(func():
		if rig != null:
			rig.zoom_by(0.88))
	h.add_child(zoom_in)
	_zoom_buttons.append(zoom_in)
	var zoom_out := Palette.icon_button("zoom_out", "", Palette.CARD_LIGHT, 13, Vector2(44, 44), 20)
	zoom_out.tooltip_text = "Allontana la vista"
	zoom_out.pressed.connect(func():
		if rig != null:
			rig.zoom_by(1.14))
	h.add_child(zoom_out)
	_zoom_buttons.append(zoom_out)

	_voice_btn = Palette.icon_button("voice", "", Palette.CARD_LIGHT, 13, Vector2(44, 44), 20)
	_voice_btn.pressed.connect(func():
		var enabled := not bool(GameState.get_setting("voice", true))
		GameState.set_setting("voice", enabled)
		toast("Lettura " + ("consentita se è disponibile una voce" if enabled else "disattivata"), 2.4)
		_update_voice_button())
	h.add_child(_voice_btn)
	_voice_icon = _find_icon(_voice_btn)
	_update_voice_button()

	if bool(GameState.get_setting("show_solution", false)):
		var solution := Palette.icon_button("hint", "", Palette.CARD_LIGHT, 13, Vector2(44, 44), 20)
		solution.tooltip_text = "Carica la soluzione di riferimento"
		solution.pressed.connect(_show_solution)
		h.add_child(solution)


func _build_text_field() -> void:
	_field_panel = PanelContainer.new()
	var style := _panel_style()
	if mission.get("presentation") == "data":
		style.bg_color.a = 1.0
	_field_panel.add_theme_stylebox_override("panel", style)
	_field_panel.hide()
	add_child(_field_panel)
	var scroll := Palette.scroll()
	scroll.follow_focus = true
	_field_panel.add_child(scroll)
	var body := Palette.vbox(10)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	body.add_child(Palette.title("Dati e stato" if mission.get("presentation") == "data" else "Campo testuale", 22))
	_field_state = Palette.label("", 17, Palette.CREAM, true)
	_field_state.focus_mode = Control.FOCUS_ALL
	body.add_child(_field_state)
	var grid: Dictionary = mission.grid
	var lines := PackedStringArray()
	if mission.get("presentation") != "data":
		lines.append("Griglia: x da %d a %d, y da %d a %d." % [grid.min_x, grid.max_x, grid.min_y, grid.max_y])
	for item in _goal_items():
		lines.append(str(item.text))
	for cell in mission.get("obstacles", []):
		lines.append("Ostacolo in (%d, %d)." % [cell[0], cell[1]])
	for entity in mission.get("entities", []):
		lines.append("%s in (%d, %d)." % [entity.label, entity.cell[0], entity.cell[1]])
	var description := Palette.label("\n".join(lines), 15, Palette.CREAM, true)
	description.focus_mode = Control.FOCUS_ALL
	body.add_child(description)


func _set_text_field(enabled: bool) -> void:
	_field_is_text = enabled
	_field_panel.visible = enabled
	_touch_area.visible = not enabled
	_camera_btn.visible = not enabled
	_field_button.text = "Campo 3D" if enabled else "Campo testuale"
	app.viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED if enabled else SubViewport.UPDATE_ALWAYS
	_update_layout()
	if enabled:
		var event := {}
		if playback.index > 0:
			event = playback.events[playback.index - 1]
		_describe_field_state(event)
		_field_state.grab_focus()


func _describe_field_state(event := {}) -> void:
	if not _field_is_text:
		return
	if mission.get("presentation") == "data":
		var data: Dictionary = mission.get("initial_vars", {})
		var vars: Dictionary = _visible_variables if not result.is_empty() else data
		var lines := PackedStringArray(["Dati del problema"])
		for key in data:
			lines.append("%s = %s" % [key, str(data[key]).left(240)])
		if not result.is_empty() and result.get("parse_error", {}).is_empty():
			lines.append("\nValori durante l’esecuzione")
			for key in vars:
				if key not in data or vars[key] != data[key]:
					lines.append("%s = %s" % [key, str(vars[key]).left(240)])
			lines.append("Evento %d di %d" % [playback.index, playback.events.size()])
		_field_state.text = "\n".join(lines)
		return
	var cell: Array = event.get("pos", mission.spawn.cell)
	var headings := ["nord", "est", "sud", "ovest"]
	var direction := int(event.get("heading", CodingSimulator.DIR_NAMES.find(mission.spawn.heading)))
	var detail := str(event.get("message", ""))
	match str(event.get("kind", "")):
		"step": detail = "Nilo avanza di una cella."
		"turn": detail = "Nilo cambia direzione."
		"variable_change": detail = "Cambia il valore di %s." % event.name
		_:
			if detail.is_empty() and event.has("label"):
				detail = "Azione su %s." % event.label
	_field_state.text = "Nilo: cella (%d, %d), verso %s.\nCelle percorse: %d." % [
		cell[0], cell[1], headings[clampi(direction, 0, 3)], playback.cells_moved]
	if not detail.is_empty():
		_field_state.text += "\nUltimo evento: " + detail


func _editor_label(editor: String) -> String:
	return {
		"icons": "ICONE",
		"beads": "PERLE",
		"text": "TESTO",
		"structured": "STRUTTURATO",
		"coordinates": "COORDINATE",
		"pseudocode": "PSEUDOCODICE",
		"systems": "SISTEMI",
		"data": "DATI",
	}.get(editor, editor.to_upper())


func _build_left_panel() -> void:
	_left_panel = PanelContainer.new()
	_left_panel.add_theme_stylebox_override("panel", _panel_style())
	_left_panel.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	add_child(_left_panel)

	var box := Palette.vbox(6)
	_left_panel.add_child(box)

	var head := Palette.hbox(6)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(head)
	head.add_child(Palette.label("PROGRAMMA", 11, Palette.MUTED))
	var grow := Control.new()
	grow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(grow)
	head.add_child(Palette.label(_editor_label(str(mission.get("editor", "text"))), 10, Palette.PURPLE))
	var collapse := Palette.icon_button("chevron_left", "", Palette.CARD_LIGHT, 11, Vector2(34, 30), 15)
	collapse.tooltip_text = "Riduci il programma"
	collapse.pressed.connect(_toggle_left_panel)
	head.add_child(collapse)

	var instruction := str(mission.get("instruction", ""))
	if not instruction.is_empty():
		box.add_child(Palette.label(instruction, 20, Palette.CREAM, true))
		var reread := Palette.ghost_button("Rileggi la consegna", 14)
		reread.pressed.connect(func(): Narration.speak(mission_id.to_lower(), instruction, 8.0))
		box.add_child(reread)

	editor = ProgramEditor.new()
	editor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(editor)

	var actions := Palette.hbox(8)
	box.add_child(actions)
	_run_btn = Palette.button("", Palette.TEAL, 20)
	_run_btn.custom_minimum_size = Vector2(0, 62)
	_run_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_run_btn.pressed.connect(_on_run)
	actions.add_child(_run_btn)
	var run_row := Palette.hbox(10)
	run_row.alignment = BoxContainer.ALIGNMENT_CENTER
	run_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	run_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_run_btn.add_child(run_row)
	_run_icon = GameIcon.new("play", 26, Palette.INK)
	run_row.add_child(_run_icon)
	_run_label = Palette.label("GIOCA" if _graphic else "ESEGUI", 19, Palette.INK)
	_run_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	run_row.add_child(_run_label)

	_step_btn = Palette.icon_button("step", "PASSO", Palette.CARD_LIGHT, 15, Vector2(132, 62), 20)
	_step_btn.tooltip_text = "Esegui un solo passo"
	_step_btn.pressed.connect(_on_step)
	actions.add_child(_step_btn)
	var reset := Palette.icon_button("reset", "", Palette.CARD_LIGHT, 15, Vector2(62, 62), 22)
	reset.tooltip_text = "Ricomincia da capo"
	reset.pressed.connect(_on_reset)
	actions.add_child(reset)

	var status_row := Palette.hbox(6)
	box.add_child(status_row)
	_status_icon = GameIcon.new("hint", 16, Palette.MUTED)
	status_row.add_child(_status_icon)
	_status = Palette.label("", 13, Palette.MUTED)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size = Vector2(0, 34)
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_child(_status)


func _build_right_panel() -> void:
	_right_panel = PanelContainer.new()
	_right_panel.add_theme_stylebox_override("panel", _panel_style())
	_right_panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	add_child(_right_panel)

	var outer := Palette.vbox(4)
	_right_panel.add_child(outer)

	var head := Palette.hbox(6)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(head)
	head.add_child(Palette.label("OBIETTIVO E AIUTI", 11, Palette.MUTED))
	var grow := Control.new()
	grow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(grow)
	var collapse := Palette.icon_button("chevron_right", "", Palette.CARD_LIGHT, 11, Vector2(34, 30), 15)
	collapse.tooltip_text = "Riduci obiettivi e aiuti"
	collapse.pressed.connect(_toggle_right_panel)
	head.add_child(collapse)

	var scroll := Palette.scroll()
	outer.add_child(scroll)
	var box := Palette.vbox(8)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)

	box.add_child(Palette.label("OBIETTIVO", 10, Palette.MUTED))
	box.add_child(Palette.label(str(mission.get("coding_goal", mission.get("narrative", ""))), 13, Palette.CREAM, true))
	if _practice_only:
		box.add_child(Palette.label("Prova libera: non cambia i progressi della missione.", 13, Palette.MUTED, true))
	if _practice_only and not _custom_activity:
		var original := Palette.ghost_button("Torna all’esempio", 13)
		original.pressed.connect(func(): go_back("mission", {"world_id": mission.world, "mission_id": mission_id}))
		box.add_child(original)
	_goal_box = Palette.vbox(3)
	box.add_child(_goal_box)

	box.add_child(Palette.spacer(2))
	box.add_child(Palette.label("AIUTI", 10, Palette.MUTED))
	_hint_button = Palette.button("MOSTRA UN AIUTO", Palette.YELLOW, 14)
	_hint_button.custom_minimum_size = Vector2(0, 44)
	_hint_button.pressed.connect(_on_hint)
	box.add_child(_hint_button)
	_hint_box = Palette.vbox(3)
	box.add_child(_hint_box)
	_advice_button = Palette.ghost_button("Un controllo da provare", 13)
	_advice_button.hide()
	_advice_button.pressed.connect(func():
		_advice_label.text = preload("res://scripts/core/mission_advice.gd").for_result(result)
		_advice_label.show())
	box.add_child(_advice_button)
	_advice_label = Palette.label("", 14, Palette.CREAM, true)
	_advice_label.hide()
	box.add_child(_advice_label)

	if mission_id in ["P1-01", "P4-01"] and bool(GameState.get_setting("reflection_prompts", false)):
		_reflection = Palette.label("", 14, Palette.CREAM, true)
		box.add_child(_reflection)
		_update_reflection(false)

	box.add_child(Palette.spacer(2))
	box.add_child(Palette.label("DIAGNOSTICA", 10, Palette.MUTED))
	_debug_label = Palette.label("Nessuna esecuzione.", 12, Palette.MUTED, true)
	_debug_label.custom_minimum_size = Vector2(0, 54)
	box.add_child(_debug_label)


func _build_subtitle() -> void:
	_subtitle_panel = PanelContainer.new()
	var st := Palette.style(Color(0.04, 0.07, 0.12, 0.86), 12, Color(1, 1, 1, 0.08), 1)
	st.content_margin_left = 16
	st.content_margin_right = 16
	st.content_margin_top = 6
	st.content_margin_bottom = 6
	st.shadow_size = 4
	_subtitle_panel.add_theme_stylebox_override("panel", st)
	_subtitle_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_subtitle_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subtitle_panel.visible = false
	add_child(_subtitle_panel)
	_subtitle_label = Palette.label("", 15, Palette.CREAM, true)
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_subtitle_label.max_lines_visible = 2
	_subtitle_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_subtitle_panel.add_child(_subtitle_label)


# ---------------------------------------------------------------------------
# Responsive layout: the panels are drawers and the camera frames only the
# screen area they leave free, so the field is never hidden behind the UI.
# ---------------------------------------------------------------------------
func _screen_size() -> Vector2:
	var s := get_viewport_rect().size
	return s if s.x > 0 and s.y > 0 else Vector2(1600, 900)


func _compute_widths() -> void:
	var w := _screen_size().x
	_left_width = clampf(w * (0.33 if _graphic else 0.36), 340.0, 560.0)
	_right_width = clampf(w * 0.22, 260.0, 350.0)


func _apply_layout_defaults() -> void:
	var w := _screen_size().x
	_left_open = w >= 900.0
	_right_open = not _graphic and mission.get("presentation") != "data" and w >= 1180.0


func _toggle_left_panel() -> void:
	_left_open = not _left_open
	_update_layout()


func _toggle_right_panel() -> void:
	_right_open = not _right_open
	_update_layout()


func _update_layout() -> void:
	if _left_panel == null or _top_bar == null:
		return
	var s := _screen_size()
	var margin := 16.0
	var top := 82.0
	var bottom := -16.0

	_top_bar.offset_left = margin
	_top_bar.offset_right = -margin
	_top_bar.offset_top = 10
	_top_bar.offset_bottom = 72

	_left_panel.visible = _left_open
	_left_panel.offset_left = margin
	_left_panel.offset_right = margin + _left_width
	_left_panel.offset_top = top
	_left_panel.offset_bottom = bottom

	_right_panel.visible = _right_open
	_right_panel.offset_left = -(margin + _right_width)
	_right_panel.offset_right = -margin
	_right_panel.offset_top = top
	_right_panel.offset_bottom = bottom

	var left_gap := margin + (_left_width + 10.0 if _left_open else 0.0)
	var right_gap := margin + (_right_width + 10.0 if _right_open else 0.0)
	_subtitle_panel.offset_left = left_gap
	_subtitle_panel.offset_right = -right_gap
	_subtitle_panel.offset_top = -86
	_subtitle_panel.offset_bottom = -16

	for b in _zoom_buttons:
		b.visible = not _field_is_text and s.x >= 1060
	if _steps_label != null:
		_steps_label.visible = s.x >= 760
	_update_panel_toggles()
	_update_safe_rect()


func _safe_rect() -> Rect2:
	var s := _screen_size()
	var margin := 16.0
	var left := margin + (_left_width + 10.0 if _left_open else 0.0)
	var right := margin + (_right_width + 10.0 if _right_open else 0.0)
	var top := 80.0
	var bottom := 150.0 if (_subtitle_panel != null and _subtitle_panel.visible) else 92.0
	var width := maxf(0.2, (s.x - left - right) / s.x)
	var height := maxf(0.2, (s.y - top - bottom) / s.y)
	return Rect2(left / s.x, top / s.y, width, height)


func _update_safe_rect() -> void:
	var safe := _safe_rect()
	if rig != null:
		rig.safe_rect = safe
	if _field_panel != null:
		_field_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_field_panel.position = safe.position * _screen_size()
		_field_panel.size = safe.size * _screen_size()


func _update_panel_toggles() -> void:
	if _left_toggle != null:
		_left_toggle.add_theme_stylebox_override("normal", _toggle_style(_left_open))
		_left_toggle.tooltip_text = "Nascondi il programma" if _left_open else "Mostra il programma"
	if _right_toggle != null:
		_right_toggle.add_theme_stylebox_override("normal", _toggle_style(_right_open))
		_right_toggle.tooltip_text = "Nascondi obiettivi e aiuti" if _right_open else "Mostra obiettivi e aiuti"
	if _right_icon != null:
		var tint := Palette.CREAM
		if _goal_state == 1:
			tint = Palette.GREEN
		elif _goal_state == -1:
			tint = Palette.CORAL
		_right_icon.set_icon("target", tint)


func _update_voice_button() -> void:
	var enabled := bool(GameState.get_setting("voice", true))
	if _voice_icon != null:
		_voice_icon.set_icon("voice", Palette.GREEN if enabled else Palette.MUTED)
	if _voice_btn != null:
		_voice_btn.tooltip_text = "Voce attiva" if enabled else "Voce disattivata"


func _on_viewport_resized() -> void:
	_compute_widths()
	# On narrow windows the drawers would cover the field: close them first.
	var w := _screen_size().x
	if w < 900.0:
		_left_open = false
	if w < 1180.0:
		_right_open = false
	_update_layout()


func _panel_style() -> StyleBoxFlat:
	var st := Palette.style(Color(0.06, 0.10, 0.17, 0.94), 18, Color(1, 1, 1, 0.10), 1)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 10
	st.content_margin_bottom = 10
	st.shadow_size = 6
	return st


func _bar_style() -> StyleBoxFlat:
	var st := Palette.style(Color(0.06, 0.10, 0.17, 0.92), 16, Color(1, 1, 1, 0.10), 1)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 6
	st.content_margin_bottom = 6
	st.shadow_size = 4
	return st


func _toggle_style(active: bool) -> StyleBoxFlat:
	var st := Palette.style(Palette.PURPLE if active else Palette.CARD_LIGHT, 12, Palette.PURPLE.lightened(0.25) if active else Color(1, 1, 1, 0.14), 1)
	st.content_margin_left = 6
	st.content_margin_right = 6
	st.content_margin_top = 6
	st.content_margin_bottom = 6
	st.shadow_size = 0
	return st


func _find_icon(node: Node) -> GameIcon:
	for c in node.get_children():
		if c is GameIcon:
			return c
		var found := _find_icon(c)
		if found != null:
			return found
	return null


func _find_label(node: Node) -> Label:
	for c in node.get_children():
		if c is Label:
			return c
		var found := _find_label(c)
		if found != null:
			return found
	return null


func _show_subtitle(text: String) -> void:
	if _subtitle_panel == null:
		return
	_subtitle_label.text = text
	_subtitle_panel.visible = text != ""
	# The subtitle occupies the bottom strip: reserve it only while visible so
	# the field can grow back as soon as the narration ends.
	_update_safe_rect()


# ---------------------------------------------------------------------------
# Execution
# ---------------------------------------------------------------------------
func _on_run() -> void:
	if playback == null:
		return
	if playback.playing:
		playback.pause()
		return
	if not playback.is_finished():
		playback.play()
		_set_status("Riprendo l'esecuzione…", Palette.CREAM)
		return
	if _can_replay():
		_replay(true)
		return
	_execute(true)


func _on_step() -> void:
	if playback == null:
		return
	if playback.is_finished():
		if _can_replay():
			_replay(false)
		else:
			_execute(false)
	playback.step()


func _can_replay() -> bool:
	return not playback.events.is_empty() and _submitted_source == editor.get_source()


func _replay(auto_play: bool) -> void:
	_hide_success()
	_pending_profile = {}
	_start_presentation(auto_play)


func _execute(auto_play: bool) -> void:
	_hide_success()
	_advice_button.hide()
	_advice_label.hide()
	_update_reflection(false)
	playback.discard()
	_pending_profile = {}
	result = {}
	var source := editor.get_source()
	if source.strip_edges().is_empty():
		_rebuild_stage()
		_refresh_goals({}, false)
		_update_debug()
		toast("Tocca almeno un comando per Nilo." if _graphic else "Scrivi almeno un comando per Nilo.", 3.0, Palette.YELLOW)
		_set_status("Il programma è vuoto.", Palette.YELLOW)
		return
	editor.clear_error()
	sim = CodingSimulator.new()
	sim.setup(mission)
	result = sim.run(source)
	_submitted_source = source
	if not result.parse_error.is_empty():
		_rebuild_stage()
		_refresh_goals({}, false)
		_update_debug()
		var line := int(result.parse_error.get("line", 0))
		editor.show_error_line(line, str(result.parse_error.get("message", "Errore di sintassi.")))
		_set_status("Errore di sintassi alla riga %d." % line, Palette.CORAL)
		_advice_button.show()
		Narration.speak("errore", "C'è un errore alla riga %d. Controlla il comando e riprova." % line, 4.0)
		return
	_pending_profile = {} if _practice_only else GameState.current_profile()
	_run_hint_level = _hint_level
	_start_presentation(auto_play)


func _start_presentation(auto_play: bool) -> void:
	_advice_button.hide()
	_advice_label.hide()
	_visible_variables = mission.get("initial_vars", {}).duplicate(true)
	_visible_variables.merge(mission.get("sensors", {}), true)
	_visible_ticks = 0
	_rebuild_stage()
	_refresh_goals({}, false)
	var events: Array = result.get("events", [])
	playback.load_events(events, builder)
	_update_debug()
	_set_status("Programma pronto: osserva Nilo.", Palette.CREAM)
	if auto_play:
		playback.play()
	else:
		_set_run_button("play", "CONTINUA")
	if events.is_empty():
		_on_playback_finished()


func _on_reset() -> void:
	_hide_success()
	_advice_button.hide()
	_advice_label.hide()
	_update_reflection(false)
	result = {}
	_pending_profile = {}
	if playback != null:
		playback.discard()
	_rebuild_stage()
	editor.clear_error()
	_refresh_goals({}, false)
	_update_debug()
	_set_status("Tocca un comando, poi GIOCA." if _graphic else "Pronto. Componi il programma e premi ESEGUI.", Palette.MUTED)
	_set_run_button("play", "GIOCA" if _graphic else "ESEGUI")


func _on_playback_state(playing: bool, index: int, total: int) -> void:
	if _run_btn != null:
		if playing:
			_set_run_button("pausa", "PAUSA")
		elif index >= total and total > 0:
			_set_run_button("ripeti", "RIVEDI")
		else:
			_set_run_button("play", "CONTINUA" if index > 0 else ("GIOCA" if _graphic else "ESEGUI"))
	if _steps_label != null:
		_steps_label.text = "celle %d" % playback.cells_moved


func _on_playback_finished() -> void:
	if result.is_empty():
		return
	var steps := int(result.get("steps", 0))
	var success := bool(result.get("success", false))
	_update_reflection(true)
	_refresh_goals(result.get("checks", {}), true)
	_update_debug()
	var can_store := not _pending_profile.is_empty() and is_same(_pending_profile, GameState.current_profile())
	_pending_profile = {}
	if can_store and not GameState.record_attempt(mission_id, success, steps, _run_hint_level, mission_id):
		toast("Il tentativo non è stato salvato. " + GameState.storage_error, 5.0, Palette.CORAL)
	if success:
		editor.mark_success()
		_set_status("Missione compiuta! Celle percorse: %d." % playback.cells_moved, Palette.GREEN)
		_set_run_button("ripeti", "RIVEDI")
		if builder != null and builder.nilo != null and not playback.immediate_motion:
			builder.nilo.celebrate()
		Narration.speak(mission_id.to_lower() + "_ok", str(mission.get("success_text", "Missione compiuta!")), 6.0)
		_show_success(steps)
	else:
		_advice_button.show()
		var reason := str(result.get("failure_reason", "Obiettivo non raggiunto."))
		_set_status(reason, Palette.CORAL)
		toast(reason, 5.0, Palette.CORAL)
		_set_run_button("reset", "RIPROVA")
		var evs: Array = result.get("events", [])
		if not evs.is_empty() and str(evs[-1].get("kind", "")) == "error":
			var msg := str(evs[-1].get("message", ""))
			if msg != "":
				Narration.speak("errore", msg, 5.0)


func _on_event(ev: Dictionary) -> void:
	var kind := str(ev.get("kind", ""))
	_visible_ticks = int(ev.get("tick", _visible_ticks))
	_visible_variables.merge(ev.get("vars_changed", {}), true)
	if kind == "variable_change":
		_visible_variables[str(ev.get("name", ""))] = ev.get("value")
	elif kind == "no_effect":
		var msg := str(ev.get("message", ""))
		if msg != "":
			_set_status(msg, Palette.YELLOW)
	_describe_field_state(ev)
	_update_debug()


# ---------------------------------------------------------------------------
# Goals, hints, debug
# ---------------------------------------------------------------------------
func _update_reflection(finished: bool) -> void:
	if _reflection == null:
		return
	if mission_id == "P1-01":
		_reflection.text = "Prevedi: dove si fermerà Nilo? Poi prova il programma." if not finished \
			else "Spiega: quale tessera ti dice quante celle percorre? Cambiala e prova ancora."
	else:
		_reflection.text = "Prevedi: in quale cella arriverà Nilo? Poi verifica usando Passo." if not finished \
			else "Spiega: quale coordinata cambia per prima? Modifica un valore e confronta i percorsi."


func _refresh_goals(checks: Dictionary, has_result: bool) -> void:
	if _goal_box == null:
		return
	for c in _goal_box.get_children():
		c.queue_free()
	var items := _goal_items()
	if items.is_empty():
		_goal_state = 0
		_goal_box.add_child(Palette.label("Esplora liberamente: non ci sono vincoli.", 13, Palette.MUTED, true))
		_update_panel_toggles()
		return
	var total := 0
	var passed := 0
	for item in items:
		var key := str(item.get("key", ""))
		var has_key := checks.has(key)
		var ok := bool(checks.get(key, false)) if has_key else false
		total += 1
		if has_result and has_key and ok:
			passed += 1
		var glyph := "target"
		var color := Palette.MUTED
		if has_result and has_key:
			glyph = "check" if ok else "cross"
			color = Palette.GREEN if ok else Palette.CORAL
		var row := Palette.hbox(8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var g := GameIcon.new(glyph, 16.0, color)
		g.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(g)
		var t := Palette.label(str(item.get("text", "")), 13, color if has_result else Palette.CREAM, true)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(t)
		_goal_box.add_child(row)
	_goal_state = 1 if has_result and passed >= total else (-1 if has_result else 0)
	_update_panel_toggles()


func _goal_items() -> Array:
	var items: Array = []
	var goal: Dictionary = mission.get("goal", {})
	if goal.has("reach"):
		items.append({"key": "reach", "text": "Raggiungi la cella (%d, %d)" % [int(goal.reach[0]), int(goal.reach[1])]})
	if goal.has("collect_all"):
		items.append({"key": "collect_all", "text": "Raccogli: " + _labels_for(goal.collect_all)})
	if goal.has("keep_inactive"):
		items.append({"key": "activate_all", "text": "Apri la porta con il numero più grande."})
		items.append({"key": "keep_inactive", "text": "Lascia chiusa l’altra porta."})
	elif goal.has("activate_all"):
		items.append({"key": "activate_all", "text": "Attiva: " + _labels_for(goal.activate_all)})
	if goal.has("photo_all"):
		items.append({"key": "photo_all", "text": "Fotografa: " + _labels_for(goal.photo_all)})
	if goal.has("visit_order"):
		items.append({"key": "visit_order", "text": "Visita le tappe nell'ordine indicato"})
	if goal.get("trace_closed", false):
		items.append({"key": "trace_closed", "text": "Chiudi la traccia tornando al punto iniziale"})
	if goal.has("square_side"):
		items.append({"key": "square_side", "text": "Disegna un quadrato con lati di %d celle" % int(goal.square_side)})
	if goal.get("vars") is Dictionary:
		for k in goal.vars:
			var text := "Calcola «%s» dai dati." % str(k) if mission.get("presentation") == "data" \
				else "La variabile «%s» deve valere %s" % [str(k), str(goal.vars[k])]
			items.append({"key": "var_" + str(k), "text": text})
	if goal.get("min_vars") is Dictionary:
		for k in goal.min_vars:
			items.append({"key": "min_" + str(k), "text": "La variabile «%s» deve essere almeno %s" % [str(k), str(goal.min_vars[k])]})
	if goal.get("event_counts") is Dictionary:
		for kind in goal.event_counts:
			items.append({"key": "event_" + str(kind), "text": "Almeno %d eventi «%s»" % [int(goal.event_counts[kind]), str(kind)]})
	return items


func _labels_for(ids: Array) -> String:
	var names: Array = []
	var counts: Dictionary = {}
	for id in ids:
		var found := str(id)
		for e in mission.get("entities", []):
			if str(e.get("id", "")) == str(id):
				found = str(e.get("label", id))
				break
		names.append(found)
		counts[found] = int(counts.get(found, 0)) + 1
	if counts.size() == 1:
		var only := str(counts.keys()[0])
		var n := int(counts[only])
		return ("%d × " % n) + only
	return ", ".join(names)


func _populate_hints() -> void:
	for c in _hint_box.get_children():
		c.queue_free()
	_hint_level = 0
	_update_hint_button()


func _on_hint() -> void:
	var hints: Array = mission.get("hints", [])
	if _hint_level >= hints.size():
		toast("Hai già visto tutti gli aiuti di questa missione.", 3.0, Palette.MUTED)
		return
	var hint: Dictionary = hints[_hint_level]
	_hint_level += 1
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Palette.style(Color(1, 1, 1, 0.06), 10))
	var l := Palette.label(str(hint.get("text", "")), 13, Palette.CREAM, true)
	panel.add_child(l)
	_hint_box.add_child(panel)
	Narration.speak("%s_hint%d" % [mission_id.to_lower(), _hint_level], str(hint.get("text", "")), 6.0)
	_update_hint_button()


func _update_hint_button() -> void:
	if _hint_button == null:
		return
	var total: int = mission.get("hints", []).size()
	var left := maxi(0, total - _hint_level)
	_hint_button.text = "MOSTRA UN AIUTO (%d)" % left if left > 0 else "AIUTI ESAURITI"
	_hint_button.disabled = left <= 0


func _update_debug() -> void:
	if _debug_label == null:
		return
	if result.is_empty() or not result.get("parse_error", {}).is_empty():
		_debug_label.text = "Nessuna esecuzione. Premi %s per vedere le variabili." % ("GIOCA" if _graphic else "ESEGUI")
		return
	var vars: Dictionary = result.state.vars if playback.is_finished() else _visible_variables
	var lines: Array = []
	var count := 0
	for k in vars:
		if count >= 9:
			lines.append("…")
			break
		var value := str(vars[k])
		lines.append("%s = %s" % [str(k), value.left(96) + "…" if value.length() > 96 else value])
		count += 1
	if playback.is_finished():
		lines.append("Istruzioni eseguite: %d · Tick: %d" % [int(result.get("steps", 0)), int(result.get("ticks", 0))])
	else:
		lines.append("Evento: %d di %d · Tick: %d" % [playback.index, playback.events.size(), _visible_ticks])
	_debug_label.text = "\n".join(lines)


func _show_solution() -> void:
	var ref := str(mission.get("reference_program", ""))
	if ref.is_empty():
		toast("Questa missione non ha una soluzione di riferimento.", 3.0, Palette.MUTED)
		return
	editor.set_source(ref)
	_set_status("Soluzione caricata nell'editor. Premi %s per provarla." % ("GIOCA" if _graphic else "ESEGUI"), Palette.YELLOW)


# ---------------------------------------------------------------------------
# Success overlay
# ---------------------------------------------------------------------------
func _show_success(steps: int) -> void:
	_hide_success()
	var dialog := AcceptDialog.new()
	_success_dialog = dialog
	dialog.title = "Missione compiuta!"
	dialog.exclusive = true
	dialog.ok_button_text = "Torna al programma"
	dialog.dialog_autowrap = true
	dialog.dialog_text = "%s\n\nCelle percorse: %d · Istruzioni eseguite: %d" % [
		str(mission.get("success_text", "")), playback.cells_moved, steps]
	var bonus := str(mission.get("extension", ""))
	if bonus != "":
		dialog.dialog_text += "\n\nProva anche: " + bonus
	var next_id := _next_mission_id()
	dialog.add_button("Rivedi", true, "replay")
	if not _practice_only and not next_id.is_empty():
		dialog.add_button("Prossima", true, "next")
	if not mission.get("variants", []).is_empty():
		dialog.add_button("Prova una variante", true, "practice")
	if mission.get("tests", []).any(func(test): return test.has("transfer_label")):
		dialog.add_button("Prova altri dati", true, "transfer")
	dialog.custom_action.connect(_on_success_action.bind(next_id))
	dialog.confirmed.connect(_hide_success)
	dialog.canceled.connect(_hide_success)
	add_child(dialog)
	dialog.popup_centered(Vector2i(610, 245))


func _on_success_action(action: StringName, next_id: String) -> void:
	_hide_success()
	match action:
		&"replay": _replay(true)
		&"next": go("mission", {"world_id": mission.world, "mission_id": next_id})
		&"practice": go("mission", {"world_id": mission.world, "mission_id": mission_id, "variant_id": mission.variants[0].id})
		&"transfer": _show_transfer()


func _show_transfer() -> void:
	var lines := PackedStringArray(["Lo stesso programma, con dati diversi:"])
	for test in mission.get("tests", []):
		if not test.has("transfer_label"):
			continue
		var test_mission := mission.duplicate(true)
		test_mission.merge(test.override, true)
		var trial := CodingSimulator.new()
		trial.setup(test_mission)
		var outcome := trial.run(_submitted_source)
		var status := "Riuscito" if outcome.success else "Da rivedere"
		if str(outcome.get("diagnostic", {}).get("code", "")).begins_with("limit_"):
			status = "Prova non conclusa"
		lines.append("%s · %s" % [test.transfer_label, status])
	lines.append("L’esito della missione originale non cambia.")
	var dialog := AcceptDialog.new()
	dialog.title = "Prova con altri dati"
	dialog.dialog_autowrap = true
	dialog.dialog_text = "\n\n".join(lines)
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(610, 245))


func _hide_success() -> void:
	if _success_dialog == null:
		return
	_success_dialog.hide()
	_success_dialog.queue_free()
	_success_dialog = null
	_run_btn.grab_focus()


func _next_mission_id() -> String:
	var ids := MissionRepository.mission_ids(str(mission.get("world", "")))
	var index := ids.find(mission_id)
	if index >= 0 and index + 1 < ids.size():
		return str(ids[index + 1])
	return ""


func _return_to_hub() -> void:
	if _custom_activity:
		go_back("menu")
		return
	go_back("hub", {"world_id": str(mission.get("world", "")), "focus_mission_id": mission_id})


# ---------------------------------------------------------------------------
# Camera and input
# ---------------------------------------------------------------------------
func _cycle_camera() -> void:
	if rig == null:
		return
	_camera_mode = rig.cycle_mode()
	_update_camera_button()
	var names := ["fixed", "chase", "first"]
	GameState.set_setting("camera_mode", names[_camera_mode])
	toast("Vista: " + rig.cycle_name(), 1.5, Palette.CREAM)


func _update_camera_button() -> void:
	if _camera_btn == null:
		return
	var short := ["FISSA", "SEGUI", "1ª"]
	if _camera_label != null:
		_camera_label.text = short[clampi(_camera_mode, 0, 2)]
	_camera_btn.tooltip_text = "Vista: " + ["campo fisso", "inseguimento 3D", "prima persona"][clampi(_camera_mode, 0, 2)]


func _set_run_button(icon_name: String, text: String) -> void:
	if _run_label != null:
		_run_label.text = text
	if _run_icon != null:
		_run_icon.set_icon(icon_name)


func _on_stage_touch(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and rig != null:
			rig.zoom_by(0.92)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and rig != null:
			rig.zoom_by(1.08)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_press_pos = event.position
				_dragging = true
			else:
				_dragging = false
	elif event is InputEventMouseMotion and _dragging and rig != null:
		rig.orbit_by(event.relative.x, event.relative.y)
	elif event is InputEventScreenTouch:
		_press_pos = event.position
	elif event is InputEventScreenDrag and rig != null:
		rig.orbit_by(event.relative.x, event.relative.y)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				_camera_mode = 0
				if rig != null:
					rig.set_mode(0)
				_update_camera_button()
			KEY_2:
				_camera_mode = 1
				if rig != null:
					rig.set_mode(1)
				_update_camera_button()
			KEY_3:
				_camera_mode = 2
				if rig != null:
					rig.set_mode(2)
				_update_camera_button()
			KEY_F5:
				_on_run()
			KEY_F6:
				_on_step()
			KEY_F7:
				_on_reset()
			KEY_ESCAPE:
				_return_to_hub()


func _on_narration_subtitle(text: String, seconds: float) -> void:
	_show_subtitle(text)
	# Subtitles clear themselves so the bottom strip (and the field it reserves)
	# is freed as soon as the line has been read.
	_subtitle_token += 1
	var token := _subtitle_token
	var hold := maxf(4.0, seconds)
	get_tree().create_timer(hold).timeout.connect(func():
		if token != _subtitle_token or not is_inside_tree():
			return
		_show_subtitle(""))


func _set_status(text: String, color: Color) -> void:
	if _status == null:
		return
	_status.text = text
	_status.add_theme_color_override("font_color", color)
	if _status_icon != null:
		var glyph := "hint"
		if color == Palette.GREEN:
			glyph = "check"
		elif color == Palette.CORAL:
			glyph = "cross"
		_status_icon.set_icon(glyph, color)
