extends RefCounted

## Checks the figures against their sheets, because a missing part only shows
## once somebody sees it.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_every_unit_has_a_puppet_that_looks_ahead() -> bool:
	for kind: LaneBattle.DefenderKind in LaneBattle.DefenderKind.values():
		if not _assert_true(PuppetCatalog.DEFENDERS.has(kind) and PuppetCatalog.defender(kind).ahead > 0.0, "Defender %d needs a puppet" % kind):
			return false
	for kind: LaneBattle.EnemyKind in LaneBattle.EnemyKind.values():
		if not _assert_true(PuppetCatalog.ENEMIES.has(kind) and PuppetCatalog.enemy(kind).ahead < 0.0, "Enemy %d needs a puppet" % kind):
			return false
	return true


func test_parts_lie_on_their_sheets() -> bool:
	var figures: Dictionary = {
		RollerFigure.SHEET: RollerFigure.PARTS, PropFigure.SHEET: PropFigure.PARTS, HeartTreeFigure.SHEET: HeartTreeFigure.PARTS,
	}
	for kind: LaneBattle.DefenderKind in LaneBattle.DefenderKind.values():
		figures[PuppetCatalog.defender(kind).sheet] = PuppetCatalog.defender(kind).parts
	for kind: LaneBattle.EnemyKind in LaneBattle.EnemyKind.values():
		figures[PuppetCatalog.enemy(kind).sheet] = PuppetCatalog.enemy(kind).parts
	for sheet: Texture2D in figures:
		var area: Rect2 = Rect2(Vector2.ZERO, sheet.get_size() / PuppetBrush.SHEET_SCALE)
		for part: StringName in figures[sheet]:
			var region: Rect2 = figures[sheet][part][0]
			if not _assert_true(area.encloses(region), "%s of %s must lie on its sheet" % [part, sheet.resource_path]):
				return false
	return true


## Every part name in the code of a puppet must exist, also in rare poses.
func test_puppets_only_use_existing_parts() -> bool:
	var names: RegEx = RegEx.create_from_string("&\"(\\w+)\"")
	for script: GDScript in PuppetCatalog.DEFENDERS.values() + PuppetCatalog.ENEMIES.values():
		var puppet: Puppet = script.new()
		var source: String = script.source_code
		for found: RegExMatch in names.search_all(source.substr(source.find("func _init"))):
			if not _assert_true(puppet.parts.has(StringName(found.get_string(1))), "%s has no part %s" % [script.resource_path, found.get_string(1)]):
				return false
	return true


## Elbows hang below an arm stretched ahead, whichever way the figure looks.
## So every arm has to bend by the side its puppet looks to.
func test_elbows_bend_the_right_way() -> bool:
	for ahead: float in [1.0, -1.0]:
		var elbow: Vector2 = PuppetBrush.joint_between(Vector2.ZERO, Vector2(20.0 * ahead, 0.0), Vector2(15.0, 15.0), ahead)
		if not _assert_true(elbow.y > 0.0, "An elbow must point down"):
			return false
	for script: GDScript in PuppetCatalog.DEFENDERS.values() + PuppetCatalog.ENEMIES.values():
		for line: String in script.source_code.split("\n"):
			if line.contains("reach(&\"upper_") and not _assert_true(line.contains(", ahead"), "%s bends an arm by a fixed side" % script.resource_path):
				return false
	return true


func test_only_a_full_charge_is_released() -> bool:
	var motion: FigureMotion = FigureMotion.new()
	for _frame: int in range(30):
		motion.work(0.1, 0.0, 0.4)
	motion.work(0.1, 0.0, 0.0)
	var after_interruption: float = motion.release_age()
	for _frame: int in range(30):
		motion.work(0.1, 0.0, 1.0)
	motion.work(0.1, 0.0, 0.0)
	return (
		_assert_true(after_interruption > 1.0, "An interrupted charge must not look like a shot")
		and _assert_true(is_zero_approx(motion.release_age()), "A full charge must be released")
	)
