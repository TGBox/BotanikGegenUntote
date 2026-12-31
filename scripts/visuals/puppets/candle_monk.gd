extends UndeadPuppet

## He wears a crown of candles. His wax has run down his whole habit.

const SHEET: Texture2D = preload("res://assets/sprites/figures/candle_monk.svg")

const PARTS: Dictionary = {
	&"robe": [Rect2(2, 2, 56, 71), Vector2(26, 28), Vector2(4, -38)],
	&"hood": [Rect2(61, 2, 51, 58), Vector2(27, 44), Vector2(2, -58)],
	&"hood_back": [Rect2(115, 2, 49, 53), Vector2(26, 38), Vector2(2, -58)],
	&"skull": [Rect2(167, 2, 45, 42), Vector2(29, 37), Vector2(2, -58)],
	&"flame": [Rect2(215, 2, 38, 38), Vector2(19, 25), Vector2(0, -16)],
	&"wax": [Rect2(2, 76, 41, 35), Vector2(20, 11), Vector2(4, -94)],
	&"belt": [Rect2(46, 76, 42, 31), Vector2(22, 3), Vector2(4, -34)],
	&"fore_arm": [Rect2(91, 76, 29, 28), Vector2(21, 20), Vector2(-4, -32), Vector2(-20, -44)],
	&"candle": [Rect2(123, 76, 16, 27), Vector2(8, 20), Vector2(0, 0)],
	&"upper_back": [Rect2(142, 76, 21, 26), Vector2(14, 7), Vector2(-6, -43)],
	&"upper_arm": [Rect2(166, 76, 25, 25), Vector2(18, 7), Vector2(7, -43)],
	&"hand": [Rect2(194, 76, 25, 22), Vector2(18, 10), Vector2(-20, -44)],
	&"claw": [Rect2(222, 76, 25, 22), Vector2(18, 10), Vector2(-24, -32)],
	&"fore_back": [Rect2(2, 114, 19, 21), Vector2(12, 11), Vector2(-13, -31), Vector2(-24, -32)],
	&"jaw": [Rect2(24, 114, 30, 19), Vector2(22, 5), Vector2(0, -60)],
	&"boot": [Rect2(57, 114, 26, 18), Vector2(17, 10), Vector2(4, 0)],
	&"glow": [Rect2(86, 114, 25, 16), Vector2(27, 22), Vector2(3, -58)],
	&"holder": [Rect2(114, 114, 28, 16), Vector2(14, 7), Vector2(-22, -44)],
}

const REACH: float = 20.0
const CANDLES: Array[Vector2] = [Vector2(-7.0, -94.0), Vector2(4.0, -97.0), Vector2(14.0, -93.0)]


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 27.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	_paint_boots(brush, motion, REACH)
	var body: Transform2D = _body(brush, &"robe", motion, REACH)
	var back: Transform2D = brush.reach(&"upper_back", &"fore_back", body, _clawing(motion, Vector2(-24.0, -32.0), 0.08), ahead, 0.25)
	brush.pose(&"claw", back, 0.1 + sin(time * 2.6) * 0.1, Vector2.ZERO, Vector2.ONE, 0.2)
	brush.show(&"robe", body)
	brush.pose(&"belt", body, sin(time * 1.9) * 0.04 + motion.recoil(0.08) * 0.1)
	var head: Transform2D = _paint_skull(brush, body, motion)
	for index: int in [1, 0, 2]:
		_paint_candle(brush, head * Transform2D((index - 1) * 0.08, CANDLES[index]), motion, index)
	brush.pose(&"wax", head)
	var arm: Transform2D = brush.reach(&"upper_arm", &"fore_arm", body, _clawing(motion, Vector2(-24.0, -38.0)), ahead)
	var holder: Transform2D = brush.turned(&"holder", arm, _hanging(arm, motion.attack(STRIKE) * -0.5))
	_paint_candle(brush, holder * Transform2D(0.0, Vector2(-22.0, -45.0)), motion, 3)
	brush.show(&"holder", holder)
	brush.pose(&"hand", arm, 0.0, Vector2(1.0, 3.0))


## The flames bend back while he walks.
static func _paint_candle(brush: PuppetBrush, place: Transform2D, motion: FigureMotion, index: int) -> void:
	brush.part(&"candle", place)
	if motion.fall < 0.0:
		var flicker: float = sin(motion.time * 11.0 + index * 2.1) * 0.5 + sin(motion.time * 17.0 + index) * 0.5
		brush.pose(&"flame", place, flicker * 0.09 + 0.3 * motion.walk + motion.attack(STRIKE, 0.04) * 0.5 - motion.recoil() * 0.5, Vector2.ZERO, Vector2(1.0 - flicker * 0.06, 1.0 + flicker * 0.14))
