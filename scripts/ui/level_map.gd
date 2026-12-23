extends Control

## Level selection along a root that runs from the heart tree to the crypt.

const MENU_SCENE: String = "res://scenes/main_menu.tscn"
const TEAM_SCENE: String = "res://scenes/team_select.tscn"
const STOPS: Array[Vector2] = [
	Vector2(200.0, 430.0), Vector2(280.0, 310.0), Vector2(360.0, 190.0), Vector2(440.0, 310.0),
	Vector2(520.0, 430.0), Vector2(600.0, 310.0), Vector2(680.0, 190.0), Vector2(760.0, 310.0),
	Vector2(840.0, 430.0), Vector2(920.0, 310.0), Vector2(1000.0, 190.0), Vector2(1080.0, 310.0),
]
const STOP_SIZE: Vector2 = Vector2(62.0, 62.0)
const ENEMY_PLACE: Vector2 = Vector2(420.0, 692.0)

var _progress: Progress = Progress.current
var _buttons: Array[Button] = []

@onready var _name_label: Label = $NameLabel
@onready var _story_label: Label = $StoryLabel
@onready var _reward_label: Label = $RewardLabel
@onready var _enemy_label: Label = $EnemyLabel
@onready var _next_button: Button = $NextButton
@onready var _back_button: Button = $BackButton


func _ready() -> void:
	SoundManager.play_music("forest")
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
	draw_rect(Rect2(76.0, 400.0, 28.0, 110.0), Palette.BARK.lightened(0.15))
	for crown: Vector3 in [Vector3(56.0, 380.0, 40.0), Vector3(124.0, 380.0, 42.0), Vector3(90.0, 335.0, 48.0)]:
		draw_circle(Vector2(crown.x, crown.y), crown.z, Palette.MOSS)
	draw_colored_polygon(PackedVector2Array([
		Vector2(1170.0, 510.0), Vector2(1170.0, 380.0), Vector2(1212.0, 330.0), Vector2(1254.0, 380.0), Vector2(1254.0, 510.0),
	]), Palette.VIOLET.darkened(0.4))
	var previous: Vector2 = Vector2(100.0, 500.0)
	for index: int in range(STOPS.size()):
		var reached: bool = _progress.is_level_unlocked(index)
		draw_line(previous, STOPS[index], Palette.ROOT if reached else Palette.FLOOR_LIGHT, 12.0 - index * 0.5)
		previous = STOPS[index]
	draw_line(previous, Vector2(1212.0, 420.0), Palette.FLOOR_LIGHT, 6.0)
	draw_circle(STOPS[_progress.selected_level], 42.0, Palette.AMBER)
	var fresh: Array[LaneBattle.EnemyKind] = LevelCatalog.new_enemies(_progress.selected_level)
	if not fresh.is_empty():
		var enemy: LaneBattle.Enemy = LaneBattle.Enemy.new()
		enemy.kind = fresh[0]
		EnemyFigure.draw(self, enemy, ENEMY_PLACE, Vector2.ONE * 0.75, 1.0, 0.0, 0.0)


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
	_enemy_label.text = _enemy_text(index)
	queue_redraw()


func _reward_text(index: int) -> String:
	if index < _progress.levels_won:
		return "Bereits gewonnen"
	var reward: int = int(LevelCatalog.LEVELS[index]["reward"])
	if reward == LevelCatalog.NO_REWARD:
		return ""
	return "Belohnung: %s" % DefenderCatalog.NAMES[reward]


func _enemy_text(index: int) -> String:
	var lines: PackedStringArray = []
	for kind: LaneBattle.EnemyKind in LevelCatalog.new_enemies(index):
		lines.append("Neuer Gegner: %s. %s" % [EnemyCatalog.NAMES[kind], EnemyCatalog.HINTS[kind]])
	return "\n".join(lines)


func _change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)
