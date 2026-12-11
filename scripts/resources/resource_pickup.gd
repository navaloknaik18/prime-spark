extends Area3D

@export var region_id: String = "shadow_valley"
@export var node_id: String = "pickup"
@export var resource_id: String = "crystal"
@export var amount: int = 1
@export var glow_color: Color = Color(0.2, 0.7, 1.0)

var _mesh: MeshInstance3D


func _ready() -> void:
	monitoring = true
	collision_layer = 1
	collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.8
	collision.shape = shape
	add_child(collision)
	_mesh = MeshInstance3D.new()
	var crystal_mesh := SphereMesh.new()
	crystal_mesh.radius = 0.35
	crystal_mesh.height = 0.8
	_mesh.mesh = crystal_mesh
	_mesh.position.y = 0.65
	_mesh.scale = Vector3(0.7, 1.3, 0.7)
	var material := StandardMaterial3D.new()
	material.albedo_color = glow_color
	material.emission_enabled = true
	material.emission = glow_color
	material.emission_energy_multiplier = 1.7
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mesh.material_override = material
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh)
	if GameState.has_collected_node(region_id, node_id):
		queue_free()


func _process(delta: float) -> void:
	if is_instance_valid(_mesh):
		_mesh.rotation.y += delta * 0.65
		_mesh.position.y = 0.65 + sin(Time.get_ticks_msec() * 0.002) * 0.1


func interact(_player: Node) -> void:
	if GameState.collect_node(region_id, node_id, resource_id, amount):
		GameState.request_message("Gathered %s ×%d" % [resource_id.capitalize(), amount])
		queue_free()
