class_name AudioSettings
extends RefCounted

## Volumes between 0 and 1, stored apart from the game progress.

const SAVE_PATH: String = "user://settings.cfg"
const SECTION: String = "audio"

var music: float = 0.6:
	set(value):
		music = clampf(value, 0.0, 1.0)
var effects: float = 0.8:
	set(value):
		effects = clampf(value, 0.0, 1.0)


## Missing or damaged values keep their defaults.
static func load_from(path: String) -> AudioSettings:
	var settings: AudioSettings = AudioSettings.new()
	var file: ConfigFile = ConfigFile.new()
	if file.load(path) != OK:
		return settings
	var stored_music: Variant = file.get_value(SECTION, "music", settings.music)
	var stored_effects: Variant = file.get_value(SECTION, "effects", settings.effects)
	if stored_music is float:
		settings.music = stored_music
	if stored_effects is float:
		settings.effects = stored_effects
	return settings


func save_to(path: String) -> Error:
	var file: ConfigFile = ConfigFile.new()
	file.set_value(SECTION, "music", music)
	file.set_value(SECTION, "effects", effects)
	return file.save(path)
