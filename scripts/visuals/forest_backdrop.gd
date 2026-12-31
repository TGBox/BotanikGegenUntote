class_name ForestBackdrop
extends Node2D

## Layered landscape behind field and menus. It is painted only once, just the
## mist in front of it moves.

const SIZE: Vector2 = Vector2(1280.0, 720.0)
const MIST_SHADER: Shader = preload("res://assets/shaders/mist.gdshader")
## Height to which the silhouettes were drawn.
const DRAWN_HEIGHT: float = 150.0

## Colour of moon and mist. Without a moon only stars light the sky.
@export var light: Color = Palette.AMBER
@export var has_moon: bool = true
@export var horizon: float = 190.0
@export var tree_height: float = 95.0
@export var moon_position: Vector2 = Vector2(1130.0, 128.0)
@export var moon_radius: float = 33.0
@export var landscape: Landscape.Kind = Landscape.Kind.FOREST

var _mist: Polygon2D = Polygon2D.new()


func _ready() -> void:
	var material_of_mist: ShaderMaterial = ShaderMaterial.new()
	material_of_mist.shader = MIST_SHADER
	_mist.material = material_of_mist
	add_child(_mist)
	_update_mist()


func set_mood(new_light: Color, new_has_moon: bool, new_landscape: Landscape.Kind) -> void:
	light = new_light
	has_moon = new_has_moon
	landscape = new_landscape
	_update_mist()
	queue_redraw()


func _haze() -> Color:
	return (Landscape.LOOKS[landscape]["haze"] as Color).lerp(light, 0.3 if has_moon else 0.12)


func _update_mist() -> void:
	var span: Vector2 = Vector2(SIZE.x, tree_height * 0.55 + 45.0)
	_mist.position = Vector2(0.0, horizon + 12.0 - span.y)
	_mist.polygon = [Vector2.ZERO, Vector2(span.x, 0.0), span, Vector2(0.0, span.y)]
	var shader: ShaderMaterial = _mist.material
	shader.set_shader_parameter("tint", _haze().lightened(0.2))
	shader.set_shader_parameter("density", Landscape.LOOKS[landscape]["mist"])
	shader.set_shader_parameter("span", span)


func _draw() -> void:
	var look: Dictionary = Landscape.LOOKS[landscape]
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 7 + landscape
	var haze: Color = _haze()
	var sky: Color = look["sky"]
	var top: float = maxf(horizon - tree_height * 2.6, 0.0)
	draw_rect(Rect2(0.0, 0.0, SIZE.x, top + 1.0), sky)
	_draw_gradient(Rect2(0.0, top, SIZE.x, horizon - top), sky, haze.darkened(0.3))
	_draw_stars(random)
	if look.has("aurora"):
		_draw_aurora(look["aurora"])
	if has_moon:
		_draw_moon()
	_draw_clouds(haze, random)
	var middle: Color = haze.darkened(0.38)
	_draw_hills(horizon - tree_height * 0.4, tree_height * 0.3, haze.darkened(0.3), random)
	_draw_row(look["far"], horizon - tree_height * 0.2, 0.5, 0.26, haze.darkened(0.22), random)
	_draw_landmarks(look["landmarks"], haze.darkened(0.3), random)
	_draw_mist_bank(horizon - tree_height * 0.55, tree_height * 0.45, Color(haze, 0.5))
	_draw_row(look["middle"], horizon - tree_height * 0.07, 0.72, 0.42, middle, random)
	_draw_mist_bank(horizon - tree_height * 0.4, tree_height * 0.4, Color(haze, 0.32))
	var ground: Color = (look["dark_tile"] as Color).darkened(0.55)
	_draw_row(look["near"], horizon + 5.0, 1.0, 0.72, middle.lerp(ground, 0.55), random)
	_draw_gradient(Rect2(0.0, horizon + 2.0, SIZE.x, SIZE.y - horizon), ground, ground.darkened(0.45))
	var x: float = 0.0
	while x < SIZE.x + 80.0:
		SceneryArt.far(self, &"grass_a" if random.randf() < 0.5 else &"grass_b", Vector2(x, horizon + 6.0), Vector2(1.0, random.randf_range(0.6, 1.0)), ground.lightened(0.12))
		x += 118.0


func _draw_stars(random: RandomNumberGenerator) -> void:
	for _star: int in range(70):
		var place: Vector2 = Vector2(random.randf() * SIZE.x, random.randf() * horizon * 0.8)
		var strength: float = random.randf_range(0.12, 0.6) * (0.6 if has_moon else 1.0) * (1.0 - place.y / horizon)
		draw_circle(place, random.randf_range(0.6, 1.5), Color(Palette.PARCHMENT, strength), true, -1.0, true)


## Curtains of light hang in the clear winter sky.
func _draw_aurora(tint: Color) -> void:
	for curtain: int in range(3):
		var color: Color = tint.lerp(Color("a878ff"), curtain * 0.4)
		var last: Vector2 = Vector2.ZERO
		var last_height: Vector2 = Vector2.ZERO
		var last_strength: float = 0.0
		for step: int in range(81):
			var x: float = SIZE.x * step / 80.0
			var foot: Vector2 = Vector2(x, horizon - tree_height * (0.85 + 0.3 * curtain + 0.22 * sin(x * 0.006 + curtain * 2.0) + 0.07 * sin(x * 0.021 + curtain)))
			var strength: float = (0.22 + 0.17 * sin(x * 0.009 + curtain * 1.7)) * (0.86 + 0.14 * sin(x * 0.05 + curtain))
			var height: Vector2 = Vector2(0.0, -tree_height * (0.75 + 0.25 * sin(x * 0.017 + curtain)))
			if step > 0:
				var hem: Vector2 = Vector2(0.0, tree_height * 0.12)
				draw_polygon([last, foot, foot + height, last + last_height], [Color(color, last_strength), Color(color, strength), Color(color, 0.0), Color(color, 0.0)])
				draw_polygon([last, foot, foot + hem, last + hem], [Color(color, last_strength), Color(color, strength), Color(color, 0.0), Color(color, 0.0)])
			last = foot
			last_height = height
			last_strength = strength


func _draw_moon() -> void:
	SceneryArt.glow(self, moon_position, Vector2.ONE * moon_radius * 5.0, Color(light, 0.3))
	SceneryArt.glow(self, moon_position, Vector2.ONE * moon_radius * 2.1, Color(light, 0.55))
	var face: Color = light.lightened(0.45)
	draw_circle(moon_position, moon_radius, face, true, -1.0, true)
	var size: float = moon_radius / 33.0
	for crater: Vector3 in [Vector3(-9.0, -8.0, 7.0), Vector3(9.0, 9.0, 5.0), Vector3(13.0, -12.0, 3.2), Vector3(-14.0, 11.0, 4.0), Vector3(1.0, 20.0, 3.0), Vector3(3.0, -21.0, 2.6)]:
		var place: Vector2 = moon_position + Vector2(crater.x, crater.y) * size
		draw_circle(place, crater.z * size, face.lerp(light, 0.45), true, -1.0, true)
		draw_arc(place, crater.z * size * 0.85, 2.4, 5.2, 16, Color(light.darkened(0.25), 0.5), 1.2 * size, true)
	# The shaded side turns the disc into a ball.
	var rim: PackedVector2Array = PackedVector2Array()
	var shades: PackedColorArray = PackedColorArray()
	for step: int in range(48):
		var direction: Vector2 = Vector2.from_angle(step * TAU / 48.0)
		rim.append(moon_position + direction * moon_radius)
		shades.append(Color(light.darkened(0.45), clampf(direction.dot(Vector2(0.8, 0.6)) * 0.6, 0.0, 1.0)))
	draw_polygon(rim, shades)


func _draw_clouds(haze: Color, random: RandomNumberGenerator) -> void:
	for _cloud: int in range(7):
		var place: Vector2 = Vector2(random.randf() * SIZE.x, horizon - tree_height * random.randf_range(0.9, 2.2))
		var length: float = tree_height * random.randf_range(1.0, 2.2)
		for part: int in range(3):
			SceneryArt.glow(self, place + Vector2(part - 1.0, sin(part * 2.0) * 0.06) * length * 0.55, Vector2(length, tree_height * 0.13), Color(haze, 0.2))


func _draw_hills(base: float, height: float, tint: Color, random: RandomNumberGenerator) -> void:
	var outline: PackedVector2Array = [Vector2(0.0, SIZE.y)]
	var shift: float = random.randf() * TAU
	for step: int in range(65):
		var x: float = step / 64.0
		outline.append(Vector2(x * SIZE.x, base - height * (0.5 * sin(x * 9.0 + shift) + 0.3 * sin(x * 21.0 + shift * 2.0) + 0.1 * sin(x * 47.0))))
	outline.append(SIZE)
	draw_colored_polygon(outline, tint)


## One row of silhouettes. Lower tone values come closer to a flat shape.
func _draw_row(parts: Array, base: float, size: float, spacing: float, tint: Color, random: RandomNumberGenerator) -> void:
	var x: float = -20.0
	var last: int = -1
	var unit: float = tree_height / DRAWN_HEIGHT
	while x < SIZE.x + 60.0:
		var pick: int = random.randi_range(0, parts.size() - 1)
		if pick == last:
			pick = (pick + 1) % parts.size()
		last = pick
		var scale_of_part: float = unit * size * random.randf_range(0.82, 1.18)
		var width: float = (SceneryArt.FAR_PARTS[parts[pick]][0] as Rect2).size.x * scale_of_part
		x += width * spacing * 0.5
		var side: float = -1.0 if random.randf() < 0.5 else 1.0
		SceneryArt.far(self, parts[pick], Vector2(x, base + random.randf_range(-2.0, 2.0)), Vector2(side * scale_of_part, scale_of_part), tint.lightened(random.randf_range(0.0, 0.1)))
		x += width * spacing * 0.5 + random.randf_range(0.0, 26.0) * unit * size
	draw_rect(Rect2(0.0, base - 1.0, SIZE.x, SIZE.y - base), tint.darkened(0.35))


## A few large shapes tell the places apart from afar.
func _draw_landmarks(parts: Array, tint: Color, random: RandomNumberGenerator) -> void:
	var unit: float = tree_height / DRAWN_HEIGHT
	for index: int in range(parts.size()):
		var x: float = SIZE.x * (0.36 + 0.34 * index + random.randf_range(-0.05, 0.05))
		SceneryArt.far(self, parts[index], Vector2(x, horizon - tree_height * 0.08), Vector2.ONE * unit * 1.02, tint)


func _draw_mist_bank(top: float, height: float, tint: Color) -> void:
	_draw_gradient(Rect2(0.0, top, SIZE.x, height), Color(tint, 0.0), tint)


func _draw_gradient(area: Rect2, top: Color, bottom: Color) -> void:
	draw_polygon(
		[area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)],
		[top, top, bottom, bottom]
	)
