extends Node3D

@export var plumage: Color = Color(0.7, 0.8, 1.0)

var _home := Vector3.ZERO
var _phase := 0.0


func _ready() -> void:
	_home = position
	_phase = randf() * TAU
	var body := MeshInstance3D.new()
	var body_mesh := SphereMesh.new()
	body_mesh.radius = 0.28
	body_mesh.height = 0.56
	body.mesh = body_mesh
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.scale = Vector3(1.0, 0.75, 1.45)
	body.position.y = 0.95
	body.material_override = _make_material(plumage)
	add_child(body)
	for side in [-1.0, 1.0]:
		var wing := MeshInstance3D.new()
		var wing_mesh := SphereMesh.new()
		wing_mesh.radius = 0.22
		wing_mesh.height = 0.16
		wing.mesh = wing_mesh
		wing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wing.position = Vector3(side * 0.25, 1.02, 0.05)
		wing.scale = Vector3(1.0, 0.7, 1.8)
		wing.rotation.z = side * 0.3
		wing.material_override = _make_material(plumage.lightened(0.18))
		add_child(wing)


func _process(_delta: float) -> void:
	var clock := Time.get_ticks_msec() * 0.00035 + _phase
	position = _home + Vector3(sin(clock) * 1.1, sin(clock * 2.0) * 0.25, cos(clock * 0.72) * 0.8)
	rotation.y = sin(clock) * 0.4


func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color.darkened(0.35)
	material.emission_energy_multiplier = 0.25
	return material
