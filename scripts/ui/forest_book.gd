extends Control

## The forest book describes all defenders and every enemy met so far.

const MENU_SCENE: String = "res://scenes/main_menu.tscn"
const ENTRY_SIZE: Vector2 = Vector2(100.0, 100.0)
const PORTRAIT_PLACE: Vector2 = Vector2(975.0, 372.0)
const PORTRAIT_SCALE: float = 2.0
const BOSS_SCALE: float = 1.6

var _shows_enemies: bool = false
var _kind: int = 0
var _time: float = 0.0
var _known: Array = []

@onready var _grid: GridContainer = $Grid
@onready var _forest_button: Button = $ForestButton
@onready var _grave_button: Button = $GraveButton
@onready var _back_button: Button = $BackButton
@onready var _name_label: Label = $NameLabel
@onready var _values_label: Label = $ValuesLabel
@onready var _hint_label: Label = $HintLabel
@onready var _lore_label: Label = $LoreLabel


func _ready() -> void:
	SoundManager.play_music("forest")
	_forest_button.pressed.connect(_show_side.bind(false))
	_grave_button.pressed.connect(_show_side.bind(true))
	_back_button.pressed.connect(_leave)
	_show_side(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_leave()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	# The figure stands in front of a moonlit window in the page.
	draw_colored_polygon(PaperStyle.cut(Rect2(745.0, 124.0, 460.0, 266.0), 12.0, 4.0), Palette.MIST.darkened(0.5))
	SceneryArt.glow(self, Vector2(975.0, 262.0), Vector2(225.0, 130.0), Color(Palette.PALE, 0.4))
	for tree: Vector2 in [Vector2(792.0, 1.0), Vector2(850.0, 0.7), Vector2(1106.0, 0.75), Vector2(1160.0, 1.05)]:
		SceneryArt.far(self, &"fir_a", Vector2(tree.x, 372.0), Vector2.ONE * tree.y * 1.1, Palette.MIST.darkened(0.3))
	for tile: int in range(3):
		SceneryArt.far(self, &"grass_a", Vector2(829.0 + tile * 145.0, 378.0), Vector2(0.94, 1.0), Palette.MOSS)
	if not _shows_enemies:
		DefenderFigure.draw(self, _kind, PORTRAIT_PLACE, Vector2.ONE * PORTRAIT_SCALE, _time)
	elif _known.has(_kind):
		var figure_scale: float = BOSS_SCALE if LaneBattle.HEAVY_KINDS.has(_kind) else PORTRAIT_SCALE
		EnemyFigure.draw(self, EnemyFigure.model(_kind), PORTRAIT_PLACE, Vector2.ONE * figure_scale, _time)


func _show_side(shows_enemies: bool) -> void:
	_shows_enemies = shows_enemies
	_forest_button.theme_type_variation = &"" if shows_enemies else &"PrimaryButton"
	_grave_button.theme_type_variation = &"PrimaryButton" if shows_enemies else &""
	for entry: Node in _grid.get_children():
		entry.queue_free()
	_known = Progress.current.known_enemies() if shows_enemies else DefenderCatalog.NAMES.keys()
	var names: Dictionary = EnemyCatalog.NAMES if shows_enemies else DefenderCatalog.NAMES
	for kind: int in names:
		_grid.add_child(_create_entry(kind))
	_show_entry(0)


func _create_entry(kind: int) -> Button:
	var entry: Button = Button.new()
	entry.custom_minimum_size = ENTRY_SIZE
	entry.pressed.connect(_show_entry.bind(kind))
	if not _known.has(kind):
		entry.text = "?"
		return entry
	var shows_enemies: bool = _shows_enemies
	entry.draw.connect(func() -> void:
		if shows_enemies:
			EnemyFigure.draw(entry, EnemyFigure.model(kind), Vector2(52.0, 88.0), Vector2.ONE * 0.72, 1.0)
		else:
			DefenderFigure.draw(entry, kind, Vector2(50.0, 86.0), Vector2.ONE * 0.8)
	)
	return entry


func _show_entry(kind: int) -> void:
	_kind = kind
	if _shows_enemies and not _known.has(kind):
		_name_label.text = "Noch unbekannt"
		_values_label.text = ""
		_hint_label.text = "Diesem Gegner bist du noch nicht begegnet."
		_lore_label.text = ""
		return
	if _shows_enemies:
		_name_label.text = EnemyCatalog.NAMES[kind]
		_values_label.text = "Kraft %d   Tempo %s   Schaden %d" % [
			int(LaneBattle.ENEMY_HEALTH[kind]), _speed_word(LaneBattle.ENEMY_SPEED[kind]), int(LaneBattle.ENEMY_DAMAGE[kind]),
		]
		_hint_label.text = EnemyCatalog.HINTS[kind]
		_lore_label.text = EnemyCatalog.LORE[kind]
		return
	_name_label.text = DefenderCatalog.NAMES[kind]
	_values_label.text = "%d Saft   Kraft %d" % [int(LaneBattle.COSTS[kind]), int(LaneBattle.DEFENDER_HEALTH[kind])]
	if not Progress.current.unlocked_defenders().has(kind):
		_values_label.text += "   Belohnung für Level %d" % Progress.unlocking_level(kind)
	_hint_label.text = DefenderCatalog.HINTS[kind]
	_lore_label.text = DefenderCatalog.LORE[kind]


static func _speed_word(speed: float) -> String:
	if speed < 0.25:
		return "sehr langsam"
	if speed < 0.38:
		return "langsam"
	return "mittel" if speed < 0.48 else "schnell"


func _leave() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)
