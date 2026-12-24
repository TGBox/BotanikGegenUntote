extends Control

## Title screen. The forest and the realm of the dead face each other.

const MAP_SCENE: String = "res://scenes/level_map.tscn"
const MODES_SCENE: String = "res://scenes/mode_select.tscn"
const BOOK_SCENE: String = "res://scenes/forest_book.tscn"
const SHOWN_DEFENDERS: int = 3
const SHOWN_ENEMIES: int = 2
const GROUND_LINE: float = 668.0

var _time: float = 0.0
var _defenders: Array = DefenderCatalog.NAMES.keys()
var _enemies: Array = [
	LaneBattle.EnemyKind.BONE_SERVANT, LaneBattle.EnemyKind.BELL_RINGER, LaneBattle.EnemyKind.GRAVE_LADY,
	LaneBattle.EnemyKind.CANDLE_MONK, LaneBattle.EnemyKind.FERRYMAN,
]

@onready var _play_button: Button = $PlayButton
@onready var _modes_button: Button = $ModesButton
@onready var _book_button: Button = $BookButton
@onready var _quit_button: Button = $QuitButton
@onready var _next_label: Label = $NextLabel


func _ready() -> void:
	get_window().title = "Wurzelwacht"
	SoundManager.play_music("forest")
	_play_button.pressed.connect(_change_scene.bind(MAP_SCENE))
	_modes_button.pressed.connect(_change_scene.bind(MODES_SCENE))
	_book_button.pressed.connect(_change_scene.bind(BOOK_SCENE))
	_quit_button.pressed.connect(get_tree().quit)
	_describe_journey()
	_play_button.grab_focus()
	_defenders.shuffle()
	_enemies.shuffle()


## Keeps the global pause from freezing the menu.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for index: int in range(SHOWN_DEFENDERS):
		DefenderFigure.draw(self, _defenders[index], Vector2(500.0 + index * 160.0, GROUND_LINE), Vector2.ONE * 1.45, _time + index * 0.9)
	for index: int in range(SHOWN_ENEMIES):
		var enemy: LaneBattle.Enemy = EnemyFigure.model(_enemies[index])
		EnemyFigure.draw(self, enemy, Vector2(1050.0 + index * 130.0, GROUND_LINE), Vector2.ONE * 1.45, _time + index, 0.0, 0.0)


func _describe_journey() -> void:
	var progress: Progress = Progress.current
	if progress.levels_won == 0:
		_play_button.text = "Reise beginnen"
		_next_label.text = "Zwanzig Level warten auf dich."
	elif progress.levels_won >= LevelCatalog.LEVELS.size():
		_play_button.text = "Zur Reise"
		_next_label.text = "Alle Level gewonnen, %d von %d Ringen gerettet." % [
			progress.total_rings(), LevelCatalog.LEVELS.size() * LaneBattle.MAX_LIFE_RINGS,
		]
	else:
		_play_button.text = "Reise fortsetzen"
		_next_label.text = "Als Nächstes: Level %d, %s" % [progress.levels_won + 1, LevelCatalog.LEVELS[progress.levels_won]["name"]]


func _change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)
