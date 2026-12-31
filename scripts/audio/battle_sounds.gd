class_name BattleSounds
extends Node

## Listens to a battle by comparing it with the previous frame.

const BITE_INTERVAL: float = 0.42
const CHARGE_SOUNDS: Dictionary = {
	LaneBattle.DefenderKind.GREY_HERON: "swoop",
	LaneBattle.DefenderKind.LYNX: "pounce",
}

var _battle: LaneBattle = null
var _wave: int = 0
var _life_rings: int = 0
var _outcome: LaneBattle.Outcome = LaneBattle.Outcome.RUNNING
## Known defenders with stun, shot timer, charge and seeds of the previous frame.
var _defenders: Dictionary = {}
## Known enemies with the bell and ability timer of the previous frame.
var _enemies: Dictionary = {}
var _soils: Dictionary = {}
var _projectiles: Dictionary = {}
var _withered: Dictionary = {}
var _bite_timer: float = 0.0
var _is_sea_rising: bool = false
var _surges: int = 0
var _is_cold_coming: bool = false
var _icicles: int = 0
var _hails: int = 0
## Snowmen without a body and giants without their ice.
var _broken: int = 0
var _awake_roots: int = 0


func watch(battle: LaneBattle) -> void:
	_battle = battle
	_wave = battle.current_wave()
	_life_rings = battle.life_rings
	_outcome = battle.outcome
	_defenders.clear()
	_enemies.clear()
	_soils.clear()
	_projectiles.clear()
	_withered.clear()
	_is_sea_rising = false
	_surges = 0
	_is_cold_coming = false
	_icicles = 0
	_hails = 0
	_broken = 0
	_awake_roots = 0


func _process(delta: float) -> void:
	if _battle == null:
		return
	_check_battle()
	_check_defenders(delta)
	_check_enemies()
	_check_soils()
	_check_projectiles()
	_check_ground()
	_check_sea()
	_check_frost()


func _check_battle() -> void:
	if _battle.current_wave() > _wave:
		SoundManager.play_sound("wave", 0.02)
	if _battle.life_rings < _life_rings:
		SoundManager.play_sound("heart_hit")
	var awake_roots: int = _battle.roots.filter(func(root: LaneBattle.SleepingRoot) -> bool: return root.is_awake).size()
	if awake_roots > _awake_roots:
		SoundManager.play_sound("roots", 0.03)
	_awake_roots = awake_roots
	if _battle.outcome != _outcome:
		SoundManager.play_sound("win" if _battle.outcome == LaneBattle.Outcome.WON else "lose", 0.0)
	_wave = _battle.current_wave()
	_life_rings = _battle.life_rings
	_outcome = _battle.outcome


func _check_defenders(delta: float) -> void:
	var present: Dictionary = {}
	var is_biting: bool = false
	for defender: LaneBattle.Defender in _battle.defenders:
		var state: Vector4 = Vector4(defender.stun_time, defender.shot_timer, 1.0 if defender.is_charging else 0.0, defender.seeds)
		present[defender] = state
		if not _defenders.has(defender):
			SoundManager.play_sound("place")
		else:
			_check_abilities(defender, _defenders[defender], state)
		is_biting = is_biting or _is_wolf_biting(defender)
	for defender: LaneBattle.Defender in _defenders:
		if not present.has(defender):
			SoundManager.play_sound(_farewell(defender))
	_defenders = present
	_bite_timer = maxf(_bite_timer - delta, 0.0)
	if is_biting and _bite_timer <= 0.0 and _battle.outcome == LaneBattle.Outcome.RUNNING:
		_bite_timer = BITE_INTERVAL
		SoundManager.play_sound("bite", 0.15)


func _check_abilities(defender: LaneBattle.Defender, before: Vector4, now: Vector4) -> void:
	if now.x > before.x:
		if not defender.is_frozen:
			SoundManager.play_sound("net" if defender.is_netted else "wail", 0.03)
	if defender.kind == LaneBattle.DefenderKind.BELL_TOAD and now.y > before.y:
		SoundManager.play_sound("toad")
	if now.z > before.z:
		SoundManager.play_sound(CHARGE_SOUNDS.get(defender.kind, "stag"))
	if defender.kind == LaneBattle.DefenderKind.STAG_BEETLE and now.y > before.y:
		SoundManager.play_sound("throw")
	if now.w < before.w:
		SoundManager.play_sound("regrow")


func _farewell(defender: LaneBattle.Defender) -> String:
	if defender.health > 0.0:
		return "dig"
	return "scream" if defender.kind == LaneBattle.DefenderKind.MANDRAKE else "wither"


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
			if enemy.is_risen:
				SoundManager.play_sound("rise")
		else:
			_check_timers(enemy, _enemies[enemy])
		present[enemy] = Vector4(enemy.bell_timer, enemy.ability_timer, enemy.trapped_time, enemy.mirror)
	for enemy: LaneBattle.Enemy in _enemies:
		if not present.has(enemy) and enemy.health <= 0.0:
			SoundManager.play_sound("crumble")
	_enemies = present


## A toad also resets the timers, so only full ones count as used.
func _check_timers(enemy: LaneBattle.Enemy, before: Vector4) -> void:
	if enemy.trapped_time > before.z:
		SoundManager.play_sound("pit")
	if enemy.mirror < before.w:
		SoundManager.play_sound("mirror")
	if enemy.bell_timer < before.x and before.x > LaneBattle.BELL_INTERVAL - 0.2:
		SoundManager.play_sound("bell", 0.03)
	if enemy.kind == LaneBattle.EnemyKind.ANCHOR_HAULER and not enemy.has_anchor and before.y > LaneBattle.ANCHOR_WINDUP - 0.2 and enemy.ability_timer <= 0.0:
		SoundManager.play_sound("clang")
	if LaneBattle.BOSS_KINDS.has(enemy.kind) and enemy.ability_timer < before.y:
		SoundManager.play_sound("king", 0.02)


func _check_soils() -> void:
	var present: Dictionary = {}
	for soil: LaneBattle.GraveSoil in _battle.soils:
		present[soil] = true
	for soil: LaneBattle.GraveSoil in _soils:
		if not present.has(soil) and soil.compost_progress >= 1.0:
			SoundManager.play_sound("compost")
	_soils = present


func _check_ground() -> void:
	var present: Dictionary = {}
	for dry_tile: LaneBattle.WitheredTile in _battle.withered:
		present[dry_tile] = true
		if not _withered.has(dry_tile):
			SoundManager.play_sound("dry")
	for dry_tile: LaneBattle.WitheredTile in _withered:
		if not present.has(dry_tile) and dry_tile.revival >= 1.0:
			SoundManager.play_sound("sprout")
	_withered = present


func _check_projectiles() -> void:
	var present: Dictionary = {}
	for projectile: LaneBattle.Projectile in _battle.projectiles:
		present[projectile] = true
		if not _projectiles.has(projectile):
			match projectile.kind:
				LaneBattle.ProjectileKind.CLOD:
					SoundManager.play_sound("throw")
				LaneBattle.ProjectileKind.VENOM:
					SoundManager.play_sound("spit")
				_:
					SoundManager.play_sound("owl")
	for projectile: LaneBattle.Projectile in _projectiles:
		if not present.has(projectile):
			SoundManager.play_sound("hit")
	_projectiles = present


## The sea roars whenever a tide starts to rise or a wave gets ready.
func _check_sea() -> void:
	var is_rising: bool = _battle.tide.edge < Tide.LOW_EDGE
	if (is_rising and not _is_sea_rising) or _battle.surges.size() > _surges:
		SoundManager.play_sound("surge", 0.03)
	_is_sea_rising = is_rising
	_surges = _battle.surges.size()


## Wind announces the cold, and ice bursts whenever something shatters.
func _check_frost() -> void:
	var is_coming: bool = _battle.frost.warning() > 0.0
	if is_coming and not _is_cold_coming:
		SoundManager.play_sound("freeze", 0.03)
	_is_cold_coming = is_coming
	var broken: int = _battle.enemies.filter(func(enemy: LaneBattle.Enemy) -> bool: return enemy.is_head or (enemy.kind == LaneBattle.EnemyKind.FROST_GIANT and not enemy.has_armour)).size()
	if broken > _broken or _battle.hails.size() < _hails or _battle.icicles.size() < _icicles:
		SoundManager.play_sound("shatter")
	if _battle.icicles.size() > _icicles:
		SoundManager.play_sound("throw")
	_broken = broken
	_hails = _battle.hails.size()
	_icicles = _battle.icicles.size()
