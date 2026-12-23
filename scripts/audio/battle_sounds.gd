class_name BattleSounds
extends Node

## Listens to a battle by comparing it with the previous frame.

const BITE_INTERVAL: float = 0.42

var _battle: LaneBattle = null
var _wave: int = 0
var _life_rings: int = 0
var _outcome: LaneBattle.Outcome = LaneBattle.Outcome.RUNNING
var _defenders: Dictionary = {}
## Known enemies with the bell timer of the previous frame.
var _enemies: Dictionary = {}
var _soils: Dictionary = {}
var _projectiles: Dictionary = {}
var _bite_timer: float = 0.0


func watch(battle: LaneBattle) -> void:
	_battle = battle
	_wave = battle.current_wave()
	_life_rings = battle.life_rings
	_outcome = battle.outcome
	_defenders.clear()
	_enemies.clear()
	_soils.clear()
	_projectiles.clear()


func _process(delta: float) -> void:
	if _battle == null:
		return
	_check_battle()
	_check_defenders(delta)
	_check_enemies()
	_check_soils()
	_check_projectiles()


func _check_battle() -> void:
	if _battle.current_wave() > _wave:
		SoundManager.play_sound("wave", 0.02)
	if _battle.life_rings < _life_rings:
		SoundManager.play_sound("heart_hit")
	if _battle.outcome != _outcome:
		SoundManager.play_sound("win" if _battle.outcome == LaneBattle.Outcome.WON else "lose", 0.0)
	_wave = _battle.current_wave()
	_life_rings = _battle.life_rings
	_outcome = _battle.outcome


func _check_defenders(delta: float) -> void:
	var present: Dictionary = {}
	var is_biting: bool = false
	for defender: LaneBattle.Defender in _battle.defenders:
		present[defender] = true
		if not _defenders.has(defender):
			SoundManager.play_sound("place")
		is_biting = is_biting or _is_wolf_biting(defender)
	for defender: LaneBattle.Defender in _defenders:
		if not present.has(defender):
			SoundManager.play_sound("wither")
	_defenders = present
	_bite_timer = maxf(_bite_timer - delta, 0.0)
	if is_biting and _bite_timer <= 0.0 and _battle.outcome == LaneBattle.Outcome.RUNNING:
		_bite_timer = BITE_INTERVAL
		SoundManager.play_sound("bite", 0.15)


func _is_wolf_biting(defender: LaneBattle.Defender) -> bool:
	if defender.kind != LaneBattle.DefenderKind.THORN_WOLF:
		return false
	for enemy: LaneBattle.Enemy in _battle.enemies:
		if enemy.lane == defender.lane and absf(enemy.position - defender.position) <= LaneBattle.CONTACT_RANGE:
			return true
	return false


func _check_enemies() -> void:
	var present: Dictionary = {}
	for enemy: LaneBattle.Enemy in _battle.enemies:
		if not _enemies.has(enemy):
			if not enemy.leaves_soil:
				SoundManager.play_sound("rise")
		elif enemy.bell_timer < float(_enemies[enemy]):
			SoundManager.play_sound("bell", 0.03)
		present[enemy] = enemy.bell_timer
	for enemy: LaneBattle.Enemy in _enemies:
		if not present.has(enemy) and enemy.health <= 0.0:
			SoundManager.play_sound("crumble")
	_enemies = present


func _check_soils() -> void:
	var present: Dictionary = {}
	for soil: LaneBattle.GraveSoil in _battle.soils:
		present[soil] = true
	for soil: LaneBattle.GraveSoil in _soils:
		if not present.has(soil) and soil.compost_progress >= 1.0:
			SoundManager.play_sound("compost")
	_soils = present


func _check_projectiles() -> void:
	var present: Dictionary = {}
	for projectile: LaneBattle.Projectile in _battle.projectiles:
		present[projectile] = true
		if not _projectiles.has(projectile):
			SoundManager.play_sound("throw" if projectile.is_clod else "owl")
	for projectile: LaneBattle.Projectile in _projectiles:
		if not present.has(projectile):
			SoundManager.play_sound("hit")
	_projectiles = present
