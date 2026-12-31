extends Puppet

## A velvet digger with big shovel paws. He shovels until his pit is ready and
## then waits for it to fill.

const SHEET: Texture2D = preload("res://assets/sprites/figures/pit_mole.svg")

const PARTS: Dictionary = {
	&"body": [Rect2(2, 2, 74, 62), Vector2(36, 50), Vector2(-6, 2)],
	&"head": [Rect2(79, 2, 55, 39), Vector2(16, 20), Vector2(10, -26)],
	&"paw": [Rect2(137, 2, 35, 29), Vector2(12, 9), Vector2(20, -12)],
	&"clover": [Rect2(175, 2, 37, 28), Vector2(19, 24), Vector2(9, -40)],
	&"mound": [Rect2(2, 67, 94, 19), Vector2(46, 14), Vector2(0, 4)],
	&"snout": [Rect2(99, 67, 22, 19), Vector2(8, 10), Vector2(36, -20)],
	&"whiskers": [Rect2(124, 67, 17, 17), Vector2(12, 5), Vector2(33, -18)],
	&"eye": [Rect2(144, 67, 14, 14), Vector2(7, 7), Vector2(22, -29)],
	&"brow": [Rect2(161, 67, 17, 9), Vector2(8, 4), Vector2(21, -34)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.SLUMP
	shadow_radius = 38.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	# Digging stops as soon as the pit is ready.
	var digging: float = 1.0 - motion.busy
	var shovel: float = time * 5.5
	var heave: float = sin(shovel) * digging
	brush.pose(&"mound", Transform2D.IDENTITY, 0.0, Vector2.ZERO, Vector2(1.0, 1.0 + 0.05 * absf(heave)))
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, heave * 0.035 - motion.recoil() * 0.1, Vector2(heave * 1.5 - motion.recoil() * 3.0, 0.0), Vector2(1.0, 1.0 + sin(time * 1.8) * 0.015))
	_paint_paw(brush, body, shovel + PI, digging, Vector2(7.0, -3.0), 0.25)
	brush.show(&"body", body)
	var sniff: float = sin(time * 13.0) * clampf(sin(time * 1.1) * 3.0, 0.0, 1.0)
	var head: Transform2D = brush.turned(&"head", body, sin(shovel - 0.6) * 0.06 * digging - 0.07 * motion.busy + sin(time * 0.9) * 0.03 - motion.recoil(0.05) * 0.2)
	brush.show(&"head", head)
	brush.pose(&"snout", head, sniff * 0.07, Vector2(sniff * 0.6, 0.0))
	brush.pose(&"whiskers", head, sniff * 0.12)
	brush.pose(&"eye", head, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"brow", head, 0.1 * digging, Vector2(0.0, -1.5 * motion.busy))
	brush.pose(&"clover", head, sin(shovel - 1.3) * 0.16 * digging + sin(time * 1.5) * 0.06 - motion.recoil(0.1) * 0.6)
	_paint_paw(brush, body, shovel, digging, Vector2.ZERO, 0.0)


func _paint_paw(brush: PuppetBrush, body: Transform2D, beat: float, digging: float, shift: Vector2, shade: float) -> void:
	var scoop: Vector2 = Vector2(cos(beat) * 5.0, sin(beat) * 5.0 - 2.0) * digging
	brush.pose(&"paw", body, (sin(beat + 0.8) * 0.5 + 0.1) * digging, shift + scoop, Vector2.ONE, shade)
