extends Node

const REGIONS := [
	{
		"id": "shadow_valley", "name": "Shadow Valley", "palette": Color(0.09, 0.12, 0.25),
		"day_sky": Color(0.48, 0.62, 0.8), "night_sky": Color(0.025, 0.035, 0.11),
		"ground": Color(0.19, 0.21, 0.25), "plant": Color(0.1, 0.66, 0.84),
		"accent": Color(0.18, 0.56, 1.0), "architecture": "ruined village and broken bridge",
		"resource": "crystal", "resources": ["crystal", "seeds", "water", "wood"], "mission_target": 2,
		"landmarks": ["First Light Gate", "Broken Crossing", "World Heart of the Valley"]
	},
	{
		"id": "forgotten_forest", "name": "Forgotten Forest", "palette": Color(0.08, 0.19, 0.16),
		"day_sky": Color(0.48, 0.68, 0.62), "night_sky": Color(0.025, 0.08, 0.09),
		"ground": Color(0.13, 0.2, 0.16), "plant": Color(0.36, 0.92, 0.48),
		"accent": Color(0.2, 0.95, 0.72), "architecture": "tree monuments and root temples",
		"resource": "seeds", "resources": ["seeds", "water", "wood", "crystal"], "mission_target": 2,
		"landmarks": ["Elder Root", "Moss Shrine", "Whispering Canopy"]
	},
	{
		"id": "silent_river", "name": "Silent River", "palette": Color(0.07, 0.17, 0.24),
		"day_sky": Color(0.48, 0.7, 0.86), "night_sky": Color(0.025, 0.06, 0.14),
		"ground": Color(0.17, 0.22, 0.25), "plant": Color(0.28, 0.78, 0.72),
		"accent": Color(0.15, 0.62, 1.0), "architecture": "water temples and stone crossings",
		"resource": "water", "resources": ["water", "stone", "seeds", "crystal"], "mission_target": 2,
		"landmarks": ["Stillwater Shrine", "Three Falls", "Blue Reed Lake"]
	},
	{
		"id": "broken_lands", "name": "Broken Lands", "palette": Color(0.21, 0.14, 0.1),
		"day_sky": Color(0.78, 0.57, 0.41), "night_sky": Color(0.09, 0.045, 0.08),
		"ground": Color(0.27, 0.2, 0.16), "plant": Color(0.81, 0.56, 0.28),
		"accent": Color(1.0, 0.43, 0.2), "architecture": "massive ruins and buried roads",
		"resource": "stone", "resources": ["stone", "metal", "wood", "seeds"], "mission_target": 2,
		"landmarks": ["Redoubt Steps", "Buried Road", "Fallen Arch"]
	},
	{
		"id": "ancient_heights", "name": "Ancient Heights", "palette": Color(0.15, 0.19, 0.3),
		"day_sky": Color(0.58, 0.75, 0.94), "night_sky": Color(0.035, 0.055, 0.15),
		"ground": Color(0.23, 0.26, 0.32), "plant": Color(0.77, 0.83, 0.54),
		"accent": Color(0.65, 0.75, 1.0), "architecture": "mountain monasteries and sunlight towers",
		"resource": "sunlight", "resources": ["sunlight", "stone", "metal", "water"], "mission_target": 2,
		"landmarks": ["Cloud Stair", "High Monastery", "Sunward Spire"]
	},
	{
		"id": "lost_civilization", "name": "Lost Civilization", "palette": Color(0.24, 0.18, 0.13),
		"day_sky": Color(0.79, 0.68, 0.53), "night_sky": Color(0.07, 0.045, 0.1),
		"ground": Color(0.31, 0.26, 0.2), "plant": Color(0.85, 0.7, 0.4),
		"accent": Color(1.0, 0.7, 0.34), "architecture": "palace courts and carved pillars",
		"resource": "bricks", "resources": ["bricks", "stone", "metal", "seeds"], "mission_target": 2,
		"landmarks": ["Sunken Court", "Archivist Hall", "Jade Garden"]
	},
	{
		"id": "moonlit_gardens", "name": "Moonlit Gardens", "palette": Color(0.16, 0.1, 0.25),
		"day_sky": Color(0.52, 0.48, 0.73), "night_sky": Color(0.045, 0.025, 0.13),
		"ground": Color(0.22, 0.16, 0.29), "plant": Color(0.94, 0.45, 0.83),
		"accent": Color(0.42, 0.42, 1.0), "architecture": "lantern gardens and moon bridges",
		"resource": "energy", "resources": ["energy", "water", "seeds", "crystal"], "mission_target": 2,
		"landmarks": ["Moonwell", "Lantern Walk", "Iris Pavilion"]
	}
]


func get_region(region_id: String) -> Dictionary:
	for region in REGIONS:
		if region.id == region_id:
			return region
	return REGIONS[0]


func get_next_region(region_id: String) -> String:
	for index in range(REGIONS.size()):
		if REGIONS[index].id == region_id and index + 1 < REGIONS.size():
			return REGIONS[index + 1].id
	return ""


func get_region_scene(region_id: String) -> String:
	return "res://scenes/maps/%s.tscn" % region_id
