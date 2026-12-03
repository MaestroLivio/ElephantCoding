extends Node

## Local-only profile, progress and settings service.
## No account, no network, no personal data required.

signal progress_changed
signal settings_changed
signal profile_changed
signal storage_changed

const SAVE_PATH := "user://elephantcoding_profile.json"
const SCHEMA_VERSION := 2
const MAX_PROFILES := 8
const PACKAGE_CHECK := "--elephantcoding-package-check"
const CLASSROOM_DEMO := "--elephantcoding-demo"
const EXPORT_DIR := "user://exports"
const COPY_WARNING := "Le copie esportate non cambiano: elimina tu i file che non servono più. Le copie già condivise restano ai destinatari."
const RESET_WARNING := "Cancella progressi, creazioni, bozze, badge e appunti del profilo attivo e rimuove il precedente backup interno. Non si può annullare."

const DEFAULT_SETTINGS := {
	"camera_mode": "fixed",
	"subtitles": true,
	"voice": true,
	"tts_fallback": false,
	"volume": 0.9,
	"high_contrast": false,
	"reduce_motion": false,
	"large_controls": true,
	"touch_controls": true,
	"classroom_mode": false,
	"ui_scale": 1.0,
	"fps": 60,
	"show_solution": false,
	"teacher_pin": "",
	"language": "it",
	"free_worlds": true,
	"remember_drafts": false,
	"reflection_prompts": false,
	"review_suggestions": false,
}

var profiles: Array = []
var active_index := 0
var settings: Dictionary = {}
# Per-instance path overrides let tests use synthetic files without opening real profiles.
var save_path := SAVE_PATH
var export_dir := EXPORT_DIR
var storage_error := ""
var _expected := {}
var _load_blocked := true
var _recovery_path := ""
var classroom_demo := false


func _ready() -> void:
	var options := OS.get_cmdline_user_args()
	classroom_demo = CLASSROOM_DEMO in options
	if classroom_demo or PACKAGE_CHECK in options:
		settings = DEFAULT_SETTINGS.duplicate()
		settings["voice"] = false
		profiles = [_default_profile("Dimostrazione (non salvata)" if classroom_demo else "Verifica")]
		return
	load_state()


func load_state() -> void:
	settings = DEFAULT_SETTINGS.duplicate(true)
	profiles = [_default_profile("Esploratore")]
	active_index = 0
	_recovery_path = ""
	_expected = _read_state(save_path)
	var primary: String = _expected.status
	_load_blocked = primary not in ["ok", "missing"]
	if primary == "ok":
		_use_state(_expected.data)
	elif primary in ["missing", "invalid"]:
		var backup := _read_state(_backup_path())
		var pending := _read_state(_pending_path())
		if backup.status == "ok":
			_recovery_path = _backup_path()
		elif pending.status == "ok":
			_recovery_path = _pending_path()
		_load_blocked = primary == "invalid" or backup.status != "missing" or pending.status != "missing"
	if storage_locked():
		_storage_fail("Salvataggio in uso o interrotto. Chiudi le altre istanze prima di sbloccarlo.")
	elif primary == "future":
		_storage_fail("Il salvataggio appartiene a una versione più recente. Usa quella versione per aprirlo.")
	elif _load_blocked:
		_storage_fail("Dati locali illeggibili o incompleti. Nessun dato verrà sovrascritto.")
	else:
		_set_storage_error("")
		if primary == "missing":
			save_state()
	profile_changed.emit()
	progress_changed.emit()
	settings_changed.emit()


func _use_state(data: Dictionary) -> void:
	profiles = _normalise_profiles(data.profiles)
	active_index = int(data.get("active", 0))
	for key in data.get("settings", {}):
		if settings.has(key):
			settings[key] = data.settings[key]


func _is_count(v: Variant) -> bool:
	return (v is int or v is float) and v >= 0 and v <= 2147483647 and floorf(float(v)) == float(v)


func _valid_profile(p: Variant) -> bool:
	if not (p is Dictionary) or not (p.get("nickname") is String):
		return false
	for key in ["created_at", "profile_id"]:
		if p.has(key) and (not (p[key] is String) or (key == "profile_id" and p[key].is_empty())):
			return false
	if not (p.get("progress", {}) is Dictionary) or not (p.get("badges", []) is Array) or not (p.get("creations", []) is Array):
		return false
	for record in p.get("progress", {}).values():
		if not (record is Dictionary) or not (record.get("completed", false) is bool) or not (record.get("last_at", "") is String):
			return false
		for key in ["attempts", "best_steps", "hints"]:
			if not _is_count(record.get(key, 0)):
				return false
		if record.has("last_success_at") and (not (record.last_success_at is String) or not _is_count(record.get("last_success_hints", 0))):
			return false
	for badge in p.get("badges", []):
		if not (badge is String):
			return false
	for creation in p.get("creations", []):
		if not (creation is Dictionary):
			return false
	var drafts: Variant = p.get("drafts", {})
	if not (drafts is Dictionary):
		return false
	for draft in drafts.values():
		if not (draft is String) or draft.length() > DSLParser.MAX_SOURCE_CHARS:
			return false
	return not p.has("notes") or p.notes is String or p.notes is Array


func _valid_state(data: Dictionary) -> bool:
	var list: Variant = data.get("profiles")
	var active: Variant = data.get("active", 0)
	if not (list is Array) or list.is_empty() or not _is_count(active) or int(active) >= list.size():
		return false
	var ids := {}
	for p in list:
		if not _valid_profile(p):
			return false
		if p.has("profile_id"):
			if ids.has(p.profile_id):
				return false
			ids[p.profile_id] = true
	var prefs: Variant = data.get("settings", {})
	if not (prefs is Dictionary):
		return false
	for key in prefs:
		if not DEFAULT_SETTINGS.has(key):
			continue
		var default: Variant = DEFAULT_SETTINGS[key]
		if default is int or default is float:
			if not (prefs[key] is int or prefs[key] is float):
				return false
		elif typeof(prefs[key]) != typeof(default):
			return false
	return true


func _read_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		# Unlike file_exists(), an open error lets us distinguish a denied read.
		var error := FileAccess.get_open_error()
		var missing := error == ERR_FILE_NOT_FOUND and not DirAccess.dir_exists_absolute(path)
		return {"status": "missing" if missing else "unreadable"}
	var text := file.get_as_text()
	var error := file.get_error()
	file.close()
	if error not in [OK, ERR_FILE_EOF]:
		return {"status": "unreadable"}
	var result := {"status": "invalid", "digest": text.sha256_text(), "text": text}
	var json := JSON.new()
	if json.parse(text) != OK:
		return result
	var parsed: Variant = json.data
	if not (parsed is Dictionary):
		return result
	var version: Variant = parsed.get("schema_version", 1)
	if not _is_count(version) or version < 1:
		return result
	result.data = parsed
	result.status = "future" if version > SCHEMA_VERSION else "ok"
	return result


func _read_state(path: String) -> Dictionary:
	var result := _read_json(path)
	if result.status == "ok" and (result.data.has("app") or not _valid_state(result.data)):
		result.status = "invalid"
	return result


func _backup_path() -> String:
	return save_path + ".bak"


func _pending_path() -> String:
	return save_path + ".pending"


func _lock_path() -> String:
	return save_path + ".lock"


func storage_locked() -> bool:
	return not classroom_demo and DirAccess.dir_exists_absolute(_lock_path())


func can_restore_backup() -> bool:
	return not _recovery_path.is_empty() and not storage_locked()


func unlock_storage() -> bool:
	# Only after explicit confirmation that no other instance is writing.
	if not storage_locked() or DirAccess.remove_absolute(_lock_path()) != OK:
		return false
	load_state()
	return true


func restore_backup() -> bool:
	if not can_restore_backup():
		return false
	var candidate := _read_state(_recovery_path)
	if candidate.status != "ok":
		return _storage_fail("La copia di recupero non è più leggibile.")
	if not _write_state(candidate.text, false, true):
		return false
	load_state()
	return true


func _set_storage_error(message: String) -> void:
	if storage_error != message:
		storage_error = message
		storage_changed.emit()


func _storage_fail(message: String) -> bool:
	_set_storage_error(message)
	return false


func _same_file(a: Dictionary, b: Dictionary) -> bool:
	return a.status == b.status and (a.status == "missing" or (a.has("digest") and a.digest == b.get("digest")))


func _write_verified(path: String, text: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	var stored := file.store_string(text)
	file.flush()
	var error := file.get_error()
	file.close()
	var check := _read_json(path)
	return stored and error == OK and check.status == "ok" and check.digest == text.sha256_text()


func _remove_if_present(path: String) -> bool:
	if DirAccess.dir_exists_absolute(path):
		return false
	return DirAccess.remove_absolute(path) == OK or _read_json(path).status == "missing"


func _write_state(text: String, purge: bool, restore: bool) -> bool:
	if _load_blocked and not restore:
		return false
	# Atomic mkdir arbitrates local writers; digest comparison rejects stale snapshots.
	if DirAccess.make_dir_absolute(_lock_path()) != OK:
		return _storage_fail("Non posso avviare il salvataggio: file in uso o cartella non scrivibile.")
	var success := _replace_locked(text, purge, restore)
	var unlocked := DirAccess.remove_absolute(_lock_path()) == OK
	if not unlocked:
		_storage_fail("Il blocco del salvataggio non è stato rimosso.")
	elif success:
		_set_storage_error("")
	return success


func _replace_locked(text: String, purge: bool, restore: bool) -> bool:
	var previous := _read_state(save_path)
	if not _same_file(previous, _expected):
		return _storage_fail("Il salvataggio è cambiato in un'altra istanza. Riavvia prima di salvare.")
	if previous.status not in (["missing", "invalid"] if restore else ["missing", "ok"]):
		return _storage_fail("Il salvataggio corrente non può essere sostituito.")
	# A recovery must keep its source intact until the replacement succeeds.
	var stage := save_path + ".restore" if restore else _pending_path()
	var backup_stage := _backup_path() + ".pending"
	if not _write_verified(stage, text):
		_remove_if_present(stage)
		return _storage_fail("Scrittura incompleta: il salvataggio precedente non è stato sostituito.")
	if purge:
		# Remove older copies first. Until commit, the original primary is still readable.
		if not _remove_if_present(backup_stage) or not _remove_if_present(save_path + ".restore") or not _remove_if_present(_backup_path()):
			_remove_if_present(stage)
			return _storage_fail("Impossibile rimuovere le copie interne. I dati correnti non sono stati cancellati.")
	elif not restore and previous.status == "ok":
		if not _write_verified(backup_stage, previous.text) or DirAccess.rename_absolute(backup_stage, _backup_path()) != OK:
			_remove_if_present(backup_stage)
			_remove_if_present(stage)
			return _storage_fail("Impossibile preparare la copia precedente. Dati correnti conservati.")
	if DirAccess.rename_absolute(stage, save_path) != OK:
		_remove_if_present(stage)
		return _storage_fail("Impossibile sostituire il salvataggio. Dati correnti conservati.")
	_expected = _read_state(save_path)
	if restore:
		_remove_if_present(_pending_path())
	return true


func save_state(purge := false) -> bool:
	if classroom_demo:
		return true
	var payload := {
		"schema_version": SCHEMA_VERSION,
		"active": active_index,
		"profiles": profiles,
		"settings": settings,
		"saved_at": Time.get_datetime_string_from_system(true),
	}
	if not _valid_state(payload):
		return _storage_fail("I dati non rispettano il formato del salvataggio.")
	return _write_state(JSON.stringify(payload, "  "), purge, false)


func _default_profile(nickname: String) -> Dictionary:
	return {
		"profile_id": Crypto.new().generate_random_bytes(16).hex_encode(),
		"nickname": nickname,
		"created_at": Time.get_datetime_string_from_system(true),
		"progress": {},
		"creations": [],
		"badges": [],
	}


func _normalise_profiles(list: Array) -> Array:
	var out := []
	var occurrences := {}
	for p in list:
		var profile := {
			"nickname": p.nickname,
			"created_at": p.get("created_at", ""),
			"progress": p.get("progress", {}),
			"creations": p.get("creations", []),
			"badges": p.get("badges", []),
		}
		if p.has("notes"):
			profile.notes = p.notes
		if p.has("drafts"):
			profile.drafts = p.drafts
		if p.get("classroom_assignment") is Dictionary:
			profile.classroom_assignment = p.classroom_assignment
		if p.has("profile_id"):
			profile.profile_id = p.profile_id
		else:
			# Old exports have no identity. Match exact legacy records, never just a
			# nickname. The ordinal keeps identical records in a legacy group distinct.
			var digest := JSON.stringify(profile).sha256_text()
			var ordinal: int = occurrences.get(digest, 0)
			occurrences[digest] = ordinal + 1
			profile.profile_id = "legacy:%s:%d" % [digest, ordinal]
		out.append(profile.duplicate(true))
	return out


func current_profile() -> Dictionary:
	if profiles.is_empty():
		profiles = [_default_profile("Esploratore")]
	return profiles[clampi(active_index, 0, profiles.size() - 1)]


func current_nickname() -> String:
	return str(current_profile().get("nickname", "Esploratore"))


func current_profile_id() -> String:
	return str(current_profile().profile_id)


func new_profile(nickname: String) -> bool:
	if profiles.size() >= MAX_PROFILES:
		return false
	var name := nickname.strip_edges()
	if name.is_empty():
		name = "Esploratore %d" % (profiles.size() + 1)
	var previous := active_index
	profiles.append(_default_profile(name))
	active_index = profiles.size() - 1
	if not save_state():
		profiles.pop_back()
		active_index = previous
		return false
	profile_changed.emit()
	return true


func select_profile(index: int) -> bool:
	if index < 0 or index >= profiles.size():
		return false
	if index == active_index:
		return true
	var previous := active_index
	active_index = index
	if not save_state():
		active_index = previous
		return false
	profile_changed.emit()
	return true


func delete_profile(index: int, expected_id := "") -> bool:
	if index < 0 or index >= profiles.size():
		return false
	if not expected_id.is_empty() and profiles[index].profile_id != expected_id:
		return false
	var previous_profiles := profiles.duplicate()
	var previous_index := active_index
	profiles.remove_at(index)
	if profiles.is_empty():
		profiles.append(_default_profile("Esploratore"))
	elif index < active_index:
		active_index -= 1
	active_index = clampi(active_index, 0, profiles.size() - 1)
	if not save_state(true):
		profiles = previous_profiles
		active_index = previous_index
		return false
	profile_changed.emit()
	progress_changed.emit()
	return true


func rename_profile(name: String) -> void:
	var p := current_profile()
	var previous: String = p.nickname
	p.nickname = name.strip_edges() if not name.strip_edges().is_empty() else "Esploratore"
	if not save_state():
		p.nickname = previous
		return
	profile_changed.emit()


func progress_for(mission_id: String) -> Dictionary:
	var p := current_profile()
	var all: Dictionary = p.get("progress", {})
	return all.get(mission_id, {"completed": false, "attempts": 0, "best_steps": 0, "hints": 0, "last_at": ""})


func is_complete(mission_id: String) -> bool:
	return bool(progress_for(mission_id).get("completed", false))


func record_attempt(mission_id: String, success: bool, steps: int, hints_used: int, badge := "") -> bool:
	var p := current_profile()
	var previous := progress_for(mission_id)
	var existed: bool = p.progress.has(mission_id)
	var pr := previous.duplicate()
	pr["attempts"] = int(pr.get("attempts", 0)) + 1
	pr["hints"] = maxi(int(pr.get("hints", 0)), hints_used)
	pr["last_at"] = Time.get_datetime_string_from_system(true)
	if success:
		pr["completed"] = true
		pr["last_success_at"] = pr["last_at"]
		pr["last_success_epoch"] = int(Time.get_unix_time_from_system())
		pr["last_success_hints"] = hints_used
		var best := int(pr.get("best_steps", 0))
		if best <= 0 or steps < best:
			pr["best_steps"] = steps
	p.progress[mission_id] = pr
	var earned: bool = success and not badge.is_empty() and not p.badges.has(badge)
	if earned:
		p.badges.append(badge)
	if not save_state():
		if existed:
			p.progress[mission_id] = previous
		else:
			p.progress.erase(mission_id)
		if earned:
			p.badges.pop_back()
		return false
	progress_changed.emit()
	if earned:
		profile_changed.emit()
	return true


func award_badge(badge: String) -> void:
	var p := current_profile()
	if not p.has("badges"):
		p.badges = []
	if not p.badges.has(badge):
		p.badges.append(badge)
		if not save_state():
			p.badges.pop_back()
			return
		profile_changed.emit()


func has_badge(badge: String) -> bool:
	return current_profile().get("badges", []).has(badge)


func completed_count(mission_ids: Array) -> int:
	var n := 0
	for id in mission_ids:
		if is_complete(str(id)):
			n += 1
	return n


func get_setting(key: String, fallback = null):
	return settings.get(key, fallback)


func set_setting(key: String, value) -> bool:
	settings[key] = value
	var saved := save_state()
	settings_changed.emit()
	return saved


func reset_progress(expected_id := "") -> bool:
	if not expected_id.is_empty() and current_profile_id() != expected_id:
		return false
	var p := current_profile()
	var previous := p.duplicate()
	p.progress = {}
	p.creations = []
	p.badges = []
	p.erase("notes")
	p.erase("drafts")
	p.erase("classroom_assignment")
	if not save_state(true):
		profiles[active_index] = previous
		return false
	progress_changed.emit()
	return true


func add_creation(creation: Dictionary) -> bool:
	var p := current_profile()
	if not p.has("creations"):
		p.creations = []
	p.creations.append(creation)
	if save_state():
		return true
	p.creations.pop_back()
	return false


func draft_for(mission_id: String) -> Variant:
	return current_profile().get("drafts", {}).get(mission_id)


func classroom_assignment() -> Dictionary:
	var assignment = current_profile().get("classroom_assignment", {})
	return assignment if assignment is Dictionary else {}


func assign_classroom_activity(data: Dictionary) -> bool:
	var checked := preload("res://scripts/core/classroom_activity.gd").validate(data)
	if not checked.error.is_empty():
		return _storage_fail(checked.error)
	var profile := current_profile()
	var previous := classroom_assignment()
	profile.classroom_assignment = checked.data
	if save_state():
		return true
	profile.classroom_assignment = previous
	return false


func remember_draft(mission_id: String, source: Variant) -> bool:
	var profile := current_profile()
	var previous: Dictionary = profile.get("drafts", {})
	if previous.get(mission_id) == source:
		return true
	var drafts := previous.duplicate()
	if source == null:
		drafts.erase(mission_id)
	else:
		drafts[mission_id] = source
	profile.drafts = drafts
	if save_state():
		return true
	profile.drafts = previous
	return false


func export_preview(group := false) -> String:
	if group:
		return "%d profili: nomi, identificativi, progressi, badge, creazioni e bozze. Preferenze e PIN esclusi." % profiles.size()
	return "Solo «%s»: nome, identificativo, stato missioni, tentativi, passi migliori, aiuti e badge. Nessuna creazione, preferenza o PIN." % current_nickname()


func _export_profile(profile: Dictionary, group: bool, include_notes: bool) -> Dictionary:
	var result := {
		"profile_id": profile.profile_id,
		"nickname": profile.nickname,
		"progress": {},
		"badges": profile.badges,
	}
	for id in profile.progress:
		var record: Dictionary = profile.progress[id]
		result.progress[id] = {
			"completed": record.get("completed", false),
			"attempts": record.get("attempts", 0),
			"best_steps": record.get("best_steps", 0),
			"hints": record.get("hints", 0),
		}
		if group and record.has("last_at"):
			result.progress[id].last_at = record.last_at
		if record.has("last_success_at"):
			result.progress[id].last_success_hints = record.get("last_success_hints", 0)
			if group:
				result.progress[id].last_success_at = record.last_success_at
				result.progress[id].last_success_epoch = record.get("last_success_epoch", 0)
	if group:
		result.created_at = profile.created_at
		result.creations = profile.creations
		if profile.has("drafts"):
			result.drafts = profile.drafts
	if include_notes and profile.has("notes"):
		result.notes = profile.notes
	return result


func export_progress(include_notes := false, expected_id := "") -> String:
	if not expected_id.is_empty() and expected_id != current_profile_id():
		return ""
	return _export_file(false, include_notes)


func export_group_backup(include_notes := false) -> String:
	return _export_file(true, include_notes)


func export_receipt(path: String) -> String:
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(FileAccess.get_file_as_bytes(path), path.get_file(), "application/json")
		return "Download richiesto: " + path.get_file()
	return "Esportato in: " + ProjectSettings.globalize_path(path)


func _export_file(group: bool, include_notes: bool) -> String:
	if _load_blocked:
		return ""
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(export_dir)) != OK:
		return ""
	var stamp := Time.get_datetime_string_from_system(true).replace(":", "-").replace(" ", "_")
	var suffix := Crypto.new().generate_random_bytes(8).hex_encode()
	var kind := "backup_gruppo" if group else "progressi_profilo"
	var path := export_dir.path_join("elephantcoding_%s_%s_%s.json" % [kind, stamp, suffix])
	var list := []
	for p in (profiles if group else [current_profile()]):
		list.append(_export_profile(p, group, include_notes))
	var payload := {
		"app": "ElephantCoding",
		"schema_version": SCHEMA_VERSION,
		"scope": "group" if group else "profile",
		"exported_at": Time.get_datetime_string_from_system(true),
		"active_profile": current_nickname(),
		"profiles": list,
	}
	var stage := path + ".pending"
	if not _write_verified(stage, JSON.stringify(payload, "  ")) or DirAccess.rename_absolute(stage, path) != OK:
		_remove_if_present(stage)
		return ""
	return path


func _import_plan(path: String) -> Dictionary:
	var result := {"status": "invalid", "added": 0, "duplicates": 0, "full": 0, "names": [], "candidates": []}
	var read := _read_json(path)
	if read.status != "ok":
		result.status = read.status
		return result
	var payload: Dictionary = read.data
	var scope: Variant = payload.get("scope", "")
	if payload.get("app", "ElephantCoding") != "ElephantCoding" or scope not in ["", "profile", "group"] or not _valid_state(payload):
		return result
	if scope == "profile" and payload.profiles.size() != 1:
		return result
	var known := {}
	for p in profiles:
		known[p.profile_id] = true
	for p in _normalise_profiles(payload.profiles):
		if known.has(p.profile_id):
			result.duplicates += 1
		elif profiles.size() + result.added >= MAX_PROFILES:
			result.full += 1
		else:
			known[p.profile_id] = true
			result.candidates.append(p)
			result.names.append(p.nickname)
			result.added += 1
	result.status = "ok"
	var local_ids := []
	for p in profiles:
		local_ids.append(p.profile_id)
	result.token = (read.digest + JSON.stringify(local_ids)).sha256_text()
	return result


func preview_import(path: String) -> Dictionary:
	var result := _import_plan(path)
	result.erase("candidates")
	return result


func import_progress_result(path: String, expected_token := "") -> Dictionary:
	var result := _import_plan(path)
	var candidates: Array = result.candidates
	result.erase("candidates")
	if result.status != "ok":
		return result
	if not expected_token.is_empty() and expected_token != result.token:
		result.status = "changed"
		result.added = 0
		return result
	if candidates.is_empty():
		return result
	var previous := profiles.duplicate()
	profiles.append_array(candidates)
	if not save_state():
		profiles = previous
		result.status = "save_failed"
		result.added = 0
		return result
	profile_changed.emit()
	progress_changed.emit()
	return result


func import_progress(path: String) -> bool:
	var result := import_progress_result(path)
	return result.status == "ok" and result.added > 0
