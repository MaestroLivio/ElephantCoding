extends AcceptDialog

const Activity := preload("res://scripts/core/classroom_activity.gd")

var _title_edit: LineEdit
var _x: SpinBox
var _y: SpinBox
var _example: TextEdit
var _feedback: Label
var _file: FileDialog
var _for_profile: String


func _ready() -> void:
	title = "Prepara una scheda attività"
	ok_button_text = "Chiudi"
	exclusive = true
	_for_profile = GameState.current_profile_id()

	var form := Palette.vbox(8)
	form.add_child(Palette.label("Nilo parte da (0, 0). Assegni la scheda solo al profilo attivo.", 14, Palette.CREAM, true))
	form.add_child(Palette.label("Titolo della scheda", 14, Palette.CREAM))
	_title_edit = LineEdit.new()
	_title_edit.max_length = 70
	_title_edit.accessibility_name = "Titolo della scheda"
	form.add_child(_title_edit)

	var coordinates := Palette.hbox(10)
	_x = _coordinate("Meta: coordinata X", coordinates)
	_y = _coordinate("Meta: coordinata Y", coordinates)
	form.add_child(coordinates)
	form.add_child(Palette.label("Programma d’esempio per verificare la meta", 14, Palette.CREAM))
	_example = TextEdit.new()
	_example.accessibility_name = "Programma d’esempio"
	_example.custom_minimum_size = Vector2(0, 134)
	form.add_child(_example)
	_feedback = Palette.label("", 14, Palette.CREAM, true)
	form.add_child(_feedback)

	var actions := HFlowContainer.new()
	form.add_child(actions)
	_button(actions, "Verifica", func(): _validate())
	_button(actions, "Assegna al profilo", _assign)
	if not OS.has_feature("web"):
		_file = FileDialog.new()
		_file.access = FileDialog.ACCESS_FILESYSTEM
		_file.filters = PackedStringArray(["*.json ; Scheda ElephantCoding"])
		_file.file_selected.connect(_file_selected)
		add_child(_file)
		_button(actions, "Importa scheda", func(): _open_file(false))
		_button(actions, "Esporta scheda", func(): _open_file(true))
	add_child(form)
	var assignment: Dictionary = GameState.classroom_assignment()
	var checked := Activity.validate(assignment)
	if checked.error.is_empty():
		_fill(checked.data)
	else:
		_fill({"title": "Una nuova meta", "target": [2, 1], "example": "VAI A (2,1)"})
	confirmed.connect(queue_free)
	canceled.connect(queue_free)


func _coordinate(label: String, parent: Control) -> SpinBox:
	parent.add_child(Palette.label(label, 14, Palette.CREAM))
	var value := SpinBox.new()
	value.max_value = 5
	value.custom_minimum_size.x = 62
	value.accessibility_name = label
	value.get_line_edit().accessibility_name = label
	parent.add_child(value)
	return value


func _button(parent: Control, label: String, action: Callable) -> void:
	var button := Palette.ghost_button(label, 14)
	button.pressed.connect(action)
	parent.add_child(button)


func _fill(data: Dictionary) -> void:
	_title_edit.text = data.title
	_x.value = data.target[0]
	_y.value = data.target[1]
	_example.text = data.example


func _validate() -> Dictionary:
	var result := Activity.validate({
		"schema_version": 1, "app": "ElephantCoding-attivita", "title": _title_edit.text,
		"target": [int(_x.value), int(_y.value)], "example": _example.text,
	})
	_feedback.text = "Esempio verificato: Nilo raggiunge (%d, %d)." % [int(_x.value), int(_y.value)] \
		if result.error.is_empty() else result.error
	return result


func _assign() -> void:
	var checked := _validate()
	if not checked.error.is_empty():
		return
	if _for_profile != GameState.current_profile_id():
		_feedback.text = "Il profilo è cambiato. Riapri la scheda prima di assegnarla."
		return
	var saved: bool = GameState.assign_classroom_activity(checked.data)
	_feedback.text = "Scheda assegnata. Si apre dal menu del profilo." if saved else GameState.storage_error


func _open_file(save: bool) -> void:
	if save and not _validate().error.is_empty():
		return
	_file.file_mode = FileDialog.FILE_MODE_SAVE_FILE if save else FileDialog.FILE_MODE_OPEN_FILE
	_file.current_file = "attivita-elephantcoding.json" if save else ""
	_file.popup_centered_ratio(0.75)


func _file_selected(path: String) -> void:
	if _file.file_mode == FileDialog.FILE_MODE_SAVE_FILE:
		var verified := _validate()
		if not verified.error.is_empty():
			return
		var output := FileAccess.open(path, FileAccess.WRITE)
		_feedback.text = "Scheda esportata." if output != null and output.store_string(JSON.stringify(verified.data, "  ")) \
			else "Impossibile scrivere il file."
		return
	var input := FileAccess.open(path, FileAccess.READ)
	if input == null or input.get_length() > Activity.MAX_FILE_BYTES:
		_feedback.text = "File non leggibile o troppo grande."
		return
	var json := JSON.new()
	if json.parse(input.get_as_text()) != OK:
		_feedback.text = "Il file non contiene JSON valido."
		return
	var checked := Activity.validate(json.data)
	if checked.error.is_empty():
		_fill(checked.data)
		_feedback.text = "Scheda caricata. Verifica e assegna quando è pronta."
	else:
		_feedback.text = checked.error
