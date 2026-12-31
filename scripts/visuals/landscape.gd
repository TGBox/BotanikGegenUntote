class_name Landscape
extends RefCounted

## Colours, plants and weather of the places in which battles are fought.

enum Kind { FOREST, MOOR, GRAVEYARD, UNDERWORLD, DROUGHT, HARBOUR, WINTER }
enum Weather { FIREFLIES, MOOR_LIGHTS, LEAVES, EMBERS, DUST, RAIN, SNOW }

## Used for all levels that do not name their own landscape.
const CHAPTERS: Array[Kind] = [Kind.FOREST, Kind.UNDERWORLD, Kind.DROUGHT, Kind.HARBOUR, Kind.WINTER]
const CHAPTER_LIGHTS: Array[Color] = [Color("f2b04a"), Color("a88ad8"), Color("e8a860"), Color("7fc0c0"), Color("a8c8f0")]

## far, middle and near list the silhouettes from the horizon to the front.
## plants cover the living part of the lanes, relics lie close to the graves.
const LOOKS: Dictionary = {
	Kind.FOREST: {
		"sky": Color("0f1f26"), "haze": Color("3f6a58"),
		"light_tile": Color("57763e"), "dark_tile": Color("3b542e"), "earth": Color("54412c"), "dead": Color("423b46"),
		"far": [&"fir_a", &"fir_b", &"fir_c"], "middle": [&"fir_a", &"oak_a", &"fir_b", &"fir_c"], "near": [&"fir_b", &"fir_a", &"oak_b", &"fir_c"],
		"landmarks": [&"crag_b"],
		"plants": [&"tuft_a", &"tuft_b", &"tuft_c", &"fern", &"clover", &"flower", &"shrooms", &"stone_moss", &"leaves", &"twig", &"tuft_a"],
		"relics": [&"ash_b", &"bone", &"stone_b", &"cracks", &"dry_b"],
		"weather": Weather.FIREFLIES, "mist": 0.4, "wetness": 0.0,
	},
	Kind.MOOR: {
		"sky": Color("0c1d22"), "haze": Color("4a7d74"),
		"light_tile": Color("4f7051"), "dark_tile": Color("354f3d"), "earth": Color("40382c"), "dead": Color("363d47"),
		"far": [&"willow", &"bare_c", &"fir_c"], "middle": [&"willow", &"bare_a", &"reeds_a"], "near": [&"bare_b", &"willow", &"reeds_a", &"reeds_b", &"reeds_a"],
		"landmarks": [&"arch"],
		"plants": [&"moor_a", &"tuft_a", &"tuft_b", &"glowcaps", &"moor_a", &"stone_moss", &"fern", &"clover", &"twig"],
		"relics": [&"ash_b", &"bone", &"moor_a", &"skull", &"stone_b"],
		"weather": Weather.MOOR_LIGHTS, "mist": 0.75, "wetness": 1.0,
	},
	Kind.GRAVEYARD: {
		"sky": Color("151a2a"), "haze": Color("56657a"),
		"light_tile": Color("566a51"), "dark_tile": Color("3b4a3d"), "earth": Color("4b4038"), "dead": Color("40384c"),
		"far": [&"fir_c", &"bare_c", &"fir_a"], "middle": [&"bare_a", &"grave_d", &"fir_c", &"bare_c"], "near": [&"grave_a", &"grave_b", &"grave_e", &"bare_b", &"grave_c", &"grave_e", &"grave_a"],
		"landmarks": [&"keep", &"grave_d"],
		"plants": [&"tuft_b", &"leaves", &"stone_a", &"tuft_a", &"twig", &"clover", &"candle", &"stone_moss", &"leaves"],
		"relics": [&"skull", &"bone", &"ash_b", &"cracks", &"candle", &"stone_b"],
		"weather": Weather.LEAVES, "mist": 0.65, "wetness": 0.0,
	},
	Kind.UNDERWORLD: {
		"sky": Color("120e20"), "haze": Color("5a4684"),
		"light_tile": Color("4d5a70"), "dark_tile": Color("3b465a"), "earth": Color("3c3748"), "dead": Color("3a3150"),
		"far": [&"crag_a", &"crag_b"], "middle": [&"crag_b", &"pillar", &"arch", &"crag_a", &"bare_c"], "near": [&"pillar", &"bare_b", &"grave_b", &"arch", &"bare_a", &"grave_c"],
		"landmarks": [&"keep", &"arch"],
		"plants": [&"ash_a", &"ash_b", &"crystal", &"stone_a", &"cracks", &"glowcaps", &"bone", &"stone_moss", &"candle"],
		"relics": [&"skull", &"bone", &"crystal", &"cracks", &"ash_b", &"stone_b"],
		"weather": Weather.EMBERS, "mist": 0.55, "wetness": 0.0,
	},
	Kind.DROUGHT: {
		"sky": Color("24171c"), "haze": Color("9a6a48"),
		"light_tile": Color("866f46"), "dark_tile": Color("5f4d32"), "earth": Color("6a4a30"), "dead": Color("4e3c40"),
		"far": [&"crag_b", &"crag_a", &"crag_b"], "middle": [&"bare_c", &"crag_b", &"bare_a"], "near": [&"bare_b", &"bare_c", &"bare_a", &"grave_b"],
		"landmarks": [&"keep", &"pillar"],
		"plants": [&"dry_a", &"dry_b", &"cracks", &"stone_a", &"dry_a", &"twig", &"leaves", &"stone_b", &"cracks"],
		"relics": [&"skull", &"bone", &"cracks", &"dry_b", &"stone_b"],
		"weather": Weather.DUST, "mist": 0.4, "wetness": 0.0,
	},
	Kind.HARBOUR: {
		"sky": Color("0d1c26"), "haze": Color("4d7c86"),
		"light_tile": Color("547063"), "dark_tile": Color("395049"), "earth": Color("51493a"), "dead": Color("34414e"),
		"far": [&"mast_a", &"roof", &"mast_b"], "middle": [&"roof", &"mast_a", &"wreck", &"mast_b"], "near": [&"mast_b", &"wreck", &"reeds_a", &"roof", &"reeds_b"],
		"landmarks": [&"lighthouse"],
		"plants": [&"kelp", &"shell", &"moor_a", &"plank", &"starfish", &"moor_a", &"stone_moss", &"kelp", &"stone_a"],
		"relics": [&"bone", &"shell", &"plank", &"skull", &"kelp"],
		"weather": Weather.RAIN, "mist": 0.6, "wetness": 1.0,
	},
	Kind.WINTER: {
		"sky": Color("0c1730"), "haze": Color("6a86ac"),
		"light_tile": Color("8ea6ba"), "dark_tile": Color("6f889f"), "earth": Color("5d6a7c"), "dead": Color("454a66"),
		"far": [&"fir_snow_a", &"fir_snow_b", &"fir_snow_a"], "middle": [&"fir_snow_b", &"bare_c", &"fir_snow_a", &"bare_a"], "near": [&"fir_snow_a", &"fir_snow_b", &"bare_b", &"fir_snow_a", &"grave_b"],
		"landmarks": [&"ice_crag", &"ice_crag"],
		"plants": [&"snow_a", &"snow_b", &"frost_a", &"snow_stone", &"frost_b", &"snow_b", &"rose_hips", &"snow_a", &"frost_a", &"twig"],
		"relics": [&"skull", &"icicle", &"bone", &"snow_b", &"stone_b"],
		"weather": Weather.SNOW, "mist": 0.45, "wetness": 0.5, "aurora": Color("6ff0c0"), "snow": 0.85,
	},
}


## A level may name its landscape, otherwise that of its chapter counts.
static func of_level(level: Dictionary, chapter: int) -> Kind:
	return level.get("landscape", of_chapter(chapter))


static func of_chapter(chapter: int) -> Kind:
	return CHAPTERS[mini(chapter, CHAPTERS.size() - 1)]


static func chapter_light(chapter: int) -> Color:
	return CHAPTER_LIGHTS[mini(chapter, CHAPTER_LIGHTS.size() - 1)]
