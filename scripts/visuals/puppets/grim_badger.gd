extends Puppet

## A stout digger. It lifts a clod of grave soil over its head as soon as it is
## ready and hurls it with its whole weight.

const SHEET: Texture2D = preload("res://assets/sprites/figures/grim_badger.svg")

const PARTS: Dictionary = {
	&"body": [Rect2(2, 2, 75, 61), Vector2(35, 31), Vector2(-8, -22)],
	&"head": [Rect2(80, 2, 56, 43), Vector2(16, 20), Vector2(15, -34)],
	&"fore_arm": [Rect2(139, 2, 32, 38), Vector2(12, 9), Vector2(17, -17), Vector2(23, 1)],
	&"hind_leg": [Rect2(174, 2, 34, 33), Vector2(15, 11), Vector2(-24, -14)],
	&"fore_leg": [Rect2(211, 2, 31, 32), Vector2(13, 10), Vector2(4, -14)],
	&"upper_arm": [Rect2(2, 66, 26, 31), Vector2(12, 12), Vector2(12, -28)],
	&"clod": [Rect2(31, 66, 27, 27), Vector2(13, 15), Vector2(25, -3)],
	&"tail": [Rect2(61, 66, 30, 24), Vector2(22, 12), Vector2(-34, -20)],
	&"ear": [Rect2(94, 66, 22, 21), Vector2(13, 14), Vector2(14, -46)],
	&"jaw": [Rect2(119, 66, 38, 21), Vector2(16, 10), Vector2(27, -24)],
	&"eye": [Rect2(160, 66, 16, 15), Vector2(8, 7.5), Vector2(25, -38.5)],
	&"brow": [Rect2(179, 66, 19, 12), Vector2(9, 5), Vector2(24, -43)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.SLUMP
	shadow_radius = 36.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var load: float = motion.load_up(0.45)
	var release: float = motion.release()
	var breath: float = sin(time * 2.0)
	var push: float = maxf(release, 0.0)
	var body: Transform2D = brush.turned(&"body", Transform2D.IDENTITY, -0.13 * load + 0.16 * release - motion.recoil() * 0.12, Vector2(push * 5.0 - load * 2.0 - motion.recoil() * 3.0, breath * 0.5), Vector2(1.0 - breath * 0.006, 1.0 + breath * 0.014))
	brush.pose(&"tail", body, sin(time * 2.6) * 0.1 - motion.release(0.1) * 0.4 + motion.recoil(0.1) * 0.4)
	brush.pose(&"hind_leg", Transform2D.IDENTITY, 0.0, Vector2(9.0, 0.0), Vector2.ONE, 0.3)
	brush.pose(&"fore_leg", Transform2D.IDENTITY, 0.0, Vector2(4.0, 0.0), Vector2.ONE, 0.3)
	brush.pose(&"hind_leg", Transform2D.IDENTITY)
	brush.show(&"body", body)
	var head: Transform2D = brush.turned(&"head", body, 0.05 + sin(time * 0.9) * 0.04 - load * 0.06 + motion.release(0.04) * 0.2 - motion.recoil(0.04) * 0.25, Vector2(0.0, breath * 0.5))
	brush.pose(&"ear", head, sin(time * 40.0) * 0.12 if fposmod(time, 4.7) < 0.25 else -motion.recoil(0.05) * 0.4)
	brush.pose(&"jaw", head, 0.03 + 0.3 * push + 0.02 * breath)
	brush.show(&"head", head)
	brush.pose(&"eye", head, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"brow", head, 0.12 * load + 0.1 * push, Vector2(0.0, load + push))
	# From scratching the ground over the raised clod to the throw.
	var scratch: Vector2 = Vector2(25.0 + sin(time * 2.4) * 2.0, 0.0 - maxf(sin(time * 2.4 + 1.3), 0.0) * 2.5)
	var hand: Vector2 = scratch.lerp(Vector2(1.0, -56.0), load).lerp(Vector2(37.0, -11.0), clampf(push * 1.5, 0.0, 1.0))
	if load > 0.0:
		brush.part(&"clod", Transform2D(-0.6 * load, hand + Vector2(1.0, -7.0) * load), 0.0, load)
	brush.reach(&"upper_arm", &"fore_arm", body, hand, ahead)
