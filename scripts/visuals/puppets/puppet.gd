class_name Puppet
extends RefCounted

## Base of all figures. A puppet consists of parts from one SVG sheet and turns
## a FigureMotion into a pose. Subclasses only describe the pose.

enum Fall {
	## Bones and stones fall apart.
	SCATTER,
	## Animals sink to the ground.
	SLUMP,
	## Plants dry up and lose their leaves.
	WILT,
	## Spirits dissolve upwards.
	FADE,
}

## Attack curves: wind up (-1), strike fast (1), spring back.
const STRIKE: PackedVector2Array = [Vector2(0.0, 0.0), Vector2(0.36, -1.0), Vector2(0.42, -0.9), Vector2(0.5, 1.0), Vector2(0.64, 0.75), Vector2(1.0, 0.0)]
## Share of a step in which a foot stands on the ground.
const STANCE: float = 0.6
const TILE_WIDTH: float = 100.0

var sheet: Texture2D
var parts: Dictionary
## Duration of one attack in seconds.
var attack_time: float = 1.25
## Fighting figures step back by this much, so that both stay readable.
var fight_distance: float = 10.0
var fall_style: Fall = Fall.SCATTER
var shadow_radius: float = 26.0
## Direction in which the figure looks: 1 for defenders, -1 for the dead.
var ahead: float = 1.0
## Moving defenders turn around on their way home.
var can_turn: bool = false

var _step_scale: float = 0.85


func _init(own_sheet: Texture2D, own_parts: Dictionary) -> void:
	sheet = own_sheet
	parts = own_parts


## unit is the Defender or Enemy, or null in menus.
func draw(
	canvas: CanvasItem, base: Vector2, figure_scale: Vector2, motion: FigureMotion, unit: RefCounted = null,
	alpha: float = 1.0, flash: float = 0.0
) -> void:
	var facing: float = motion.facing if can_turn else 1.0
	base.x -= ahead * fight_distance * motion.fight * facing * figure_scale.x
	_step_scale = absf(figure_scale.y)
	var brush: PuppetBrush = PuppetBrush.new(canvas, sheet, parts, base, figure_scale * Vector2(_turned(facing), 1.0))
	var decay: float = maxf(motion.fall, 0.0) / FigureMotion.FALL_TIME
	brush.fall = motion.fall
	brush.alpha = alpha * (1.0 - smoothstep(0.7, 1.0, decay))
	brush.tint = _tint(unit)
	if shadow_radius > 0.0:
		brush.shadow(0.0, shadow_radius)
	if motion.fall >= 0.0:
		_collapse(brush, decay)
	brush.tint = brush.tint * (1.0 + flash * 1.4)
	_paint(brush, motion, unit)
	brush.finish()


## Draws all parts from back to front.
func _paint(_brush: PuppetBrush, _motion: FigureMotion, _unit: RefCounted) -> void:
	pass


func _tint(_unit: RefCounted) -> Color:
	return Color.WHITE


func _collapse(brush: PuppetBrush, decay: float) -> void:
	var sink: float = smoothstep(0.05, 0.4, decay)
	match fall_style:
		Fall.SCATTER:
			brush.is_loose = true
		Fall.SLUMP:
			brush.bend_root(Transform2D(-ahead * 0.22 * sin(minf(decay * 4.0, 1.0) * PI) + ahead * 0.12 * sink, Vector2(1.0 + sink * 0.12, 1.0 - sink * 0.5), 0.0, Vector2.ZERO))
			brush.tint = brush.tint.lerp(Color("8d8790"), sink)
		Fall.WILT:
			brush.bend_root(Transform2D(ahead * 0.5 * smoothstep(0.1, 0.7, decay), Vector2(1.0 - sink * 0.1, 1.0 - sink * 0.35), ahead * sink * 0.35, Vector2.ZERO))
			brush.tint = brush.tint.lerp(Color("a5835a"), sink)
		Fall.FADE:
			brush.bend_root(Transform2D(0.0, Vector2(1.0 - decay * 0.55, 1.0 + decay * 0.5), sin(decay * 9.0) * 0.12, Vector2(0.0, -34.0 * decay)))
			brush.alpha *= 1.0 - smoothstep(0.15, 0.8, decay)


## Vertical size of an open eye. It closes now and then, and when hit.
static func blink(motion: FigureMotion, offset: float = 0.0) -> Vector2:
	var is_shut: bool = fposmod(motion.time + offset, 3.9) < 0.13 or absf(motion.recoil()) > 0.45 or motion.fall > 0.25
	return Vector2(1.0, 0.12 if is_shut else 1.0)


## Number of steps so far, for feet that reach this far without sliding.
func steps(motion: FigureMotion, reach: float) -> float:
	return ahead * motion.stride * STANCE * TILE_WIDTH / (_step_scale * reach)


## Offset of a foot from its resting place. The planted foot moves back exactly
## as fast as the body moves forward.
func foot(step: float, walk: float, reach: float, lift: float = 7.0) -> Vector2:
	var phase: float = fposmod(step, 1.0)
	var place: Vector2 = Vector2(lerpf(0.5, -0.5, phase / STANCE) * reach * ahead, 0.0)
	if phase > STANCE:
		var swing: float = (phase - STANCE) / (1.0 - STANCE)
		place = Vector2(lerpf(-0.5, 0.5, smoothstep(0.0, 1.0, swing)) * reach * ahead, -sin(swing * PI) * lift)
	return place * walk


## A turn squeezes the figure for a moment, but never to nothing.
static func _turned(facing: float) -> float:
	return (1.0 if facing >= 0.0 else -1.0) * maxf(absf(facing), 0.25)
