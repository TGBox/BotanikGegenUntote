extends UndeadPuppet

## A scarab that rolls stolen grave soil in front of it. The ball grows with
## every portion.

const SHEET: Texture2D = preload("res://assets/sprites/figures/grave_beetle.svg")

const PARTS: Dictionary = {
	&"head": [Rect2(2, 2, 37, 41), Vector2(30, 26), Vector2(-8, -16)],
	&"ball": [Rect2(42, 2, 40, 40), Vector2(20, 20), Vector2(0, 0)],
	&"shell": [Rect2(85, 2, 60, 39), Vector2(46, 31), Vector2(30, -14)],
	&"leg_lower": [Rect2(148, 2, 13, 32), Vector2(6, 4), Vector2(15, -20), Vector2(18, 3)],
	&"antenna": [Rect2(164, 2, 18, 28), Vector2(14, 24), Vector2(-13, -26)],
	&"belly": [Rect2(185, 2, 56, 23), Vector2(29, 12), Vector2(10, -10)],
	&"jaw": [Rect2(2, 46, 25, 18), Vector2(18, 8), Vector2(-22, -9)],
	&"leg_upper": [Rect2(30, 46, 17, 16), Vector2(5, 11), Vector2(8, -14)],
	&"eye": [Rect2(50, 46, 16, 16), Vector2(8, 8), Vector2(-17, -17)],
}

const REACH: float = 13.0
const BALL_RADIUS: float = 16.0


func _init() -> void:
	super(SHEET, PARTS)
	shadow_radius = 34.0
	fall_style = Fall.SLUMP
	fight_distance = 6.0


func _paint(brush: PuppetBrush, motion: FigureMotion, unit: RefCounted) -> void:
	var enemy: LaneBattle.Enemy = unit as LaneBattle.Enemy
	var cargo: int = 0 if enemy == null else enemy.carried_soil
	var time: float = motion.time
	var step: float = steps(motion, REACH)
	var strike: float = motion.attack(STRIKE)
	var body: Transform2D = Transform2D(sin(step * TAU) * 0.025 * motion.walk - strike * 0.08 + motion.recoil() * 0.08, Vector2(4.0 - strike * 6.0 + motion.recoil() * 4.0, sin(time * 2.0) * 0.5))
	for leg: int in range(3):
		_paint_leg(brush, body, motion, step + 0.5 + leg * 0.37, 3.0 + leg * 11.0, 0.35)
	brush.pose(&"belly", body)
	for leg: int in range(3):
		_paint_leg(brush, body, motion, step + leg * 0.37, -5.0 + leg * 12.0, 0.0)
	var head: Transform2D = brush.turned(&"head", body, sin(time * 1.7) * 0.05 - strike * 0.25 + motion.recoil(0.04) * 0.2)
	brush.pose(&"antenna", head, 0.35 + sin(time * 3.7 + 1.0) * 0.12, Vector2.ZERO, Vector2.ONE, 0.3)
	brush.pose(&"jaw", head, 0.25 + strike * 0.4, Vector2(3.0, 2.0), Vector2.ONE, 0.25)
	brush.show(&"head", head)
	brush.pose(&"jaw", head, -strike * 0.45 + sin(time * 2.3) * 0.05)
	brush.pose(&"antenna", head, sin(time * 3.7) * 0.14 - motion.recoil(0.05) * 0.5)
	brush.pose(&"eye", head, 0.0, Vector2.ZERO, blink(motion))
	# The shell opens a little when the beetle is hit or strikes.
	brush.pose(&"shell", body, 0.02 * sin(time * 2.0) + 0.12 * maxf(-strike, 0.0) + absf(motion.recoil()) * 0.15)
	if cargo > 0:
		var radius: float = 9.0 + cargo * 4.0
		var center: Vector2 = Vector2(-28.0 - radius - maxf(strike, 0.0) * 6.0, 4.0 - radius)
		brush.part(&"ball", Transform2D(motion.stride * TILE_WIDTH / (_step_scale * radius), Vector2.ONE * radius / BALL_RADIUS, 0.0, center))


func _paint_leg(brush: PuppetBrush, body: Transform2D, motion: FigureMotion, step: float, shift: float, shade: float) -> void:
	var root: Transform2D = body * Transform2D(0.0, Vector2(shift, 0.0))
	brush.reach(&"leg_upper", &"leg_lower", root, Vector2(14.0 + shift * 1.15, 3.0) + foot(step, motion.walk, REACH, 5.0), -1.0, shade)
