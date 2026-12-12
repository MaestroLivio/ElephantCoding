extends AppScreen

## Accessible settings: voice, subtitles, motion, camera, classroom defaults.
## Everything is stored locally with the profile.

var _dialog: FileDialog
var _confirm: ConfirmationDialog
var _toast_line: Label


func build() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Palette.BG
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", Palette.style(Color(0.06, 0.10, 0.17, 0.96), 18, Color(1, 1, 1, 0.10), 1))
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 36
	bar.offset_right = -36
	bar.offset_top = 24
	bar.offset_bottom = 108
	add_child(bar)
	var h := Palette.hbox(14)
	bar.add_child(h)
	var back := Palette.ghost_button("← MENU", 16)
	back.custom_minimum_size = Vector2(130, 54)
	back.pressed.connect(func(): go("menu"))
	h.add_child(back)
	var t := Palette.vbox(1)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(t)
	t.add_child(Palette.label("PREFERENZE LOCALI · NESSUN ACCOUNT", 12, Palette.MUTED))
	t.add_child(Palette.title("Impostazioni", 27))
	h.add_child(Palette.chip(GameState.current_nickname(), Palette.YELLOW, Palette.INK))

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Palette.style(Palette.CARD, 22, Color(1, 1, 1, 0.10), 1))
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -460
	panel.offset_right = 460
	panel.offset_top = -350
	panel.offset_bottom = 366
	add_child(panel)
	var scroll := Palette.scroll()
	panel.add_child(scroll)
	var box := Palette.vbox(12)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)

	box.add_child(_section("VOCE E SOTTOTITOLI"))
	box.add_child(_toggle_row("Consenti la lettura", "voice", "Legge ad alta voce se è disponibile una registrazione o se hai abilitato la voce del dispositivo."))
	box.add_child(_toggle_row("Sottotitoli", "subtitles", "Mostra il testo della narrazione sullo schermo."))
	box.add_child(_toggle_row("Usa la voce del dispositivo", "tts_fallback", "Quando la lettura è consentita e non c'è una registrazione, usa una voce italiana disponibile sul dispositivo."))
	box.add_child(_volume_row())

	box.add_child(_section("ACCESSIBILITÀ"))
	box.add_child(_toggle_row("Controlli grandi", "large_controls", "Testi e pulsanti più grandi per touch screen e kiosk."))
	box.add_child(_toggle_row("Riduci animazioni", "reduce_motion", "Esecuzione istantanea e meno movimento."))
	box.add_child(_toggle_row("Contrasto rinforzato", "high_contrast", "Aumenta il contrasto di testi e superfici."))
	box.add_child(_camera_row())
	box.add_child(_toggle_row("Suggerisci la soluzione", "show_solution", "Mostra il pulsante Soluzione nelle missioni (per docenti)."))

	box.add_child(_section("CLASSE E PERCORSO"))
	box.add_child(_toggle_row("Modalità classe", "classroom_mode", "Interfaccia semplificata per la lavagna interattiva."))
	box.add_child(_toggle_row("Mondi sempre accessibili", "free_worlds", "Se disattivato, i mondi si sbloccano in ordine."))
	box.add_child(_toggle_row("Ricorda le bozze", "remember_drafts", "Salva il programma nel profilo locale quando lasci una missione. Al rientro non parte da solo."))
	box.add_child(_toggle_row("Domande di riflessione", "reflection_prompts", "Aggiunge una traccia facoltativa in P1-01 e P4-01."))
	box.add_child(_toggle_row("Comandi touch", "touch_controls", "Mostra joystick e pulsanti camera nelle scene 3D."))

	box.add_child(_section("DATI DEL PROFILO"))
	var data_row := Palette.hbox(10)
	box.add_child(data_row)
	var export_btn := Palette.button("ESPORTA PROGRESSI", Palette.TEAL, 15)
	export_btn.custom_minimum_size = Vector2(0, 50)
	export_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	export_btn.pressed.connect(_export)
	data_row.add_child(export_btn)
	var import_btn := Palette.ghost_button("IMPORTA", 15)
	import_btn.custom_minimum_size = Vector2(150, 50)
	import_btn.pressed.connect(func(): _dialog.popup_centered(Vector2i(760, 560)))
	data_row.add_child(import_btn)
	var reset_btn := Palette.ghost_button("AZZERA", 15)
	reset_btn.custom_minimum_size = Vector2(140, 50)
	reset_btn.add_theme_color_override("font_color", Palette.CORAL)
	reset_btn.pressed.connect(_confirm_reset)
	data_row.add_child(reset_btn)

	_toast_line = Palette.label("", 13, Palette.MUTED, true)
	box.add_child(_toast_line)
	var folder := Palette.ghost_button("APRI CARTELLA ESPORTAZIONI", 14)
	folder.custom_minimum_size = Vector2(0, 44)
	folder.pressed.connect(_open_exports)
	if not OS.has_feature("web"):
		box.add_child(folder)
	else:
		folder.free()
	box.add_child(Palette.label("Su dispositivi condivisi usa account del sistema separati o limita l'accesso alla cartella dell'app. Il PIN docente non protegge i file.", 13, Palette.MUTED, true))
	box.add_child(Palette.label(GameState.COPY_WARNING, 13, Palette.MUTED, true))
	box.add_child(Palette.label("Licenza dell'app: CC BY 4.0. Vedi Crediti e licenze per le note di terze parti.", 12, Palette.MUTED, true))
	box.add_child(Palette.spacer(10))

	_dialog = FileDialog.new()
	_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_dialog.filters = PackedStringArray(["*.json ; Profili ElephantCoding"])
	_dialog.title = "Scegli un file di profili"
	_dialog.file_selected.connect(_import)
	add_child(_dialog)

	_confirm = ConfirmationDialog.new()
	_confirm.get_label().autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm.cancel_button_text = "Annulla"
	add_child(_confirm)


func _section(text: String) -> Control:
	var box := Palette.vbox(2)
	var l := Palette.label(text, 13, Palette.YELLOW)
	box.add_child(l)
	var line := ColorRect.new()
	line.color = Color(1, 1, 1, 0.10)
	line.custom_minimum_size = Vector2(0, 1)
	box.add_child(line)
	return box


func _toggle_row(title: String, key: String, hint: String) -> PanelContainer:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", Palette.style(Color(1, 1, 1, 0.045), 12))
	var h := Palette.hbox(12)
	row.add_child(h)
	var v := Palette.vbox(2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	v.add_child(Palette.label(title, 17, Palette.CREAM))
	v.add_child(Palette.label(hint, 12, Palette.MUTED, true))
	var toggle := CheckButton.new()
	toggle.button_pressed = bool(GameState.get_setting(key, false))
	toggle.accessibility_name = title
	toggle.accessibility_description = hint
	toggle.custom_minimum_size = Vector2(74, 52)
	toggle.focus_mode = Control.FOCUS_ALL
	toggle.toggled.connect(func(on: bool):
		var saved: bool = GameState.set_setting(key, on)
		if saved and key == "classroom_mode" and on:
			saved = GameState.set_setting("large_controls", true) and GameState.set_setting("subtitles", true)
		_on_setting_result(saved))
	h.add_child(toggle)
	return row


func _volume_row() -> PanelContainer:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", Palette.style(Color(1, 1, 1, 0.045), 12))
	var h := Palette.hbox(12)
	row.add_child(h)
	var label := Palette.label("Volume", 17, Palette.CREAM)
	label.custom_minimum_size = Vector2(160, 0)
	h.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(GameState.get_setting("volume", 0.9))
	slider.custom_minimum_size = Vector2(0, 44)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var value_label := Palette.label("%d%%" % int(slider.value * 100.0), 14, Palette.MUTED)
	value_label.custom_minimum_size = Vector2(56, 0)
	slider.value_changed.connect(func(v: float):
		_on_setting_result(GameState.set_setting("volume", v))
		value_label.text = "%d%%" % int(v * 100.0))
	h.add_child(slider)
	h.add_child(value_label)
	return row


func _camera_row() -> PanelContainer:
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", Palette.style(Color(1, 1, 1, 0.045), 12))
	var h := Palette.hbox(12)
	row.add_child(h)
	var v := Palette.vbox(2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	v.add_child(Palette.label("Vista 3D predefinita", 17, Palette.CREAM))
	v.add_child(Palette.label("Le tre viste richieste dal progetto: campo fisso, inseguimento, prima persona.", 12, Palette.MUTED, true))
	var option := OptionButton.new()
	option.add_item("Campo fisso", 0)
	option.add_item("Inseguimento", 1)
	option.add_item("Prima persona", 2)
	option.custom_minimum_size = Vector2(220, 50)
	var current := str(GameState.get_setting("camera_mode", "fixed"))
	option.select(maxi(0, ["fixed", "chase", "first"].find(current)))
	option.item_selected.connect(func(index: int):
		_on_setting_result(GameState.set_setting("camera_mode", ["fixed", "chase", "first"][index])))
	h.add_child(option)
	return row


func _export() -> void:
	var id: String = GameState.current_profile_id()
	_show_confirmation("Esportare i progressi?", GameState.export_preview() + " Nessun appunto.\n\n" + GameState.COPY_WARNING, "Esporta", func():
		var path: String = GameState.export_progress(false, id)
		if path.is_empty():
			_show_status("Esportazione non riuscita. Controlla i dati locali e lo spazio disponibile.", false)
		else:
			_show_status(GameState.export_receipt(path), true))


func _confirm_reset() -> void:
	var id: String = GameState.current_profile_id()
	_show_confirmation("Azzerare «%s»?" % GameState.current_nickname(), GameState.RESET_WARNING + "\n\n" + GameState.COPY_WARNING, "Azzera", func():
		if GameState.reset_progress(id):
			_show_status("Progressi azzerati per " + GameState.current_nickname() + ".", true)
		else:
			_show_status("Progressi non azzerati. " + GameState.storage_error, false))


func _open_exports() -> void:
	var path := ProjectSettings.globalize_path(GameState.export_dir)
	if not DirAccess.dir_exists_absolute(path):
		_show_status("Non c'è ancora una cartella delle esportazioni.", false)
	elif OS.shell_open(path) != OK:
		_show_status("Apri la cartella dal gestore dei file: " + path, false)


func _import(path: String) -> void:
	var preview: Dictionary = GameState.preview_import(path)
	if preview.status != "ok":
		_show_status("Versione del file più recente: aggiorna il gioco." if preview.status == "future" else "File illeggibile o formato non valido. Scegli un file di profili ElephantCoding.", false)
		return
	var summary := "%d da aggiungere · %d con identità già presente · %d oltre il limite di %d." % [preview.added, preview.duplicates, preview.full, GameState.MAX_PROFILES]
	if preview.added == 0:
		_show_status("Nessun profilo aggiunto. " + summary, false)
		return
	var names := ", ".join(PackedStringArray(preview.names))
	_show_confirmation("Importare nuovi profili?", "%s\n\nDa aggiungere: %s.\nI profili già presenti non vengono uniti né sostituiti. Il profilo attivo non cambia." % [summary, names], "Importa", func():
		var result: Dictionary = GameState.import_progress_result(path, preview.token)
		if result.status == "ok" and result.added > 0:
			_show_status("%d aggiunti · %d già presenti · %d esclusi per il limite di %d." % [result.added, result.duplicates, result.full, GameState.MAX_PROFILES], true)
		elif result.status == "save_failed":
			_show_status("Nessun profilo aggiunto. " + GameState.storage_error, false)
		else:
			_show_status("Il file o i profili sono cambiati. Seleziona di nuovo il file per vedere la nuova anteprima.", false))


func _show_confirmation(title: String, description: String, action: String, callback: Callable) -> void:
	for connection in _confirm.confirmed.get_connections():
		_confirm.confirmed.disconnect(connection.callable)
	_confirm.title = title
	_confirm.dialog_text = description
	_confirm.ok_button_text = action
	_confirm.confirmed.connect(callback, CONNECT_ONE_SHOT)
	_confirm.popup_centered(Vector2i(530, 185))
	_confirm.get_cancel_button().grab_focus()


func _show_status(message: String, success: bool) -> void:
	_toast_line.text = message
	_toast_line.add_theme_color_override("font_color", Palette.GREEN if success else Palette.CORAL)


func _on_setting_result(saved: bool) -> void:
	if not saved and is_instance_valid(_toast_line):
		_show_status("Preferenza non salvata. " + GameState.storage_error, false)
