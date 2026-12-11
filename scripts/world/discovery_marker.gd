extends Area3D

@export var region_id: String = "shadow_valley"
@export var landmark_name: String = "Ancient Landmark"
@export var marker_id: String = "landmark"


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 2.3
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	var already_discovered: bool = GameState.get_progress(region_id).discoveries.has(marker_id)
	GameState.record_discovery(region_id, marker_id)
	if not already_discovered:
		GameState.request_message("Discovered: %s" % landmark_name)
