extends Node2D

## Runs the level and connects the battle rules with field and HUD.

const TEAM_SCENE: String = "res://scenes/team_select.tscn"

@export var card_style: StyleBox

var _battle: LaneBattle = null
var _cards: Dictionary = {}
var _team: Array[LaneBattle.DefenderKind] = TeamSelection.current.members

@onready var _field: BattleField = $Field
@onready var _sap_label: Label = $HUD/SapLabel
@onready var _wave_label: Label = $HUD/WaveLabel
@onready var _card_bar: HBoxContainer = $HUD/CardBar
@onready var _hint_label: Label = $HUD/HintLabel
@onready var _message_label: Label = $HUD/MessageLabel
@onready var _restart_button: Button = $HUD/RestartButton
@onready var _team_button: Button = $HUD/TeamButton


func _ready() -> void:
	_field.tile_clicked.connect(_on_tile_clicked)
	_restart_button.pressed.connect(_start_battle)
	_team_button.pressed.connect(_change_team)
	GameManager.pause_toggled.connect(_on_pause_toggled)
	for kind: LaneBattle.DefenderKind in _team:
		_add_card(kind)
	_start_battle()
	_select(_team[0])


func _physics_process(delta: float) -> void:
	_battle.step(delta)
	_update_hud()


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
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
	_battle = LaneBattle.new(LaneBattle.WAVES, randi())
	_field.battle = _battle
	_update_hud()


## Also reachable while paused, so the pause has to end first.
func _change_team() -> void:
	if GameManager.state.is_paused:
		GameManager.toggle_pause()
	get_tree().change_scene_to_file(TEAM_SCENE)


func _select(kind: LaneBattle.DefenderKind) -> void:
	_field.selected_kind = kind
	_hint_label.text = "%s: %s" % [DefenderCatalog.NAMES[kind], DefenderCatalog.HINTS[kind]]
	_update_hud()


func _on_tile_clicked(lane: int, tile: int) -> void:
	_battle.place(_field.selected_kind, lane, tile)


func _on_pause_toggled(_paused: bool) -> void:
	_update_hud()


func _update_hud() -> void:
	_sap_label.text = "Lebenssaft: %d" % _battle.sap
	_wave_label.text = "Welle %d von %d" % [_battle.current_wave(), LaneBattle.WAVES.size()]
	for kind: LaneBattle.DefenderKind in _cards:
		var card: Button = _cards[kind]
		var affordable: bool = _battle.sap >= int(LaneBattle.COSTS[kind])
		card.self_modulate = BattleField.AMBER if kind == _field.selected_kind else Color.WHITE
		card.modulate.a = 1.0 if affordable else 0.45
	_message_label.text = _message()
	var is_over: bool = _battle.outcome != LaneBattle.Outcome.RUNNING
	_restart_button.visible = is_over
	_team_button.visible = is_over or GameManager.state.is_paused


func _message() -> String:
	if _battle.outcome == LaneBattle.Outcome.WON:
		return "Der Hain steht noch. Gewonnen!"
	if _battle.outcome == LaneBattle.Outcome.LOST:
		return "Der Herzbaum ist gefallen."
	if GameManager.state.is_paused:
		return "Pausiert"
	return ""
