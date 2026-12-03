extends SceneTree

const StateScript := preload("res://scripts/core/game_state.gd")
const SAVE := "user://profile-storage-tests/state.json"
const EXPORTS := "user://profile-storage-tests/exports"

var failures := 0


func _initialize() -> void:
	if not preload("res://tests/test_sandbox.gd").is_isolated():
		quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	if DirAccess.make_dir_recursive_absolute(SAVE.get_base_dir()) != OK:
		quit(2)
		return
	var store := _new_store(SAVE)
	_check(store.new_profile("Classe A"), "adds second profile")
	store.set_setting("teacher_pin", "9876")
	store.record_attempt("P1-01", true, 4, 1)
	store.add_creation({"type": "lab", "source": "AVANTI"})
	var active_id := store.current_profile_id()
	var individual := _read(store.export_progress())
	var group_path := store.export_group_backup()
	var group := _read(group_path)
	_check(individual.get("profiles", []).size() == 1 and not individual.has("settings"), "exports only the selected profile without preferences")
	if individual.get("profiles", []).size() == 1:
		var profile: Dictionary = individual.profiles[0]
		_check(profile.profile_id == active_id and not profile.has("creations"), "individual export has identity and no creations")
	_check(group.get("profiles", []).size() == 2 and not group.has("settings"), "group backup omits preferences and PIN")

	var receiver := _new_store(SAVE.get_base_dir().path_join("receiver.json"))
	var preview: Dictionary = receiver.preview_import(group_path)
	_check(preview.added == 2, "previews two imported profiles")
	_check(receiver.import_progress_result(group_path, preview.get("token", "")).added == 2, "imports the previewed profiles")
	var retry: Dictionary = receiver.import_progress_result(group_path)
	_check(retry.added == 0 and retry.duplicates == 2 and receiver.profiles.size() == 3, "reimport is idempotent")

	var previous := FileAccess.get_file_as_string(SAVE)
	_check(DirAccess.make_dir_absolute(SAVE + ".pending") == OK, "simulates a failed staging write")
	_check(not store.new_profile("Classe B") and FileAccess.get_file_as_string(SAVE) == previous, "failed write keeps existing bytes and selection")
	_check(not store.record_attempt("P1-02", true, 3, 0, "P1-02") and not store.is_complete("P1-02") \
		and not store.has_badge("P1-02"), "failed save rolls back both progress and badge")
	_check(DirAccess.remove_absolute(SAVE + ".pending") == OK, "removes synthetic staging obstruction")
	_check(_write(SAVE, "{"), "simulates interrupted primary")
	store.load_state()
	_check(store.can_restore_backup() and store.restore_backup(), "recovers readable backup")
	_check(store.current_profile_id() == active_id and store.progress_for("P1-01").completed, "backup retains profile and progress")
	var future := '{"schema_version":99}'
	_check(_write(SAVE, future), "creates synthetic future save")
	store.load_state()
	_check(not store.new_profile("Classe B") and FileAccess.get_file_as_string(SAVE) == future, "does not replace newer save schema")

	_check(receiver.select_profile(2) and receiver.delete_profile(2, active_id), "deletes the confirmed profile")
	_check(not FileAccess.get_file_as_string(receiver.save_path).contains(active_id), "primary no longer includes deleted profile")
	_check(not FileAccess.file_exists(receiver.save_path + ".bak") and _read(group_path) == group, "deletion purges internal backup and leaves the exported copy")
	for i in range(receiver.profiles.size(), receiver.MAX_PROFILES):
		_check(receiver.new_profile("Profilo di prova %d" % i), "fills the available slots")
	var full: Dictionary = receiver.preview_import(group_path)
	_check(full.full == 1 and full.duplicates == 1 and full.added == 0, "preview accounts for capacity")

	var demo := StateScript.new()
	demo.save_path = SAVE.get_base_dir().path_join("demo.json")
	demo.classroom_demo = true
	_check(demo.new_profile("Dimostrazione") and demo.record_attempt("P1-01", true, 1, 0), "demo can practice in memory")
	_check(not FileAccess.file_exists(demo.save_path), "demo never writes a profile")
	demo.free()
	print("PROFILE STORAGE: %d failures" % failures)
	quit(0 if failures == 0 else 1)


func _new_store(path: String) -> StateScript:
	var store := StateScript.new()
	store.save_path = path
	store.export_dir = EXPORTS
	root.add_child(store)
	return store


func _read(path: String) -> Dictionary:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


func _write(path: String, text: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	return file != null and file.store_string(text)


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL: ", label)
