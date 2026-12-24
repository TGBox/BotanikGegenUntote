extends Node

## Central audio autoload. Plays music across scene changes and short sounds.

const MUSIC_PATH: String = "res://assets/audio/music_%s.ogg"
const SOUND_PATH: String = "res://assets/audio/sfx_%s.ogg"
const MUSIC_BUS: StringName = &"Music"
const EFFECTS_BUS: StringName = &"Effects"
const VOICES: int = 12
const CROSSFADE: float = 1.2
const SILENCE_DB: float = -60.0
## The same sound does not start twice within this time.
const MIN_GAP_MSEC: int = 70

var settings: AudioSettings = AudioSettings.load_from(AudioSettings.SAVE_PATH)

var _voices: Array[AudioStreamPlayer] = []
var _last_played: Dictionary = {}
var _music_player: AudioStreamPlayer = null
var _music_name: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: StringName in [MUSIC_BUS, EFFECTS_BUS]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for _index: int in range(VOICES):
		_voices.append(_create_player(EFFECTS_BUS))
	apply_settings()
	get_tree().node_added.connect(_on_node_added)


func apply_settings() -> void:
	_set_volume(MUSIC_BUS, settings.music)
	_set_volume(EFFECTS_BUS, settings.effects)


func save_settings() -> void:
	if settings.save_to(AudioSettings.SAVE_PATH) != OK:
		push_warning("Lautstärke konnte nicht gespeichert werden.")


## Fades over to another track. The current track simply keeps playing.
func play_music(track: String) -> void:
	if track == _music_name:
		return
	_music_name = track
	var stream: AudioStreamOggVorbis = load(MUSIC_PATH % track) as AudioStreamOggVorbis
	stream.loop = true
	var previous: AudioStreamPlayer = _music_player
	_music_player = _create_player(MUSIC_BUS)
	_music_player.stream = stream
	_music_player.volume_db = SILENCE_DB
	_music_player.play()
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(_music_player, "volume_db", 0.0, CROSSFADE).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	if previous != null:
		tween.tween_property(previous, "volume_db", SILENCE_DB, CROSSFADE).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
		tween.chain().tween_callback(previous.queue_free)


## Slightly varies the pitch so that repeated sounds stay pleasant.
func play_sound(sound: String, pitch_range: float = 0.06) -> void:
	var now: int = Time.get_ticks_msec()
	if now - int(_last_played.get(sound, -MIN_GAP_MSEC)) < MIN_GAP_MSEC:
		return
	_last_played[sound] = now
	# The voice that started first makes room when all are busy.
	var voice: AudioStreamPlayer = _voices.pop_front()
	_voices.append(voice)
	voice.stream = load(SOUND_PATH % sound) as AudioStream
	voice.pitch_scale = randf_range(1.0 - pitch_range, 1.0 + pitch_range)
	voice.play()


func _create_player(bus: StringName) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _set_volume(bus: StringName, volume: float) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, volume <= 0.0)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.001)))


## Gives every button in every scene the same click.
func _on_node_added(node: Node) -> void:
	var button: BaseButton = node as BaseButton
	if button != null:
		button.pressed.connect(play_sound.bind("select"))
