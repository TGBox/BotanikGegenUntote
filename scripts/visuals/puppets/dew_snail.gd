extends Puppet

## Dew drops glitter on her shell and hurry everyone along. She stretches and
## pulls herself together again.

const SHEET: Texture2D = preload("res://assets/sprites/figures/dew_snail.svg")

const PARTS: Dictionary = {
	&"shell": [Rect2(2, 2, 66, 59), Vector2(35, 53), Vector2(-8, -6)],
	&"neck": [Rect2(71, 2, 43, 53), Vector2(14, 41), Vector2(20, -6)],
	&"stalk": [Rect2(117, 2, 18, 30), Vector2(6, 26), Vector2(27, -38)],
	&"stalk_front": [Rect2(138, 2, 18, 30), Vector2(6, 26), Vector2(38, -38)],
	&"foot": [Rect2(159, 2, 90, 25), Vector2(48, 20), Vector2(0, 4)],
	&"glint": [Rect2(2, 64, 24, 24), Vector2(12, 12), Vector2(0, 0)],
	&"dew": [Rect2(29, 64, 16, 16), Vector2(8, 8), Vector2(0, 0)],
	&"face": [Rect2(48, 64, 18, 14), Vector2(8, 5), Vector2(34, -29)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.SLUMP
	shadow_radius = 40.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var glide: float = sin(time * 1.6)
	var hide: float = clampf(absf(motion.recoil()), 0.0, 1.0)
	brush.pose(&"foot", Transform2D.IDENTITY, 0.0, Vector2.ZERO, Vector2(1.0 + glide * 0.03, 1.0 - glide * 0.05))
	var neck: Transform2D = brush.turned(&"neck", Transform2D.IDENTITY, sin(time * 1.6 - 0.6) * 0.06 - 0.25 * hide - 0.08 * motion.busy, Vector2(glide * 1.2 - hide * 6.0, 0.0), Vector2(1.0, 1.0 + sin(time * 1.6 - 0.4) * 0.03 - 0.2 * hide))
	brush.pose(&"stalk", neck, sin(time * 1.9) * 0.16 - 0.1, Vector2.ZERO, Vector2(1.0, 1.0 - 0.55 * hide), 0.12)
	brush.show(&"neck", neck)
	brush.pose(&"face", neck)
	brush.pose(&"stalk_front", neck, sin(time * 1.9 - 0.9) * 0.16 + 0.06, Vector2.ZERO, Vector2(1.0, 1.0 - 0.55 * hide))
	var shell: Transform2D = brush.pose(&"shell", Transform2D.IDENTITY, sin(time * 1.6 - 1.0) * 0.035 + motion.recoil(0.05) * 0.12, Vector2(glide * 0.8, 0.0))
	for drop: int in range(4):
		var place: Vector2 = Vector2(-9.0, -30.0) + Vector2.from_angle(-2.5 + drop * 0.62) * 21.0
		var roll: float = 1.0 + 0.12 * sin(time * 2.6 + drop * 1.9) + 0.25 * motion.busy
		brush.part(&"dew", shell * Transform2D(0.0, Vector2.ONE * roll, 0.0, place))
		var shine: float = maxf(sin(time * 1.9 + drop * 1.7), 0.0)
		brush.part(&"glint", shell * Transform2D(time, Vector2.ONE * shine * (0.5 + 0.4 * motion.busy), 0.0, place + Vector2(2.0, -4.0)), 0.0, shine)
