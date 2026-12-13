extends Node3D

@export var region_id: String = "shadow_valley"

var _config: Dictionary
var _environment: Environment
var _sun: DirectionalLight3D
var _flora: Array[MeshInstance3D] = []
var _river_material: StandardMaterial3D
var _wildlife_added := false
var _moon: MeshInstance3D
var _stars: MultiMeshInstance3D
var _night_motes: MultiMeshInstance3D
var _mote_positions: Array[Vector3] = []
var _mote_phases: Array[float] = []
var _terrain_noise: FastNoiseLite
var _day_phase := 0.18
var _restored := false

const PICKUP_POSITIONS := [
	Vector3(-3, 0, 0), Vector3(3, 0, -2), Vector3(-7, 0, -6), Vector3(7, 0, -8),
	Vector3(-9, 0, 2), Vector3(9, 0, 3), Vector3(-4, 0, -15), Vector3(5, 0, -16),
	Vector3(0, 0, -23), Vector3(-10, 0, -13), Vector3(10, 0, -14),
	Vector3(-12, 0, -27), Vector3(12, 0, -27)
]


func _ready() -> void:
	add_to_group("region_root")
	_config = RegionCatalog.get_region(region_id)
	GameState.set_active_region(region_id)
	_restored = GameState.is_region_restored(region_id)
	_build_environment()
	_build_ground()
	_build_boundaries()
	_build_hills()
	_build_architecture()
	_build_vegetation()
	_build_pickups()
	_build_restoration_patches()
	_build_discovery()
	_build_world_heart()
	_spawn_saved_structures()
	_spawn_player()
	_spawn_hud()
	refresh_restoration()


func _process(delta: float) -> void:
	_day_phase = fposmod(_day_phase + delta / 240.0, 1.0)
	var daylight := maxf(0.0, sin(_day_phase * TAU - PI * 0.5))
	if not _restored:
		daylight *= 0.2
	var night_color: Color = _config.night_sky.lightened(0.1).lerp(_config.palette, 0.18)
	_environment.background_color = night_color.lerp(_config.day_sky, daylight)
	_environment.ambient_light_color = _config.palette.lightened(0.25).lerp(_config.day_sky, daylight)
	_environment.ambient_light_energy = lerpf(0.34, 0.85, daylight)
	_sun.light_energy = lerpf(0.14, 1.15, daylight)
	_sun.light_color = Color(0.48, 0.57, 0.88).lerp(Color(1.0, 0.82, 0.58), daylight)
	_sun.rotation.y += delta * 0.002
	var night_visibility := 1.0 - smoothstep(0.12, 0.46, daylight)
	if is_instance_valid(_moon):
		_moon.visible = night_visibility > 0.08
		_moon.scale = Vector3.ONE * lerpf(0.01, 1.0, night_visibility)
	if is_instance_valid(_stars):
		_stars.visible = night_visibility > 0.45
	if is_instance_valid(_night_motes):
		_night_motes.visible = night_visibility > 0.3
		if _night_motes.visible:
			_animate_night_motes()


func _build_environment() -> void:
	var world := WorldEnvironment.new()
	_environment = Environment.new()
	_environment.background_mode = Environment.BG_COLOR
	_environment.background_color = _config.night_sky
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_environment.ambient_light_color = _config.night_sky.lightened(0.25)
	_environment.ambient_light_energy = 0.3
	_environment.fog_enabled = true
	_environment.fog_light_color = _config.night_sky.lightened(0.35)
	_environment.fog_density = 0.006
	world.environment = _environment
	add_child(world)
	_build_night_sky()
	_sun = DirectionalLight3D.new()
	_sun.rotation = Vector3(deg_to_rad(-47), deg_to_rad(-25), 0.0)
	_sun.shadow_enabled = true
	_sun.directional_shadow_max_distance = 34.0
	add_child(_sun)


func _build_night_sky() -> void:
	var moon_material := _material(Color(0.55, 0.7, 1.0), 0.35)
	moon_material.emission_enabled = true
	moon_material.emission = Color(0.32, 0.48, 0.9)
	moon_material.emission_energy_multiplier = 0.7
	moon_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_moon = MeshInstance3D.new()
	var moon_mesh := SphereMesh.new()
	moon_mesh.radius = 2.4
	moon_mesh.height = 4.8
	_moon.mesh = moon_mesh
	_moon.position = Vector3(-21.0, 29.0, -42.0)
	_moon.material_override = moon_material
	_moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_moon)
	var random := RandomNumberGenerator.new()
	random.seed = hash(region_id)
	var star_material := _material(Color(0.65, 0.85, 1.0), 0.2)
	star_material.emission_enabled = true
	star_material.emission = Color(0.38, 0.64, 1.0)
	star_material.emission_energy_multiplier = 0.85
	star_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_stars = MultiMeshInstance3D.new()
	var star_mesh := SphereMesh.new()
	star_mesh.radius = 0.07
	star_mesh.height = 0.14
	star_mesh.material = star_material
	var star_multimesh := MultiMesh.new()
	star_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	star_multimesh.mesh = star_mesh
	star_multimesh.instance_count = 46
	for index in range(star_multimesh.instance_count):
		var scale := random.randf_range(0.55, 1.3)
		var at := Vector3(random.randf_range(-38.0, 38.0), random.randf_range(12.0, 35.0), random.randf_range(-50.0, -25.0))
		star_multimesh.set_instance_transform(index, Transform3D(Basis().scaled(Vector3.ONE * scale), at))
	_stars.multimesh = star_multimesh
	_stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_stars)
	var mote_material := _material(_config.accent.lightened(0.18), 0.2)
	mote_material.emission_enabled = true
	mote_material.emission = _config.accent.lightened(0.2)
	mote_material.emission_energy_multiplier = 1.35
	mote_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var mote_mesh := SphereMesh.new()
	mote_mesh.radius = 0.055
	mote_mesh.height = 0.11
	mote_mesh.material = mote_material
	_night_motes = MultiMeshInstance3D.new()
	var mote_multimesh := MultiMesh.new()
	mote_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	mote_multimesh.mesh = mote_mesh
	mote_multimesh.instance_count = 14
	for index in range(mote_multimesh.instance_count):
		var at := Vector3(random.randf_range(-18.0, 18.0), random.randf_range(0.6, 5.5), random.randf_range(-31.0, 5.0))
		_mote_positions.append(at)
		_mote_phases.append(random.randf_range(0.0, TAU))
		mote_multimesh.set_instance_transform(index, Transform3D(Basis(), at))
	_night_motes.multimesh = mote_multimesh
	_night_motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_night_motes.visible = false
	add_child(_night_motes)


func _animate_night_motes() -> void:
	if _night_motes.multimesh == null:
		return
	var time_value := float(Time.get_ticks_msec()) * 0.001
	for index in range(_mote_positions.size()):
		var base_position: Vector3 = _mote_positions[index]
		var at := base_position
		at.y += sin(time_value * 1.1 + _mote_phases[index]) * 0.38
		at.x += cos(time_value * 0.7 + _mote_phases[index]) * 0.18
		_night_motes.multimesh.set_instance_transform(index, Transform3D(Basis(), at))


func _build_ground() -> void:
	_terrain_noise = FastNoiseLite.new()
	_terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_terrain_noise.frequency = 0.045
	_terrain_noise.fractal_octaves = 3
	_terrain_noise.fractal_gain = 0.42
	_terrain_noise.seed = hash(region_id)
	var ground := StaticBody3D.new()
	ground.name = "Ground"
	var terrain_mesh := ArrayMesh.new()
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	const GRID_SIZE := 41
	const TERRAIN_STEP := 1.8
	for z_index in range(GRID_SIZE):
		for x_index in range(GRID_SIZE):
			var x := -36.0 + float(x_index) * TERRAIN_STEP
			var z := -36.0 + float(z_index) * TERRAIN_STEP
			vertices.append(Vector3(x, _terrain_height(x, z), z))
	for z_index in range(GRID_SIZE - 1):
		for x_index in range(GRID_SIZE - 1):
			var a := z_index * GRID_SIZE + x_index
			var b := a + 1
			var c := a + GRID_SIZE
			var d := c + 1
			indices.append_array(PackedInt32Array([a, c, b, b, c, d]))
	var normals := PackedVector3Array()
	normals.resize(vertices.size())
	for index in range(0, indices.size(), 3):
		var first := int(indices[index])
		var second := int(indices[index + 1])
		var third := int(indices[index + 2])
		var face_normal := (vertices[second] - vertices[first]).cross(vertices[third] - vertices[first]).normalized()
		normals[first] += face_normal
		normals[second] += face_normal
		normals[third] += face_normal
	for index in range(normals.size()):
		normals[index] = normals[index].normalized()
	var surface := []
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX] = vertices
	surface[Mesh.ARRAY_NORMAL] = normals
	surface[Mesh.ARRAY_INDEX] = indices
	terrain_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
	var terrain_instance := MeshInstance3D.new()
	terrain_instance.name = "TerrainSurface"
	terrain_instance.mesh = terrain_mesh
	terrain_instance.material_override = _material(_config.ground, 0.96)
	terrain_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.add_child(terrain_instance)
	var collision := CollisionShape3D.new()
	collision.shape = terrain_mesh.create_trimesh_shape()
	ground.add_child(collision)
	add_child(ground)
	for index in range(7):
		var path_stone := MeshInstance3D.new()
		var stone := BoxMesh.new()
		stone.size = Vector3(2.2, 0.12, 1.5)
		path_stone.mesh = stone
		path_stone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var stone_x := sin(index * 0.7) * 1.3
		var stone_z := 1.0 - index * 3.8
		path_stone.position = Vector3(stone_x, _terrain_height(stone_x, stone_z) + 0.02, stone_z)
		path_stone.material_override = _material(_config.ground.lightened(0.12), 0.82)
		add_child(path_stone)


func _build_boundaries() -> void:
	for side in [-1.0, 1.0]:
		_add_boundary(Vector3(side * 36.0, 5.0, 0), Vector3(1.2, 12.0, 72.0))
		_add_boundary(Vector3(0, 5.0, side * 36.0), Vector3(72.0, 12.0, 1.2))


func _add_boundary(at: Vector3, size: Vector3) -> void:
	var wall := StaticBody3D.new()
	wall.position = at
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	wall.add_child(collision)
	add_child(wall)


func _terrain_height(x: float, z: float) -> float:
	if _terrain_noise == null:
		return 0.0
	var distance := Vector2(x, z).length()
	var outer_blend := smoothstep(7.0, 34.0, distance)
	var broad_shape := _terrain_noise.get_noise_2d(x * 0.55, z * 0.55) * 1.65
	var detail := _terrain_noise.get_noise_2d(x, z) * 0.45
	var ridge := maxf(0.0, _terrain_noise.get_noise_2d(x * 0.28 + 32.0, z * 0.28 - 19.0)) * 1.6
	return (broad_shape + detail + ridge) * outer_blend


func _build_hills() -> void:
	for index in range(14):
		var hill := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 1.0
		mesh.height = 2.0
		hill.mesh = mesh
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var side := -1.0 if index % 2 == 0 else 1.0
		hill.position = Vector3(side * (17.0 + float(index % 3) * 3.0), 2.0 + float(index % 4), -28.0 + float(index) * 4.2)
		hill.scale = Vector3(5.5 + float(index % 4), 4.5 + float(index % 3), 7.0)
		hill.material_override = _material(_config.palette.darkened(0.08 + float(index % 3) * 0.035), 1.0)
		add_child(hill)


func _build_architecture() -> void:
	var stone_material := _material(Color(0.35, 0.37, 0.42), 0.9)
	var gate := Node3D.new()
	gate.name = "Original_%s_Sanctuary" % region_id
	gate.position = Vector3(0, _terrain_height(0.0, -11.0), -11)
	add_child(gate)
	for side in [-1.0, 1.0]:
		_add_box(gate, Vector3(side * 2.3, 1.5, 0), Vector3(0.65, 3.0, 0.7), stone_material)
		_add_box(gate, Vector3(side * 2.3, 3.1, 0), Vector3(0.85, 0.25, 0.9), _material(_config.accent.darkened(0.35), 0.8))
	_add_box(gate, Vector3(0, 3.15, 0), Vector3(5.2, 0.65, 0.85), stone_material)
	_add_box(gate, Vector3(0, 3.62, 0), Vector3(6.3, 0.18, 1.15), _material(_config.accent.darkened(0.3), 0.8))
	# Region-specific silhouettes are composed from original primitive forms.
	match region_id:
		"shadow_valley":
			_add_box(self, Vector3(-7, 0.55, -14), Vector3(4.2, 1.1, 2.5), stone_material)
			_add_box(self, Vector3(7, 0.25, -18), Vector3(7.0, 0.35, 2.2), stone_material)
			for crystal_position in [Vector3(-5, 0.8, -19), Vector3(5, 0.6, -14), Vector3(-9, 0.7, -8)]:
				_add_sphere(self, crystal_position, 0.42, _config.accent, true)
		"forgotten_forest":
			for index in range(5):
				_add_tree(Vector3(-4.0 + index * 2.0, 0, -18.0 - float(index % 2) * 2.0), true)
		"silent_river":
			_add_box(self, Vector3(0, 0.1, -5), Vector3(8, 0.28, 2.6), stone_material)
			_add_box(self, Vector3(0, 0.18, -5), Vector3(8.5, 0.1, 3.0), _material(_config.accent, 0.8))
			var river := MeshInstance3D.new()
			var river_plane := PlaneMesh.new()
			river_plane.size = Vector2(6.0, 52.0)
			river.mesh = river_plane
			river.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			river.position = Vector3(10.0, _terrain_height(10.0, -11.0) + 0.04, -11.0)
			_river_material = _material(Color(0.025, 0.13, 0.28), 0.24)
			river.material_override = _river_material
			add_child(river)
		"broken_lands":
			for index in range(4):
				_add_box(self, Vector3(-7 + index * 4, 0.35, -22), Vector3(3.7, 0.7, 1.2), stone_material)
		"ancient_heights":
			for index in range(6):
				_add_box(self, Vector3(0, 0.12 + index * 0.42, -19 - index * 1.1), Vector3(5.5, 0.22, 1.4), stone_material)
			_add_box(self, Vector3(7, 2.2, -19), Vector3(1.3, 4.4, 1.3), _material(_config.accent, 0.7))
		"lost_civilization":
			for x in [-5.0, 5.0]:
				for z in [-15.0, -21.0]:
					_add_box(self, Vector3(x, 1.7, z), Vector3(0.6, 3.4, 0.6), stone_material)
		"moonlit_gardens":
			for side in [-1.0, 1.0]:
				_add_box(self, Vector3(side * 5.0, 1.5, -17), Vector3(0.22, 3.0, 0.22), _material(_config.accent, 0.6))
				_add_sphere(self, Vector3(side * 5.0, 3.4, -17), 0.35, _config.plant, true)


func _build_vegetation() -> void:
	for index in range(18):
		var side := -1.0 if index % 2 == 0 else 1.0
		var z := -2.0 - float(index) * 1.45
		var x := side * (7.0 + float(index % 4) * 1.8)
		_add_tree(Vector3(x, 0, z), false)
	for index in range(22):
		var flower := _add_sphere(self, Vector3(sin(index * 8.4) * 12.0, 0.24, -2.0 - float(index % 14) * 1.7), 0.18, _config.plant, true)
		flower.set_meta("restoration_flower", true)
		_flora.append(flower)
		flower.visible = _restored


func _add_tree(at: Vector3, monument: bool) -> void:
	var tree := Node3D.new()
	tree.position = _on_ground(at)
	add_child(tree)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16 if not monument else 0.42
	trunk_mesh.bottom_radius = 0.3 if not monument else 0.75
	trunk_mesh.height = 2.7 if not monument else 6.0
	trunk.mesh = trunk_mesh
	trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trunk.position.y = trunk_mesh.height * 0.5
	trunk.material_override = _material(Color(0.24, 0.18, 0.16), 0.95)
	tree.add_child(trunk)
	var trunk_body := StaticBody3D.new()
	var trunk_collision := CollisionShape3D.new()
	var trunk_shape := CylinderShape3D.new()
	trunk_shape.radius = trunk_mesh.bottom_radius
	trunk_shape.height = trunk_mesh.height
	trunk_collision.shape = trunk_shape
	trunk_collision.position.y = trunk_mesh.height * 0.5
	trunk_body.add_child(trunk_collision)
	tree.add_child(trunk_body)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.1 if not monument else 2.2
	crown_mesh.height = crown_mesh.radius * 2.0
	crown.mesh = crown_mesh
	crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crown.position.y = trunk_mesh.height + crown_mesh.radius * 0.55
	crown.scale = Vector3(1.0, 1.35, 0.9)
	crown.material_override = _material(_config.palette.darkened(0.08), 0.95)
	tree.add_child(crown)
	_flora.append(crown)


func _build_pickups() -> void:
	var resources: Array[String] = [str(_config.resource), str(_config.resource), "seeds", "water", "wood", "stone", "bricks", "energy", "sunlight", "crystal", "metal", "seeds", "water"]
	for index in range(resources.size()):
		var pickup := Area3D.new()
		pickup.set_script(load("res://scripts/resources/resource_pickup.gd"))
		pickup.set("region_id", region_id)
		pickup.set("node_id", "%s_resource_%02d" % [region_id, index])
		pickup.set("resource_id", resources[index])
		var amount := 1
		if resources[index] in ["wood", "stone", "bricks"]:
			amount = 3
		elif resources[index] in ["seeds", "water"]:
			amount = 2
		pickup.set("amount", amount)
		pickup.set("glow_color", _resource_color(resources[index]))
		pickup.position = _on_ground(PICKUP_POSITIONS[index])
		add_child(pickup)


func _build_restoration_patches() -> void:
	var positions := [Vector3(-5, 0, -3), Vector3(5, 0, -7), Vector3(0, 0, -23)]
	for index in range(positions.size()):
		var patch := Area3D.new()
		patch.set_script(load("res://scripts/restoration/restoration_patch.gd"))
		patch.set("region_id", region_id)
		patch.set("patch_id", "%s_patch_%02d" % [region_id, index])
		patch.position = _on_ground(positions[index])
		add_child(patch)


func _build_discovery() -> void:
	var positions := [Vector3(0, 0, -10), Vector3(-12, 0, -20), Vector3(12, 0, -24)]
	for index in range(_config.landmarks.size()):
		var marker := Area3D.new()
		marker.set_script(load("res://scripts/world/discovery_marker.gd"))
		marker.set("region_id", region_id)
		marker.set("landmark_name", str(_config.landmarks[index]))
		marker.set("marker_id", "%s_landmark_%02d" % [region_id, index])
		marker.position = _on_ground(positions[index])
		add_child(marker)
		var plaque := _add_box(self, positions[index] + Vector3(0, 1.05, 0.2), Vector3(1.6, 0.9, 0.15), _material(_config.accent.darkened(0.3), 0.9))
		plaque.name = "LandmarkPlaque_%02d" % index


func _build_world_heart() -> void:
	var heart := Area3D.new()
	heart.set_script(load("res://scripts/world/world_heart.gd"))
	heart.set("region_id", region_id)
	heart.set("heart_name", "World Heart of %s" % _config.name)
	heart.position = _on_ground(Vector3(0, 0, -24))
	add_child(heart)


func _spawn_player() -> void:
	var player_path := "res://scenes/player/lumi_graybox.tscn"
	if GameState.selected_character_id == "kuren":
		player_path = "res://assets/characters/kuren/scenes/KUREN.tscn"
	var player_scene: PackedScene = load(player_path)
	var player := player_scene.instantiate()
	player.position = _on_ground(Vector3(0, 0.04, 5))
	add_child(player)


func _spawn_saved_structures() -> void:
	for record in GameState.get_progress(region_id).get("structures", []):
		if not record is Dictionary:
			continue
		var coordinates: Array = record.get("position", [0.0, 0.0, 0.0])
		if coordinates.size() != 3:
			continue
		var structure := StaticBody3D.new()
		structure.set_script(load("res://scripts/world/built_structure.gd"))
		structure.set("structure_id", str(record.get("id", "bridge")))
		var structure_position := Vector3(float(coordinates[0]), float(coordinates[1]), float(coordinates[2]))
		structure_position.y = maxf(structure_position.y, _terrain_height(structure_position.x, structure_position.z) + 0.1)
		structure.position = structure_position
		var rotation_data: Array = record.get("rotation", [0.0, 0.0, 0.0])
		if rotation_data.size() == 3:
			structure.rotation = Vector3(float(rotation_data[0]), float(rotation_data[1]), float(rotation_data[2]))
		add_child(structure)


func purchase_shop_item(item_id: String, credit_cost: int, resource_cost: Dictionary, footprint: Array) -> Dictionary:
	if item_id.begins_with("river_") and region_id != "silent_river":
		return {"success": false, "message": "Water restoration blueprints are available in Silent River."}
	var player := get_tree().get_first_node_in_group("player") as CharacterBody3D
	if player == null:
		return {"success": false, "message": "The player must be in the region before building."}
	if GameState.credit_balance < credit_cost:
		return {"success": false, "message": "Need %d more credits for this restoration." % (credit_cost - GameState.credit_balance)}
	if not GameState.has_cost(resource_cost):
		return {"success": false, "message": "Missing the materials for this restoration."}
	if footprint.size() != 3:
		return {"success": false, "message": "This restoration blueprint has no valid footprint."}
	var forward := -player.global_basis.z
	var candidate := player.global_position + forward * 4.0
	var ground_position := Vector3(candidate.x, _terrain_height(candidate.x, candidate.z), candidate.z)
	if Vector2(ground_position.x, ground_position.z).length() > 31.0:
		return {"success": false, "message": "This spot is too close to the edge of the region."}
	var bounds := Vector3(float(footprint[0]), maxf(0.35, float(footprint[1])), float(footprint[2]))
	var shape := BoxShape3D.new()
	shape.size = bounds
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, ground_position + Vector3.UP * (bounds.y * 0.5 + 0.12))
	query.collision_mask = 1
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [player.get_rid()]
	if not get_world_3d().direct_space_state.intersect_shape(query, 12).is_empty():
		return {"success": false, "message": "That space is blocked. Find clear ground nearby."}
	if not GameState.purchase(credit_cost, resource_cost):
		return {"success": false, "message": "The credit or material balance changed; purchase cancelled."}
	var structure := StaticBody3D.new()
	structure.set_script(load("res://scripts/world/built_structure.gd"))
	structure.set("structure_id", item_id)
	structure.name = "Restoration_%s" % item_id
	structure.position = ground_position + Vector3.UP * 0.1
	add_child(structure)
	GameState.record_structure(region_id, item_id, structure.position, structure.rotation, credit_cost, resource_cost)
	if item_id.begins_with("river_"):
		var channel_id := "restored_channel_%02d" % GameState.get_progress(region_id).river_channels.size()
		GameState.record_river_restoration(region_id, channel_id)
		refresh_restoration()
	MissionDirector.record_event(region_id, "build", item_id, 1)
	return {"success": true}


func undo_last_structure() -> Dictionary:
	var removed := GameState.remove_last_structure(region_id)
	if removed.is_empty():
		return {}
	var coordinates: Array = removed.get("position", [0.0, 0.0, 0.0])
	if coordinates.size() == 3:
		var target_position := Vector3(float(coordinates[0]), float(coordinates[1]), float(coordinates[2]))
		var target_id := str(removed.get("id", ""))
		var nearest: Node3D
		var nearest_distance := INF
		for child in get_children():
			if child is StaticBody3D and str(child.get("structure_id")) == target_id:
				var distance: float = child.position.distance_to(target_position)
				if distance < nearest_distance:
					nearest = child
					nearest_distance = distance
		if is_instance_valid(nearest):
			nearest.queue_free()
	refresh_restoration()
	return removed


func _spawn_hud() -> void:
	var hud_scene: PackedScene = load("res://scenes/ui/game_hud.tscn")
	add_child(hud_scene.instantiate())


func refresh_restoration() -> void:
	_restored = GameState.is_region_restored(region_id)
	for flora in _flora:
		if is_instance_valid(flora):
			var material := flora.material_override as StandardMaterial3D
			if material:
				material.albedo_color = _config.plant if _restored else _config.palette.darkened(0.2)
				material.emission_enabled = _restored
				material.emission = _config.plant if _restored else Color.BLACK
				material.emission_energy_multiplier = 0.25
				flora.visible = _restored if flora.has_meta("restoration_flower") else true
	if is_instance_valid(_environment):
		_environment.fog_light_color = _config.day_sky if _restored else _config.night_sky.lightened(0.35)
	if is_instance_valid(_river_material):
		var river_channels: Array = GameState.get_progress(region_id).get("river_channels", [])
		var water_recovered: bool = _restored or not river_channels.is_empty()
		_river_material.albedo_color = Color(0.12, 0.72, 0.84) if water_recovered else Color(0.025, 0.13, 0.28)
		_river_material.emission_enabled = water_recovered
		_river_material.emission = Color(0.04, 0.24, 0.32) if water_recovered else Color.BLACK
		_river_material.emission_energy_multiplier = 0.25
	if _restored and not _wildlife_added:
		_wildlife_added = true
		for index in range(3):
			var wildlife := Node3D.new()
			wildlife.set_script(load("res://scripts/world/wildlife_actor.gd"))
			wildlife.set("plumage", [_config.plant, _config.accent, Color(1.0, 0.78, 0.36)][index])
			wildlife.position = Vector3(-3.0 + index * 3.0, 0, -5.0 - index * 2.0)
			add_child(wildlife)


func _resource_color(resource_id: String) -> Color:
	match resource_id:
		"seeds":
			return Color(0.4, 0.92, 0.35)
		"water":
			return Color(0.2, 0.72, 1.0)
		"wood":
			return Color(0.58, 0.34, 0.18)
		"stone":
			return Color(0.66, 0.7, 0.76)
		"bricks":
			return Color(0.86, 0.4, 0.25)
		"metal":
			return Color(0.7, 0.8, 0.9)
		"energy":
			return Color(1.0, 0.34, 0.84)
		"sunlight":
			return Color(1.0, 0.78, 0.25)
		_:
			return _config.accent


func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = roughness
	return result


func _add_box(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var body := StaticBody3D.new()
	body.position = _on_ground(at) if parent == self else at
	parent.add_child(body)
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	body.add_child(instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	return instance


func _add_sphere(parent: Node3D, at: Vector3, radius: float, color: Color, emissive: bool) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	instance.mesh = mesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.position = _on_ground(at) if parent == self else at
	var material := _material(color, 0.75)
	if emissive:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 0.35
	instance.material_override = material
	parent.add_child(instance)
	return instance


func _on_ground(at: Vector3) -> Vector3:
	return Vector3(at.x, at.y + _terrain_height(at.x, at.z), at.z)
