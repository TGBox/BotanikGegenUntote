extends Control

## Title screen with a small row of defenders as decoration.

const MAP_SCENE: String = "res://scenes/level_map.tscn"
const BOOK_SCENE: String = "res://scenes/forest_book.tscn"
const SHOWN_FIGURES: int = 6

var _time: float = 0.0
var _shown_kinds: Array = DefenderCatalog.NAMES.keys()

@onready var _play_button: Button = $PlayButton
@onready var _book_button: Button = $BookButton
@onready var _quit_button: Button = $QuitButton


func _ready() -> void:
	get_window().title = "Wurzelwacht"
	SoundManager.play_music("forest")
	_play_button.pressed.connect(_on_play_pressed)
	_book_button.pressed.connect(_on_book_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_play_button.grab_focus()
	_shown_kinds.shuffle()
	_shown_kinds.resize(SHOWN_FIGURES)


## Keeps the global pause from freezing the menu.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for index: int in range(_shown_kinds.size()):
		DefenderFigure.draw(self, _shown_kinds[index], Vector2(190.0 + index * 180.0, 648.0), Vector2.ONE * 1.1, _time + index * 0.9)


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(MAP_SCENE)


func _on_book_pressed() -> void:
	get_tree().change_scene_to_file(BOOK_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()
