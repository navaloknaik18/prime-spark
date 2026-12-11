extends Node

signal inventory_changed
signal progression_changed
signal message_requested(message: String)

const SAVE_PATH := "user://lightborn_save.json"
const PREFERENCES_PATH := "user://lightborn_preferences.json"
const STARTING_INVENTORY := {
	"seeds": 2, "water": 2, "wood": 1, "stone": 0, "bricks": 0,
	"metal": 0, "energy": 0, "sunlight": 0, "crystal": 0
}

var inventory: Dictionary = STARTING_INVENTORY.duplicate(true)
var unlocked_regions: Array[String] = ["shadow_valley"]
var region_progress: Dictionary = {}
var active_region_id: String = "shadow_valley"
var mouse_sensitivity: float = 0.0025
var master_volume: float = 0.8


func _ready() -> void:
	if has_save():
		load_game()
	_load_preferences()
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_volume_db(master_bus, linear_to_db(maxf(master_volume, 0.001)))


func begin_new_game() -> void:
	inventory = STARTING_INVENTORY.duplicate(true)
	unlocked_regions = ["shadow_valley"]
	region_progress.clear()
	active_region_id = "shadow_valley"
	progression_changed.emit()
	inventory_changed.emit()
	save_game()


func set_active_region(region_id: String) -> void:
	active_region_id = region_id
	_ensure_progress(region_id)
	save_game()


func _ensure_progress(region_id: String) -> Dictionary:
	var defaults := {
		"collected": 0, "restored": 0, "discovered": false,
		"heart_active": false, "patches": [], "collected_nodes": [],
		"contract_index": 0, "contract_progress": 0, "structures": [], "discoveries": []
	}
	if not region_progress.has(region_id):
		region_progress[region_id] = defaults.duplicate(true)
	var progress: Dictionary = region_progress[region_id]
	for key in defaults:
		if not progress.has(key):
			progress[key] = defaults[key]
	return progress


func get_progress(region_id: String = "") -> Dictionary:
	return _ensure_progress(active_region_id if region_id.is_empty() else region_id)


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func add_resource(resource_id: String, amount: int = 1) -> void:
	inventory[resource_id] = int(inventory.get(resource_id, 0)) + amount
	inventory_changed.emit()
	save_game()


func has_cost(cost: Dictionary) -> bool:
	for resource_id in cost:
		if int(inventory.get(resource_id, 0)) < int(cost[resource_id]):
			return false
	return true


func spend(cost: Dictionary) -> bool:
	if not has_cost(cost):
		return false
	for resource_id in cost:
		inventory[resource_id] = int(inventory.get(resource_id, 0)) - int(cost[resource_id])
	inventory_changed.emit()
	save_game()
	return true


func has_collected_node(region_id: String, node_id: String) -> bool:
	return _ensure_progress(region_id).collected_nodes.has(node_id)


func collect_node(region_id: String, node_id: String, resource_id: String, amount: int = 1) -> bool:
	var progress := _ensure_progress(region_id)
	if progress.collected_nodes.has(node_id):
		return false
	progress.collected_nodes.append(node_id)
	var region_data := RegionCatalog.get_region(region_id)
	if resource_id == str(region_data.resource):
		progress.collected = int(progress.collected) + amount
	add_resource(resource_id, amount)
	MissionDirector.record_event(region_id, "collect", resource_id, amount)
	progression_changed.emit()
	save_game()
	return true


func record_restoration(region_id: String, patch_id: String) -> void:
	var progress := _ensure_progress(region_id)
	if progress.patches.has(patch_id):
		return
	progress.patches.append(patch_id)
	progress.restored = progress.patches.size()
	MissionDirector.record_event(region_id, "restore", patch_id, 1)
	progression_changed.emit()
	save_game()


func record_discovery(region_id: String, marker_id: String) -> void:
	var progress := _ensure_progress(region_id)
	if progress.discoveries.has(marker_id):
		return
	progress.discoveries.append(marker_id)
	progress.discovered = true
	MissionDirector.record_event(region_id, "discover", "any", 1)
	progression_changed.emit()
	save_game()


func record_structure(region_id: String, structure_id: String, position: Vector3) -> void:
	var progress := _ensure_progress(region_id)
	progress.structures.append({
		"id": structure_id,
		"position": [position.x, position.y, position.z]
	})
	save_game()


func can_activate_heart(region_id: String) -> bool:
	var progress := _ensure_progress(region_id)
	var region := RegionCatalog.get_region(region_id)
	return int(progress.collected) >= int(region.mission_target) and int(progress.restored) >= 1 and bool(progress.discovered)


func activate_heart(region_id: String) -> bool:
	if not can_activate_heart(region_id):
		return false
	var progress := _ensure_progress(region_id)
	if progress.heart_active:
		return false
	progress.heart_active = true
	var next_region := RegionCatalog.get_next_region(region_id)
	if not next_region.is_empty() and not unlocked_regions.has(next_region):
		unlocked_regions.append(next_region)
	progression_changed.emit()
	save_game()
	return true


func is_region_restored(region_id: String) -> bool:
	return bool(_ensure_progress(region_id).heart_active)


func get_objective_text(region_id: String) -> String:
	var region := RegionCatalog.get_region(region_id)
	var progress := _ensure_progress(region_id)
	if int(progress.collected) < int(region.mission_target):
		return "Gather %d %s  (%d/%d)" % [int(region.mission_target), str(region.resource), int(progress.collected), int(region.mission_target)]
	if int(progress.restored) < 1:
		return "Restore a nature patch with E"
	if not bool(progress.discovered):
		return "Find the ancient marker"
	if not bool(progress.heart_active):
		return "Activate the World Heart"
	return "Region restored — explore or choose another region"


func request_message(message: String) -> void:
	message_requested.emit(message)


func save_game() -> void:
	var payload := {
		"inventory": inventory,
		"unlocked_regions": unlocked_regions,
		"region_progress": region_progress,
		"active_region_id": active_region_id,
		"mouse_sensitivity": mouse_sensitivity,
		"master_volume": master_volume
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(payload))


func save_preferences() -> void:
	var file := FileAccess.open(PREFERENCES_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({
			"mouse_sensitivity": mouse_sensitivity,
			"master_volume": master_volume
		}))


func _load_preferences() -> void:
	if not FileAccess.file_exists(PREFERENCES_PATH):
		return
	var file := FileAccess.open(PREFERENCES_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		mouse_sensitivity = float(parsed.get("mouse_sensitivity", mouse_sensitivity))
		master_volume = float(parsed.get("master_volume", master_volume))


func load_game() -> bool:
	if not has_save():
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return false
	inventory = parsed.get("inventory", STARTING_INVENTORY.duplicate(true))
	unlocked_regions.clear()
	for region_id in parsed.get("unlocked_regions", ["shadow_valley"]):
		unlocked_regions.append(str(region_id))
	region_progress = parsed.get("region_progress", {})
	active_region_id = str(parsed.get("active_region_id", "shadow_valley"))
	mouse_sensitivity = float(parsed.get("mouse_sensitivity", mouse_sensitivity))
	master_volume = float(parsed.get("master_volume", master_volume))
	if not unlocked_regions.has("shadow_valley"):
		unlocked_regions.push_front("shadow_valley")
	inventory_changed.emit()
	progression_changed.emit()
	return true
