extends Control

## Lets the player choose the defenders for the next battle.

const MAP_SCENE: String = "res://scenes/level_map.tscn"
const BATTLE_SCENE: String = "res://scenes/battle.tscn"

var _team: TeamSelection = TeamSelection.current
var _cards: Array[TeamCard] = []

@onready var _grid: GridContainer = $Grid
@onready var _count_label: Label = $CountLabel
@onready var _hint_label: Label = $HintLabel
@onready var _start_button: Button = $StartButton
@onready var _back_button: Button = $BackButton


func _ready() -> void:
	SoundManager.play_music("forest")
	var unlocked: Array[LaneBattle.DefenderKind] = Progress.current.unlocked_defenders()
	_team.prepare(unlocked)
	for kind: LaneBattle.DefenderKind in DefenderCatalog.NAMES:
		var card: TeamCard = TeamCard.create(kind, unlocked.has(kind))
		card.pressed.connect(_on_card_pressed.bind(kind))
		card.mouse_entered.connect(_show_hint.bind(kind))
		_grid.add_child(card)
		_cards.append(card)
	_start_button.pressed.connect(_start_battle)
	_back_button.pressed.connect(_change_scene.bind(MAP_SCENE))
	_update_view()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_change_scene(MAP_SCENE)


func _on_card_pressed(kind: LaneBattle.DefenderKind) -> void:
	var changed: bool = _team.toggle(kind)
	_update_view()
	if not changed:
		_count_label.text = "Dein Team ist voll. Nimm zuerst jemanden heraus."


func _update_view() -> void:
	for card: TeamCard in _cards:
		card.is_member = _team.members.has(card.kind)
	_count_label.text = "%d von %d gewählt" % [_team.members.size(), TeamSelection.MAX_SIZE]
	_start_button.disabled = not _team.is_ready()


func _show_hint(kind: LaneBattle.DefenderKind) -> void:
	_hint_label.text = "%s: %s" % [DefenderCatalog.NAMES[kind], DefenderCatalog.HINTS[kind]]


func _start_battle() -> void:
	if _team.save_to(TeamSelection.SAVE_PATH) != OK:
		push_warning("Team konnte nicht gespeichert werden.")
	_change_scene(BATTLE_SCENE)


func _change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)
