class_name AlleyLayer
extends Node2D

## Aiming, rollers and points of the hedgehog alley.

const MESSAGE_TIME: float = 1.1
const PREVIEW_LENGTH: float = 9.0
const PREVIEW_STEP: float = 0.32
const CHAIN_NAMES: Dictionary = {3: "Dreier!", 4: "Vierer!", 5: "Fünfer!", 6: "Sechser!"}


class Floating extends RefCounted:
	var place: Vector2
	var text: String
	var font_size: int
	var age: float = 0.0
	var is_blast: bool = false


var alley: HedgehogAlley = null
var selected_slot: int = 0

var _time: float = 0.0
var _texts: Array[Floating] = []


## A null alley hides the layer in all other modes.
func show_alley(new_alley: HedgehogAlley) -> void:
	alley = new_alley
	_texts.clear()
	visible = alley != null
	set_process(visible)
	set_process_unhandled_input(visible)


## Middle of a tile in pixels, for places given as position and lane.
static func point_for(place: Vector2) -> Vector2:
	return BattleField.LANE_ORIGIN + (place + Vector2(0.5, 0.5)) * BattleField.TILE_SIZE


static func place_for(point: Vector2) -> Vector2:
	return (point - BattleField.LANE_ORIGIN) / BattleField.TILE_SIZE - Vector2(0.5, 0.5)


func _process(delta: float) -> void:
	_time += delta
	_collect_strikes()
	for text: Floating in _texts:
		text.age += delta
	_texts = _texts.filter(func(text: Floating) -> bool: return text.age < MESSAGE_TIME)
	if not alley.can_launch(selected_slot):
		_select_loaded_slot()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button == null or not button.pressed or button.button_index != MOUSE_BUTTON_LEFT:
		return
	var point: Vector2 = (make_input_local(button) as InputEventMouseButton).position
	if point.y > HudFrame.TOP.end.y and point.y < HudFrame.BOTTOM.position.y and alley.launch(selected_slot, place_for(point)):
		SoundManager.play_sound("throw")


func _select_loaded_slot() -> void:
	for slot: int in range(HedgehogAlley.SLOT_COUNT):
		if alley.can_launch(slot):
			selected_slot = slot
			return


func _collect_strikes() -> void:
	for strike: HedgehogAlley.Strike in alley.strikes:
		var text: Floating = Floating.new()
		text.place = point_for(strike.place) + Vector2(0.0, -30.0)
		text.text = "+%d" % strike.points
		text.font_size = mini(20 + strike.chain * 5, 48)
		text.is_blast = strike.is_blast
		if CHAIN_NAMES.has(strike.chain):
			text.text = "%s +%d" % [CHAIN_NAMES[strike.chain], strike.points]
			SoundManager.play_sound("compost")
		_texts.append(text)
		SoundManager.play_sound("pit" if strike.is_blast else "hit")
	alley.strikes.clear()


func _draw() -> void:
	if alley == null:
		return
	if alley.can_launch(selected_slot):
		_draw_preview()
		RollerFigure.draw(self, alley.slots[selected_slot] as HedgehogAlley.RollerKind, point_for(HedgehogAlley.LAUNCH_PLACE), 1.0, 0.0, _time)
	for roller: HedgehogAlley.Roller in alley.rollers:
		RollerFigure.draw(self, roller.kind, point_for(roller.place), 1.35 if roller.kind == HedgehogAlley.RollerKind.BOULDER else 1.0, roller.place.x * 3.6, _time)
	for text: Floating in _texts:
		var share: float = text.age / MESSAGE_TIME
		if text.is_blast and share < 0.4:
			var spread: float = share * 2.5
			var center: Vector2 = text.place + Vector2(0.0, 30.0)
			var reach: Vector2 = Vector2.ONE * HedgehogAlley.BLAST_RANGE * 100.0
			SceneryArt.glow(self, center, reach * (0.5 + spread), Color(Palette.AMBER, 1.0 - spread))
			SceneryArt.wave(self, center, reach * spread, Color(Palette.BERRY.lightened(0.3), 1.0 - spread))
		Lettering.centered(self, Lettering.TITLE, text.text, text.place + Vector2(0.0, -46.0 * share), text.font_size, Color(Palette.AMBER, minf((1.0 - share) * 3.0, 1.0)), 8)


## Dots show the way including the first bounce off the edge.
func _draw_preview() -> void:
	var place: Vector2 = HedgehogAlley.LAUNCH_PLACE
	var direction: Vector2 = HedgehogAlley.aim(place_for(get_local_mouse_position()))
	var travelled: float = fposmod(_time * 1.2, PREVIEW_STEP)
	place += direction * travelled
	while travelled < PREVIEW_LENGTH and place.x < LaneBattle.TILE_COUNT - 0.5:
		draw_circle(point_for(place), 5.0 * (1.0 - travelled / PREVIEW_LENGTH) + 1.5, Color(Palette.AMBER, 0.75 * (1.0 - travelled / PREVIEW_LENGTH)), true, -1.0, true)
		place += direction * PREVIEW_STEP
		travelled += PREVIEW_STEP
		if place.y < HedgehogAlley.TOP_EDGE or place.y > HedgehogAlley.BOTTOM_EDGE:
			direction.y *= -1.0
			place.y = clampf(place.y, HedgehogAlley.TOP_EDGE, HedgehogAlley.BOTTOM_EDGE)
