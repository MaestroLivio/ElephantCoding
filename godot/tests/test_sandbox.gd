extends RefCounted

## Fails closed when a UI test is accidentally called against a real profile.
static func is_isolated() -> bool:
	var expected := OS.get_environment("ELEPHANTCODING_TEST_PROFILE")
	if not expected.begins_with("ElephantCoding-Test-"):
		printerr("Run tests through tools/validation/run_godot_tests.py.")
		return false
	var actual := OS.get_user_data_dir().replace("\\", "/").get_file()
	if actual != expected:
		printerr("Godot did not select the requested isolated test profile.")
		return false
	return true
