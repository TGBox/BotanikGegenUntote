extends GridContainer

## Two sliders for music and effects, used in the menu and while paused.

@onready var _music_slider: HSlider = $MusicSlider
@onready var _effects_slider: HSlider = $EffectsSlider


func _ready() -> void:
	_music_slider.set_value_no_signal(SoundManager.settings.music)
	_effects_slider.set_value_no_signal(SoundManager.settings.effects)
	_music_slider.value_changed.connect(_on_music_changed)
	_effects_slider.value_changed.connect(_on_effects_changed)
	_music_slider.drag_ended.connect(_on_drag_ended)
	_effects_slider.drag_ended.connect(_on_drag_ended)


func _exit_tree() -> void:
	SoundManager.save_settings()


func _on_music_changed(value: float) -> void:
	SoundManager.settings.music = value
	SoundManager.apply_settings()


func _on_effects_changed(value: float) -> void:
	SoundManager.settings.effects = value
	SoundManager.apply_settings()


## Plays an example, so the new loudness can be judged at once.
func _on_drag_ended(_value_changed: bool) -> void:
	SoundManager.save_settings()
	SoundManager.play_sound("compost")
