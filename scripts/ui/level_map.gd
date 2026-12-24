extends Control

## Level selection along a root. Every chapter has its own page.

const MENU_SCENE: String = "res://scenes/main_menu.tscn"
const TEAM_SCENE: String = "res://scenes/team_select.tscn"
const MODES_SCENE: String = "res://scenes/mode_select.tscn"
const FIRST_STOP_X: float = 250.0
const LAST_STOP_X: float = 1070.0
const STOP_HEIGHTS: Array[float] = [400.0, 285.0, 195.0, 295.0]
const ENEMY_PLACE: Vector2 = Vector2(438.0, 672.0)

var _progress: Progress = Progress.current
var _chapter: int = 0
var _stops: Array[LevelStop] = []

@onready var _title_label: Label = $TitleLabel
@onready var _name_label: Label = $NameLabel
@onready var _story_label: Label = $StoryLabel
@onready var _reward_label: Label = $RewardLabel
@onready var _enemy_label: Label = $EnemyLabel
@onready var _next_button: Button = $NextButton
@onready var _back_button: Button = $BackButton
@onready var _modes_button: Button = $ModesButton
@onready var _previous_page_button: Button = $PreviousPageButton
@onready var _next_page_button: Button = $NextPageButton


func _ready() -> void:
	SoundManager.play_music("forest")
	_next_button.pressed.connect(_choose_team)
	_modes_button.pressed.connect(_change_scene.bind(MODES_SCENE))
	_back_button.pressed.connect(_change_scene.bind(MENU_SCENE))
	_previous_page_button.pressed.connect(_turn_page.bind(-1))
	_next_page_button.pressed.connect(_turn_page.bind(1))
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
	var previous: Vector2 = Vector2(100.0, 480.0) if _chapter == 0 else Vector2(-20.0, 450.0)
	for index: int in range(first, first + _stops.size()):
		var place: Vector2 = _stop_place(index)
		_draw_root(previous, place, Palette.ROOT if _progress.is_level_unlocked(index) else Palette.FUR.darkened(0.6))
		previous = place
	if _chapter < LevelCatalog.CHAPTERS.size() - 1:
		_draw_root(previous, Vector2(1212.0, 420.0), Palette.FUR.darkened(0.6))
	_draw_new_enemy()


## The way is a root that swings from level to level.
func _draw_root(from: Vector2, to: Vector2, tint: Color) -> void:
	var bend: Vector2 = Vector2((to.x - from.x) * 0.5, 0.0)
	var points: PackedVector2Array = PackedVector2Array()
	for step: int in range(21):
		points.append(from.bezier_interpolate(from + bend, to - bend, to, step / 20.0))
	draw_polyline(Transform2D(0.0, Vector2(3.0, 6.0)) * points, Color(0.0, 0.0, 0.0, 0.3), 13.0, true)
	draw_polyline(points, tint.darkened(0.3), 13.0, true)
	draw_polyline(Transform2D(0.0, Vector2(0.0, -2.0)) * points, tint, 6.0, true)


func _draw_heart_tree() -> void:
	draw_rect(Rect2(76.0, 400.0, 28.0, 110.0), Palette.BARK.lightened(0.15))
	for crown: Vector3 in [Vector3(56.0, 380.0, 40.0), Vector3(124.0, 380.0, 42.0), Vector3(90.0, 335.0, 48.0)]:
		draw_circle(Vector2(crown.x, crown.y), crown.z, Palette.MOSS)


## The gate to the next chapter glows between two stone pillars.
func _draw_gate() -> void:
	var stone: Color = Palette.HOOD.darkened(0.45)
	draw_colored_polygon(PackedVector2Array([
		Vector2(1158.0, 510.0), Vector2(1158.0, 372.0), Vector2(1212.0, 306.0), Vector2(1266.0, 372.0), Vector2(1266.0, 510.0),
	]), stone)
	for halo: int in range(3):
		var inset: float = halo * 8.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(1174.0 + inset, 510.0), Vector2(1174.0 + inset, 384.0 + inset), Vector2(1212.0, 338.0 + inset * 1.6),
			Vector2(1250.0 - inset, 384.0 + inset), Vector2(1250.0 - inset, 510.0),
		]), Palette.GROUND.lerp(Palette.VIOLET, 0.18 + halo * 0.2))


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
	for stop: LevelStop in _stops:
		stop.queue_free()
	_stops.clear()
	var first: int = LevelCatalog.CHAPTERS[_chapter]["first"]
	for index: int in range(first, first + int(LevelCatalog.CHAPTERS[_chapter]["count"])):
		_add_stop(index)
	queue_redraw()


func _add_stop(index: int) -> void:
	var stop: LevelStop = LevelStop.new()
	stop.number = index + 1
	stop.is_won = index < _progress.levels_won
	stop.is_boss = LevelCatalog.has_boss(LevelCatalog.LEVELS[index])
	stop.rings = _progress.best_rings[index]
	stop.is_selected = index == _progress.selected_level
	stop.position = _stop_place(index) - LevelStop.STOP_SIZE / 2.0
	stop.disabled = not _progress.is_level_unlocked(index)
	stop.pressed.connect(_select_level.bind(index))
	add_child(stop)
	_stops.append(stop)


func _select_level(index: int) -> void:
	_progress.selected_level = index
	for stop: LevelStop in _stops:
		stop.is_selected = stop.number == index + 1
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


func _choose_team() -> void:
	_progress.selected_mode = GameMode.Kind.JOURNEY
	_change_scene(TEAM_SCENE)


func _change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)
