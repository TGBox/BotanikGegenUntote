extends UndeadPuppet

## A cheeky flame that drinks light. It flickers faster until it takes a gulp.

const SHEET: Texture2D = preload("res://assets/sprites/figures/wisp.svg")

const PARTS: Dictionary = {
	&"light": [Rect2(2, 2, 96, 96), Vector2(48, 48), Vector2(0, -34)],
	&"flame": [Rect2(101, 2, 50, 72), Vector2(24, 60), Vector2(0, -24)],
	&"flame_back": [Rect2(154, 2, 44, 62), Vector2(16, 46), Vector2(4, -34)],
	&"tail": [Rect2(201, 2, 43, 44), Vector2(17, 4), Vector2(2, -30)],
	&"spark": [Rect2(2, 101, 20, 20), Vector2(10, 10), Vector2(0, 0)],
	&"eye_right": [Rect2(25, 101, 16, 18), Vector2(8, 9), Vector2(2, -37)],
	&"hand": [Rect2(44, 101, 24, 18), Vector2(15, 10), Vector2(-16, -28)],
	&"eye_left": [Rect2(71, 101, 14, 16), Vector2(7, 8), Vector2(-9, -37)],
	&"mouth": [Rect2(88, 101, 19, 14), Vector2(9, 6), Vector2(-4, -27)],
}


func _init() -> void:
	super(SHEET, PARTS)
	fall_style = Fall.FADE
	shadow_radius = 16.0


func _paint(brush: PuppetBrush, motion: FigureMotion, _unit: RefCounted) -> void:
	var time: float = motion.time
	var strike: float = motion.attack(STRIKE)
	var gulp: float = motion.release()
	var beat: float = sin(time * 6.0) + 0.6 * motion.charge * sin(time * 17.0)
	var root: Transform2D = Transform2D(sin(time * 1.9) * 0.08 - strike * 0.25 - 0.1 * motion.walk + motion.recoil() * 0.3, Vector2(-strike * 9.0 + motion.recoil() * 6.0 + sin(time * 1.5) * 2.0, sin(time * 3.0) * 5.0 - 8.0))
	brush.pose(&"light", root, 0.0, Vector2.ZERO, Vector2.ONE * (0.85 + beat * 0.04 + 0.2 * motion.charge + 0.3 * absf(gulp)))
	brush.pose(&"tail", root, sin(time * 5.0) * 0.18 - 0.35 * motion.walk, Vector2.ZERO, Vector2(1.0, 1.0 + beat * 0.08))
	brush.pose(&"flame_back", root, sin(time * 5.0 - 1.0) * 0.1, Vector2.ZERO, Vector2(1.0, 1.0 - beat * 0.09))
	brush.pose(&"flame", root, sin(time * 5.0 + 0.6) * 0.05, Vector2.ZERO, Vector2(1.0 - beat * 0.035 + gulp * 0.15, 1.0 + beat * 0.05 + motion.load_up() * 0.08))
	brush.pose(&"eye_left", root, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"eye_right", root, 0.0, Vector2.ZERO, blink(motion))
	brush.pose(&"mouth", root, 0.0, Vector2.ZERO, Vector2(1.0, 1.0 + 0.7 * absf(strike) + absf(gulp)))
	brush.pose(&"hand", root, sin(time * 4.0) * 0.15 - strike * 0.7, Vector2(-maxf(strike, 0.0) * 6.0, 0.0))
	for spark: int in range(3):
		var rise: float = fposmod(time * 0.8 + spark / 3.0, 1.0)
		brush.part(&"spark", root * Transform2D(0.0, Vector2.ONE * (0.8 - rise * 0.5), 0.0, Vector2(10.0 + spark * 5.0 + rise * 8.0, -30.0 - rise * 40.0)), 0.0, 1.0 - rise)
		# Stolen light flies into its mouth.
		var age: float = motion.release_age() * 2.2 - spark * 0.2
		if age > 0.0 and age < 1.0:
			brush.part(&"spark", root * Transform2D(0.0, Vector2.ONE * (1.4 - age * 0.6), 0.0, Vector2(lerpf(-58.0, -4.0, age), -26.0 - sin(age * PI) * (10.0 + spark * 12.0))))
