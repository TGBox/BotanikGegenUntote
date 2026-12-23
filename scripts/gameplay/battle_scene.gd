extends Node2D

## Runs the level and connects the battle rules with field and HUD.

const MAP_SCENE: String = "res://scenes/level_map.tscn"
const TEAM_SCENE: String = "res://scenes/team_select.tscn"

@export var card_style: StyleBox

const FAST_SPEED: float = 2.0

var _battle: LaneBattle = null
var _guide: TutorialGuide = null
var _level_index: int = Progress.current.selected_level
var _is_endless: bool = Progress.current.is_endless_selected
var _level: Dictionary = LevelCatalog.ENDLESS if _is_endless else LevelCatalog.LEVELS[_level_index]
var _victory_text: String = ""
var _cards: Dictionary = {}
var _team: Array[LaneBattle.DefenderKind] = TeamSelection.current.members

@onready var _field: BattleField = $Field
@onready var _backdrop: ForestBackdrop = $Backdrop
@onready var _sounds: BattleSounds = $Sounds
@onready var _volume_panel: Control = $HUD/VolumePanel
@onready var _sap_label: Label = $HUD/SapLabel
@onready var _wave_label: Label = $HUD/WaveLabel
@onready var _card_bar: HBoxContainer = $HUD/CardBar
@onready var _hint_label: Label = $HUD/HintLabel
@onready var _controls_label: Label = $HUD/ControlsLabel
@onready var _message_label: Label = $HUD/MessageLabel
@onready var _restart_button: Button = $HUD/RestartButton
@onready var _map_button: Button = $HUD/MapButton
@onready var _overlay: BattleOverlay = $HUD/Overlay
@onready var _continue_button: Button = $HUD/ContinueButton
@onready var _speed_button: Button = $HUD/SpeedButton
@onready var _guide_label: Label = $HUD/GuideLabel
@onready var _team_button: Button = $HUD/TeamButton


func _ready() -> void:
	_field.tile_clicked.connect(_on_tile_clicked)
	_field.tile_dug.connect(_on_tile_dug)
	_speed_button.pressed.connect(_toggle_speed)
	_restart_button.pressed.connect(_start_battle)
	_continue_button.pressed.connect(_continue_journey)
	_team_button.pressed.connect(_leave_to.bind(TEAM_SCENE))
	_map_button.pressed.connect(_leave_to.bind(MAP_SCENE))
	GameManager.pause_toggled.connect(_on_pause_toggled)
	for kind: LaneBattle.DefenderKind in _team:
		_add_card(kind)
	_backdrop.set_mood(_level["light"], _level["has_moon"])
	SoundManager.play_music("boss" if LevelCatalog.has_boss(_level) else "battle")
	_start_battle()
	_select(_team[0])


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _physics_process(delta: float) -> void:
	var was_running: bool = _battle.outcome == LaneBattle.Outcome.RUNNING
	_battle.step(delta)
	if was_running and _battle.outcome == LaneBattle.Outcome.WON:
		_record_victory()
	elif was_running and _battle.outcome == LaneBattle.Outcome.LOST and _is_endless:
		_record_endless_night()
	_update_hud()


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_SPACE:
		_toggle_speed()
		return
	var number: int = key.keycode - KEY_1
	if key.keycode >= KEY_KP_1 and key.keycode <= KEY_KP_9:
		number = key.keycode - KEY_KP_1
	if number >= 0 and number < _team.size():
		_select(_team[number])


func _add_card(kind: LaneBattle.DefenderKind) -> void:
	var card: Button = Button.new()
	card.text = "%d  %s\n%d Saft" % [_cards.size() + 1, DefenderCatalog.NAMES[kind], int(LaneBattle.COSTS[kind])]
	card.focus_mode = Control.FOCUS_NONE
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for state: String in ["normal", "hover", "pressed"]:
		card.add_theme_stylebox_override(state, card_style)
	card.pressed.connect(_select.bind(kind))
	_card_bar.add_child(card)
	_cards[kind] = card


## Every battle uses a new seed, so the lanes differ from round to round.
func _start_battle() -> void:
	_battle = LaneBattle.from_level(_level, randi())
	_guide = TutorialGuide.new() if _level_index == 0 and not _is_endless else null
	BlessingCatalog.apply(TeamSelection.current.blessing, _battle)
	_field.show_battle(_battle)
	_overlay.watch(_battle, _new_enemies())
	_sounds.watch(_battle)
	_update_hud()


func _record_victory() -> void:
	_victory_text = "Der Hain steht noch. Gewonnen!"
	var is_better: bool = Progress.current.record_rings(_level_index, _battle.life_rings)
	var is_first: bool = Progress.current.win_level(_level_index)
	if is_better or is_first:
		_save_progress()
	if not is_first:
		return
	var reward: int = int(LevelCatalog.LEVELS[_level_index]["reward"])
	if reward != LevelCatalog.NO_REWARD:
		_victory_text = "Gewonnen! Neu im Hain: %s" % DefenderCatalog.NAMES[reward]
	elif _level.has("victory"):
		_victory_text = _level["victory"]
	Progress.current.selected_level = mini(_level_index + 1, LevelCatalog.LEVELS.size() - 1)


func _record_endless_night() -> void:
	var wave: int = _battle.current_wave()
	if Progress.current.record_endless(wave):
		_save_progress()
		_victory_text = "Neue Bestleistung: Welle %d!" % wave
	else:
		_victory_text = "Welle %d erreicht. Bestleistung: Welle %d" % [wave, Progress.current.endless_best]


func _save_progress() -> void:
	if Progress.current.save_to(Progress.SAVE_PATH) != OK:
		push_warning("Fortschritt konnte nicht gespeichert werden.")


func _toggle_speed() -> void:
	Engine.time_scale = 1.0 if Engine.time_scale > 1.0 else FAST_SPEED
	_speed_button.text = "Tempo %dx" % int(Engine.time_scale)


func _new_enemies() -> Array[LaneBattle.EnemyKind]:
	if _is_endless or _level_index < Progress.current.levels_won:
		return []
	return LevelCatalog.new_enemies(_level_index)


## Leads to the team for the next level, or to the map after the last one.
func _continue_journey() -> void:
	var next: int = _level_index + 1
	if next >= LevelCatalog.LEVELS.size():
		_leave_to(MAP_SCENE)
		return
	Progress.current.selected_level = next
	_leave_to(TEAM_SCENE)


## Also reachable while paused, so the pause has to end first.
func _leave_to(scene_path: String) -> void:
	if GameManager.state.is_paused:
		GameManager.toggle_pause()
	get_tree().change_scene_to_file(scene_path)


func _select(kind: LaneBattle.DefenderKind) -> void:
	_field.selected_kind = kind
	_update_hud()


func _on_tile_clicked(lane: int, tile: int) -> void:
	_battle.place(_field.selected_kind, lane, tile)


func _on_tile_dug(lane: int, tile: int) -> void:
	_battle.dig_up(lane, tile)


func _on_pause_toggled(_paused: bool) -> void:
	_update_hud()


func _update_hud() -> void:
	_sap_label.text = "Lebenssaft: %d" % _battle.sap
	_wave_label.text = "Welle %d" % _battle.current_wave()
	if not _is_endless:
		_wave_label.text += " von %d" % _battle.wave_count()
	_hint_label.text = _hint()
	_guide_label.text = "" if _guide == null or GameManager.state.is_paused else _guide.hint_for(_battle)
	# The overlay announces waves and new enemies in the same places.
	_guide_label.visible = not _overlay.is_showing_banner()
	_controls_label.visible = not _overlay.is_showing_news()
	for kind: LaneBattle.DefenderKind in _cards:
		var card: Button = _cards[kind]
		var affordable: bool = _battle.sap >= int(LaneBattle.COSTS[kind])
		card.self_modulate = Palette.AMBER if kind == _field.selected_kind else Color.WHITE
		card.modulate.a = 1.0 if affordable else 0.45
	_message_label.text = _message()
	var is_over: bool = _battle.outcome != LaneBattle.Outcome.RUNNING
	var is_won: bool = _battle.outcome == LaneBattle.Outcome.WON
	_restart_button.visible = is_over
	_restart_button.position.y = _team_button.position.y if is_won else _continue_button.position.y
	_continue_button.visible = is_won
	_map_button.visible = is_over or GameManager.state.is_paused
	_team_button.visible = _map_button.visible and not is_won
	_volume_panel.visible = GameManager.state.is_paused


## Explains what is under the mouse, otherwise the selected defender.
func _hint() -> String:
	var enemy: LaneBattle.Enemy = _field.hovered_enemy()
	if enemy != null:
		return "%s: %s" % [EnemyCatalog.NAMES[enemy.kind], EnemyCatalog.HINTS[enemy.kind]]
	var defender: LaneBattle.Defender = _field.hovered_defender()
	if defender != null:
		return "%s: %d von %d Kraft. Rechtsklick gräbt aus und gibt %d Saft zurück." % [
			DefenderCatalog.NAMES[defender.kind], ceili(defender.health), int(defender.max_health), LaneBattle.refund(defender),
		]
	return "%s: %s" % [DefenderCatalog.NAMES[_field.selected_kind], DefenderCatalog.HINTS[_field.selected_kind]]


func _message() -> String:
	if _battle.outcome == LaneBattle.Outcome.WON:
		return _victory_text
	if _battle.outcome == LaneBattle.Outcome.LOST:
		return _victory_text if _is_endless else "Der Herzbaum ist gefallen."
	if GameManager.state.is_paused:
		return "Pausiert"
	return ""
