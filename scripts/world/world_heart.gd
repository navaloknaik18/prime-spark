extends Area3D

@export var region_id: String = "shadow_valley"
@export var heart_name: String = "World Heart"

var _orb: MeshInstance3D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.3
	collision.shape = shape
	add_child(collision)
	_orb = MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.62
	mesh.height = 1.24
	_orb.mesh = mesh
	_orb.position.y = 1.4
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.3, 0.78, 1.0)
	material.emission_enabled = true
	material.emission = Color(0.18, 0.55, 1.0)
	material.emission_energy_multiplier = 2.4
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_orb.material_override = material
	add_child(_orb)
	var light := OmniLight3D.new()
	light.light_color = Color(0.16, 0.55, 1.0)
	light.light_energy = 1.0
	light.omni_range = 8.0
	_orb.add_child(light)
	_update_appearance()
	GameState.progression_changed.connect(_update_appearance)


func _process(delta: float) -> void:
	if is_instance_valid(_orb):
		_orb.rotation.y += delta * 0.35
		_orb.position.y = 1.4 + sin(Time.get_ticks_msec() * 0.0015) * 0.12


func interact(_player: Node) -> void:
	if GameState.is_region_restored(region_id):
		GameState.request_message("%s shines over the restored region." % heart_name)
		return
	if not GameState.can_activate_heart(region_id):
		GameState.request_message(GameState.get_objective_text(region_id))
		return
	GameState.activate_heart(region_id)
	if GameState.is_journey_complete():
		GameState.request_message("%s awakens. All seven World Hearts shine as one. The world is whole." % heart_name)
	else:
		GameState.request_message("%s awakens. Sunlight returns to this region." % heart_name)
	var region := get_tree().get_first_node_in_group("region_root")
	if region and region.has_method("refresh_restoration"):
		region.refresh_restoration()


func _update_appearance() -> void:
	if not is_instance_valid(_orb):
		return
	var restored := GameState.is_region_restored(region_id)
	var material := _orb.material_override as StandardMaterial3D
	material.albedo_color = Color(1.0, 0.78, 0.32) if restored else Color(0.3, 0.78, 1.0)
	material.emission = Color(1.0, 0.58, 0.16) if restored else Color(0.18, 0.55, 1.0)
