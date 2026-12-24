class_name RollerFigure
extends RefCounted

## Hedgehog, boulder and ember cone, rolled up and ready to go.

const SPINES: int = 15

static var STONE: PackedVector2Array = PaperBrush.smooth([
	Vector2(-24.0, -8.0), Vector2(-13.0, -23.0), Vector2(7.0, -25.0), Vector2(23.0, -12.0),
	Vector2(25.0, 9.0), Vector2(10.0, 23.0), Vector2(-11.0, 24.0), Vector2(-25.0, 11.0),
])
static var CONE: PackedVector2Array = PaperBrush.smooth([
	Vector2(0.0, -25.0), Vector2(13.0, -14.0), Vector2(16.0, 6.0), Vector2(7.0, 21.0),
	Vector2(-7.0, 21.0), Vector2(-16.0, 6.0), Vector2(-13.0, -14.0),
])


static func draw(canvas: CanvasItem, kind: HedgehogAlley.RollerKind, center: Vector2, figure_scale: float, turn: float, time: float) -> void:
	var brush: PaperBrush = PaperBrush.new(canvas)
	brush.draw_figure(center, Vector2.ONE * figure_scale, _paint.bind(kind, turn, time))


static func _paint(brush: PaperBrush, kind: HedgehogAlley.RollerKind, turn: float, time: float) -> void:
	brush.part(Vector2.ZERO, turn)
	match kind:
		HedgehogAlley.RollerKind.HEDGEHOG:
			_paint_hedgehog(brush, time)
		HedgehogAlley.RollerKind.BOULDER:
			brush.paper(STONE, Palette.FUR)
			brush.detail_stroke([Vector2(-14.0, -10.0), Vector2(-2.0, -4.0), Vector2(3.0, 9.0)], 2.5, Palette.FUR.darkened(0.4))
			for patch: Vector3 in [Vector3(9.0, -13.0, 7.0), Vector3(15.0, -5.0, 5.0), Vector3(-13.0, 13.0, 6.0)]:
				brush.detail_dot(Vector2(patch.x, patch.y), patch.z, Palette.THORN.darkened(0.15))
		HedgehogAlley.RollerKind.EMBER_CONE:
			var glow: float = 0.7 + 0.3 * sin(time * 9.0)
			brush.detail_dot(Vector2.ZERO, 31.0, Color(Palette.AMBER, 0.16 * glow))
			brush.paper(CONE, Palette.ROOT.darkened(0.15))
			for row: int in range(4):
				for column: int in range(3):
					var place: Vector2 = Vector2((column - 1) * 8.5 + (4.0 if row % 2 == 1 else 0.0) - 2.0, -13.0 + row * 9.0)
					brush.detail_stroke([place + Vector2(-4.0, -3.0), place + Vector2(0.0, 3.0), place + Vector2(4.0, -3.0)], 2.4, Color(Palette.AMBER.lerp(Palette.BERRY, row * 0.2), glow))


static func _paint_hedgehog(brush: PaperBrush, time: float) -> void:
	var spikes: PackedVector2Array = PackedVector2Array()
	for spine: int in range(SPINES * 2):
		var reach: float = 26.0 if spine % 2 == 0 else 17.0
		spikes.append(Vector2.from_angle(spine * PI / SPINES) * reach)
	brush.paper(spikes, Palette.ROOT.darkened(0.25))
	for spine: int in range(9):
		var direction: Vector2 = Vector2.from_angle(spine * TAU / 9.0 + 0.2)
		brush.detail_stroke([direction * 9.0, direction * 17.0], 2.0, Palette.ROOT.lightened(0.25))
	brush.dot(Vector2(7.0, 4.0), 11.0, Palette.BONE.lerp(Palette.ROOT, 0.35))
	brush.detail_dot(Vector2(17.0, 6.0), 3.2, Palette.GROUND)
	brush.eye(Vector2(9.0, 0.0), 2.2, Palette.GROUND, time)
