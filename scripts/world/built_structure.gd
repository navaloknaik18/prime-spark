extends StaticBody3D

@export var structure_id: String = "bridge"


func _ready() -> void:
	match structure_id:
		"bridge":
			_add_box(Vector3(5.0, 0.35, 2.0), Vector3(0, 0.18, 0), Color(0.42, 0.35, 0.28), true)
		"large_bridge":
			_add_box(Vector3(8.0, 0.42, 2.6), Vector3(0, 0.22, 0), Color(0.43, 0.36, 0.29), true)
			for side in [-1.0, 1.0]:
				_add_box(Vector3(8.0, 0.35, 0.18), Vector3(0, 0.58, side * 1.18), Color(0.54, 0.42, 0.3), false)
		"shelter", "small_house":
			_add_house()
		"village_house":
			_add_house()
			scale = Vector3.ONE * 1.2
		"community_building":
			_add_house()
			scale = Vector3.ONE * 1.45
		"small_tree":
			_add_tree(2.4, Color(0.18, 0.58, 0.4))
		"medium_tree":
			_add_tree(3.7, Color(0.25, 0.72, 0.48))
		"ancient_tree":
			_add_tree(5.4, Color(0.32, 0.8, 0.6))
		"flower_garden":
			_add_garden()
		"river_beacon", "river_large_beacon":
			_add_beacon(Color(0.12, 0.66, 0.9), false)
			if structure_id == "river_large_beacon":
				scale = Vector3(1.35, 1.25, 1.35)
		"sunlight_beacon":
			_add_beacon(Color(1.0, 0.72, 0.34), true)
		"sunlight_tower":
			_add_beacon(Color(1.0, 0.72, 0.34), true)
			scale.y = 2.2
		_:
			_add_house()


func _add_house() -> void:
	_add_box(Vector3(3.0, 2.4, 3.0), Vector3(0, 1.2, 0), Color(0.64, 0.49, 0.32), true)
	_add_box(Vector3(3.5, 0.25, 3.5), Vector3(0, 2.5, 0), Color(0.28, 0.22, 0.2), false)
	for side in [-1.0, 1.0]:
		_add_box(Vector3(0.22, 2.1, 3.1), Vector3(side * 1.35, 1.2, 0), Color(0.48, 0.34, 0.24), false)
		_add_box(Vector3(2.7, 2.1, 0.22), Vector3(0, 1.2, side * 1.35), Color(0.48, 0.34, 0.24), false)


func _add_tree(height: float, leaf_color: Color) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12
	trunk_mesh.bottom_radius = 0.24
	trunk_mesh.height = height * 0.58
	trunk.mesh = trunk_mesh
	trunk.position.y = trunk_mesh.height * 0.5
	trunk.material_override = _material(Color(0.3, 0.2, 0.13))
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = height * 0.29
	crown_mesh.height = height * 0.58
	crown.mesh = crown_mesh
	crown.position.y = height * 0.79
	crown.material_override = _emissive_material(leaf_color, leaf_color.darkened(0.35), 0.3)
	add_child(crown)
	var trunk_collision := CollisionShape3D.new()
	var trunk_shape := CylinderShape3D.new()
	trunk_shape.radius = 0.3
	trunk_shape.height = height * 0.6
	trunk_collision.shape = trunk_shape
	trunk_collision.position.y = height * 0.3
	add_child(trunk_collision)


func _add_garden() -> void:
	_add_box(Vector3(2.8, 0.14, 2.8), Vector3(0, 0.08, 0), Color(0.16, 0.22, 0.15), false)
	var colors := [Color(0.96, 0.45, 0.82), Color(0.5, 0.82, 1.0), Color(1.0, 0.75, 0.32)]
	for index in range(9):
		var plant := MeshInstance3D.new()
		var flower := SphereMesh.new()
		flower.radius = 0.12
		flower.height = 0.16
		plant.mesh = flower
		plant.position = Vector3(float(index % 3 - 1) * 0.72, 0.32, float(index / 3 - 1) * 0.72)
		plant.material_override = _emissive_material(colors[index % colors.size()], colors[index % colors.size()], 0.65)
		plant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(plant)


func _add_beacon(color: Color, emits_light: bool) -> void:
	_add_box(Vector3(0.8, 1.7, 0.8), Vector3(0, 0.85, 0), Color(0.28, 0.31, 0.38), true)
	var orb := MeshInstance3D.new()
	var orb_mesh := SphereMesh.new()
	orb_mesh.radius = 0.44
	orb_mesh.height = 0.88
	orb.mesh = orb_mesh
	orb.position.y = 1.9
	orb.material_override = _emissive_material(color, color, 1.7)
	add_child(orb)
	if emits_light:
		var light := OmniLight3D.new()
		light.light_color = color
		light.light_energy = 0.8
		light.omni_range = 6.0
		orb.add_child(light)


func _add_box(size: Vector3, at: Vector3, color: Color, collidable: bool) -> void:
	var mesh_node := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_node.mesh = box
	mesh_node.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	mesh_node.material_override = material
	add_child(mesh_node)
	if collidable:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		collision.position = at
		add_child(collision)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material


func _emissive_material(color: Color, emission: Color, strength: float) -> StandardMaterial3D:
	var material := _material(color)
	material.emission_enabled = true
	material.emission = emission
	material.emission_energy_multiplier = strength
	return material
