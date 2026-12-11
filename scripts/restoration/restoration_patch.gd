extends Area3D

@export var region_id: String = "shadow_valley"
@export var patch_id: String = "patch"
@export var seeds_needed: int = 1
@export var water_needed: int = 1

var _restored := false
var _base: MeshInstance3D
var _foliage: Node3D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.25
	collision.shape = shape
	add_child(collision)
	_base = MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.75
	base_mesh.bottom_radius = 0.9
	base_mesh.height = 0.14
	_base.mesh = base_mesh
	_base.position.y = 0.08
	_base.material_override = _material(Color(0.16, 0.19, 0.2))
	add_child(_base)
	_foliage = Node3D.new()
	_foliage.name = "NewGrowth"
	_foliage.position.y = 0.2
	add_child(_foliage)
	var saved := GameState.get_progress(region_id).patches
	if saved.has(patch_id):
		set_restored(true)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material


func interact(_player: Node) -> void:
	if _restored:
		GameState.request_message("This patch is flourishing.")
		return
	var cost := {"seeds": seeds_needed, "water": water_needed}
	if not GameState.spend(cost):
		GameState.request_message("Needs %d seed(s) and %d water." % [seeds_needed, water_needed])
		return
	_restored = true
	GameState.record_restoration(region_id, patch_id)
	set_restored(true)
	GameState.request_message("New life takes root.")


func set_restored(value: bool) -> void:
	_restored = value
	if not is_instance_valid(_foliage):
		return
	for child in _foliage.get_children():
		child.queue_free()
	if not value:
		return
	var palette: Color = RegionCatalog.get_region(region_id).plant
	for index in range(5):
		var bloom := MeshInstance3D.new()
		var bloom_mesh := SphereMesh.new()
		bloom_mesh.radius = 0.25
		bloom_mesh.height = 0.5
		bloom.mesh = bloom_mesh
		bloom.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bloom.position = Vector3(cos(index * TAU / 5.0) * 0.52, 0.45 + (index % 2) * 0.12, sin(index * TAU / 5.0) * 0.52)
		bloom.scale = Vector3(0.6, 1.4, 0.6)
		var material := _material(palette.lightened(0.1))
		material.emission_enabled = true
		material.emission = palette
		material.emission_energy_multiplier = 0.35
		bloom.material_override = material
		_foliage.add_child(bloom)
	var region := get_tree().get_first_node_in_group("region_root")
	if region and region.has_method("refresh_restoration"):
		region.refresh_restoration()
