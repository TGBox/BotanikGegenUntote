extends UndeadPuppet

## He rows two lost souls across the land. They get off when his boat sinks.

const SHEET: Texture2D = preload("res://assets/sprites/figures/ferryman.svg")

const PARTS: Dictionary = {
	&"oar": [Rect2(2, 2, 21, 99), Vector2(13, 41), Vector2(6, -40)],
	&"cloak": [Rect2(26, 2, 45, 67), Vector2(20, 56), Vector2(12, -10)],
	&"hood": [Rect2(74, 2, 49, 56), Vector2(25, 42), Vector2(12, -58)],
	&"hood_back": [Rect2(126, 2, 46, 51), Vector2(23, 37), Vector2(12, -58)],
	&"hull": [Rect2(2, 104, 115, 48), Vector2(58, 34), Vector2(0, -4)],
	&"skull": [Rect2(120, 104, 43, 40), Vector2(26, 35), Vector2(12, -58)],
	&"lantern": [Rect2(166, 104, 38, 38), Vector2(26, 20), Vector2(-50, -28)],
	&"ghost_front": [Rect2(207, 104, 25, 23), Vector2(13, 20), Vector2(-12, -16)],
	&"upper_arm": [Rect2(235, 104, 16, 23), Vector2(10, 6), Vector2(20, -42)],
	&"ghost": [Rect2(2, 155, 22, 21), Vector2(11, 18), Vector2(-30, -16)],
	&"fore_arm": [Rect2(27, 155, 20, 20), Vector2(13, 12), Vector2(16, -31), Vector2(5, -34)],
	&"jaw": [Rect2(50, 155, 28, 17), Vector2(21, 3), Vector2(11, -60)],
	&"fist": [Rect2(81, 155, 16, 16), Vector2(9, 8), Vector2(5, -34)],
	&"glow": [Rect2(100, 155, 24, 15), Vector2(26, 21), Vector2(14, -58)],
	&"water": [Rect2(127, 155, 88, 12), Vector2(50, 6), Vector2(0, 4)],
}

const STROKES_PER_TILE: float = 1.1


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 46.0
	fight_distance = 8.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var strike: float = motion.attack(STRIKE)
	var row: float = -motion.stride * STROKES_PER_TILE * TAU
	var pull: float = sin(row) * motion.walk
	var rock: float = sin(time * 1.7) * 0.025 + sin(row - 0.8) * 0.04 * motion.walk - strike * 0.06 + motion.recoil() * 0.07
	brush.pose(&"water", Transform2D.IDENTITY, 0.0, Vector2(sin(time * 2.0) * 4.0, sin(time * 3.1) * 0.8))
	var boat: Transform2D = brush.turned(&"hull", Transform2D.IDENTITY, rock, Vector2(-strike * 5.0 + motion.recoil() * 3.0, sin(time * 1.7 + 1.0) * 1.2 - 1.0))
	var body: Transform2D = brush.turned(&"cloak", boat, -rock * 0.5 - pull * 0.1 - strike * 0.12)
	brush.show(&"cloak", body)
	# The passengers duck when the boat is hit.
	for passenger: int in range(2):
		var bob: float = sin(time * 2.0 + passenger * 1.7) * 1.5 + absf(motion.recoil(0.05 * passenger)) * 6.0
		brush.pose(&"ghost" if passenger == 0 else &"ghost_front", boat, sin(time * 1.3 + passenger * 2.0) * 0.1, Vector2(0.0, bob))
	brush.show(&"hull", boat)
	brush.pose(&"lantern", boat, sin(time * 2.2) * 0.05)
	# The oar turns around his fist. In a fight it comes down on the prey.
	var lift: float = maxf(-strike, 0.0)
	var fist: Vector2 = body * Vector2(3.0 - pull * 6.0, -33.0 - cos(row) * 3.0 * motion.walk - lift * 12.0)
	fist.x -= maxf(strike, 0.0) * 8.0
	var oar_turn: float = 0.08 + pull * 0.35 + lift * 0.5 - maxf(strike, 0.0) * 1.15
	brush.part(&"oar", Transform2D(oar_turn, fist))
	_paint_skull(brush, body, motion)
	brush.reach(&"upper_arm", &"fore_arm", body, fist, ahead)
	brush.part(&"fist", Transform2D(oar_turn, fist))
