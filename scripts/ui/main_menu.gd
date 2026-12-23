extends Control

## Title screen with a small row of defenders as decoration.

const MAP_SCENE: String = "res://scenes/level_map.tscn"

var _time: float = 0.0

@onready var _play_button: Button = $PlayButton
@onready var _quit_button: Button = $QuitButton


func _ready() -> void:
	SoundManager.play_music("forest")
	_play_button.pressed.connect(_on_play_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_play_button.grab_focus()


## Keeps the global pause from freezing the menu.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var kinds: Array = DefenderCatalog.NAMES.keys()
	for index: int in range(kinds.size()):
		DefenderFigure.draw(self, kinds[index], Vector2(190.0 + index * 180.0, 646.0), Vector2.ONE * 1.35, _time + index * 0.9)


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(MAP_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()
