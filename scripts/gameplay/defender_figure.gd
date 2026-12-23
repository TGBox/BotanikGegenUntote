class_name DefenderFigure
extends RefCounted

## Draws defender placeholder shapes on any canvas item, for field and menu.


static func draw(canvas: CanvasItem, kind: LaneBattle.DefenderKind, base: Vector2, figure_scale: float, alpha: float = 1.0) -> void:
	canvas.draw_set_transform(base, 0.0, Vector2.ONE * figure_scale)
	match kind:
		LaneBattle.DefenderKind.THORN_WOLF:
			_draw_wolf(canvas, alpha)
		LaneBattle.DefenderKind.SPORE_CIRCLE:
			_draw_spores(canvas, alpha)
		LaneBattle.DefenderKind.OLD_YEW:
			_draw_yew(canvas, alpha)
		LaneBattle.DefenderKind.OWL_WILLOW:
			_draw_willow(canvas, alpha)
		LaneBattle.DefenderKind.SPRING_NYMPH:
			_draw_nymph(canvas, alpha)
		LaneBattle.DefenderKind.GRIM_BADGER:
			_draw_badger(canvas, alpha)
	canvas.draw_set_transform(Vector2.ZERO)


## Bramble wolf: a low, spiky silhouette with one amber eye.
static func _draw_wolf(canvas: CanvasItem, alpha: float) -> void:
	var body: Color = Color(BattleField.THORN.darkened(0.15), alpha)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-36.0, -26.0), Vector2(-24.0, -46.0), Vector2(-14.0, -34.0),
		Vector2(-4.0, -52.0), Vector2(6.0, -38.0), Vector2(18.0, -58.0),
		Vector2(24.0, -44.0), Vector2(44.0, -32.0), Vector2(24.0, -22.0),
		Vector2(-28.0, -16.0),
	]), body)
	for leg: float in [-24.0, -12.0, 10.0, 20.0]:
		canvas.draw_line(Vector2(leg, -22.0), Vector2(leg - 3.0, 4.0), body, 6.0)
	canvas.draw_polyline(PackedVector2Array([
		Vector2(-34.0, -28.0), Vector2(-50.0, -40.0), Vector2(-46.0, -54.0),
	]), Color(BattleField.THORN, alpha), 5.0)
	canvas.draw_circle(Vector2(26.0, -38.0), 3.5, Color(BattleField.AMBER, alpha))


## Ring of small mushrooms around a glowing centre.
static func _draw_spores(canvas: CanvasItem, alpha: float) -> void:
	canvas.draw_circle(Vector2(0.0, -8.0), 26.0, Color(BattleField.AMBER, 0.15 * alpha))
	for cap: Vector3 in [Vector3(-26.0, -20.0, 11.0), Vector3(0.0, -34.0, 14.0), Vector3(25.0, -18.0, 12.0), Vector3(-6.0, -8.0, 9.0)]:
		var top: Vector2 = Vector2(cap.x, cap.y)
		canvas.draw_line(top, Vector2(top.x, 4.0), Color(BattleField.ASH, alpha), 5.0)
		canvas.draw_colored_polygon(PackedVector2Array([
			top + Vector2(-cap.z, 2.0), top + Vector2(-cap.z * 0.6, -cap.z * 0.7),
			top + Vector2(cap.z * 0.6, -cap.z * 0.7), top + Vector2(cap.z, 2.0),
		]), Color(BattleField.MUSHROOM, alpha))


## Old yew: a broad, twisted trunk with needles and red berries.
static func _draw_yew(canvas: CanvasItem, alpha: float) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-32.0, 4.0), Vector2(-14.0, -22.0), Vector2(-18.0, -60.0), Vector2(16.0, -60.0),
		Vector2(12.0, -22.0), Vector2(34.0, 4.0),
	]), Color(Color("6b4a35"), alpha))
	for crown: Vector3 in [Vector3(-22.0, -64.0, 17.0), Vector3(20.0, -66.0, 18.0), Vector3(-2.0, -80.0, 19.0)]:
		canvas.draw_circle(Vector2(crown.x, crown.y), crown.z, Color(BattleField.MOSS.lightened(0.05), alpha))
	for berry: Vector2 in [Vector2(-26.0, -60.0), Vector2(-6.0, -84.0), Vector2(14.0, -70.0), Vector2(28.0, -60.0)]:
		canvas.draw_circle(berry, 3.0, Color(BattleField.BERRY, alpha))
	canvas.draw_line(Vector2(-7.0, -40.0), Vector2(-2.0, -37.0), Color(BattleField.AMBER, alpha), 3.0)
	canvas.draw_line(Vector2(9.0, -40.0), Vector2(4.0, -37.0), Color(BattleField.AMBER, alpha), 3.0)


## Owl willow: drooping branches with pale owl eyes between them.
static func _draw_willow(canvas: CanvasItem, alpha: float) -> void:
	canvas.draw_line(Vector2(0.0, 4.0), Vector2(4.0, -70.0), Color(Color("57483a"), alpha), 10.0)
	for branch: int in range(7):
		var x: float = -33.0 + branch * 11.0
		var length: float = 40.0 + float((branch * 17) % 20)
		canvas.draw_polyline(PackedVector2Array([
			Vector2(3.0, -84.0), Vector2(x, -74.0), Vector2(x * 1.15, -74.0 + length),
		]), Color(BattleField.THORN.lerp(BattleField.PALE, 0.35), alpha), 5.0)
	for eye: float in [-9.0, 9.0]:
		canvas.draw_circle(Vector2(eye + 3.0, -56.0), 6.0, Color(BattleField.PALE, alpha))
		canvas.draw_circle(Vector2(eye + 3.0, -56.0), 2.5, Color(BattleField.GROUND, alpha))


## Spring nymph: a slender water figure rising from a pool.
static func _draw_nymph(canvas: CanvasItem, alpha: float) -> void:
	var water: Color = Color(Color("5fa8b8"), alpha)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-36.0, 0.0), Vector2(-20.0, -7.0), Vector2(20.0, -7.0), Vector2(36.0, 0.0),
		Vector2(20.0, 7.0), Vector2(-20.0, 7.0),
	]), water.darkened(0.35))
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-16.0, 0.0), Vector2(-6.0, -32.0), Vector2(-9.0, -56.0), Vector2(9.0, -56.0),
		Vector2(6.0, -32.0), Vector2(16.0, 0.0),
	]), water)
	canvas.draw_circle(Vector2(0.0, -66.0), 10.0, water.lightened(0.35))
	canvas.draw_polyline(PackedVector2Array([
		Vector2(0.0, -77.0), Vector2(-14.0, -68.0), Vector2(-16.0, -46.0), Vector2(-24.0, -34.0),
	]), Color(BattleField.MOSS.lightened(0.2), alpha), 6.0)
	canvas.draw_line(Vector2(7.0, -50.0), Vector2(26.0, -62.0), water, 4.0)
	canvas.draw_circle(Vector2(29.0, -66.0), 6.0, Color(BattleField.PALE, alpha))
	canvas.draw_circle(Vector2(4.0, -67.0), 2.0, Color(BattleField.GROUND, alpha))


## Grim badger: a stout digger with a striped head and large claws.
static func _draw_badger(canvas: CanvasItem, alpha: float) -> void:
	var fur: Color = Color(Color("6d6a72"), alpha)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-38.0, -8.0), Vector2(-30.0, -36.0), Vector2(-4.0, -46.0), Vector2(18.0, -38.0),
		Vector2(24.0, -8.0),
	]), fur)
	for leg: float in [-26.0, -10.0, 12.0]:
		canvas.draw_line(Vector2(leg, -10.0), Vector2(leg, 4.0), fur.darkened(0.4), 9.0)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(10.0, -42.0), Vector2(28.0, -44.0), Vector2(48.0, -22.0), Vector2(14.0, -16.0),
	]), Color(BattleField.PALE, alpha))
	canvas.draw_line(Vector2(15.0, -36.0), Vector2(44.0, -23.0), Color(BattleField.GROUND, alpha), 6.0)
	canvas.draw_circle(Vector2(29.0, -30.0), 2.5, Color(BattleField.AMBER, alpha))
	for claw: float in [14.0, 19.0, 24.0]:
		canvas.draw_line(Vector2(claw, 1.0), Vector2(claw + 7.0, 7.0), Color(BattleField.ASH, alpha), 2.5)
