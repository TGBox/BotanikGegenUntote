extends SceneTree

## Lightweight headless test runner executing all test_* methods without external addons.
## Names after "--" limit the run, for example: -- test_progress test_audio

const TEST_SCRIPTS: Array[String] = [
	"res://tests/test_game_state.gd",
	"res://tests/test_lane_battle.gd",
	"res://tests/test_tide.gd",
	"res://tests/test_frost.gd",
	"res://tests/test_roots.gd",
	"res://tests/test_team_selection.gd",
	"res://tests/test_progress.gd",
	"res://tests/test_modes.gd",
	"res://tests/test_levels.gd",
	"res://tests/test_audio.gd",
	"res://tests/test_figure_motion.gd",
	"res://tests/test_puppets.gd",
	"res://tests/test_scenery.gd",
]


func _initialize() -> void:
	var passed: int = 0
	var failed: int = 0

	var wanted: PackedStringArray = OS.get_cmdline_user_args()
	for script_path: String in TEST_SCRIPTS:
		if not wanted.is_empty() and not wanted.has(script_path.get_file().get_basename()):
			continue
		var test_script: GDScript = load(script_path) as GDScript
		if test_script == null:
			push_error("Test-Skript konnte nicht geladen werden: %s" % script_path)
			failed += 1
			continue

		var instance: Object = test_script.new()
		for method_info: Dictionary in instance.get_method_list():
			var method_name: String = str(method_info.get("name", ""))
			if not method_name.begins_with("test_"):
				continue

			var result: Variant = instance.call(method_name)
			var ok: bool = true if result == null else bool(result)
			if ok:
				print("[OK] %s::%s" % [script_path, method_name])
				passed += 1
			else:
				push_error("[FEHLER] %s::%s" % [script_path, method_name])
				failed += 1

	print("Ergebnis: %d bestanden, %d fehlgeschlagen" % [passed, failed])
	quit(0 if failed == 0 else 1)