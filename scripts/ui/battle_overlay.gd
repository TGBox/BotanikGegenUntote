class_name BattleOverlay
extends Control

## Announces waves and new enemies and shows the health of the boss.

const BANNER_TIME: float = 2.6
const NEWS_TIME: float = 7.0
const BOSS_AREA: Rect2 = Rect2(410.0, 148.0, 500.0, 14.0)
const BANNER_CENTER: Vector2 = Vector2(705.0, 158.0)

var _battle: LaneBattle = null
var _wave: int = 0
var _banner_age: float = BANNER_TIME
var _banner: String = ""
var _count_text: String = ""
var _wave_word: String = "Welle"
var _news_age: float = NEWS_TIME
var _news: LaneBattle.EnemyKind = LaneBattle.EnemyKind.BONE_SERVANT
## Kinds that are new in this level and have not been announced yet.
var _expected: Array[LaneBattle.EnemyKind] = []


func watch(battle: LaneBattle, new_kinds: Array[LaneBattle.EnemyKind], wave_word: String) -> void:
	_battle = battle
	_wave_word = wave_word
	_wave = 0
	_banner_age = BANNER_TIME
	_news_age = NEWS_TIME
	_expected = new_kinds.duplicate()


func is_showing_banner() -> bool:
	return _banner_age < BANNER_TIME


func is_showing_news() -> bool:
	return _news_age < NEWS_TIME


func news() -> LaneBattle.EnemyKind:
	return _news


func _process(delta: float) -> void:
	if _battle == null:
		return
	_banner_age += delta
	_news_age += delta
	if _battle.current_wave() > _wave:
		_wave = _battle.current_wave()
		_banner_age = 0.0
		var has_end: bool = not _battle.is_endless or _battle.final_wave > 0
		if has_end and _wave == _battle.wave_count():
			_banner = "Letzte %s!" % _wave_word
		elif _battle.is_endless and EndlessWaves.is_surge(_wave):
			_banner = "%s %d: Totenflut!" % [_wave_word, _wave]
		else:
			_banner = "%s %d" % [_wave_word, _wave]
		var size: int = _battle.wave_size()
		_count_text = "%d Tote im Anmarsch" % size if size > 1 else ""
	for enemy: LaneBattle.Enemy in _battle.enemies:
		if _expected.has(enemy.kind):
			_expected.erase(enemy.kind)
			_news = enemy.kind
			_news_age = 0.0
	queue_redraw()


func _draw() -> void:
	if _battle == null:
		return
	var boss: LaneBattle.Enemy = _battle.current_boss()
	if boss != null:
		_draw_boss(boss)
	elif is_showing_banner() and _battle.outcome == LaneBattle.Outcome.RUNNING:
		_draw_banner()


func _draw_boss(boss: LaneBattle.Enemy) -> void:
	Lettering.centered(self, Lettering.TITLE, EnemyCatalog.NAMES[boss.kind], Vector2(BOSS_AREA.get_center().x, BOSS_AREA.position.y - 10.0), 32, Palette.PARCHMENT, 10)
	draw_colored_polygon(PaperStyle.cut(BOSS_AREA.grow(5.0), 5.0, 2.0), Palette.GROUND)
	var filled: Rect2 = BOSS_AREA
	filled.size.x *= clampf(boss.health / boss.max_health, 0.0, 1.0)
	var tint: Color = Palette.MUSHROOM
	if boss.kind == LaneBattle.EnemyKind.HOLLOW_KING:
		tint = Palette.VIOLET
	elif boss.kind == LaneBattle.EnemyKind.DEEP_ADMIRAL:
		tint = Palette.WATER
	elif boss.kind == LaneBattle.EnemyKind.FROST_GIANT:
		tint = FrostLayer.COLD.darkened(0.2)
	draw_rect(filled, tint)
	# His ice lies over the health until it bursts.
	if boss.has_armour:
		var armour: Rect2 = BOSS_AREA
		armour.size = Vector2(BOSS_AREA.size.x * clampf(boss.shield / LaneBattle.GIANT_ARMOUR, 0.0, 1.0), 5.0)
		draw_rect(armour, Color.WHITE)


func _draw_banner() -> void:
	var alpha: float = clampf(minf(_banner_age * 4.0, (BANNER_TIME - _banner_age) * 2.0), 0.0, 1.0)
	Lettering.centered(self, Lettering.TITLE, _banner, BANNER_CENTER, 58 if _banner.ends_with("!") else 48, Color(Palette.AMBER, alpha), 14)
	if not _count_text.is_empty():
		Lettering.centered(self, Lettering.BOLD, _count_text, BANNER_CENTER + Vector2(0.0, 26.0), 20, Color(Palette.PARCHMENT, alpha), 8)
