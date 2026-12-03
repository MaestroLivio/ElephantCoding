extends Control

## Application shell: owns the shared 3D viewport, the UI layer, the screen
## router and global services (settings, profiles, narration).

const SCREEN_SCRIPTS := {
	"menu": preload("res://scripts/ui/menu_screen.gd"),
	"worlds": preload("res://scripts/ui/world_select_screen.gd"),
	"hub": preload("res://scripts/ui/hub_screen.gd"),
	"mission": preload("res://scripts/ui/mission_screen.gd"),
	"lab": preload("res://scripts/ui/lab_screen.gd"),
	"settings": preload("res://scripts/ui/settings_screen.gd"),
	"teacher": preload("res://scripts/ui/teacher_screen.gd"),
	"credits": preload("res://scripts/ui/credits_screen.gd"),
}

var viewport: SubViewport
var stage_container: SubViewportContainer
var ui_layer: Control
var screen_layer: Control
var overlay_layer: Control
var current: AppScreen
var current_name := ""
var screen_history: Array[Dictionary] = []
var _current_args: Dictionary = {}
var _pending_route: Dictionary = {}
var _transitioning := false

var _toast: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _fade: ColorRect
var _fade_tween: Tween
var _contrast: ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	MissionRepository.load_all()
	_build_shell()
	_apply_theme()
	GameState.settings_changed.connect(_on_settings_changed)
	show_screen("menu")
	var issues := MissionRepository.issues()
	if not issues.is_empty():
		show_toast("Contenuto non caricato: " + issues[0], 7.0, Palette.CORAL)
	if GameState.PACKAGE_CHECK in OS.get_cmdline_user_args():
		_check_package()


func _check_package() -> void:
	var mission := MissionRepository.mission("P1-01")
	var simulator := CodingSimulator.new()
	simulator.setup(mission)
	var valid: bool = current_name == "menu" and MissionRepository.data_root() == "res://data" \
		and MissionRepository.issues().is_empty() \
		and MissionRepository.missions().size() >= 90 and MissionRepository.worlds().size() >= 9 \
		and simulator.run(str(mission.get("reference_program", ""))).success
	for file in ["LICENSE", "Godot-LICENSE.txt", "Godot-COPYRIGHT.txt", "BUILD_SOURCE.json"]:
		valid = valid and not FileAccess.get_file_as_string("res://licenses/" + file).is_empty()
	if valid:
		print("ELEPHANTCODING PACKAGE CHECK OK")
	else:
		printerr("ElephantCoding: package contains missing or invalid content.")
	get_tree().quit(0 if valid else 1)


func _build_shell() -> void:
	stage_container = SubViewportContainer.new()
	stage_container.name = "Stage"
	stage_container.stretch = true
	stage_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage_container)

	viewport = SubViewport.new()
	viewport.name = "StageViewport"
	viewport.own_world_3d = true
	viewport.transparent_bg = false
	viewport.handle_input_locally = false
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	viewport.size = Vector2i(1600, 900)
	viewport.msaa_3d = Viewport.MSAA_2X
	viewport.positional_shadow_atlas_size = 2048
	stage_container.add_child(viewport)

	ui_layer = Control.new()
	ui_layer.name = "UI"
	ui_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui_layer)

	screen_layer = Control.new()
	screen_layer.name = "Screens"
	screen_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(screen_layer)

	overlay_layer = Control.new()
	overlay_layer.name = "Overlay"
	overlay_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(overlay_layer)

	_contrast = ColorRect.new()
	_contrast.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_contrast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_contrast.visible = false
	var shader := Shader.new()
	shader.code = """shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
void fragment() {
	vec3 c = texture(screen_texture, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, 1.25);
	c = clamp((c - 0.5) * 1.22 + 0.5, 0.0, 1.0);
	COLOR = vec4(c, 1.0);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	_contrast.material = mat
	overlay_layer.add_child(_contrast)

	_fade = ColorRect.new()
	_fade.color = Color(Palette.BG.r, Palette.BG.g, Palette.BG.b, 0.0)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_layer.add_child(_fade)

	_build_toast()


func _build_toast() -> void:
	_toast = PanelContainer.new()
	_toast.add_theme_stylebox_override("panel", Palette.style(Color("#102033"), 16, Palette.YELLOW, 2))
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast.offset_left = -320
	_toast.offset_right = 320
	_toast.offset_top = 92
	_toast.custom_minimum_size = Vector2(0, 54)
	_toast.modulate.a = 0.0
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_layer.add_child(_toast)
	_toast_label = Palette.label("", 19, Palette.CREAM)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast.add_child(_toast_label)


func set_stage(node: Node3D) -> void:
	if viewport == null:
		return
	for c in viewport.get_children():
		viewport.remove_child(c)
		c.queue_free()
	if node != null:
		viewport.add_child(node)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if node != null else SubViewport.UPDATE_DISABLED


func clear_stage() -> void:
	set_stage(null)


func show_screen(screen_name: String, p_args: Dictionary = {}) -> void:
	if not SCREEN_SCRIPTS.has(screen_name):
		push_error("Schermata sconosciuta: " + screen_name)
		return
	if screen_name == "mission":
		var id := str(p_args.get("mission_id", ""))
		var mission := find_mission(p_args)
		if mission.is_empty() or str(p_args.get("world_id", mission.get("world", ""))) != str(mission.world):
			show_toast("Missione non disponibile: " + id, 4.5, Palette.CORAL)
			return
	_request_screen(screen_name, p_args, true)


func find_mission(route: Dictionary) -> Dictionary:
	var id := str(route.get("mission_id", ""))
	const Activity = preload("res://scripts/core/classroom_activity.gd")
	if id == Activity.ID:
		var checked := Activity.validate(GameState.classroom_assignment())
		return Activity.mission(checked.data) if checked.error.is_empty() else {}
	return MissionRepository.mission(id, str(route.get("variant_id", "")))


func _request_screen(screen_name: String, p_args: Dictionary, remember: bool, view := {}) -> void:
	_pending_route = {"name": screen_name, "args": p_args.duplicate(true), "remember": remember, "view": view}
	if _transitioning:
		return
	_transitioning = true
	if current != null:
		await _fade_out()
	while not _pending_route.is_empty():
		var route := _pending_route
		_pending_route = {}
		_mount_screen(str(route.name), route.args, bool(route.remember), route.view)
	_transitioning = false
	_fade_in()


func _mount_screen(screen_name: String, p_args: Dictionary, remember: bool, view: Dictionary) -> void:
	if current != null:
		current.leave()
		if remember and (current_name != screen_name or _current_args != p_args):
			screen_history.append({"name": current_name, "args": _current_args, "view": current.navigation_state()})
			if screen_history.size() > 32:
				screen_history.pop_front()
		screen_layer.remove_child(current)
		current.queue_free()
		current = null
	clear_stage()
	current_name = screen_name
	_current_args = p_args
	var script: Script = SCREEN_SCRIPTS[screen_name]
	var screen: AppScreen = script.new()
	screen.name = "Screen_" + screen_name
	screen.attach(self, p_args)
	screen.navigate.connect(_on_navigate)
	screen_layer.add_child(screen)
	current = screen
	screen.build()
	screen.enter()
	screen.restore_navigation_state(view)


func go_back(destination := "menu", fallback_args := {}) -> void:
	if _transitioning:
		return
	var route: Dictionary = {"name": destination, "args": fallback_args, "view": {}}
	for i in range(screen_history.size() - 1, -1, -1):
		var previous := screen_history[i]
		if previous.name != destination:
			continue
		if destination == "hub" and previous.args.get("world_id") != fallback_args.get("world_id"):
			continue
		route = previous
		screen_history.resize(i)
		break
	_request_screen(str(route.name), route.args, false, route.view)


func _on_navigate(screen_name: String, p_args: Dictionary) -> void:
	show_screen(screen_name, p_args)


func show_toast(message: String, seconds := 3.2, tint: Color = Palette.CREAM) -> void:
	if _toast == null:
		return
	_toast_label.text = message
	_toast_label.add_theme_color_override("font_color", tint)
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(maxf(1.0, seconds))
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.35)


func _fade_out() -> void:
	if _fade == null:
		return
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if bool(GameState.get_setting("reduce_motion", false)):
		return
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade, "color:a", 1.0, 0.12)
	await _fade_tween.finished


func _fade_in() -> void:
	if _fade == null:
		return
	if bool(GameState.get_setting("reduce_motion", false)) or is_zero_approx(_fade.color.a):
		_fade.color.a = 0.0
		_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade, "color:a", 0.0, 0.20)
	_fade_tween.tween_callback(func(): _fade.mouse_filter = Control.MOUSE_FILTER_IGNORE)


func _apply_theme() -> void:
	var theme := Theme.new()
	theme.default_font_size = 22 if bool(GameState.get_setting("large_controls", true)) else 18
	ui_layer.theme = theme
	if _contrast != null:
		_contrast.visible = bool(GameState.get_setting("high_contrast", false))


func _on_settings_changed() -> void:
	_apply_theme()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F11:
			var mode := DisplayServer.window_get_mode()
			if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			get_viewport().set_input_as_handled()
