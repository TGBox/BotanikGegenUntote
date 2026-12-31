class_name EnemyFigure
extends RefCounted

## Draws the dead. They all face the heart tree. How they look and move is up
## to their puppets.


## A resting enemy for menus.
static func model(kind: LaneBattle.EnemyKind) -> LaneBattle.Enemy:
	var enemy: LaneBattle.Enemy = LaneBattle.Enemy.new()
	enemy.kind = kind
	enemy.mirror = LaneBattle.MIRROR_STRENGTH
	enemy.has_anchor = kind == LaneBattle.EnemyKind.ANCHOR_HAULER
	enemy.has_armour = kind == LaneBattle.EnemyKind.FROST_GIANT
	enemy.loot = LaneBattle.LOOT * 2
	if kind == LaneBattle.EnemyKind.SHELL_SERVANT:
		enemy.shield = LaneBattle.SHELL_STRENGTH
	return enemy


static func draw(
	canvas: CanvasItem, enemy: LaneBattle.Enemy, base: Vector2, figure_scale: Vector2,
	time: float, flash: float = 0.0, motion: FigureMotion = null
) -> void:
	PuppetCatalog.enemy(enemy.kind).draw(canvas, base, figure_scale, motion if motion != null else _strolling(enemy, time), enemy, 1.0, flash)


## In menus an enemy walks as soon as it has been given a position.
static func _strolling(enemy: LaneBattle.Enemy, time: float) -> FigureMotion:
	var motion: FigureMotion = FigureMotion.resting(time)
	motion.stride = enemy.position
	motion.walk = 0.0 if is_zero_approx(enemy.position) else 1.0
	return motion
