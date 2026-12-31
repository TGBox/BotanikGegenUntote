extends RefCounted

## Checks the landscapes against their sheets, because a missing plant only
## shows once somebody plays that level.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_parts_lie_on_their_sheets() -> bool:
	var sheets: Dictionary = {
		SceneryArt.FAR: SceneryArt.FAR_PARTS, SceneryArt.GROUND: SceneryArt.GROUND_PARTS,
		SceneryArt.GATE: SceneryArt.GATE_PARTS, SceneryArt.EFFECTS: SceneryArt.EFFECT_PARTS,
	}
	for sheet: Texture2D in sheets:
		var area: Rect2 = Rect2(Vector2.ZERO, sheet.get_size() / SceneryArt.SHEET_SCALE)
		for part: StringName in sheets[sheet]:
			if not _assert_true(area.encloses(sheets[sheet][part][0]), "%s of %s must lie on its sheet" % [part, sheet.resource_path]):
				return false
	return true


func test_every_landscape_only_uses_existing_parts() -> bool:
	for kind: Landscape.Kind in Landscape.Kind.values():
		if not _assert_true(Landscape.LOOKS.has(kind), "Landscape %d needs a look" % kind):
			return false
		var look: Dictionary = Landscape.LOOKS[kind]
		for row: String in ["far", "middle", "near", "landmarks", "plants", "relics"]:
			var known: Dictionary = SceneryArt.GROUND_PARTS if row in ["plants", "relics"] else SceneryArt.FAR_PARTS
			for part: StringName in look[row]:
				if not _assert_true(known.has(part), "Landscape %d has no part %s" % [kind, part]):
					return false
	return true


func test_levels_and_chapters_find_their_landscape() -> bool:
	return (
		_assert_true(Landscape.of_level({}, 1) == Landscape.Kind.UNDERWORLD, "A level follows its chapter")
		and _assert_true(Landscape.of_level({"landscape": Landscape.Kind.MOOR}, 1) == Landscape.Kind.MOOR, "A level may choose for itself")
		and _assert_true(Landscape.of_chapter(99) == Landscape.CHAPTERS.back(), "Later chapters fall back to the last landscape")
		and _assert_true(Landscape.CHAPTERS.size() == Landscape.CHAPTER_LIGHTS.size(), "Every chapter needs a light")
	)


## Effects follow a whole battle and must clean up behind themselves.
func test_effects_come_and_go() -> bool:
	var battle: LaneBattle = LaneBattle.from_level(LevelCatalog.LEVELS[0], 5)
	var effects: BattleEffects = BattleEffects.new()
	effects.watch(battle)
	battle.sap = 999
	battle.place(LaneBattle.DefenderKind.THORN_WOLF, 0, 2)
	battle.spawn_enemy(LaneBattle.EnemyKind.BONE_SERVANT, 1, LaneBattle.TILE_COUNT - 1.0)
	effects._process(0.02)
	var has_started: bool = not effects._pieces.is_empty() and effects.gate_flare(1) > 0.9 and effects.gate_flare(0) == 0.0
	battle.enemies[0].health = 0.0
	battle.enemies.clear()
	for _frame: int in range(80):
		effects._process(0.05)
	var has_ended: bool = effects._pieces.is_empty() and effects.gate_flare(1) == 0.0 and effects.fallen.is_empty()
	effects.free()
	return _assert_true(has_started, "Arrivals must show") and _assert_true(has_ended, "Effects must end")
