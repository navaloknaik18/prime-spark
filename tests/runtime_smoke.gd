extends SceneTree

const REGION_SCENES := [
	"res://scenes/maps/shadow_valley.tscn",
	"res://scenes/maps/forgotten_forest.tscn",
	"res://scenes/maps/silent_river.tscn",
	"res://scenes/maps/broken_lands.tscn",
	"res://scenes/maps/ancient_heights.tscn",
	"res://scenes/maps/lost_civilization.tscn",
	"res://scenes/maps/moonlit_gardens.tscn"
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var failures := 0
	for scene_path in REGION_SCENES:
		var error := change_scene_to_file(scene_path)
		if error != OK:
			push_error("Could not change to %s (error %d)" % [scene_path, error])
			failures += 1
			continue
		await process_frame
		await process_frame
		if get_first_node_in_group("region_root") == null:
			push_error("Region root did not initialize for %s" % scene_path)
			failures += 1
		else:
			print("REGION_OK ", scene_path)
	if failures == 0:
		print("RUNTIME_SMOKE_OK: all seven regions initialized")
	else:
		print("RUNTIME_SMOKE_FAILED: ", failures, " failure(s)")
	quit(0 if failures == 0 else 1)
