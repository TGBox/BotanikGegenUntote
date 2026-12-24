extends Control

## Offers all modes besides the journey. None of them has to be unlocked.

const MENU_SCENE: String = "res://scenes/main_menu.tscn"
const MAP_SCENE: String = "res://scenes/level_map.tscn"
const TEAM_SCENE: String = "res://scenes/team_select.tscn"
const BATTLE_SCENE: String = "res://scenes/battle.tscn"

@onready var _cards: HBoxContainer = $Cards
@onready var _back_button: Button = $BackButton
@onready var _map_button: Button = $MapButton


func _ready() -> void:
	SoundManager.play_music("forest")
	for mode: GameMode.Kind in GameMode.BATTLES:
		var card: ModeCard = ModeCard.create(mode)
		card.pressed.connect(_play.bind(mode))
		_cards.add_child(card)
	_back_button.pressed.connect(_change_scene.bind(MENU_SCENE))
	_map_button.pressed.connect(_change_scene.bind(MAP_SCENE))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_change_scene(MENU_SCENE)


## Only the endless night uses the player's own team.
func _play(mode: GameMode.Kind) -> void:
	Progress.current.selected_mode = mode
	_change_scene(TEAM_SCENE if mode == GameMode.Kind.ENDLESS else BATTLE_SCENE)


func _change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)
