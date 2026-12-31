extends RefCounted

## Unit tests for volume settings and the generated audio files.

const TEST_PATH: String = "user://test_settings.cfg"
const MUSIC: Array[String] = ["forest", "battle", "boss"]
const SOUNDS: Array[String] = [
	"select", "place", "bite", "owl", "throw", "hit", "crumble", "compost",
	"rise", "bell", "wither", "heart_hit", "wave", "win", "lose",
	"toad", "stag", "wail", "regrow", "king",
	"mirror", "dry", "sprout", "pit", "dig",
	"net", "surge", "spit", "scream", "swoop", "clang",
]


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_volume_is_limited() -> bool:
	var settings: AudioSettings = AudioSettings.new()
	settings.music = 7.0
	settings.effects = -1.0
	return _assert_true(settings.music == 1.0 and settings.effects == 0.0, "Volume must stay between 0 and 1")


func test_volume_survives_saving_and_loading() -> bool:
	var settings: AudioSettings = AudioSettings.new()
	settings.music = 0.25
	settings.effects = 0.0
	var saved: bool = settings.save_to(TEST_PATH) == OK
	var loaded: AudioSettings = AudioSettings.load_from(TEST_PATH)
	DirAccess.remove_absolute(TEST_PATH)
	return _assert_true(saved and loaded.music == 0.25 and loaded.effects == 0.0, "Volume must be restored")


func test_all_audio_files_can_be_loaded() -> bool:
	var complete: bool = true
	for track: String in MUSIC:
		complete = complete and load("res://assets/audio/music_%s.ogg" % track) is AudioStreamOggVorbis
	for sound: String in SOUNDS:
		complete = complete and load("res://assets/audio/sfx_%s.ogg" % sound) is AudioStreamOggVorbis
	return _assert_true(complete, "Every sound needs its audio file")
