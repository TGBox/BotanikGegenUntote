extends Node2D

## Runs a battle in any mode and connects its rules with field and HUD.

const MAP_SCENE: String = "res://scenes/level_map.tscn"
const TEAM_SCENE: String = "res://scenes/team_select.tscn"
const MODES_SCENE: String = "res://scenes/mode_select.tscn"
const FAST_SPEED: float = 2.0

var _battle: LaneBattle = null
var _guide: TutorialGuide = null
## Only used in the night walk.
var _wander: WanderRun = null
## Only used in the hedgehog alley.
var _alley: HedgehogAlley = null
var _mode: GameMode.Kind = Progress.current.selected_mode
var _level_index: int = Progress.current.selected_level
var _level: Dictionary = LevelCatalog.LEVELS[_level_index] if _mode == GameMode.Kind.JOURNEY else GameMode.BATTLES[_mode]
var _result_text: String = ""
var _cards: Array[BattleCard] = []

@onready var _field: BattleField = $Field
@onready var _alley_layer: AlleyLayer = $AlleyLayer
@onready var _backdrop: ForestBackdrop = $Backdrop
@onready var _floor: ForestFloor = $Floor
@onready var _fireflies: Fireflies = $Fireflies
@onready var _sounds: BattleSounds = $Sounds
@onready var _overlay: BattleOverlay = $HUD/Root/Overlay
@onready var _sap_sign: Control = $HUD/Root/SapSign
@onready var _sap_label: Label = $HUD/Root/SapLabel
@onready var _sap_caption: Label = $HUD/Root/SapCaption
@onready var _card_bar: HBoxContainer = $HUD/Root/CardBar
@onready var _wave_tracker: WaveTracker = $HUD/Root/WaveTracker
@onready var _guide_label: Label = $HUD/Root/GuideLabel
@onready var _hint_title: Label = $HUD/Root/HintTitle
@onready var _hint_label: Label = $HUD/Root/HintLabel
@onready var _undo_button: GlyphButton = $HUD/Root/Tools/UndoButton
@onready var _dig_button: GlyphButton = $HUD/Root/Tools/DigButton
@onready var _speed_button: GlyphButton = $HUD/Root/Tools/SpeedButton
@onready var _pause_button: GlyphButton = $HUD/Root/Tools/PauseButton
@onready var _shade: ColorRect = $HUD/Root/Shade
@onready var _gifts: Control = $HUD/Root/Gifts
@onready var _gift_title: Label = $HUD/Root/Gifts/TitleLabel
@onready var _gift_cards: HBoxContainer = $HUD/Root/Gifts/Cards
@onready var _result: Control = $HUD/Root/Result
@onready var _message_label: Label = $HUD/Root/Result/Box/MessageLabel
@onready var _detail_label: Label = $HUD/Root/Result/Box/DetailLabel
@onready var _resume_button: Button = $HUD/Root/Result/Box/ResumeButton
@onready var _continue_button: Button = $HUD/Root/Result/Box/ContinueButton
@onready var _restart_button: Button = $HUD/Root/Result/Box/RestartButton
@onready var _team_button: Button = $HUD/Root/Result/Box/TeamButton
@onready var _map_button: Button = $HUD/Root/Result/Box/MapButton
@onready var _volume_panel: Control = $HUD/Root/Result/Box/VolumePanel


func _ready() -> void:
	_field.tile_clicked.connect(_on_tile_clicked)
	_field.tile_dug.connect(_dig_up)
	_undo_button.pressed.connect(_undo)
	_dig_button.pressed.connect(_toggle_digging)
	_speed_button.pressed.connect(_toggle_speed)
	_pause_button.pressed.connect(GameManager.toggle_pause)
	_resume_button.pressed.connect(GameManager.toggle_pause)
	_restart_button.pressed.connect(_restart)
	_continue_button.pressed.connect(_continue_journey)
	_team_button.pressed.connect(_leave_to.bind(TEAM_SCENE))
	_map_button.pressed.connect(_leave_to.bind(MAP_SCENE if _is_journey() else MODES_SCENE))
	_map_button.text = "Zur Karte" if _is_journey() else "Zu den Spielmodi"
	GameManager.pause_toggled.connect(func(_paused: bool) -> void: _update_hud())
	var landscape: Landscape.Kind = Landscape.of_level(_level, LevelCatalog.chapter_of(_level_index) if _is_journey() else 0)
	_backdrop.set_mood(_level["light"], _level["has_moon"], landscape)
	_floor.set_mood(_level["light"], landscape)
	_fireflies.set_mood(_level["light"], landscape)
	var has_boss: bool = _is_journey() and LevelCatalog.has_boss(_level)
	SoundManager.play_music("boss" if has_boss else "battle")
	_start_battle()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _physics_process(delta: float) -> void:
	if _battle.awaits_call:
		return
	var was_running: bool = _battle.outcome == LaneBattle.Outcome.RUNNING
	if _alley != null:
		_alley.step(delta)
	else:
		_battle.step(delta)
	if was_running and _battle.outcome != LaneBattle.Outcome.RUNNING:
		_record_result()
	if _battle.awaits_call and _battle.outcome == LaneBattle.Outcome.RUNNING:
		_offer_gifts()
	_update_hud()


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_SPACE:
			_toggle_speed()
		KEY_Z:
			_undo()
		KEY_X:
			_toggle_digging()
		_:
			var number: int = key.keycode - KEY_1
			if key.keycode >= KEY_KP_1 and key.keycode <= KEY_KP_9:
				number = key.keycode - KEY_KP_1
			if number >= 0 and number < _cards.size():
				_select(number)


func _is_journey() -> bool:
	return _mode == GameMode.Kind.JOURNEY


## Every battle uses a new seed, so the lanes differ from round to round.
func _start_battle() -> void:
	_guide = null
	match _mode:
		GameMode.Kind.WANDER:
			_wander = WanderRun.new(randi())
			_battle = WanderRun.create_battle(randi())
		GameMode.Kind.ALLEY:
			_alley = HedgehogAlley.new(randi())
			_battle = _alley.battle
		_:
			_battle = LaneBattle.from_level(_level, randi())
			BlessingCatalog.apply(TeamSelection.current.blessing, _battle)
			if _is_journey() and _level_index == 0:
				_guide = TutorialGuide.new()
	_field.show_battle(_battle)
	_field.is_interactive = _alley == null
	_field.is_digging = false
	_alley_layer.show_alley(_alley)
	_overlay.watch(_battle, _new_enemies(), "Nacht" if _wander != null else "Welle")
	_sounds.watch(_battle)
	_gifts.visible = false
	_undo_button.visible = _alley == null
	_dig_button.visible = _alley == null
	_fill_card_bar()
	_select(0)


func _team() -> Array[LaneBattle.DefenderKind]:
	return _wander.team if _wander != null else TeamSelection.current.members


func _fill_card_bar() -> void:
	for card: BattleCard in _cards:
		card.queue_free()
	_cards.clear()
	if _alley != null:
		for slot: int in range(HedgehogAlley.SLOT_COUNT):
			_add_card(BattleCard.for_slot(slot + 1))
	else:
		for kind: LaneBattle.DefenderKind in _team():
			_add_card(BattleCard.for_defender(kind, _cards.size() + 1))


func _add_card(card: BattleCard) -> void:
	card.pressed.connect(_select.bind(_cards.size()))
	_card_bar.add_child(card)
	_cards.append(card)


func _select(index: int) -> void:
	if _alley != null:
		if _alley.can_launch(index):
			_alley_layer.selected_slot = index
	else:
		_field.selected_kind = _team()[index]
		_field.is_digging = false
	_update_hud()


## The offer stops the battle until one gift is chosen.
func _offer_gifts() -> void:
	for card: Node in _gift_cards.get_children():
		card.queue_free()
	_gift_title.text = "Nacht %d überstanden. Wähle eine Gabe:" % _battle.current_wave()
	for gift: WanderRun.Gift in _wander.create_offer(_battle):
		var card: GiftCard = GiftCard.create(gift)
		card.pressed.connect(_accept_gift.bind(gift))
		_gift_cards.add_child(card)
	_gifts.visible = true
	SoundManager.play_sound("sprout")


func _accept_gift(gift: WanderRun.Gift) -> void:
	if not _battle.awaits_call:
		return
	_wander.accept(gift, _battle)
	_gifts.visible = false
	if gift.kind == WanderRun.GiftKind.DEFENDER:
		var selected: LaneBattle.DefenderKind = _field.selected_kind
		_fill_card_bar()
		_select(_wander.team.find(selected))
	_battle.call_next_wave()


func _record_result() -> void:
	var is_won: bool = _battle.outcome == LaneBattle.Outcome.WON
	if _is_journey():
		_result_text = "Die Toten haben ihn erreicht. Versuch es mit einem anderen Team."
		if is_won:
			_record_victory()
		return
	var result: int = _alley.points if _alley != null else _battle.current_wave()
	match _mode:
		GameMode.Kind.ALLEY:
			_result_text = "%d Punkte, längste Kette: %d Treffer." % [result, _alley.longest_chain]
		GameMode.Kind.WANDER:
			_result_text = "Der Morgen graut, und der Hain steht noch." if is_won else "Du bist bis Nacht %d gekommen." % result
		_:
			_result_text = "Du bist bis Welle %d gekommen." % result
	if Progress.current.record_result(_mode, result):
		_result_text += "\nDas ist eine neue Bestleistung!"
		_save_progress()
	else:
		_result_text += "\n" + GameMode.RECORD_TEXTS[_mode] % int(Progress.current.records[_mode])


func _record_victory() -> void:
	_result_text = "Gerettete Lebensringe: %d von %d" % [_battle.life_rings, LaneBattle.MAX_LIFE_RINGS]
	var is_better: bool = Progress.current.record_rings(_level_index, _battle.life_rings)
	var is_first: bool = Progress.current.win_level(_level_index)
	if is_better or is_first:
		_save_progress()
	if not is_first:
		return
	var reward: int = int(LevelCatalog.LEVELS[_level_index]["reward"])
	if reward != LevelCatalog.NO_REWARD:
		_result_text += "\nNeu im Hain: %s" % DefenderCatalog.NAMES[reward]
	elif _level.has("victory"):
		_result_text += "\n%s" % _level["victory"]
	Progress.current.selected_level = mini(_level_index + 1, LevelCatalog.LEVELS.size() - 1)


func _save_progress() -> void:
	if Progress.current.save_to(Progress.SAVE_PATH) != OK:
		push_warning("Fortschritt konnte nicht gespeichert werden.")


func _toggle_speed() -> void:
	Engine.time_scale = 1.0 if Engine.time_scale > 1.0 else FAST_SPEED


func _new_enemies() -> Array[LaneBattle.EnemyKind]:
	if not _is_journey() or _level_index < Progress.current.levels_won:
		return []
	return LevelCatalog.new_enemies(_level_index)


func _restart() -> void:
	if GameManager.state.is_paused:
		GameManager.toggle_pause()
	_start_battle()


## Leads to the team for the next level, or to the map after the last one.
func _continue_journey() -> void:
	var next: int = _level_index + 1
	if next >= LevelCatalog.LEVELS.size():
		_leave_to(MAP_SCENE)
		return
	Progress.current.selected_level = next
	_leave_to(TEAM_SCENE)


## Also reachable while paused, so the pause has to end first.
func _leave_to(scene_path: String) -> void:
	if GameManager.state.is_paused:
		GameManager.toggle_pause()
	get_tree().change_scene_to_file(scene_path)


func _on_tile_clicked(lane: int, tile: int) -> void:
	if _battle.awaits_call:
		return
	if _field.is_digging:
		_dig_up(lane, tile)
	else:
		_battle.place(_field.selected_kind, lane, tile)


func _dig_up(lane: int, tile: int) -> void:
	if not _battle.awaits_call and _battle.dig_up(lane, tile):
		_field.is_digging = false


func _toggle_digging() -> void:
	_field.is_digging = _alley == null and not _field.is_digging


func _undo() -> void:
	if not _battle.awaits_call:
		_battle.undo_purchase()


func _update_hud() -> void:
	_update_counters()
	_update_cards()
	_update_tools()
	_update_hint()
	_update_result()


func _update_counters() -> void:
	_sap_sign.visible = _alley == null
	_sap_label.text = str(_battle.sap if _alley == null else _alley.points)
	_sap_caption.text = "Lebenssaft" if _alley == null else "Punkte"
	var is_endless: bool = _mode == GameMode.Kind.ENDLESS
	var text: String = "%s %d" % ["Nacht" if _wander != null else "Welle", maxi(_battle.current_wave(), 1)]
	var progress: float = _battle.wave_progress()
	if _wander != null:
		progress = float(_battle.current_wave()) / WanderRun.NIGHTS
	if not is_endless:
		text += " von %d" % _battle.wave_count()
	_wave_tracker.display(text, progress, not is_endless)


func _update_cards() -> void:
	for index: int in range(_cards.size()):
		var card: BattleCard = _cards[index]
		if _alley != null:
			card.kind = _alley.slots[index]
			card.is_selected = index == _alley_layer.selected_slot and card.kind >= 0
			card.refill = _alley.refill_progress() if _alley.slots.find(-1) == index else 0.0
		else:
			card.is_selected = card.kind == _field.selected_kind and not _field.is_digging
			card.is_affordable = _battle.sap >= int(LaneBattle.COSTS[card.kind])


func _update_tools() -> void:
	var purchase: LaneBattle.Defender = _battle.last_purchase()
	_undo_button.disabled = purchase == null
	_undo_button.note = "" if purchase == null else "+%d Saft" % _battle.refund(purchase)
	_undo_button.countdown = 0.0 if purchase == null else _battle.regret_time_left(purchase) / LaneBattle.REGRET_TIME
	_dig_button.is_active = _field.is_digging
	_speed_button.is_active = Engine.time_scale > 1.0
	_speed_button.note = "Tempo %dx" % int(Engine.time_scale)


## Explains what is new or under the mouse, otherwise the selection.
func _update_hint() -> void:
	# Wave banners appear in the same place as the guide.
	_guide_label.visible = not _overlay.is_showing_banner() and not GameManager.state.is_paused
	_guide_label.text = "" if _guide == null else _guide.hint_for(_battle)
	var enemy: LaneBattle.Enemy = _field.hovered_enemy()
	var defender: LaneBattle.Defender = _field.hovered_defender()
	if _overlay.is_showing_news():
		_set_hint("Neuer Gegner: %s" % EnemyCatalog.NAMES[_overlay.news()], EnemyCatalog.HINTS[_overlay.news()])
	elif enemy != null:
		_set_hint(EnemyCatalog.NAMES[enemy.kind], EnemyCatalog.HINTS[enemy.kind])
	elif defender != null:
		var offer: String = "Gerade gesetzt: Ausgraben gibt den vollen Preis zurück." if _battle.can_regret(defender) else "Ausgraben gibt noch %d Saft zurück." % _battle.refund(defender)
		_set_hint("%s, %d von %d Kraft" % [DefenderCatalog.NAMES[defender.kind], ceili(defender.health), int(defender.max_health)], offer)
	elif _field.is_digging:
		_set_hint("Ausgraben", "Klicke auf den Verteidiger, den du herausnehmen willst. Das geht auch jederzeit mit der rechten Maustaste.")
	elif _alley != null:
		var kind: int = _alley.slots[_alley_layer.selected_slot]
		if kind < 0:
			_set_hint("Gleich geht es weiter", "Der nächste Igel rollt sich gerade zusammen.")
		else:
			_set_hint(HedgehogAlley.NAMES[kind], "%s Zielen mit der Maus, rollen mit Klick." % HedgehogAlley.HINTS[kind])
	else:
		_set_hint(DefenderCatalog.NAMES[_field.selected_kind], DefenderCatalog.HINTS[_field.selected_kind])


func _set_hint(title: String, text: String) -> void:
	_hint_title.text = title
	_hint_label.text = text


func _update_result() -> void:
	var is_over: bool = _battle.outcome != LaneBattle.Outcome.RUNNING
	var is_won: bool = _battle.outcome == LaneBattle.Outcome.WON
	var is_paused: bool = GameManager.state.is_paused
	_result.visible = is_over or is_paused
	_shade.visible = _result.visible or _gifts.visible
	if not _result.visible:
		return
	if is_over:
		_message_label.text = "Gewonnen!" if is_won else "Der Herzbaum ist gefallen"
		_detail_label.text = _result_text
	else:
		_message_label.text = "Pausiert"
	_detail_label.visible = is_over
	_resume_button.visible = is_paused and not is_over
	_continue_button.visible = is_won and _is_journey()
	_team_button.visible = not is_won and (_is_journey() or _mode == GameMode.Kind.ENDLESS)
	_volume_panel.visible = is_paused
