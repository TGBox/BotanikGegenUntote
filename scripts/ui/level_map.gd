extends Control

## Level selection along a root that runs from the heart tree to the crypt.

const MENU_SCENE: String = "res://scenes/main_menu.tscn"
const TEAM_SCENE: String = "res://scenes/team_select.tscn"
const STOPS: Array[Vector2] = [
	Vector2(260.0, 430.0), Vector2(410.0, 250.0), Vector2(580.0, 400.0),
	Vector2(750.0, 230.0), Vector2(910.0, 390.0), Vector2(1080.0, 250.0),
]
const STOP_SIZE: Vector2 = Vector2(76.0, 76.0)
const ROOT_COLOR: Color = Color("8a6244")

var _progress: Progress = Progress.current
var _buttons: Array[Button] = []

@onready var _name_label: Label = $NameLabel
@onready var _story_label: Label = $StoryLabel
@onready var _reward_label: Label = $RewardLabel
@onready var _next_button: Button = $NextButton
@onready var _back_button: Button = $BackButton


func _ready() -> void:
	for index: int in range(LevelCatalog.LEVELS.size()):
		_add_stop(index)
	_next_button.pressed.connect(_change_scene.bind(TEAM_SCENE))
	_back_button.pressed.connect(_change_scene.bind(MENU_SCENE))
	_select_level(_progress.selected_level)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_change_scene(MENU_SCENE)


func _draw() -> void:
	draw_rect(Rect2(76.0, 400.0, 28.0, 110.0), BattleField.BARK.lightened(0.15))
	for crown: Vector3 in [Vector3(56.0, 380.0, 40.0), Vector3(124.0, 380.0, 42.0), Vector3(90.0, 335.0, 48.0)]:
		draw_circle(Vector2(crown.x, crown.y), crown.z, BattleField.MOSS)
	draw_colored_polygon(PackedVector2Array([
		Vector2(1170.0, 510.0), Vector2(1170.0, 380.0), Vector2(1212.0, 330.0), Vector2(1254.0, 380.0), Vector2(1254.0, 510.0),
	]), BattleField.VIOLET.darkened(0.4))
	var previous: Vector2 = Vector2(100.0, 500.0)
	for index: int in range(STOPS.size()):
		var reached: bool = _progress.is_level_unlocked(index)
		draw_line(previous, STOPS[index], ROOT_COLOR if reached else BattleField.FLOOR_LIGHT, 12.0 - index)
		previous = STOPS[index]
	draw_line(previous, Vector2(1212.0, 420.0), BattleField.FLOOR_LIGHT, 6.0)
	draw_circle(STOPS[_progress.selected_level], 50.0, BattleField.AMBER)


func _add_stop(index: int) -> void:
	var button: Button = Button.new()
	button.text = str(index + 1)
	button.size = STOP_SIZE
	button.position = STOPS[index] - STOP_SIZE / 2.0
	button.disabled = not _progress.is_level_unlocked(index)
	button.pressed.connect(_select_level.bind(index))
	add_child(button)
	_buttons.append(button)


func _select_level(index: int) -> void:
	_progress.selected_level = index
	var level: Dictionary = LevelCatalog.LEVELS[index]
	_name_label.text = "Level %d: %s" % [index + 1, level["name"]]
	_story_label.text = level["story"]
	_reward_label.text = _reward_text(index)
	queue_redraw()


func _reward_text(index: int) -> String:
	if index < _progress.levels_won:
		return "Bereits gewonnen"
	var reward: int = int(LevelCatalog.LEVELS[index]["reward"])
	if reward == LevelCatalog.NO_REWARD:
		return ""
	return "Belohnung: %s" % DefenderCatalog.NAMES[reward]


func _change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)
