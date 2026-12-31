shader_type canvas_item;

// Painted ground of the lanes: soft checked tiles with frayed edges, blotches
// and grass strokes. Life fades towards the graves on the right.

uniform vec4 light_tile : source_color;
uniform vec4 dark_tile : source_color;
uniform vec4 earth : source_color;
uniform vec4 dead : source_color;
uniform vec4 glow : source_color;
uniform float wetness = 0.0;
uniform float snow = 0.0;
uniform vec2 origin = vec2(210.0, 190.0);
uniform vec2 tile_size = vec2(100.0, 104.0);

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

float cloud(vec2 point) {
	return noise(point) * 0.55 + noise(point * 2.1 + 7.0) * 0.3 + noise(point * 4.3 + 19.0) * 0.15;
}

void fragment() {
	vec2 fray = vec2(noise(place / 9.0), noise(place / 9.0 + 40.0)) - 0.5;
	fray += (vec2(noise(place / 31.0 + 11.0), noise(place / 31.0 + 71.0)) - 0.5) * 1.6;
	vec2 tile = (place - origin + fray * 9.0) / tile_size;
	float checked = mod(floor(tile.x) + floor(tile.y), 2.0);
	vec3 color = mix(dark_tile.rgb, light_tile.rgb, checked);

	// Blotches in two clear steps keep the look of a painting.
	float blotch = cloud(place / 46.0);
	color *= 1.0 + 0.08 * smoothstep(0.56, 0.61, blotch) - 0.08 * smoothstep(0.42, 0.37, blotch);
	float bare = smoothstep(0.69, 0.73, cloud(place / 60.0 + 31.0));
	color = mix(color, earth.rgb * (0.85 + 0.3 * noise(place / 6.0)), bare * 0.55);

	// Short strokes of grass, unless snow covers them.
	float stroke = noise(vec2(place.x / 2.6, place.y / 11.0));
	color *= 1.0 + (0.16 * smoothstep(0.74, 0.86, stroke) - 0.12 * smoothstep(0.24, 0.12, stroke)) * (1.0 - snow);

	// A soft groove runs between the tiles.
	vec2 edge = abs(fract(tile + 0.5) - 0.5) * tile_size;
	color *= 0.72 + 0.28 * smoothstep(0.0, 4.5, min(edge.x, edge.y));

	// Nothing grows close to the graves, and no lane runs left of the field.
	float field = (place.x - origin.x) / (tile_size.x * 10.0);
	float decay = smoothstep(0.62, 1.02, field + (blotch - 0.5) * 0.35);
	color = mix(color, dead.rgb * (0.75 + 0.5 * blotch) * (0.88 + 0.24 * checked), decay * 0.85);
	float yard = smoothstep(6.0, -8.0, place.x - origin.x + fray.x * 26.0);
	color = mix(color, earth.rgb * (0.55 + 0.45 * blotch), yard * 0.9);

	// Wet ground mirrors the sky in small patches.
	float wet = smoothstep(0.7, 0.73, cloud(place * vec2(0.6, 1.7) / 40.0 + 90.0)) * wetness;
	color = mix(color, glow.rgb * 0.55 + color * 0.4, wet * 0.35);

	// Moonlight falls onto the middle, the borders lie in the shade.
	vec2 pool = (place - vec2(640.0, 372.0)) / vec2(620.0, 300.0);
	color += glow.rgb * 0.085 * exp(-dot(pool, pool) * 2.2);
	color *= 1.0 - 0.3 * smoothstep(0.35, 1.5, dot(pool, pool));
	color *= 0.68 + 0.32 * smoothstep(186.0, 214.0, place.y);
	color *= 0.72 + 0.28 * smoothstep(1280.0, 1150.0, place.x);
	COLOR = vec4(color, 1.0);
}
