extends CharacterBody3D
# Prototype third-person controller for the LUMI movement graybox.

@export var walk_speed: float = 4.2
@export var run_speed: float = 7.0
@export var acceleration: float = 24.0
@export var jump_velocity: float = 5.0
@export var mouse_sensitivity: float = 0.0025
@export var min_pitch_degrees: float = -35.0
@export var max_pitch_degrees: float = 55.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var visual: Node3D = $Visual
@onready var core_glow: OmniLight3D = $Visual/Core/CoreGlow

var _camera_pitch: float = deg_to_rad(-8.0)
var _build_mode := false
var _build_index := 0
var _walk_phase := 0.0
var _build_options: Array[Dictionary] = []
var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D


func _ready() -> void:
	add_to_group("player")
	mouse_sensitivity = GameState.mouse_sensitivity
	_load_build_options()
	_create_limb_pivots()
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
	if Input.is_action_just_pressed("interact"):
		_try_interact()
	if Input.is_action_just_pressed("light_ability"):
		core_glow.visible = not core_glow.visible
		GameState.request_message("LUMI's light %s." % ("brightens" if core_glow.visible else "dims"))
	if Input.is_action_just_pressed("toggle_build"):
		_build_mode = not _build_mode
		GameState.request_message("Build mode: %s" % ("ON — click to place" if _build_mode else "OFF"))
	if Input.is_action_just_pressed("cycle_building") and _build_mode and not _build_options.is_empty():
		_build_index = (_build_index + 1) % _build_options.size()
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
	_animate_locomotion(delta)


func _create_limb_pivots() -> void:
	_left_arm = _make_limb("LeftArm", Vector3(-0.48, 1.4, 0), 0.12, 0.78)
	_right_arm = _make_limb("RightArm", Vector3(0.48, 1.4, 0), 0.12, 0.78)
	_left_leg = _make_limb("LeftLeg", Vector3(-0.21, 0.78, 0), 0.15, 0.92)
	_right_leg = _make_limb("RightLeg", Vector3(0.21, 0.78, 0), 0.15, 0.92)


func _make_limb(limb_name: String, at: Vector3, radius: float, height: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = limb_name
	pivot.position = at
	var mesh_node := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh_node.mesh = mesh
	mesh_node.position.y = -height * 0.38
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.49, 0.58, 0.76)
	material.roughness = 0.78
	mesh_node.material_override = material
	pivot.add_child(mesh_node)
	visual.add_child(pivot)
	return pivot


func _animate_locomotion(delta: float) -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var moving := is_on_floor() and horizontal_speed > 0.35
	var swing := 0.0
	if moving:
		_walk_phase += delta * (11.0 if horizontal_speed > walk_speed + 0.5 else 7.5)
		swing = sin(_walk_phase) * 0.48
	visual.position.y = move_toward(visual.position.y, 0.025 if moving else 0.0, delta * 0.25)
	_left_arm.rotation.x = lerp(_left_arm.rotation.x, swing, minf(delta * 10.0, 1.0))
	_right_arm.rotation.x = lerp(_right_arm.rotation.x, -swing, minf(delta * 10.0, 1.0))
	_left_leg.rotation.x = lerp(_left_leg.rotation.x, -swing, minf(delta * 10.0, 1.0))
	_right_leg.rotation.x = lerp(_right_leg.rotation.x, swing, minf(delta * 10.0, 1.0))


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
	var result := _camera_ray(18.0, false)
	if result.is_empty():
		GameState.request_message("Aim at the ground to place a structure.")
		return
	var build: Dictionary = _build_options[_build_index]
	var cost: Dictionary = build.cost
	if not GameState.spend(cost):
		GameState.request_message("Need %s to build." % _format_cost(cost))
		return
	_create_structure(str(build.id), result.position + Vector3.UP * 0.1)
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


func _create_structure(structure_id: String, world_position: Vector3) -> void:
	var root := StaticBody3D.new()
	root.set_script(load("res://scripts/world/built_structure.gd"))
	root.set("structure_id", structure_id)
	root.name = "PlayerBuilt_%s" % structure_id
	root.position = world_position
	get_tree().current_scene.add_child(root)
	GameState.record_structure(GameState.active_region_id, structure_id, world_position)
