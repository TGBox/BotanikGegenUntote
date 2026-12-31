class_name Fireflies
extends Node2D

## Everything that drifts through the air: fireflies, leaves, embers, rain or snow.

@export var count: int = 16
@export var area: Rect2 = Rect2(0.0, 90.0, 1280.0, 560.0)
@export var light: Color = Palette.AMBER
@export var weather: Landscape.Weather = Landscape.Weather.FIREFLIES

var _time: float = 0.0


func set_mood(new_light: Color, landscape: Landscape.Kind) -> void:
	light = new_light
	weather = Landscape.LOOKS[landscape]["weather"]


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	match weather:
		Landscape.Weather.FIREFLIES:
			_draw_lights(count, Palette.AMBER)
			_draw_leaves(5, &"leaf", 22.0)
		Landscape.Weather.MOOR_LIGHTS:
			_draw_lights(count, Color("7fe8d0"))
		Landscape.Weather.LEAVES:
			_draw_lights(count / 2, Palette.PALE)
			_draw_leaves(9, &"dry_leaf", 26.0)
		Landscape.Weather.EMBERS:
			_draw_embers(count * 2, light.lerp(Color("b07aff"), 0.5))
		Landscape.Weather.DUST:
			_draw_embers(count, Palette.AMBER)
			_draw_leaves(7, &"dry_leaf", 60.0)
		Landscape.Weather.RAIN:
			_draw_rain(70)
		Landscape.Weather.SNOW:
			_draw_snow(80)


## A fixed place for every index, spread evenly over the area.
func _home(index: int) -> Vector2:
	return Vector2(fposmod(index * 0.618, 1.0), fposmod(index * 0.377, 1.0))


func _draw_lights(amount: int, tint: Color) -> void:
	for index: int in range(amount):
		var drift: Vector2 = Vector2(sin(_time * 0.31 + index * 1.9), cos(_time * 0.43 + index * 2.7)) * Vector2(60.0, 26.0)
		var strength: float = maxf(sin(_time * 1.3 + index * 2.1), 0.0)
		var center: Vector2 = area.position + _home(index) * area.size + drift
		SceneryArt.glow(self, center, Vector2.ONE * 15.0, Color(tint, 0.4 * strength))
		draw_circle(center, 1.7, Color(tint.lightened(0.4), 0.9 * strength), true, -1.0, true)


func _draw_leaves(amount: int, part: StringName, wind: float) -> void:
	for index: int in range(amount):
		var home: Vector2 = _home(index + 3)
		var fall: float = fposmod(home.y + _time * (0.035 + 0.012 * (index % 3)), 1.0)
		var x: float = fposmod(home.x * area.size.x - _time * wind * (0.7 + 0.2 * (index % 4)), area.size.x + 40.0) - 20.0
		var swing: float = sin(_time * 1.6 + index * 2.0)
		var center: Vector2 = area.position + Vector2(x + swing * 16.0, fall * area.size.y)
		SceneryArt.effect(self, part, center, swing * 0.9 + index, Vector2(0.62, 0.62 * (0.35 + 0.65 * absf(cos(_time * 1.1 + index)))), Color(0.8, 0.8, 0.8, 0.75 * sin(fall * PI)))


func _draw_embers(amount: int, tint: Color) -> void:
	for index: int in range(amount):
		var home: Vector2 = _home(index)
		var rise: float = fposmod(home.y + _time * (0.05 + 0.02 * (index % 4)), 1.0)
		var center: Vector2 = area.position + Vector2(home.x * area.size.x + sin(_time * 0.8 + index * 1.7) * 26.0, (1.0 - rise) * area.size.y)
		SceneryArt.effect(self, &"spark", center, 0.0, Vector2.ONE * (0.45 + 0.12 * (index % 4)), Color(tint, 0.6 * sin(rise * PI)))


func _draw_rain(amount: int) -> void:
	for index: int in range(amount):
		var home: Vector2 = _home(index)
		var fall: float = fposmod(home.y + _time * (1.3 + 0.2 * (index % 4)), 1.0)
		var start: Vector2 = area.position + Vector2(home.x * (area.size.x + 120.0) - fall * 90.0, fall * area.size.y)
		draw_line(start, start + Vector2(-4.0, 22.0), Color(light.lightened(0.4), 0.2), 1.3, true)
		if index % 4 == 0:
			var age: float = fposmod(_time * 1.7 + home.x * 9.0, 1.0)
			var splash: Vector2 = Vector2(fposmod(home.x * 7.3, 1.0) * area.size.x, 210.0 + home.y * 380.0)
			SceneryArt.wave(self, splash, Vector2(13.0, 4.5) * age, Color(light.lightened(0.4), 0.35 * (1.0 - age)))


## Large flakes fall in front, small ones behind them.
func _draw_snow(amount: int) -> void:
	for index: int in range(amount):
		var home: Vector2 = _home(index)
		var size: float = 0.25 + 0.2 * (index % 4)
		var fall: float = fposmod(home.y + _time * (0.04 + 0.075 * size), 1.0)
		var x: float = fposmod(home.x * area.size.x - _time * 22.0 * (0.5 + size), area.size.x + 30.0) - 15.0
		var center: Vector2 = area.position + Vector2(x + sin(_time * 0.9 + index * 1.7) * 14.0, fall * area.size.y)
		SceneryArt.effect(self, &"flake", center, _time * 0.5 * sin(index * 2.0) + index, Vector2.ONE * size, Color(0.92, 0.97, 1.0, 0.3 + 0.55 * size))
