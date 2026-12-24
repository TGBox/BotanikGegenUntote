class_name ForestFloor
extends Node2D

## The lanes with leaves, roots and stones, and the crypt. Painted only once.


func _draw() -> void:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 23
	for lane: int in range(LaneBattle.LANE_COUNT):
		for tile: int in range(LaneBattle.TILE_COUNT):
			_draw_tile(Rect2(BattleField.LANE_ORIGIN + Vector2(tile, lane) * BattleField.TILE_SIZE, BattleField.TILE_SIZE), (tile + lane) % 2 == 0, random)
		_draw_gate(BattleField.LANE_ORIGIN.y + lane * BattleField.TILE_SIZE.y)


func _draw_tile(area: Rect2, is_dark: bool, random: RandomNumberGenerator) -> void:
	draw_rect(area, Palette.FLOOR if is_dark else Palette.FLOOR_LIGHT)
	for _patch: int in range(2):
		var center: Vector2 = _random_point(area, 24.0, random)
		var outline: PackedVector2Array = PackedVector2Array()
		for corner: int in range(6):
			outline.append(center + Vector2.from_angle(corner * TAU / 6.0) * random.randf_range(9.0, 21.0) * Vector2(1.0, 0.55))
		draw_colored_polygon(PaperBrush.smooth(outline), Color(Palette.MOSS, random.randf_range(0.12, 0.3)))
	for _leaf: int in range(4):
		var center: Vector2 = _random_point(area, 9.0, random)
		var direction: Vector2 = Vector2.from_angle(random.randf_range(0.0, TAU)) * random.randf_range(3.0, 6.0)
		var side: Vector2 = direction.orthogonal() * 0.45
		var tint: Color = Palette.ROOT.lerp(Palette.MOSS, random.randf())
		draw_colored_polygon([center - direction, center + side, center + direction, center - side], Color(tint, 0.45))
	if random.randf() < 0.35:
		var stone: Vector2 = _random_point(area, 14.0, random)
		draw_circle(stone + Vector2(1.5, 2.0), 5.0, Color(0.0, 0.0, 0.0, 0.3))
		draw_circle(stone, 4.5, Palette.FUR.darkened(0.35))


func _draw_gate(top: float) -> void:
	var stone: Color = Color("2f2939")
	draw_rect(Rect2(1210.0, top, 70.0, BattleField.TILE_SIZE.y), Palette.GROUND)
	for row: int in range(5):
		for column: int in range(2):
			var shift: float = -10.0 if row % 2 == 1 else 0.0
			var block: Rect2 = Rect2(1211.0 + column * 36.0 + shift, top + row * 21.0, 34.0, 19.0)
			draw_rect(block.intersection(Rect2(1210.0, top, 70.0, 104.0)), stone.lightened(0.05 * ((row + column) % 3)))
	draw_colored_polygon(PaperBrush.smooth([
		Vector2(1224.0, top + 98.0), Vector2(1223.0, top + 48.0), Vector2(1248.0, top + 14.0),
		Vector2(1273.0, top + 48.0), Vector2(1272.0, top + 98.0),
	]), Palette.GROUND.darkened(0.3))


func _random_point(area: Rect2, margin: float, random: RandomNumberGenerator) -> Vector2:
	var inner: Rect2 = area.grow(-margin)
	return inner.position + Vector2(random.randf(), random.randf()) * inner.size
