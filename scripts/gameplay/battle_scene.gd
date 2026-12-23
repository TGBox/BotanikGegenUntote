extends Node2D

## Runs the prototype level and connects the battle rules with field and HUD.

const NAMES: Dictionary = {
	LaneBattle.DefenderKind.THORN_WOLF: "Dornenwolf",
	LaneBattle.DefenderKind.SPORE_CIRCLE: "Sporenkreis",
}

var _battle: LaneBattle = LaneBattle.new()

@onready var _field: BattleField = $Field
@onready var _sap_label: Label = $HUD/SapLabel
@onready var _wave_label: Label = $HUD/WaveLabel
@onready var _wolf_button: Button = $HUD/WolfButton
@onready var _spore_button: Button = $HUD/SporeButton
@onready var _message_label: Label = $HUD/MessageLabel
@onready var _restart_button: Button = $HUD/RestartButton


func _ready() -> void:
	_field.tile_clicked.connect(_on_tile_clicked)
	_wolf_button.pressed.connect(_select.bind(LaneBattle.DefenderKind.THORN_WOLF))
	_spore_button.pressed.connect(_select.bind(LaneBattle.DefenderKind.SPORE_CIRCLE))
	_restart_button.pressed.connect(_start_battle)
	GameManager.pause_toggled.connect(_on_pause_toggled)
	_wolf_button.text = _card_text(1, LaneBattle.DefenderKind.THORN_WOLF)
	_spore_button.text = _card_text(2, LaneBattle.DefenderKind.SPORE_CIRCLE)
	_select(LaneBattle.DefenderKind.THORN_WOLF)
	_start_battle()


func _physics_process(delta: float) -> void:
	_battle.step(delta)
	_update_hud()


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_1, KEY_KP_1:
			_select(LaneBattle.DefenderKind.THORN_WOLF)
		KEY_2, KEY_KP_2:
			_select(LaneBattle.DefenderKind.SPORE_CIRCLE)


func _start_battle() -> void:
	_battle = LaneBattle.new()
	_field.battle = _battle
	_update_hud()


func _select(kind: LaneBattle.DefenderKind) -> void:
	_field.selected_kind = kind
	_wolf_button.set_pressed_no_signal(kind == LaneBattle.DefenderKind.THORN_WOLF)
	_spore_button.set_pressed_no_signal(kind == LaneBattle.DefenderKind.SPORE_CIRCLE)
	_wolf_button.self_modulate = BattleField.AMBER if _wolf_button.button_pressed else Color.WHITE
	_spore_button.self_modulate = BattleField.AMBER if _spore_button.button_pressed else Color.WHITE


func _on_tile_clicked(tile: int) -> void:
	_battle.place(_field.selected_kind, tile)


func _on_pause_toggled(_paused: bool) -> void:
	_update_hud()


func _update_hud() -> void:
	_sap_label.text = "Lebenssaft: %d" % _battle.sap
	_wave_label.text = "Welle %d von %d" % [_battle.current_wave(), LaneBattle.WAVES.size()]
	_message_label.text = _message()
	_restart_button.visible = _battle.outcome != LaneBattle.Outcome.RUNNING


func _message() -> String:
	if _battle.outcome == LaneBattle.Outcome.WON:
		return "Der Hain steht noch. Gewonnen!"
	if _battle.outcome == LaneBattle.Outcome.LOST:
		return "Der Herzbaum ist gefallen."
	if GameManager.state.is_paused:
		return "Pausiert"
	return ""


func _card_text(number: int, kind: LaneBattle.DefenderKind) -> String:
	return "%d  %s\n%d Saft" % [number, NAMES[kind], int(LaneBattle.COSTS[kind])]
