extends StaticBody3D

@export var structure_id: String = "bridge"


func _ready() -> void:
	if structure_id == "bridge":
		_add_box(Vector3(5.0, 0.35, 2.0), Vector3(0, 0.18, 0), Color(0.42, 0.35, 0.28), true)
	else:
		_add_box(Vector3(3.0, 2.4, 3.0), Vector3(0, 1.2, 0), Color(0.64, 0.49, 0.32), true)
		_add_box(Vector3(3.5, 0.25, 3.5), Vector3(0, 2.5, 0), Color(0.28, 0.22, 0.2), false)
		for side in [-1.0, 1.0]:
			_add_box(Vector3(0.22, 2.1, 3.1), Vector3(side * 1.35, 1.2, 0), Color(0.48, 0.34, 0.24), false)
			_add_box(Vector3(2.7, 2.1, 0.22), Vector3(0, 1.2, side * 1.35), Color(0.48, 0.34, 0.24), false)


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
