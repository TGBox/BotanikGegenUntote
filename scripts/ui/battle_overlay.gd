class_name BattleOverlay
extends Control

## Announces waves and new enemies and shows wave progress and the boss.

const BANNER_TIME: float = 2.6
const NEWS_TIME: float = 7.0
const PROGRESS_AREA: Rect2 = Rect2(1060.0, 54.0, 196.0, 5.0)
const BOSS_AREA: Rect2 = Rect2(410.0, 128.0, 500.0, 14.0)
const NEWS_CENTER: Vector2 = Vector2(640.0, 688.0)

var _battle: LaneBattle = null
var _wave: int = 0
var _banner_age: float = BANNER_TIME
var _banner: String = ""
var _news_age: float = NEWS_TIME
var _news: LaneBattle.EnemyKind = LaneBattle.EnemyKind.BONE_SERVANT
## Kinds that are new in this level and have not been announced yet.
var _expected: Array[LaneBattle.EnemyKind] = []


func watch(battle: LaneBattle, new_kinds: Array[LaneBattle.EnemyKind]) -> void:
	_battle = battle
	_wave = 0
	_banner_age = BANNER_TIME
	_news_age = NEWS_TIME
	_expected = new_kinds.duplicate()


func is_showing_banner() -> bool:
	return _banner_age < BANNER_TIME


func is_showing_news() -> bool:
	return _news_age < NEWS_TIME


func _process(delta: float) -> void:
	if _battle == null:
		return
	_banner_age += delta
	_news_age += delta
	if _battle.current_wave() > _wave:
		_wave = _battle.current_wave()
		_banner_age = 0.0
		var is_last: bool = not _battle.is_endless and _wave == _battle.wave_count()
		_banner = "Letzte Welle!" if is_last else "Welle %d" % _wave
	for enemy: LaneBattle.Enemy in _battle.enemies:
		if _expected.has(enemy.kind):
			_expected.erase(enemy.kind)
			_news = enemy.kind
			_news_age = 0.0
	queue_redraw()


func _draw() -> void:
	if _battle == null:
		return
	if not _battle.is_endless:
		draw_rect(PROGRESS_AREA, Palette.GROUND)
		var done: Rect2 = PROGRESS_AREA
		done.size.x *= _battle.wave_progress()
		draw_rect(done, Palette.AMBER)
	var boss: LaneBattle.Enemy = _battle.current_boss()
	if boss != null:
		_draw_boss(boss)
	elif is_showing_banner() and _battle.outcome == LaneBattle.Outcome.RUNNING:
		_draw_banner()
	if is_showing_news() and _battle.outcome == LaneBattle.Outcome.RUNNING:
		_draw_news()


func _draw_boss(boss: LaneBattle.Enemy) -> void:
	_draw_centered(EnemyCatalog.NAMES[boss.kind], Vector2(BOSS_AREA.get_center().x, BOSS_AREA.position.y - 9.0), 22, Palette.PALE)
	draw_rect(BOSS_AREA.grow(3.0), Palette.GROUND)
	var filled: Rect2 = BOSS_AREA
	filled.size.x *= clampf(boss.health / boss.max_health, 0.0, 1.0)
	draw_rect(filled, Palette.VIOLET if boss.kind == LaneBattle.EnemyKind.HOLLOW_KING else Palette.MUSHROOM)


func _draw_banner() -> void:
	var alpha: float = clampf(minf(_banner_age * 4.0, (BANNER_TIME - _banner_age) * 2.0), 0.0, 1.0)
	var size: int = 46 if _banner.ends_with("!") else 38
	_draw_centered(_banner, Vector2(705.0, 158.0), size, Color(Palette.AMBER, alpha))


func _draw_news() -> void:
	var alpha: float = clampf(minf(_news_age * 4.0, (NEWS_TIME - _news_age) * 2.0), 0.0, 1.0)
	var text: String = "Neu: %s. %s" % [EnemyCatalog.NAMES[_news], EnemyCatalog.HINTS[_news]]
	var width: float = ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 40.0
	draw_rect(Rect2(NEWS_CENTER - Vector2(width / 2.0, 24.0), Vector2(width, 36.0)), Color(Palette.HOOD.darkened(0.45), 0.92 * alpha))
	_draw_centered(text, NEWS_CENTER, 19, Color(Palette.PALE, alpha))


func _draw_centered(text: String, center: Vector2, font_size: int, color: Color) -> void:
	var font: Font = ThemeDB.fallback_font
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var origin: Vector2 = center - Vector2(width / 2.0, 0.0)
	draw_string_outline(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 8, Color(Palette.GROUND, color.a))
	draw_string(font, origin, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
