extends CharacterBody3D
# Grounded third-person controller for LUMI's original rigged character.

@export var walk_speed: float = 4.2
@export var run_speed: float = 7.0
@export var acceleration: float = 24.0
@export var jump_velocity: float = 5.0
@export var mouse_sensitivity: float = 0.0025
@export var min_pitch_degrees: float = -35.0
@export var max_pitch_degrees: float = 55.0
@export var character_name: String = "LUMI"
@export var progression_visuals: bool = true

@onready var camera_pivot: Node3D = $CameraPivot
@onready var visual: Node3D = $Visual
@onready var core_glow: OmniLight3D = $Visual/CoreGlow

var _camera_pitch: float = deg_to_rad(-8.0)
var _build_mode := false
var _build_index := 0
var _build_options: Array[Dictionary] = []
var _build_preview: MeshInstance3D
var _valid_preview_material: StandardMaterial3D
var _invalid_preview_material: StandardMaterial3D
var _build_candidate := Vector3.ZERO
var _build_rotation := 0.0
var _build_candidate_valid := false
var _animation_player: AnimationPlayer
var _current_animation := ""
var _core_sparks: MultiMeshInstance3D
var _spark_clock := 0.0
var _lumi_tier := ""


func _ready() -> void:
	add_to_group("player")
	mouse_sensitivity = GameState.mouse_sensitivity
	_load_build_options()
	_animation_player = visual.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_play_animation("Idle")
	_create_build_preview()
	_create_core_sparks()
	if progression_visuals:
		GameState.progression_changed.connect(_refresh_lumi_tier)
		_refresh_lumi_tier()
	camera_pivot.rotation.x = _camera_pitch
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_pivot.rotation.y -= event.relative.x * mouse_sensitivity
		_camera_pitch = clampf(
			_camera_pitch - event.relative.y * mouse_sensitivity,
			deg_to_rad(min_pitch_degrees),
			deg_to_rad(max_pitch_degrees)
		)
		camera_pivot.rotation.x = _camera_pitch


func _physics_process(delta: float) -> void:
	if GameState.interface_open:
		return
	if Input.is_action_just_pressed("interact"):
		_try_interact()
	if Input.is_action_just_pressed("light_ability"):
		core_glow.visible = not core_glow.visible
		var light_label := "light" if character_name == "LUMI" else "ember"
		GameState.request_message("%s's %s %s." % [character_name, light_label, "brightens" if core_glow.visible else "dims"])
	if Input.is_action_just_pressed("toggle_build"):
		_build_mode = not _build_mode
		_build_preview.visible = _build_mode
		GameState.request_message("Build mode: %s" % ("ON — click to place" if _build_mode else "OFF"))
	if Input.is_action_just_pressed("cycle_building") and _build_mode and not _build_options.is_empty():
		_build_index = (_build_index + 1) % _build_options.size()
		_update_preview_mesh()
		GameState.request_message("Selected: %s" % str(_build_options[_build_index].id).capitalize())
	if Input.is_action_just_pressed("place_building") and _build_mode:
		_try_place_structure()
	var input_axis := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var move_direction := Vector3(input_axis.x, 0.0, input_axis.y).rotated(Vector3.UP, camera_pivot.rotation.y)
	var target_speed := run_speed if Input.is_action_pressed("run") else walk_speed

	velocity.x = move_toward(velocity.x, move_direction.x * target_speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, move_direction.z * target_speed, acceleration * delta)

	if not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	if move_direction.length_squared() > 0.01:
		var target_yaw := atan2(-move_direction.x, -move_direction.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, target_yaw, minf(12.0 * delta, 1.0))

	move_and_slide()
	_animate_locomotion()


func _process(_delta: float) -> void:
	if _build_mode:
		_update_build_preview()
	if is_instance_valid(_core_sparks) and _core_sparks.visible:
		_spark_clock += _delta
		_animate_core_sparks()


func _unhandled_key_input(event: InputEvent) -> void:
	if _build_mode and event is InputEventKey and event.keycode == KEY_F and event.pressed and not event.echo:
		_build_rotation = fposmod(_build_rotation + PI * 0.25, TAU)
		GameState.request_message("Placement rotated.")
	elif not GameState.interface_open and event is InputEventKey and event.keycode == KEY_Z and event.pressed and not event.echo:
		var region := get_tree().get_first_node_in_group("region_root")
		if region != null and region.has_method("undo_last_structure"):
			var result: Dictionary = region.undo_last_structure()
			GameState.request_message("Removed the last structure and refunded half its placement cost." if not result.is_empty() else "There is no placed structure to undo.")


func _animate_locomotion() -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var desired := "Jump" if not is_on_floor() else "Idle"
	if is_on_floor() and horizontal_speed > 0.3:
		desired = "Run" if Input.is_action_pressed("run") else "Walk"
	if desired != _current_animation:
		_play_animation(desired)


func _play_animation(animation_name: String) -> void:
	if not is_instance_valid(_animation_player) or not _animation_player.has_animation(animation_name):
		return
	_animation_player.play(animation_name, 0.18)
	_current_animation = animation_name


func _camera_ray(max_distance: float, collide_with_areas: bool) -> Dictionary:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return {}
	var origin := camera.global_position
	var destination := origin + (-camera.global_basis.z * max_distance)
	var query := PhysicsRayQueryParameters3D.create(origin, destination, 1)
	query.exclude = [get_rid()]
	query.collide_with_areas = collide_with_areas
	query.collide_with_bodies = true
	return get_world_3d().direct_space_state.intersect_ray(query)


func _try_interact() -> void:
	if _build_mode:
		_build_mode = false
		_build_preview.visible = false
	var result := _camera_ray(4.0, true)
	if result.is_empty():
		return
	var target: Object = result.get("collider")
	if target and target.has_method("interact"):
		target.interact(self)


func _try_place_structure() -> void:
	if _build_options.is_empty():
		GameState.request_message("No building recipes are available.")
		return
	_update_build_preview()
	if not _build_candidate_valid:
		GameState.request_message("That space is blocked. Move the preview to clear ground.")
		return
	var build: Dictionary = _build_options[_build_index]
	var cost: Dictionary = build.cost
	if not GameState.spend(cost):
		GameState.request_message("Need %s to build." % _format_cost(cost))
		return
	_create_structure(str(build.id), _build_candidate, _build_rotation, cost)
	MissionDirector.record_event(GameState.active_region_id, "build", str(build.id), 1)
	GameState.request_message("Built %s." % str(build.id).capitalize())


func _load_build_options() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/recipes/recipes.json"))
	if parsed is Array:
		for recipe in parsed:
			if recipe is Dictionary:
				_build_options.append(recipe)


func _format_cost(cost: Dictionary) -> String:
	var parts: PackedStringArray = []
	for resource_id in cost:
		parts.append("%d %s" % [int(cost[resource_id]), str(resource_id)])
	return " and ".join(parts)


func _create_structure(structure_id: String, world_position: Vector3, yaw: float, resource_cost: Dictionary) -> void:
	var root := StaticBody3D.new()
	root.set_script(load("res://scripts/world/built_structure.gd"))
	root.set("structure_id", structure_id)
	root.name = "PlayerBuilt_%s" % structure_id
	root.position = world_position
	root.rotation.y = yaw
	get_tree().current_scene.add_child(root)
	GameState.record_structure(GameState.active_region_id, structure_id, world_position, root.rotation, 0, resource_cost)
	_build_preview.visible = _build_mode


func _create_build_preview() -> void:
	_build_preview = MeshInstance3D.new()
	_build_preview.name = "PlacementPreview"
	_build_preview.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_valid_preview_material = _preview_material(Color(0.25, 1.0, 0.45, 0.5))
	_invalid_preview_material = _preview_material(Color(1.0, 0.25, 0.22, 0.55))
	_build_preview.material_override = _valid_preview_material
	var preview_parent: Node = get_tree().current_scene
	if preview_parent == null:
		preview_parent = self
	preview_parent.add_child(_build_preview)
	_update_preview_mesh()
	_build_preview.visible = false


func _update_preview_mesh() -> void:
	if not is_instance_valid(_build_preview):
		return
	var footprint := Vector3(3.0, 1.0, 3.0)
	if not _build_options.is_empty():
		var raw: Array = _build_options[_build_index].get("footprint", [3.0, 1.0, 3.0])
		if raw.size() == 3:
			footprint = Vector3(float(raw[0]), maxf(0.4, float(raw[1])), float(raw[2]))
	var preview_box := BoxMesh.new()
	preview_box.size = footprint
	_build_preview.mesh = preview_box
	_build_preview.position.y = footprint.y * 0.5


func _update_build_preview() -> void:
	if not is_instance_valid(_build_preview):
		return
	var result := _camera_ray(18.0, false)
	if result.is_empty():
		_build_candidate_valid = false
		_build_preview.visible = true
		_build_preview.material_override = _invalid_preview_material
		return
	_build_candidate = result.position + Vector3.UP * 0.1
	var footprint := Vector3(3.0, 1.0, 3.0)
	if not _build_options.is_empty():
		var raw: Array = _build_options[_build_index].get("footprint", [3.0, 1.0, 3.0])
		if raw.size() == 3:
			footprint = Vector3(float(raw[0]), maxf(0.4, float(raw[1])), float(raw[2]))
	var query := PhysicsShapeQueryParameters3D.new()
	var collision_box := BoxShape3D.new()
	collision_box.size = footprint
	query.shape = collision_box
	query.transform = Transform3D(Basis(Vector3.UP, _build_rotation), _build_candidate + Vector3.UP * (footprint.y * 0.5 + 0.12))
	query.collision_mask = 1
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [get_rid()]
	_build_candidate_valid = Vector2(_build_candidate.x, _build_candidate.z).length() < 31.0 and get_world_3d().direct_space_state.intersect_shape(query, 8).is_empty()
	var preview_box := _build_preview.mesh as BoxMesh
	if preview_box == null:
		preview_box = BoxMesh.new()
		_build_preview.mesh = preview_box
	preview_box.size = footprint
	_build_preview.position = _build_candidate + Vector3.UP * (footprint.y * 0.5)
	_build_preview.rotation.y = _build_rotation
	_build_preview.visible = true
	_build_preview.material_override = _valid_preview_material if _build_candidate_valid else _invalid_preview_material


func _preview_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.no_depth_test = false
	return material


func _create_core_sparks() -> void:
	_core_sparks = MultiMeshInstance3D.new()
	_core_sparks.name = "LUMI_EvolutionSparks"
	var particle_mesh := SphereMesh.new()
	particle_mesh.radius = 0.055
	particle_mesh.height = 0.11
	var particle_material := StandardMaterial3D.new()
	particle_material.albedo_color = Color(0.42, 0.85, 1.0)
	particle_material.emission_enabled = true
	particle_material.emission = Color(0.4, 0.82, 1.0)
	particle_material.emission_energy_multiplier = 1.7
	particle_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	particle_mesh.material = particle_material
	var instances := MultiMesh.new()
	instances.transform_format = MultiMesh.TRANSFORM_3D
	instances.mesh = particle_mesh
	instances.instance_count = 8
	_core_sparks.multimesh = instances
	_core_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_core_sparks.visible = false
	visual.add_child(_core_sparks)
	_animate_core_sparks()


func _animate_core_sparks() -> void:
	if not is_instance_valid(_core_sparks) or _core_sparks.multimesh == null:
		return
	for index in range(_core_sparks.multimesh.instance_count):
		var angle := _spark_clock * (0.65 + float(index % 3) * 0.12) + TAU * float(index) / float(_core_sparks.multimesh.instance_count)
		var position := Vector3(cos(angle) * 0.34, 1.18 + sin(angle * 1.7) * 0.22, sin(angle) * 0.34)
		var particle_scale := 0.72 + 0.28 * sin(angle * 2.0)
		var transform := Transform3D(Basis().scaled(Vector3.ONE * particle_scale), position)
		_core_sparks.multimesh.set_instance_transform(index, transform)


func _refresh_lumi_tier() -> void:
	var tier := GameState.get_lumi_tier()
	if tier == _lumi_tier:
		return
	var previous := _lumi_tier
	_lumi_tier = tier
	var tier_data: Dictionary = {
		"Dormant": {"color": Color(0.24, 0.68, 0.96), "energy": 0.45, "range": 2.4},
		"Awakened": {"color": Color(0.32, 0.86, 1.0), "energy": 0.72, "range": 3.6},
		"Radiant": {"color": Color(1.0, 0.68, 0.32), "energy": 1.08, "range": 5.2},
		"Luminary": {"color": Color(1.0, 0.84, 0.48), "energy": 1.5, "range": 7.0}
	}[tier]
	var core_color: Color = tier_data.color
	core_glow.light_color = core_color
	core_glow.light_energy = float(tier_data.energy)
	core_glow.omni_range = float(tier_data.range)
	_core_sparks.visible = tier in ["Radiant", "Luminary"]
	var core_mesh := visual.find_child("Living light core", true, false) as MeshInstance3D
	if is_instance_valid(core_mesh) and core_mesh.mesh != null:
		for surface_index in range(core_mesh.mesh.get_surface_count()):
			var source := core_mesh.mesh.surface_get_material(surface_index)
			if source is StandardMaterial3D:
				var material := (source as StandardMaterial3D).duplicate() as StandardMaterial3D
				material.emission_enabled = true
				material.emission = core_color
				material.emission_energy_multiplier = 0.5 + float(tier_data.energy) * 0.9
				core_mesh.set_surface_override_material(surface_index, material)
	if not previous.is_empty() and previous != tier:
		GameState.request_message("LUMI is now %s." % tier)
