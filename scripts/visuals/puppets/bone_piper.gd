extends UndeadPuppet

## He dances through the graves and plays a flute made of bone. The dead around
## him walk to his beat.

const SHEET: Texture2D = preload("res://assets/sprites/figures/bone_piper.svg")

const PARTS: Dictionary = {
	&"tunic": [Rect2(2, 2, 49, 63), Vector2(25, 43), Vector2(5, -26)],
	&"skull": [Rect2(54, 2, 45, 42), Vector2(29, 37), Vector2(2, -60)],
	&"feather": [Rect2(102, 2, 36, 34), Vector2(6, 29), Vector2(12, -90)],
	&"cap": [Rect2(141, 2, 57, 34), Vector2(35, 20), Vector2(4, -88)],
	&"fore_arm": [Rect2(201, 2, 27, 26), Vector2(23, 22), Vector2(-1, -36), Vector2(-20, -54)],
	&"thigh": [Rect2(231, 2, 18, 25), Vector2(9, 8), Vector2(5, -22), Vector2(5, -12)],
	&"ruff": [Rect2(2, 68, 40, 25), Vector2(19, 11), Vector2(3, -57)],
	&"shin": [Rect2(45, 68, 16, 24), Vector2(8, 8), Vector2(5, -12), Vector2(5, -3)],
	&"fore_back": [Rect2(64, 68, 25, 24), Vector2(21, 20), Vector2(-9, -36), Vector2(-26, -52)],
	&"note": [Rect2(92, 68, 21, 24), Vector2(8, 17), Vector2(0, 0)],
	&"upper_back": [Rect2(116, 68, 16, 21), Vector2(11, 5), Vector2(-3, -47)],
	&"flute": [Rect2(135, 68, 44, 21), Vector2(38, 5), Vector2(-15, -60)],
	&"upper_arm": [Rect2(182, 68, 18, 21), Vector2(13, 5), Vector2(7, -47)],
	&"jaw": [Rect2(203, 68, 30, 19), Vector2(22, 5), Vector2(0, -62)],
	&"boot": [Rect2(2, 96, 26, 18), Vector2(17, 10), Vector2(5, 0)],
	&"glow": [Rect2(31, 96, 25, 16), Vector2(27, 22), Vector2(3, -60)],
	&"fingers": [Rect2(59, 96, 15, 15), Vector2(9, 9), Vector2(-20, -54)],
	&"belt": [Rect2(77, 96, 33, 11), Vector2(17, 5), Vector2(5, -30)],
}

const REACH: float = 26.0
const BEAT: float = 5.0
const NOTES: int = 3


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 22.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var step: float = steps(motion, REACH)
	var strike: float = motion.attack(STRIKE)
	var hop: float = absf(sin(time * BEAT))
	var sway: float = sin(time * BEAT)
	var body: Transform2D = brush.turned(&"tunic", Transform2D.IDENTITY, sway * 0.07 - 0.04 * motion.walk - strike * 0.14 + motion.recoil() * 0.15, Vector2(motion.recoil() * 4.0 - strike * 5.0, -hop * 3.5))
	# On the spot he taps his feet in turn.
	for far: int in [1, 0]:
		var tap: float = maxf(sway * (1.0 if far == 1 else -1.0), 0.0) * (1.0 - motion.walk) * 4.0
		var ankle: Vector2 = Vector2(8.0 if far == 1 else -2.0, -tap) + foot(step + 0.5 * far, motion.walk, REACH, 8.0)
		var hip: Transform2D = body * Transform2D(0.0, Vector2(2.0 if far == 1 else -3.0, 0.0))
		brush.reach(&"thigh", &"shin", hip, ankle + Vector2(0.0, -3.0), 1.0, 0.28 * far)
		brush.pose(&"boot", Transform2D.IDENTITY, tap * 0.06 - minf(ankle.y, 0.0) * 0.02, ankle - Vector2(5.0, 0.0), Vector2.ONE, 0.28 * far)
	var head: Transform2D = brush.turned(&"skull", body, -sway * 0.09 + motion.attack(STRIKE, 0.05) * 0.1 + motion.recoil(0.05) * 0.25)
	var flute: Transform2D = brush.turned(&"flute", head, -0.06 * sway + maxf(-strike, 0.0) * 0.5 - maxf(strike, 0.0) * 0.35)
	brush.reach(&"upper_back", &"fore_back", body, flute * Vector2(-30.0, -51.0), ahead, 0.2)
	brush.show(&"tunic", body)
	brush.pose(&"belt", body)
	brush.pose(&"ruff", body, sway * 0.03)
	head = brush.pose(&"skull", body, -sway * 0.09 + motion.attack(STRIKE, 0.05) * 0.1 + motion.recoil(0.05) * 0.25)
	brush.pose(&"jaw", head, -0.05 - 0.1 * hop)
	_paint_glow(brush, head, motion)
	brush.pose(&"feather", head, sin(time * BEAT - 0.9) * 0.14 + 0.12 * motion.walk + motion.recoil(0.1) * 0.4)
	brush.pose(&"cap", head, sin(time * BEAT - 0.5) * 0.03)
	brush.show(&"flute", flute)
	brush.reach(&"upper_arm", &"fore_arm", body, flute * Vector2(-20.0, -54.0), ahead)
	brush.pose(&"fingers", flute, 0.0, Vector2(sin(time * 13.0) * 0.8, 0.0))
	if motion.fall < 0.0:
		for note: int in range(NOTES):
			var rise: float = fposmod(time * 0.6 + note / float(NOTES), 1.0)
			brush.part(&"note", Transform2D(sin(time * 3.0 + note) * 0.25, Vector2.ONE * (0.6 + rise * 0.4), 0.0, flute * Vector2(-52.0, -50.0) + Vector2(-rise * 10.0 + sin(time * 3.0 + note) * 4.0, -rise * 36.0)), 0.0, minf((1.0 - rise) * 2.0, 1.0))
