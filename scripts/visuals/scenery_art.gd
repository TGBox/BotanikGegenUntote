class_name SceneryArt
extends RefCounted

## Parts of forest, graves and effects from the scenery sheets. Each part has
## its region on the sheet and the point inside it that stands on the ground.

const FAR: Texture2D = preload("res://assets/sprites/scenery/far_scenery.svg")
const GROUND: Texture2D = preload("res://assets/sprites/scenery/ground_scenery.svg")
const GATE: Texture2D = preload("res://assets/sprites/scenery/grave_gate.svg")
const EFFECTS: Texture2D = preload("res://assets/sprites/scenery/effects.svg")
const SHEET_SCALE: float = 4.0

## Grey silhouettes that take on the colour of their distance.
const FAR_PARTS: Dictionary = {
	&"fir_b": [Rect2(2, 2, 108, 168), Vector2(54, 161)],
	&"bare_b": [Rect2(113, 2, 101, 166), Vector2(57, 159)],
	&"lighthouse": [Rect2(217, 2, 68, 161), Vector2(34, 154)],
	&"arch": [Rect2(288, 2, 112, 151), Vector2(56, 144)],
	&"fir_a": [Rect2(403, 2, 108, 148), Vector2(54, 141)],
	&"mast_a": [Rect2(514, 2, 75, 143), Vector2(30, 136)],
	&"fir_snow_a": [Rect2(592, 2, 112, 143), Vector2(56, 136)],
	&"willow": [Rect2(707, 2, 120, 137), Vector2(62, 130)],
	&"bare_a": [Rect2(2, 173, 100, 137), Vector2(48, 130)],
	&"keep": [Rect2(105, 173, 84, 137), Vector2(40, 130)],
	&"oak_a": [Rect2(192, 173, 113, 136), Vector2(54, 129)],
	&"crag_a": [Rect2(308, 173, 116, 131), Vector2(54, 124)],
	&"oak_b": [Rect2(427, 173, 93, 122), Vector2(43, 115)],
	&"fir_c": [Rect2(523, 173, 106, 120), Vector2(53, 113)],
	&"ice_crag": [Rect2(632, 173, 128, 119), Vector2(62, 114)],
	&"mast_b": [Rect2(763, 173, 64, 115), Vector2(40, 108)],
	&"fir_snow_b": [Rect2(2, 313, 102, 114), Vector2(51, 107)],
	&"bare_c": [Rect2(107, 313, 80, 112), Vector2(27, 105)],
	&"pillar": [Rect2(190, 313, 36, 105), Vector2(18, 98)],
	&"wreck": [Rect2(229, 313, 168, 99), Vector2(86, 92)],
	&"grave_d": [Rect2(400, 313, 92, 99), Vector2(46, 92)],
	&"crag_b": [Rect2(495, 313, 137, 97), Vector2(64, 90)],
	&"reeds_a": [Rect2(635, 313, 67, 85), Vector2(32, 78)],
	&"roof": [Rect2(705, 313, 108, 84), Vector2(54, 70)],
	&"reeds_b": [Rect2(2, 430, 49, 84), Vector2(28, 77)],
	&"grave_b": [Rect2(54, 430, 38, 57), Vector2(19, 50)],
	&"grave_a": [Rect2(95, 430, 34, 50), Vector2(17, 43)],
	&"grave_c": [Rect2(132, 430, 38, 42), Vector2(19, 33)],
	&"grave_e": [Rect2(173, 430, 88, 42), Vector2(44, 35)],
	&"grass_a": [Rect2(264, 430, 165, 32), Vector2(81, 24)],
	&"grass_b": [Rect2(432, 430, 162, 31), Vector2(81, 23)],
}
const GROUND_PARTS: Dictionary = {
	&"parched": [Rect2(2, 2, 100, 104), Vector2(50, 52)],
	&"ice": [Rect2(105, 2, 102, 104), Vector2(51, 52)],
	&"candle": [Rect2(210, 2, 48, 48), Vector2(24, 38)],
	&"crystal": [Rect2(261, 2, 48, 48), Vector2(24, 34)],
	&"pit": [Rect2(312, 2, 98, 44), Vector2(49, 21)],
	&"icicle": [Rect2(2, 109, 44, 44), Vector2(22, 32)],
	&"glowcaps": [Rect2(49, 109, 42, 42), Vector2(21, 28)],
	&"pond": [Rect2(94, 109, 100, 42), Vector2(50, 21)],
	&"fern": [Rect2(197, 109, 56, 41), Vector2(28, 34)],
	&"rose_hips": [Rect2(256, 109, 36, 40), Vector2(18, 32)],
	&"kelp": [Rect2(295, 109, 34, 38), Vector2(17, 32)],
	&"moor_a": [Rect2(332, 109, 40, 30), Vector2(19, 23)],
	&"root_b": [Rect2(2, 156, 111, 30), Vector2(6, 6)],
	&"tuft_c": [Rect2(116, 156, 45, 29), Vector2(22, 22)],
	&"root_a": [Rect2(164, 156, 138, 29), Vector2(7, 17)],
	&"frost_a": [Rect2(305, 156, 37, 28), Vector2(19, 21)],
	&"snow_stone": [Rect2(345, 156, 38, 28), Vector2(18, 21)],
	&"flower": [Rect2(386, 156, 24, 27), Vector2(12, 21)],
	&"leaves": [Rect2(2, 189, 43, 27), Vector2(21, 17)],
	&"skull": [Rect2(48, 189, 32, 27), Vector2(16, 19)],
	&"tuft_a": [Rect2(83, 189, 37, 26), Vector2(18, 19)],
	&"dry_a": [Rect2(123, 189, 39, 25), Vector2(21, 18)],
	&"ash_a": [Rect2(165, 189, 39, 25), Vector2(18, 18)],
	&"snow_a": [Rect2(207, 189, 61, 24), Vector2(29, 14)],
	&"tuft_b": [Rect2(271, 189, 32, 23), Vector2(15, 16)],
	&"clover": [Rect2(306, 189, 30, 23), Vector2(15, 17)],
	&"shrooms": [Rect2(339, 189, 34, 23), Vector2(17, 16)],
	&"bone": [Rect2(376, 189, 35, 23), Vector2(17, 12)],
	&"shell": [Rect2(2, 219, 26, 23), Vector2(13, 16)],
	&"cracks": [Rect2(31, 219, 45, 23), Vector2(22, 11)],
	&"frost_b": [Rect2(79, 219, 33, 23), Vector2(18, 16)],
	&"dry_b": [Rect2(115, 219, 32, 22), Vector2(16, 15)],
	&"stone_moss": [Rect2(150, 219, 34, 22), Vector2(16, 15)],
	&"plank": [Rect2(187, 219, 69, 22), Vector2(34, 11)],
	&"ash_b": [Rect2(259, 219, 37, 21), Vector2(18, 14)],
	&"stone_a": [Rect2(299, 219, 34, 21), Vector2(16, 14)],
	&"snow_b": [Rect2(336, 219, 39, 20), Vector2(19, 11)],
	&"starfish": [Rect2(378, 219, 26, 19), Vector2(13, 9)],
	&"stone_b": [Rect2(2, 245, 34, 18), Vector2(16, 11)],
	&"twig": [Rect2(39, 245, 38, 18), Vector2(19, 11)],
}
const GATE_PARTS: Dictionary = {
	&"gate": [Rect2(2, 2, 76, 108), Vector2(38, 104)],
}
const EFFECT_PARTS: Dictionary = {
	&"glow": [Rect2(2, 2, 64, 64), Vector2(32, 32)],
	&"wave": [Rect2(69, 2, 64, 64), Vector2(32, 32)],
	&"star": [Rect2(136, 2, 48, 48), Vector2(24, 24)],
	&"scratch": [Rect2(2, 69, 56, 48), Vector2(28, 26)],
	&"puff": [Rect2(61, 69, 42, 38), Vector2(21, 20)],
	&"drop": [Rect2(106, 69, 20, 25), Vector2(10, 13)],
	&"flake": [Rect2(129, 69, 22, 22), Vector2(11, 11)],
	&"leaf": [Rect2(154, 69, 31, 18), Vector2(17, 9)],
	&"dry_leaf": [Rect2(2, 120, 31, 18), Vector2(17, 9)],
	&"spark": [Rect2(36, 120, 18, 18), Vector2(9, 9)],
	&"crumb": [Rect2(57, 120, 18, 17), Vector2(9, 9)],
	&"splinter": [Rect2(78, 120, 23, 16), Vector2(12, 8)],
	&"shard": [Rect2(104, 120, 26, 16), Vector2(13, 8)],
}


static func far(canvas: CanvasItem, name: StringName, base: Vector2, size: Vector2, tint: Color) -> void:
	_draw(canvas, FAR, FAR_PARTS[name], Transform2D(0.0, size, 0.0, base), tint)


static func ground(canvas: CanvasItem, name: StringName, base: Vector2, size: Vector2 = Vector2.ONE, tint: Color = Color.WHITE) -> void:
	_draw(canvas, GROUND, GROUND_PARTS[name], Transform2D(0.0, size, 0.0, base), tint)


static func gate(canvas: CanvasItem, base: Vector2, size: float, tint: Color) -> void:
	_draw(canvas, GATE, GATE_PARTS[&"gate"], Transform2D(0.0, Vector2.ONE * size, 0.0, base), tint)


static func effect(canvas: CanvasItem, name: StringName, center: Vector2, angle: float, size: Vector2, tint: Color) -> void:
	_draw(canvas, EFFECTS, EFFECT_PARTS[name], Transform2D(angle, size, 0.0, center), tint)


## A soft light without visible steps.
static func glow(canvas: CanvasItem, center: Vector2, radius: Vector2, tint: Color) -> void:
	effect(canvas, &"glow", center, 0.0, radius / 32.0, tint)


## A soft ring that spreads over the ground.
static func wave(canvas: CanvasItem, center: Vector2, radius: Vector2, tint: Color) -> void:
	effect(canvas, &"wave", center, 0.0, radius / 28.0, tint)


static func _draw(canvas: CanvasItem, sheet: Texture2D, part: Array, place: Transform2D, tint: Color) -> void:
	var region: Rect2 = part[0]
	var joint: Vector2 = part[1]
	canvas.draw_set_transform_matrix(place)
	canvas.draw_texture_rect_region(sheet, Rect2(-joint, region.size), Rect2(region.position * SHEET_SCALE, region.size * SHEET_SCALE), tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
