class_name GiftCard
extends Button

## One of three gifts between two nights.

const CARD_SIZE: Vector2 = Vector2(264.0, 316.0)

const SIGNS: Dictionary = {
	WanderRun.GiftKind.SAP: Glyph.Kind.DROP,
	WanderRun.GiftKind.LIFE_RING: Glyph.Kind.RING,
	WanderRun.GiftKind.TOUGH_BARK: Glyph.Kind.SHIELD,
	WanderRun.GiftKind.SWIFT_NIGHT: Glyph.Kind.MOON,
	WanderRun.GiftKind.RICH_COMPOST: Glyph.Kind.LEAF,
}

var gift: WanderRun.Gift = null

var _time: float = 0.0


static func create(offered: WanderRun.Gift) -> GiftCard:
	var card: GiftCard = GiftCard.new()
	card.gift = offered
	card.custom_minimum_size = CARD_SIZE
	card.focus_mode = Control.FOCUS_NONE
	var label: Label = Label.new()
	label.text = offered.hint()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 18)
	label.position = Vector2(20.0, 204.0)
	label.size = Vector2(CARD_SIZE.x - 40.0, 96.0)
	card.add_child(label)
	return card


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var middle: float = CARD_SIZE.x / 2.0
	draw_circle(Vector2(middle, 88.0), 66.0, Color(Palette.GROUND, 0.35), true, -1.0, true)
	if gift.kind == WanderRun.GiftKind.DEFENDER:
		DefenderFigure.draw(self, gift.defender, Vector2(middle, 142.0), Vector2.ONE * 1.25, _time)
		Glyph.draw(self, Glyph.Kind.DROP, Vector2(26.0, 28.0), 10.0, Palette.WATER.lightened(0.2))
		draw_string(Lettering.BOLD, Vector2(40.0, 36.0), str(LaneBattle.COSTS[gift.defender]), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Palette.PARCHMENT)
	else:
		Glyph.draw(self, SIGNS[gift.kind], Vector2(middle, 88.0), 38.0 + 2.0 * sin(_time * 2.0), Palette.AMBER)
	var title: String = gift.title()
	Lettering.centered(self, Lettering.TITLE, title, Vector2(middle, 192.0), Lettering.fitting_size(Lettering.TITLE, title, CARD_SIZE.x - 30.0, 32), Palette.AMBER)
