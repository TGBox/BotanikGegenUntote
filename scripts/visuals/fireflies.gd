class_name Fireflies
extends Node2D

## Drifting lights and mist that keep the forest alive.

@export var count: int = 16
@export var area: Rect2 = Rect2(0.0, 90.0, 1280.0, 560.0)
@export var light: Color = Palette.AMBER

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for index: int in range(count):
		var home: Vector2 = Vector2(fposmod(index * 0.618, 1.0), fposmod(index * 0.377, 1.0))
		var drift: Vector2 = Vector2(sin(_time * 0.31 + index * 1.9), cos(_time * 0.43 + index * 2.7)) * Vector2(60.0, 26.0)
		var center: Vector2 = area.position + home * area.size + drift
		var glow: float = maxf(sin(_time * 1.3 + index * 2.1), 0.0)
		draw_circle(center, 7.0, Color(light, 0.1 * glow))
		draw_circle(center, 1.8, Color(light, 0.8 * glow))
