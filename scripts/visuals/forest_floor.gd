class_name ForestFloor
extends Node2D

## The lanes with plants, roots and relics, and the grave gates. Painted once.

const GROUND_SHADER: Shader = preload("res://assets/shaders/ground.gdshader")
const AREA: Rect2 = Rect2(0.0, 190.0, 1280.0, 426.0)
## The ground is painted into a picture at this scale to stay sharp.
const PICTURE_SCALE: float = 2.0
const GATE_X: float = 1244.0

var landscape: Landscape.Kind = Landscape.Kind.FOREST

var _ground: Polygon2D = Polygon2D.new()
var _picture: SubViewport = SubViewport.new()


func _ready() -> void:
	var material_of_ground: ShaderMaterial = ShaderMaterial.new()
	material_of_ground.shader = GROUND_SHADER
	material_of_ground.set_shader_parameter("origin", BattleField.LANE_ORIGIN)
	material_of_ground.set_shader_parameter("tile_size", BattleField.TILE_SIZE)
	_ground.material = material_of_ground
	_ground.polygon = [AREA.position, Vector2(AREA.end.x, AREA.position.y), AREA.end, Vector2(AREA.position.x, AREA.end.y)]
	# Painting once spares weak graphics chips the shader in every frame.
	_picture.size = Vector2i(AREA.size * PICTURE_SCALE)
	_picture.disable_3d = true
	_picture.add_child(_ground)
	add_child(_picture)
	# The viewport knows its canvas only once it is in the tree.
	_picture.canvas_transform = Transform2D(0.0, Vector2.ONE * PICTURE_SCALE, 0.0, -AREA.position * PICTURE_SCALE)
	set_mood(Palette.AMBER, landscape)


func set_mood(light: Color, new_landscape: Landscape.Kind) -> void:
	landscape = new_landscape
	var look: Dictionary = Landscape.LOOKS[landscape]
	var shader: ShaderMaterial = _ground.material
	for tone: String in ["light_tile", "dark_tile", "earth", "dead", "wetness"]:
		shader.set_shader_parameter(tone, look[tone])
	shader.set_shader_parameter("snow", look.get("snow", 0.0))
	shader.set_shader_parameter("glow", light)
	_picture.render_target_update_mode = SubViewport.UPDATE_ONCE
	queue_redraw()


func _draw() -> void:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 23 + landscape
	draw_texture_rect(_picture.get_texture(), AREA, false)
	_draw_yard()
	for lane: int in range(LaneBattle.LANE_COUNT):
		for tile: int in range(LaneBattle.TILE_COUNT):
			_draw_plants(lane, tile, random)
	for lane: int in range(LaneBattle.LANE_COUNT):
		var foot: float = BattleField.LANE_ORIGIN.y + (lane + 1.0) * BattleField.TILE_SIZE.y
		SceneryArt.glow(self, Vector2(GATE_X - 40.0, foot - 12.0), Vector2(70.0, 26.0), Color(0.0, 0.0, 0.0, 0.5))
		SceneryArt.gate(self, Vector2(GATE_X, foot - 3.0), 0.97, Color(0.8, 0.8, 0.84))


## The heart tree warms the ground and reaches for the lanes.
func _draw_yard() -> void:
	SceneryArt.glow(self, BattleField.HEART_PLACE + Vector2(0.0, -20.0), Vector2(230.0, 130.0), Color(Palette.AMBER, 0.2))
	var tint: Color = Color(0.72, 0.7, 0.72)
	SceneryArt.ground(self, &"root_a", Vector2(140.0, 582.0), Vector2(0.95, 0.9), tint)
	SceneryArt.ground(self, &"root_b", Vector2(132.0, 540.0), Vector2(0.95, -0.8), tint)
	for plant: Array in [[&"fern", 28.0, 470.0, 1.3], [&"tuft_c", 168.0, 470.0, 1.0], [&"stone_moss", 182.0, 330.0, 1.0], [&"fern", 186.0, 390.0, 1.0], [&"tuft_a", 24.0, 380.0, 1.1], [&"shrooms", 176.0, 520.0, 1.0]]:
		SceneryArt.ground(self, plant[0], Vector2(plant[1], plant[2]), Vector2.ONE * float(plant[3]), Color(0.75, 0.75, 0.75))


## Plants keep to the borders of a tile, where no figure covers them.
func _draw_plants(lane: int, tile: int, random: RandomNumberGenerator) -> void:
	var look: Dictionary = Landscape.LOOKS[landscape]
	var corner: Vector2 = BattleField.LANE_ORIGIN + Vector2(tile, lane) * BattleField.TILE_SIZE
	for spot: Vector2 in [Vector2(0.14, 0.2), Vector2(0.84, 0.3), Vector2(0.5, 0.12), Vector2(0.1, 0.74), Vector2(0.9, 0.9)]:
		if random.randf() < 0.52:
			continue
		var is_dead: bool = random.randf() < smoothstep(5.0, 9.0, tile + spot.x)
		var parts: Array = look["relics"] if is_dead else look["plants"]
		var place: Vector2 = corner + (spot + Vector2(random.randf_range(-0.09, 0.09), random.randf_range(-0.06, 0.06))) * BattleField.TILE_SIZE
		var size: float = random.randf_range(0.75, 1.05)
		var side: float = -1.0 if random.randf() < 0.5 else 1.0
		SceneryArt.ground(self, parts[random.randi_range(0, parts.size() - 1)], place, Vector2(side * size, size), Color(0.74, 0.74, 0.76, 0.92))
