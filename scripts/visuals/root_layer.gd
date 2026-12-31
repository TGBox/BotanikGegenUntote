class_name RootLayer
extends RefCounted

## Draws the roots of the heart tree that sleep beside the lanes. Once in a
## battle each of them dives into the ground and bursts out all along its lane.

const SHEET: Texture2D = preload("res://assets/sprites/figures/root_layer.svg")

const PARTS: Dictionary = {
	&"spike_a": [Rect2(2, 2, 57, 112), Vector2(28, 106), Vector2(0, 4)],
	&"spike_b": [Rect2(62, 2, 72, 88), Vector2(46, 82), Vector2(0, 4)],
	&"spike_c": [Rect2(137, 2, 76, 70), Vector2(38, 64), Vector2(0, 4)],
	&"coil": [Rect2(2, 117, 107, 57), Vector2(53, 45), Vector2(0, 2)],
	&"head": [Rect2(112, 117, 47, 57), Vector2(21, 44), Vector2(-4, -2)],
	&"mound": [Rect2(162, 117, 80, 21), Vector2(40, 11), Vector2(0, 0)],
	&"eyes": [Rect2(2, 177, 35, 20), Vector2(16, 10), Vector2(-2, -8)],
	&"lids": [Rect2(40, 177, 31, 10), Vector2(14, 4), Vector2(-2, -8)],
	&"mouth": [Rect2(74, 177, 14, 9), Vector2(7, 3), Vector2(0, 0)],
}

const BED: float = -0.93
const SPIKES: Array[StringName] = [&"spike_a", &"spike_c", &"spike_b"]
## Distance between two spikes in tiles.
const SPIKE_STEP: float = 0.62
const SPIKE_TIME: float = 1.15
const DIVE_TIME: float = 0.22


## The sleeper lies in front of the heart tree, or only its hole is left.
static func draw_bed(canvas: CanvasItem, root: LaneBattle.SleepingRoot, time: float) -> void:
	var base: Vector2 = BattleField.ground_point(root.lane, BED)
	var phase: float = time * 1.1 + root.lane * 1.7
	var breath: float = sin(phase)
	SceneryArt.glow(canvas, base + Vector2(0.0, 2.0), Vector2(56.0, 17.0), Color(0.0, 0.0, 0.0, 0.45))
	var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, base, Vector2.ONE * 0.74)
	var dive: float = clampf(root.age / DIVE_TIME, 0.0, 1.0)
	if dive < 1.0:
		var body: Transform2D = Transform2D(0.0, Vector2(1.0 + 0.012 * breath, 1.0 + 0.035 * breath) * Vector2(1.0 - 0.3 * dive, 1.0 + 0.5 * sin(dive * PI) - dive), 0.0, Vector2.ZERO)
		brush.pose(&"coil", body)
		var head: Transform2D = brush.pose(&"head", body, 0.05 * sin(phase - 0.5) - 0.3 * dive, Vector2(0.0, breath * 0.8 - 8.0 * dive))
		brush.pose(&"eyes" if root.is_awake else &"lids", head)
		brush.pose(&"mouth", head, 0.0, Vector2.ZERO, Vector2(1.0, 1.0 + 0.3 * breath))
	if root.is_awake:
		brush.pose(&"mound", Transform2D.IDENTITY, 0.0, Vector2.ZERO, Vector2(1.0, 0.4 + 0.6 * dive), 0.1)
	brush.finish()
	if not root.is_awake:
		_draw_dream(canvas, base + Vector2(8.0, -36.0), phase)


## Little lights rise from the sleeper.
static func _draw_dream(canvas: CanvasItem, from: Vector2, phase: float) -> void:
	for index: int in range(2):
		var rise: float = fposmod(phase * 0.16 + index * 0.5, 1.0)
		var place: Vector2 = from + Vector2(sin(rise * 7.0 + index) * 6.0, -30.0 * rise)
		SceneryArt.glow(canvas, place, Vector2.ONE * (4.0 + 5.0 * rise), Color(Palette.AMBER, 0.65 * sin(rise * PI)))


## Every spike shoots up as the strike passes and sinks back again.
static func draw_strike(canvas: CanvasItem, root: LaneBattle.SleepingRoot) -> void:
	if not root.is_awake or root.age > LaneBattle.LANE_LENGTH / LaneBattle.ROOT_SPEED + SPIKE_TIME:
		return
	for index: int in range(int(LaneBattle.LANE_LENGTH / SPIKE_STEP)):
		var spot: float = -0.4 + index * SPIKE_STEP
		var age: float = (root.front() - spot) / LaneBattle.ROOT_SPEED
		if age <= 0.0 or age >= SPIKE_TIME:
			continue
		var share: float = age / SPIKE_TIME
		var height: float = smoothstep(0.0, 0.1, share) * (1.0 + 0.25 * sin(clampf(share / 0.3, 0.0, 1.0) * PI)) * (1.0 - smoothstep(0.6, 1.0, share))
		var base: Vector2 = BattleField.ground_point(root.lane, spot) + Vector2(0.0, sin(index * 2.4) * 9.0 - 2.0)
		var size: float = 0.92 + 0.16 * sin(index * 1.7)
		var brush: PuppetBrush = PuppetBrush.new(canvas, SHEET, PARTS, base, Vector2.ONE * size)
		brush.pose(SPIKES[index % SPIKES.size()], Transform2D.IDENTITY, 0.14 + 0.1 * sin(index * 3.1), Vector2.ZERO, Vector2(1.0, height))
		brush.pose(&"mound", Transform2D.IDENTITY, 0.0, Vector2(0.0, 4.0), Vector2(0.75, 0.8) * smoothstep(0.0, 0.1, share), 0.0, 1.0 - smoothstep(0.8, 1.0, share))
		brush.finish()
