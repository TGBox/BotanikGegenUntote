extends Control

## Lets the player choose the defenders for the next battle.

const MAP_SCENE: String = "res://scenes/level_map.tscn"
const BATTLE_SCENE: String = "res://scenes/battle.tscn"

var _team: TeamSelection = TeamSelection.current
var _cards: Array[TeamCard] = []
var _blessings: Array[BlessingCatalog.Kind] = []

@onready var _title_label: Label = $TitleLabel
@onready var _grid: GridContainer = $Grid
@onready var _count_label: Label = $CountLabel
@onready var _blessing_button: Button = $BlessingButton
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
	_blessings = BlessingCatalog.unlocked(Progress.current.total_rings())
	if not _blessings.has(_team.blessing):
		_team.blessing = BlessingCatalog.Kind.NONE
	_blessing_button.pressed.connect(_on_blessing_pressed)
	_blessing_button.mouse_entered.connect(_show_blessing_hint)
	_start_button.pressed.connect(_start_battle)
	_back_button.pressed.connect(_change_scene.bind(MAP_SCENE))
	var progress: Progress = Progress.current
	_title_label.text = "Endlose Nacht" if progress.is_endless_selected else "Level %d: %s" % [progress.selected_level + 1, LevelCatalog.LEVELS[progress.selected_level]["name"]]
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
	_count_label.text = "Wähle dein Team: %d von %d" % [_team.members.size(), TeamSelection.MAX_SIZE]
	_blessing_button.text = "Segen: %s" % BlessingCatalog.NAMES[_team.blessing]
	_start_button.disabled = not _team.is_ready()


func _show_hint(kind: LaneBattle.DefenderKind) -> void:
	_hint_label.text = "%s: %s" % [DefenderCatalog.NAMES[kind], DefenderCatalog.HINTS[kind]]


func _on_blessing_pressed() -> void:
	_team.cycle_blessing(_blessings)
	_update_view()
	_show_blessing_hint()


## Also tells how many life rings are missing for the next blessing.
func _show_blessing_hint() -> void:
	var text: String = BlessingCatalog.HINTS[_team.blessing]
	var rings: int = Progress.current.total_rings()
	for kind: BlessingCatalog.Kind in BlessingCatalog.RINGS_NEEDED:
		if int(BlessingCatalog.RINGS_NEEDED[kind]) > rings:
			text += "\n%s ab %d geretteten Ringen, du hast %d." % [BlessingCatalog.NAMES[kind], BlessingCatalog.RINGS_NEEDED[kind], rings]
			break
	_hint_label.text = text


func _start_battle() -> void:
	if _team.save_to(TeamSelection.SAVE_PATH) != OK:
		push_warning("Team konnte nicht gespeichert werden.")
	_change_scene(BATTLE_SCENE)


func _change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)
