class_name ModeCard
extends Button

## A large card with a small scene, the rules and the record of one mode.

const CARD_SIZE: Vector2 = Vector2(372.0, 446.0)
const WINDOW: Rect2 = Rect2(20.0, 20.0, 332.0, 176.0)

var mode: GameMode.Kind = GameMode.Kind.ENDLESS

var _time: float = 0.0


static func create(card_mode: GameMode.Kind) -> ModeCard:
	var card: ModeCard = ModeCard.new()
	card.mode = card_mode
	card.custom_minimum_size = CARD_SIZE
	card._add_label(GameMode.NAMES[card_mode], &"TitleLabel", 208.0, 50.0, 40)
	card._add_label(GameMode.HINTS[card_mode], &"Label", 266.0, 100.0, 20)
	var record: int = int(Progress.current.records[card_mode])
	var text: String = "Noch nicht gespielt" if record == 0 else GameMode.RECORD_TEXTS[card_mode] % record
	card._add_label(text, &"BoldLabel", 386.0, 30.0, 19)
	return card


func _add_label(content: String, variation: StringName, top: float, height: float, font_size: int) -> void:
	var label: Label = Label.new()
	label.text = content
	label.theme_type_variation = variation
	label.add_theme_font_size_override("font_size", font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.position = Vector2(26.0, top)
	label.size = Vector2(CARD_SIZE.x - 52.0, height)
	add_child(label)


func _process(delta: float) -> void:
	_time += delta * (1.0 if is_hovered() or has_focus() else 0.35)
	queue_redraw()


func _draw() -> void:
	var light: Color = GameMode.BATTLES[mode]["light"]
	var top: Color = Palette.SKY.darkened(0.3)
	var bottom: Color = Palette.MIST.lerp(light, 0.4).darkened(0.25)
	draw_polygon(
		[WINDOW.position, Vector2(WINDOW.end.x, WINDOW.position.y), WINDOW.end, Vector2(WINDOW.position.x, WINDOW.end.y)],
		[top, top, bottom, bottom]
	)
	draw_circle(Vector2(292.0, 66.0), 34.0, Color(light, 0.14))
	draw_circle(Vector2(292.0, 66.0), 21.0, light.lightened(0.3), true, -1.0, true)
	draw_rect(Rect2(20.0, 168.0, 332.0, 28.0), Palette.GROUND)
	match mode:
		GameMode.Kind.ENDLESS:
			_draw_horde()
		GameMode.Kind.WANDER:
			_draw_gifts()
		GameMode.Kind.ALLEY:
			_draw_alley()
	draw_rect(WINDOW, Color(light, 0.55), false, 2.0)


## Rows of the dead, bigger from right to left.
func _draw_horde() -> void:
	for index: int in range(6):
		var enemy: LaneBattle.Enemy = EnemyFigure.model(LaneBattle.EnemyKind.BONE_SERVANT if index % 3 != 1 else LaneBattle.EnemyKind.BELL_RINGER)
		enemy.position = -_time * 0.25 + index * 0.3
		EnemyFigure.draw(self, enemy, Vector2(318.0 - index * 44.0, 176.0 + index * 1.5), Vector2.ONE * (0.55 + index * 0.1), _time + index * 0.7, 0.0, 0.0)


func _draw_gifts() -> void:
	var kinds: Array[LaneBattle.DefenderKind] = [
		LaneBattle.DefenderKind.MOON_MOTH, LaneBattle.DefenderKind.GHOST_STAG, LaneBattle.DefenderKind.WEAVER_SPIDER,
	]
	for index: int in range(kinds.size()):
		var lift: float = 6.0 * sin(_time * 1.6 + index * 1.4)
		var base: Vector2 = Vector2(78.0 + index * 102.0, 168.0)
		draw_colored_polygon(PaperStyle.cut(Rect2(base.x - 43.0, 74.0 + lift, 86.0, 104.0), 8.0, 3.0), Palette.PARCHMENT.darkened(0.12))
		DefenderFigure.draw(self, kinds[index], base + Vector2(0.0, lift), Vector2.ONE * 0.72, _time + index)


func _draw_alley() -> void:
	var travel: float = fposmod(_time * 0.55, 1.6)
	for index: int in range(3):
		var place: Vector2 = Vector2(196.0 + index * 56.0, 182.0)
		var hit_time: float = travel - 0.42 - index * 0.17
		var brush_scale: Vector2 = Vector2.ONE * 0.72
		if hit_time > 0.0:
			place += Vector2(hit_time * 90.0, -170.0 * hit_time + 260.0 * hit_time * hit_time)
			brush_scale *= maxf(1.0 - hit_time * 1.4, 0.0)
		if brush_scale.x > 0.05 and place.x < 326.0:
			EnemyFigure.draw(self, EnemyFigure.model(LaneBattle.EnemyKind.BONE_SERVANT), place, brush_scale, _time, 0.0, 0.0)
	var x: float = 48.0 + travel * 330.0
	if x < 326.0:
		RollerFigure.draw(self, HedgehogAlley.RollerKind.HEDGEHOG, Vector2(x, 158.0), 0.85, x * 0.045, _time)
