class_name FrostLayer
extends RefCounted

## Draws the winter on the battle field: ice on the ground, frozen defenders,
## icicles and the cold that is on its way.

const SHEET: Texture2D = preload("res://assets/sprites/figures/frost_layer.svg")

const PARTS: Dictionary = {
	&"block": [Rect2(2, 2, 97, 113), Vector2(48, 98), Vector2(0, 4)],
	&"hail": [Rect2(102, 2, 54, 54), Vector2(27, 37), Vector2(0, 0)],
	&"icicle": [Rect2(159, 2, 46, 42), Vector2(25, 21), Vector2(0, 0)],
	&"flake": [Rect2(208, 2, 26, 30), Vector2(13, 15), Vector2(0, 0)],
}

const COLD: Color = Color("bfe6ff")
const HAIL_HEIGHT: float = 420.0


## Old ice gets thin before it is gone.
static func draw_ice(canvas: CanvasItem, battle: LaneBattle, time: float) -> void:
	for ice_tile: LaneBattle.IceTile in battle.ice:
		var middle: Vector2 = BattleField.LANE_ORIGIN + (Vector2(ice_tile.tile, ice_tile.lane) + Vector2(0.5, 0.5)) * BattleField.TILE_SIZE
		var strength: float = minf(ice_tile.age * 3.0, 1.0) * minf((LaneBattle.ICE_TIME - ice_tile.age) / 6.0, 1.0)
		var side: float = -1.0 if (ice_tile.tile + ice_tile.lane) % 2 == 0 else 1.0
		SceneryArt.ground(canvas, &"ice", middle, Vector2(side, 1.0) * (0.86 + 0.1 * strength), Color(1.0, 1.0, 1.0, 0.85 * strength))
		var gleam: float = fposmod(time * 0.35 + ice_tile.tile * 0.3 + ice_tile.lane * 0.17, 1.0)
		SceneryArt.glow(canvas, middle + Vector2(lerpf(-34.0, 34.0, gleam), -8.0), Vector2(16.0, 30.0), Color(1.0, 1.0, 1.0, 0.3 * strength * sin(gleam * PI)))


static func draw_icicles(canvas: CanvasItem, battle: LaneBattle, time: float) -> void:
	for icicle: LaneBattle.Icicle in battle.icicles:
		var center: Vector2 = BattleField.ground_point(icicle.lane, icicle.position) + Vector2(0.0, -40.0)
		for step: int in range(1, 6):
			SceneryArt.glow(canvas, center + Vector2(step * 12.0, 0.0), Vector2(16.0, 6.0) * (1.0 - step / 6.0), Color(COLD, 0.4))
		_part(canvas, &"icicle", center, 0.0, Vector2(1.0, 1.0 + 0.1 * sin(time * 30.0)))
	for hail: LaneBattle.Hail in battle.hails:
		var ground: Vector2 = BattleField.ground_point(hail.lane, hail.tile) + Vector2(0.0, -4.0)
		var threat: float = clampf(1.0 - hail.delay / LaneBattle.HAIL_WARNING, 0.0, 1.0)
		SceneryArt.glow(canvas, ground, Vector2(52.0, 20.0) * (0.4 + 0.6 * threat), Color(0.05, 0.1, 0.25, 0.75 * threat))
		SceneryArt.wave(canvas, ground, Vector2(50.0, 19.0) * (1.6 - 0.6 * threat), Color(COLD, 0.5 + 0.4 * sin(time * 14.0)))
		var fall: float = smoothstep(0.55, 1.0, threat)
		if fall > 0.0:
			_part(canvas, &"hail", ground + Vector2(0.0, -HAIL_HEIGHT * (1.0 - fall)), 0.0, Vector2.ONE * 1.2)


## A block of ice that begins to tremble shortly before it breaks.
static func draw_block(canvas: CanvasItem, base: Vector2, time_left: float, time: float) -> void:
	var tremble: float = sin(time * 55.0) * 1.8 * clampf(1.0 - time_left, 0.0, 1.0)
	var growth: float = clampf((LaneBattle.FREEZE_TIME - time_left) * 5.0, 0.3, 1.0)
	_part(canvas, &"block", base + Vector2(tremble, 0.0), 0.0, Vector2(0.92, 0.92 * growth))


## Frost creeps in from the borders. Whoever would freeze shows a flake.
static func draw_cold(canvas: CanvasItem, battle: LaneBattle, time: float) -> void:
	var warning: float = battle.frost.warning()
	var flash: float = maxf(1.0 - battle.frost.age * 1.4, 0.0)
	var strength: float = maxf(warning * 0.75, flash)
	if strength <= 0.0:
		return
	var field: Rect2 = Rect2(BattleField.LANE_ORIGIN, BattleField.TILE_SIZE * Vector2(LaneBattle.TILE_COUNT, LaneBattle.LANE_COUNT))
	canvas.draw_rect(field, Color(COLD, 0.1 * warning + 0.32 * flash))
	for index: int in range(26):
		var share: float = fposmod(index * 0.618, 1.0)
		var is_top: bool = index % 2 == 0
		var place: Vector2 = Vector2(field.position.x + share * field.size.x, field.position.y if is_top else field.end.y)
		SceneryArt.glow(canvas, place, Vector2(90.0, 46.0 + 24.0 * sin(index * 1.9)) * (0.4 + 0.8 * strength), Color(COLD, 0.34 * strength))
	for gust: int in range(14):
		var run: float = fposmod(time * (0.5 + 0.05 * (gust % 5)) + gust * 0.37, 1.0)
		var from: Vector2 = Vector2(field.end.x - run * (field.size.x + 160.0) + 80.0, field.position.y + field.size.y * fposmod(gust * 0.29 + 0.1, 1.0))
		canvas.draw_line(from, from + Vector2(90.0, -5.0), Color(1.0, 1.0, 1.0, 0.45 * strength * sin(run * PI)), 2.0, true)
	if warning <= 0.0:
		return
	for defender: LaneBattle.Defender in battle.defenders:
		if battle.is_sheltered(defender):
			continue
		var center: Vector2 = BattleField.ground_point(defender.lane, defender.position) + Vector2(0.0, -96.0 + sin(time * 5.0) * 3.0)
		SceneryArt.glow(canvas, center, Vector2(26.0, 26.0), Color(COLD, 0.7 * warning))
		_part(canvas, &"flake", center, time * 0.8, Vector2.ONE * (0.8 + 0.25 * warning))


static func _part(canvas: CanvasItem, part: StringName, place: Vector2, angle: float, size: Vector2) -> void:
	var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, place, Vector2.ONE)
	brush.pose(part, Transform2D(angle, size, 0.0, Vector2.ZERO))
	brush.finish()
