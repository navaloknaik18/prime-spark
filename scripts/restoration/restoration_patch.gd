extends Area3D

@export var region_id: String = "shadow_valley"
@export var patch_id: String = "patch"
@export var seeds_needed: int = 1
@export var water_needed: int = 1

const GROWTH_SECONDS := 16.0

var _stage := "dormant"
var _growth_started_at := 0
var _base: MeshInstance3D
var _seedling: Node3D
var _tree: Node3D
var _trunk: MeshInstance3D
var _crown: MeshInstance3D
var _growth_notified := false


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.35
	collision.shape = shape
	add_child(collision)
	_build_visuals()
	_load_stage()


func _process(_delta: float) -> void:
	if _stage != "growing":
		return
	var age := maxf(0.0, float(Time.get_unix_time_from_system() - _growth_started_at))
	var progress := clampf(age / GROWTH_SECONDS, 0.0, 1.0)
	var eased := 1.0 - pow(1.0 - progress, 3.0)
	_tree.scale = Vector3.ONE * maxf(eased, 0.035)
	if progress >= 1.0:
		_stage = "mature"
		_tree.scale = Vector3.ONE
		GameState.set_patch_stage(region_id, patch_id, "mature")
		if not _growth_notified:
			_growth_notified = true
			GameState.request_message("A new tree takes root. The land remembers your care.")


func _build_visuals() -> void:
	_base = MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.75
	base_mesh.bottom_radius = 0.9
	base_mesh.height = 0.14
	_base.mesh = base_mesh
	_base.position.y = 0.08
	_base.material_override = _material(Color(0.12, 0.14, 0.19), 0.92)
	add_child(_base)
	_seedling = Node3D.new()
	_seedling.position.y = 0.16
	_seedling.visible = false
	add_child(_seedling)
	_add_seed_sprout()
	_tree = Node3D.new()
	_tree.position.y = 0.12
	_tree.scale = Vector3.ZERO
	_tree.visible = false
	add_child(_tree)
	_add_growing_tree()


func _add_seed_sprout() -> void:
	var stem := MeshInstance3D.new()
	var stem_mesh := CylinderMesh.new()
	stem_mesh.top_radius = 0.025
	stem_mesh.bottom_radius = 0.045
	stem_mesh.height = 0.24
	stem.mesh = stem_mesh
	stem.position.y = 0.12
	stem.material_override = _material(Color(0.35, 0.65, 0.38), 0.84)
	_seedling.add_child(stem)
	for side in [-1.0, 1.0]:
		var leaf := MeshInstance3D.new()
		var leaf_mesh := SphereMesh.new()
		leaf_mesh.radius = 0.12
		leaf_mesh.height = 0.08
		leaf.mesh = leaf_mesh
		leaf.position = Vector3(side * 0.1, 0.2, 0.0)
		leaf.rotation.z = side * 0.45
		leaf.material_override = _material(Color(0.34, 0.77, 0.48), 0.78)
		_seedling.add_child(leaf)


func _add_growing_tree() -> void:
	var palette: Color = RegionCatalog.get_region(region_id).plant
	_trunk = MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12
	trunk_mesh.bottom_radius = 0.22
	trunk_mesh.height = 2.8
	_trunk.mesh = trunk_mesh
	_trunk.position.y = 1.4
	_trunk.material_override = _material(Color(0.31, 0.2, 0.16), 0.92)
	_tree.add_child(_trunk)
	_crown = MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.0
	crown_mesh.height = 2.0
	_crown.mesh = crown_mesh
	_crown.position = Vector3(0.0, 2.65, 0.0)
	_crown.scale = Vector3(0.88, 1.05, 0.82)
	_crown.material_override = _material(palette.darkened(0.12), 0.9)
	_tree.add_child(_crown)
	for index in range(3):
		var branch := MeshInstance3D.new()
		var branch_mesh := CylinderMesh.new()
		branch_mesh.top_radius = 0.045
		branch_mesh.bottom_radius = 0.085
		branch_mesh.height = 0.9
		branch.mesh = branch_mesh
		branch.position = Vector3(cos(index * TAU / 3.0) * 0.31, 1.72 + float(index % 2) * 0.28, sin(index * TAU / 3.0) * 0.31)
		branch.rotation.z = cos(index * TAU / 3.0) * 0.8
		branch.rotation.x = sin(index * TAU / 3.0) * 0.8
		branch.material_override = _trunk.material_override
		_tree.add_child(branch)
	_crown.material_override.emission_enabled = true
	_crown.material_override.emission = palette.darkened(0.35)
	_crown.material_override.emission_energy_multiplier = 0.12


func _load_stage() -> void:
	_stage = GameState.get_patch_stage(region_id, patch_id)
	var progress: Dictionary = GameState.get_progress(region_id)
	var patch_states: Dictionary = progress.get("patch_states", {})
	var state: Variant = patch_states.get(patch_id, {})
	if state is Dictionary:
		_growth_started_at = int(state.get("started_at", 0))
	if _stage == "seeded":
		_seedling.visible = true
	elif _stage == "growing":
		_tree.visible = true
		var age := maxf(0.0, float(Time.get_unix_time_from_system() - _growth_started_at))
		var progress_amount := clampf(age / GROWTH_SECONDS, 0.0, 1.0)
		_tree.scale = Vector3.ONE * maxf(0.035, 1.0 - pow(1.0 - progress_amount, 3.0))
	elif _stage == "mature":
		_tree.visible = true
		_tree.scale = Vector3.ONE
		GameState.record_restoration(region_id, patch_id)
	_update_patch_color()


func interact(_player: Node) -> void:
	match _stage:
		"dormant":
			if not GameState.spend({"seeds": seeds_needed}):
				GameState.request_message("This patch needs %d seed(s)." % seeds_needed)
				return
			_stage = "seeded"
			_seedling.visible = true
			GameState.set_patch_stage(region_id, patch_id, "seeded")
			GameState.request_message("Seed planted. Bring water to wake the soil.")
		"seeded":
			if not GameState.spend({"water": water_needed}):
				GameState.request_message("The seed is waiting for %d water." % water_needed)
				return
			_stage = "growing"
			_growth_started_at = int(Time.get_unix_time_from_system())
			_seedling.visible = false
			_tree.visible = true
			_tree.scale = Vector3.ONE * 0.035
			GameState.set_patch_stage(region_id, patch_id, "growing", _growth_started_at)
			GameState.request_message("Water flows through the soil. A tree begins to grow.")
		"growing":
			GameState.request_message("The young tree is growing. Stay close and watch it take shape.")
		"mature":
			GameState.request_message("This tree is flourishing. The land remembers.")
	_update_patch_color()


func _update_patch_color() -> void:
	if not is_instance_valid(_base):
		return
	var material := _base.material_override as StandardMaterial3D
	if material:
		material.albedo_color = Color(0.19, 0.22, 0.24) if _stage == "dormant" else Color(0.25, 0.22, 0.18)


func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
