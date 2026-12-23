extends Control

## Level selection along a root. Every chapter has its own page.

const MENU_SCENE: String = "res://scenes/main_menu.tscn"
const TEAM_SCENE: String = "res://scenes/team_select.tscn"
const BOOK_SCENE: String = "res://scenes/forest_book.tscn"
const STOP_SIZE: Vector2 = Vector2(66.0, 66.0)
const FIRST_STOP_X: float = 250.0
const LAST_STOP_X: float = 1070.0
const STOP_HEIGHTS: Array[float] = [420.0, 300.0, 205.0, 310.0]
const ENEMY_PLACE: Vector2 = Vector2(420.0, 692.0)

var _progress: Progress = Progress.current
var _chapter: int = 0
var _buttons: Array[Button] = []

@onready var _title_label: Label = $TitleLabel
@onready var _name_label: Label = $NameLabel
@onready var _story_label: Label = $StoryLabel
@onready var _reward_label: Label = $RewardLabel
@onready var _enemy_label: Label = $EnemyLabel
@onready var _next_button: Button = $NextButton
@onready var _back_button: Button = $BackButton
@onready var _book_button: Button = $BookButton
@onready var _endless_button: Button = $EndlessButton
@onready var _previous_page_button: Button = $PreviousPageButton
@onready var _next_page_button: Button = $NextPageButton


func _ready() -> void:
	SoundManager.play_music("forest")
	_next_button.pressed.connect(_choose_team.bind(false))
	_endless_button.pressed.connect(_choose_team.bind(true))
	_back_button.pressed.connect(_change_scene.bind(MENU_SCENE))
	_book_button.pressed.connect(_change_scene.bind(BOOK_SCENE))
	_previous_page_button.pressed.connect(_turn_page.bind(-1))
	_next_page_button.pressed.connect(_turn_page.bind(1))
	_endless_button.disabled = not _progress.is_endless_unlocked()
	if _endless_button.disabled:
		_endless_button.text = "Endlose Nacht\nab Level %d" % (LevelCatalog.ENDLESS_UNLOCK + 1)
	elif _progress.endless_best > 0:
		_endless_button.text = "Endlose Nacht\nBestleistung: Welle %d" % _progress.endless_best
	_show_chapter(LevelCatalog.chapter_of(_progress.selected_level))
	_select_level(_progress.selected_level)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_change_scene(MENU_SCENE)


func _draw() -> void:
	if _chapter == 0:
		_draw_heart_tree()
	if _chapter < LevelCatalog.CHAPTERS.size() - 1:
		_draw_gate()
	var first: int = LevelCatalog.CHAPTERS[_chapter]["first"]
	var previous: Vector2 = Vector2(100.0, 500.0) if _chapter == 0 else Vector2(0.0, 470.0)
	for index: int in range(first, first + _buttons.size()):
		var place: Vector2 = _stop_place(index)
		var tint: Color = Palette.ROOT if _progress.is_level_unlocked(index) else Palette.FLOOR_LIGHT
		draw_line(previous, place, tint, 11.0, true)
		previous = place
	if _chapter < LevelCatalog.CHAPTERS.size() - 1:
		draw_line(previous, Vector2(1212.0, 420.0), Palette.FLOOR_LIGHT, 8.0, true)
	if LevelCatalog.chapter_of(_progress.selected_level) == _chapter:
		draw_circle(_stop_place(_progress.selected_level), 46.0, Palette.AMBER)
	for index: int in range(first, first + _buttons.size()):
		if index < _progress.levels_won:
			_draw_rings(_stop_place(index) + Vector2(0.0, 48.0), _progress.best_rings[index])
	_draw_new_enemy()


func _draw_heart_tree() -> void:
	draw_rect(Rect2(76.0, 400.0, 28.0, 110.0), Palette.BARK.lightened(0.15))
	for crown: Vector3 in [Vector3(56.0, 380.0, 40.0), Vector3(124.0, 380.0, 42.0), Vector3(90.0, 335.0, 48.0)]:
		draw_circle(Vector2(crown.x, crown.y), crown.z, Palette.MOSS)


func _draw_gate() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(1170.0, 510.0), Vector2(1170.0, 380.0), Vector2(1212.0, 330.0), Vector2(1254.0, 380.0), Vector2(1254.0, 510.0),
	]), Palette.VIOLET.darkened(0.4))


## Shows how many life rings were left in the best round.
func _draw_rings(center: Vector2, rings: int) -> void:
	for ring: int in range(LaneBattle.MAX_LIFE_RINGS):
		var place: Vector2 = center + Vector2((ring - 1) * 19.0, 0.0)
		draw_circle(place, 8.5, Palette.GROUND)
		draw_arc(place, 5.5, 0.0, TAU, 20, Palette.AMBER if ring < rings else Palette.FUR.darkened(0.4), 3.0, true)


func _draw_new_enemy() -> void:
	var fresh: Array[LaneBattle.EnemyKind] = LevelCatalog.new_enemies(_progress.selected_level)
	if not fresh.is_empty():
		EnemyFigure.draw(self, EnemyFigure.model(fresh[0]), ENEMY_PLACE, Vector2.ONE * 0.75, 1.0, 0.0, 0.0)


func _stop_place(index: int) -> Vector2:
	var chapter: Dictionary = LevelCatalog.CHAPTERS[_chapter]
	var number: int = index - int(chapter["first"])
	var share: float = number / float(int(chapter["count"]) - 1)
	return Vector2(lerpf(FIRST_STOP_X, LAST_STOP_X, share), STOP_HEIGHTS[number % STOP_HEIGHTS.size()])


func _turn_page(step: int) -> void:
	_show_chapter(_chapter + step)


func _show_chapter(chapter: int) -> void:
	_chapter = clampi(chapter, 0, LevelCatalog.CHAPTERS.size() - 1)
	_title_label.text = LevelCatalog.CHAPTERS[_chapter]["name"]
	_previous_page_button.visible = _chapter > 0
	_next_page_button.visible = _chapter < LevelCatalog.CHAPTERS.size() - 1
	for button: Button in _buttons:
		button.queue_free()
	_buttons.clear()
	var first: int = LevelCatalog.CHAPTERS[_chapter]["first"]
	for index: int in range(first, first + int(LevelCatalog.CHAPTERS[_chapter]["count"])):
		_add_stop(index)
	queue_redraw()


func _add_stop(index: int) -> void:
	var button: Button = Button.new()
	button.text = str(index + 1)
	button.size = STOP_SIZE
	button.position = _stop_place(index) - STOP_SIZE / 2.0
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


func _choose_team(is_endless: bool) -> void:
	_progress.is_endless_selected = is_endless
	_change_scene(TEAM_SCENE)


func _change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)
