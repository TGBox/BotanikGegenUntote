class_name ForestBackdrop
extends Node2D

## Layered paper forest behind field and menus. It is painted only once.

const SIZE: Vector2 = Vector2(1280.0, 720.0)
const LAYERS: int = 4

## Colour of moon and mist. Without a moon the sky stays empty.
@export var light: Color = Palette.AMBER
@export var has_moon: bool = true
@export var horizon: float = 190.0
@export var tree_height: float = 95.0
@export var moon_position: Vector2 = Vector2(1130.0, 128.0)
@export var moon_radius: float = 33.0


func set_mood(new_light: Color, new_has_moon: bool) -> void:
	light = new_light
	has_moon = new_has_moon
	queue_redraw()


func _draw() -> void:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 7
	var haze: Color = Palette.MIST.lerp(light, 0.22 if has_moon else 0.05)
	_draw_gradient(Rect2(0.0, 0.0, SIZE.x, horizon), Palette.SKY.darkened(0.25), haze.darkened(0.45))
	if has_moon:
		var size: float = moon_radius / 33.0
		for halo: int in range(4):
			draw_circle(moon_position, (92.0 - halo * 16.0) * size, Color(light, 0.05))
		draw_circle(moon_position, moon_radius, light.lightened(0.25), true, -1.0, true)
		for crater: Vector3 in [Vector3(-9.0, -6.0, 6.0), Vector3(8.0, 9.0, 4.0), Vector3(12.0, -12.0, 3.0), Vector3(-13.0, 11.0, 3.5)]:
			draw_circle(moon_position + Vector2(crater.x, crater.y) * size, crater.z * size, Color(light, 0.5))
	for layer: int in range(LAYERS):
		var depth: float = float(layer) / (LAYERS - 1)
		var tint: Color = haze.darkened(0.3).lerp(Palette.GROUND, 0.15 + depth * 0.75)
		var base: float = horizon - 24.0 + depth * 30.0
		var x: float = -30.0
		while x < SIZE.x + 40.0:
			_draw_fir(Vector2(x, base), tree_height * random.randf_range(0.65, 1.1) * (1.0 - depth * 0.35), tint, random)
			x += random.randf_range(34.0, 74.0)
		draw_rect(Rect2(0.0, base - 3.0, SIZE.x, SIZE.y - base + 3.0), tint)
		if layer < LAYERS - 1:
			_draw_gradient(Rect2(0.0, base - 46.0, SIZE.x, 46.0), Color(haze, 0.0), Color(haze, 0.2))
	_draw_gradient(Rect2(0.0, horizon + 6.0, SIZE.x, SIZE.y - horizon), Palette.GROUND.lightened(0.04), Palette.GROUND.darkened(0.3))


func _draw_gradient(area: Rect2, top: Color, bottom: Color) -> void:
	draw_polygon(
		[area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)],
		[top, top, bottom, bottom]
	)


## A fir cut from paper: ragged branches in shrinking tiers.
func _draw_fir(base: Vector2, height: float, tint: Color, random: RandomNumberGenerator) -> void:
	var tiers: int = 5
	var lean: float = random.randf_range(-5.0, 5.0)
	draw_line(base, base + Vector2(0.0, -height * 0.3), tint, 6.0)
	for tier: int in range(tiers):
		var level: float = float(tier) / tiers
		var width: float = height * 0.27 * (1.0 - level * 0.75) * random.randf_range(0.85, 1.15)
		var bottom: float = -height * (0.14 + level * 0.7)
		var tip: float = bottom - height * 0.3
		var fray: float = width * 0.12
		draw_colored_polygon([
			base + Vector2(-width, bottom + fray * 1.6), base + Vector2(-width * 0.4, bottom - fray), base + Vector2(0.0, bottom + fray),
			base + Vector2(width * 0.45, bottom - fray), base + Vector2(width, bottom + fray * 2.0), base + Vector2(lean * level, tip),
		], tint)
