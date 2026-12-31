shader_type canvas_item;

// Two slow banks of mist that drift past each other.

uniform vec4 tint : source_color;
uniform float density = 0.5;
uniform vec2 span = vec2(1280.0, 200.0);

varying vec2 place;

void vertex() {
	place = VERTEX;
}

float hash(vec2 cell) {
	cell = fract(cell * vec2(0.1031, 0.1137));
	cell += dot(cell, cell.yx + 33.33);
	return fract((cell.x + cell.y) * cell.x * 7.13);
}

float noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 inside = fract(point);
	inside = inside * inside * (3.0 - 2.0 * inside);
	return mix(
		mix(hash(cell), hash(cell + vec2(1.0, 0.0)), inside.x),
		mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), inside.x), inside.y);
}

void fragment() {
	vec2 point = place / vec2(190.0, 52.0);
	float near = noise(point + vec2(TIME * 0.06, 0.0)) * 0.65 + noise(point * 2.3 + vec2(TIME * 0.09, 5.0)) * 0.35;
	float far = noise(point * 0.8 + vec2(60.0 - TIME * 0.035, 9.0));
	float height = place.y / span.y;
	float fade = smoothstep(0.0, 0.55, height) * smoothstep(1.0, 0.72, height);
	COLOR = vec4(tint.rgb, smoothstep(0.3, 0.85, near * 0.6 + far * 0.45) * fade * density);
}
