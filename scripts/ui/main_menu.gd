extends Control

## Title screen with a small row of defenders as decoration.

const TEAM_SCENE: String = "res://scenes/team_select.tscn"

@onready var _play_button: Button = $PlayButton
@onready var _quit_button: Button = $QuitButton


func _ready() -> void:
	_play_button.pressed.connect(_on_play_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_play_button.grab_focus()


## Keeps the global pause from freezing the menu.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()


func _draw() -> void:
	draw_circle(Vector2(640.0, 190.0), 120.0, Color(BattleField.AMBER, 0.18))
	draw_rect(Rect2(0.0, 640.0, 1280.0, 80.0), BattleField.GROUND)
	var kinds: Array = DefenderCatalog.NAMES.keys()
	for index: int in range(kinds.size()):
		DefenderFigure.draw(self, kinds[index], Vector2(190.0 + index * 180.0, 640.0), 1.2)


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(TEAM_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()
