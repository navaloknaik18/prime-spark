extends Node

signal inventory_changed
signal progression_changed
signal message_requested(message: String)

const SAVE_PATH := "user://lightborn_save.json"
const SAVE_TEMP_PATH := "user://lightborn_save.tmp"
const SAVE_BACKUP_PATH := "user://lightborn_save.backup.json"
const PREFERENCES_PATH := "user://lightborn_preferences.json"
const SAVE_VERSION := 3
const STARTING_INVENTORY := {
	"seeds": 2, "water": 2, "wood": 1, "stone": 0, "bricks": 0,
	"metal": 0, "energy": 0, "sunlight": 0, "crystal": 0
}

var inventory: Dictionary = STARTING_INVENTORY.duplicate(true)
var unlocked_regions: Array[String] = ["shadow_valley"]
var region_progress: Dictionary = {}
var credit_balance := 0
var credits_earned := 0
var credits_spent := 0
var credit_transactions: Array[String] = []
var task_boards: Dictionary = {}
var task_history: Array[String] = []
var task_rotation_history: Dictionary = {}
var active_region_id: String = "shadow_valley"
var interface_open := false
var mouse_sensitivity: float = 0.0025
var master_volume: float = 0.8
var selected_character_id: String = "lumi"


func _ready() -> void:
	if has_save():
		load_game()
	_load_preferences()
	if is_instance_valid(MissionDirector):
		MissionDirector.ensure_task_board(active_region_id)
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_volume_db(master_bus, linear_to_db(maxf(master_volume, 0.001)))


func begin_new_game() -> void:
	inventory = STARTING_INVENTORY.duplicate(true)
	unlocked_regions = ["shadow_valley"]
	region_progress.clear()
	credit_balance = 0
	credits_earned = 0
	credits_spent = 0
	credit_transactions.clear()
	task_boards.clear()
	task_history.clear()
	task_rotation_history.clear()
	active_region_id = "shadow_valley"
	progression_changed.emit()
	inventory_changed.emit()
	save_game()
	if is_instance_valid(MissionDirector):
		MissionDirector.ensure_task_board(active_region_id)


func set_active_region(region_id: String) -> void:
	active_region_id = region_id
	_ensure_progress(region_id)
	if is_instance_valid(MissionDirector):
		MissionDirector.ensure_task_board(region_id)
	save_game()


func _ensure_progress(region_id: String) -> Dictionary:
	var defaults := {
		"collected": 0, "restored": 0, "discovered": false,
		"heart_active": false, "patches": [], "collected_nodes": [],
		"patch_states": {}, "contract_index": 0, "contract_progress": 0,
		"structures": [], "discoveries": [], "river_channels": []
	}
	if not region_progress.has(region_id):
		region_progress[region_id] = defaults.duplicate(true)
	var progress: Dictionary = region_progress[region_id]
	for key in defaults:
		if not progress.has(key):
			progress[key] = defaults[key]
		elif defaults[key] is Array and not progress[key] is Array:
			progress[key] = defaults[key].duplicate(true)
		elif defaults[key] is Dictionary and not progress[key] is Dictionary:
			progress[key] = defaults[key].duplicate(true)
	return progress


func get_progress(region_id: String = "") -> Dictionary:
	return _ensure_progress(active_region_id if region_id.is_empty() else region_id)


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(SAVE_BACKUP_PATH)


func add_resource(resource_id: String, amount: int = 1) -> void:
	inventory[resource_id] = int(inventory.get(resource_id, 0)) + amount
	inventory_changed.emit()
	save_game()


func has_cost(cost: Dictionary) -> bool:
	for resource_id in cost:
		if int(cost[resource_id]) < 0 or int(inventory.get(resource_id, 0)) < int(cost[resource_id]):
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


func grant_credits(amount: int, transaction_id: String) -> bool:
	if amount <= 0 or transaction_id.is_empty() or credit_transactions.has(transaction_id):
		return false
	credit_transactions.append(transaction_id)
	if credit_transactions.size() > 256:
		credit_transactions.pop_front()
	credit_balance += amount
	credits_earned += amount
	progression_changed.emit()
	save_game()
	return true


func spend_credits(amount: int) -> bool:
	if amount < 0 or credit_balance < amount:
		return false
	credit_balance -= amount
	credits_spent += amount
	progression_changed.emit()
	save_game()
	return true


func purchase(credit_cost: int, resource_cost: Dictionary) -> bool:
	if credit_cost < 0 or credit_balance < credit_cost or not has_cost(resource_cost):
		return false
	credit_balance -= credit_cost
	credits_spent += credit_cost
	for resource_id in resource_cost:
		inventory[resource_id] = int(inventory.get(resource_id, 0)) - int(resource_cost[resource_id])
	inventory_changed.emit()
	progression_changed.emit()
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
	progress.patch_states[patch_id] = {"stage": "mature", "started_at": 0}
	progress.restored = progress.patches.size()
	MissionDirector.record_event(region_id, "restore", patch_id, 1)
	progression_changed.emit()
	save_game()


func get_patch_stage(region_id: String, patch_id: String) -> String:
	var progress := _ensure_progress(region_id)
	var states: Dictionary = progress.patch_states
	if states.has(patch_id):
		var saved: Variant = states[patch_id]
		if saved is Dictionary:
			return str(saved.get("stage", "dormant"))
		return str(saved)
	return "mature" if progress.patches.has(patch_id) else "dormant"


func set_patch_stage(region_id: String, patch_id: String, stage: String, started_at: int = 0) -> void:
	var progress := _ensure_progress(region_id)
	progress.patch_states[patch_id] = {"stage": stage, "started_at": started_at}
	if stage == "mature":
		record_restoration(region_id, patch_id)
	else:
		progression_changed.emit()
		save_game()


func record_discovery(region_id: String, marker_id: String) -> void:
	var progress := _ensure_progress(region_id)
	if progress.discoveries.has(marker_id):
		return
	progress.discoveries.append(marker_id)
	progress.discovered = true
	MissionDirector.record_event(region_id, "discover", "any", 1)
	MissionDirector.record_surprise_discovery(region_id, marker_id)
	progression_changed.emit()
	save_game()


func record_structure(region_id: String, structure_id: String, position: Vector3, rotation: Vector3 = Vector3.ZERO, credit_cost: int = 0, resource_cost: Dictionary = {}) -> void:
	var progress := _ensure_progress(region_id)
	progress.structures.append({
		"id": structure_id,
		"position": [position.x, position.y, position.z],
		"rotation": [rotation.x, rotation.y, rotation.z],
		"credit_cost": credit_cost,
		"resource_cost": resource_cost.duplicate(true)
	})
	save_game()


func remove_last_structure(region_id: String) -> Dictionary:
	var progress := _ensure_progress(region_id)
	var structures: Array = progress.get("structures", [])
	if structures.is_empty():
		return {}
	var removed: Variant = structures.pop_back()
	if not removed is Dictionary:
		progress.structures = structures
		save_game()
		return {}
	progress.structures = structures
	var credit_refund := int(floor(float(removed.get("credit_cost", 0)) * 0.5))
	credit_balance += credit_refund
	var resource_cost: Variant = removed.get("resource_cost", {})
	if resource_cost is Dictionary:
		for resource_id in resource_cost:
			var refund := int(floor(float(resource_cost[resource_id]) * 0.5))
			if refund > 0:
				inventory[resource_id] = int(inventory.get(resource_id, 0)) + refund
	if str(removed.get("id", "")).begins_with("river_"):
		var channels: Array = progress.get("river_channels", [])
		if not channels.is_empty():
			channels.pop_back()
		progress.river_channels = channels
	inventory_changed.emit()
	progression_changed.emit()
	save_game()
	return removed


func record_river_restoration(region_id: String, channel_id: String) -> void:
	var progress := _ensure_progress(region_id)
	var channels: Array = progress.get("river_channels", [])
	if channels.has(channel_id):
		return
	channels.append(channel_id)
	progress.river_channels = channels
	MissionDirector.record_event(region_id, "water_restore", channel_id, 1)
	progression_changed.emit()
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
	MissionDirector.record_event(region_id, "heart", region_id, 1)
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
		return "Plant a seed, then water it to grow a tree"
	if not bool(progress.discovered):
		return "Find the ancient marker"
	if not bool(progress.heart_active):
		return "Activate the World Heart"
	return "Region restored — explore or choose another region"


func get_restored_region_count() -> int:
	var restored_count := 0
	for region in RegionCatalog.REGIONS:
		if is_region_restored(str(region.id)):
			restored_count += 1
	return restored_count


func get_lumi_tier() -> String:
	var hearts := get_restored_region_count()
	if hearts >= RegionCatalog.REGIONS.size():
		return "Luminary"
	if hearts >= 4:
		return "Radiant"
	if hearts >= 1:
		return "Awakened"
	return "Dormant"


func is_journey_complete() -> bool:
	return get_restored_region_count() >= RegionCatalog.REGIONS.size()


func request_message(message: String) -> void:
	message_requested.emit(message)


func save_game() -> void:
	var payload := {
		"schema_version": SAVE_VERSION,
		"inventory": inventory,
		"unlocked_regions": unlocked_regions,
		"region_progress": region_progress,
		"credit_balance": credit_balance,
		"credits_earned": credits_earned,
		"credits_spent": credits_spent,
		"credit_transactions": credit_transactions,
		"task_boards": task_boards,
		"task_history": task_history,
		"task_rotation_history": task_rotation_history,
		"active_region_id": active_region_id,
		"mouse_sensitivity": mouse_sensitivity,
		"master_volume": master_volume
	}
	var file := FileAccess.open(SAVE_TEMP_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(payload))
	file.flush()
	file = null
	var target_path := ProjectSettings.globalize_path(SAVE_PATH)
	var temp_path := ProjectSettings.globalize_path(SAVE_TEMP_PATH)
	var backup_path := ProjectSettings.globalize_path(SAVE_BACKUP_PATH)
	var had_previous := FileAccess.file_exists(SAVE_PATH)
	if had_previous:
		if FileAccess.file_exists(SAVE_BACKUP_PATH):
			DirAccess.remove_absolute(backup_path)
		if DirAccess.rename_absolute(target_path, backup_path) != OK:
			return
	if DirAccess.rename_absolute(temp_path, target_path) != OK and had_previous:
		DirAccess.rename_absolute(backup_path, target_path)


func save_preferences() -> void:
	var file := FileAccess.open(PREFERENCES_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({
			"mouse_sensitivity": mouse_sensitivity,
			"master_volume": master_volume,
			"selected_character_id": selected_character_id
		}))


func _load_preferences() -> void:
	if not FileAccess.file_exists(PREFERENCES_PATH):
		return
	var file := FileAccess.open(PREFERENCES_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		mouse_sensitivity = clampf(float(parsed.get("mouse_sensitivity", mouse_sensitivity)), 0.001, 0.006)
		master_volume = clampf(float(parsed.get("master_volume", master_volume)), 0.0, 1.0)
		var character_id := str(parsed.get("selected_character_id", selected_character_id))
		selected_character_id = character_id if character_id in ["lumi", "kuren"] else "lumi"


func load_game() -> bool:
	if not has_save():
		return false
	var parsed: Variant = _read_save(SAVE_PATH)
	if not parsed is Dictionary:
		parsed = _read_save(SAVE_BACKUP_PATH)
	if not parsed is Dictionary:
		return false
	if int(parsed.get("schema_version", 1)) > SAVE_VERSION:
		return false
	var loaded_inventory: Variant = parsed.get("inventory", STARTING_INVENTORY.duplicate(true))
	inventory = loaded_inventory.duplicate(true) if loaded_inventory is Dictionary else STARTING_INVENTORY.duplicate(true)
	for resource_id in STARTING_INVENTORY:
		inventory[resource_id] = int(inventory.get(resource_id, STARTING_INVENTORY[resource_id]))
	unlocked_regions.clear()
	for region_id in parsed.get("unlocked_regions", ["shadow_valley"]):
		unlocked_regions.append(str(region_id))
	var loaded_progress: Variant = parsed.get("region_progress", {})
	region_progress.clear()
	if loaded_progress is Dictionary:
		for saved_region_id in loaded_progress:
			if not loaded_progress[saved_region_id] is Dictionary:
				continue
			var is_known_region := false
			for region in RegionCatalog.REGIONS:
				if str(region.id) == str(saved_region_id):
					is_known_region = true
					break
			if is_known_region:
				region_progress[str(saved_region_id)] = loaded_progress[saved_region_id].duplicate(true)
	active_region_id = str(parsed.get("active_region_id", "shadow_valley"))
	if RegionCatalog.get_region(active_region_id).id != active_region_id:
		active_region_id = "shadow_valley"
	mouse_sensitivity = clampf(float(parsed.get("mouse_sensitivity", mouse_sensitivity)), 0.001, 0.006)
	master_volume = clampf(float(parsed.get("master_volume", master_volume)), 0.0, 1.0)
	credit_balance = maxi(0, int(parsed.get("credit_balance", 0)))
	credits_earned = maxi(0, int(parsed.get("credits_earned", 0)))
	credits_spent = maxi(0, int(parsed.get("credits_spent", 0)))
	credit_transactions.clear()
	var loaded_transactions: Variant = parsed.get("credit_transactions", [])
	if loaded_transactions is Array:
		for transaction_id in loaded_transactions:
			credit_transactions.append(str(transaction_id))
	var loaded_boards: Variant = parsed.get("task_boards", {})
	task_boards = loaded_boards.duplicate(true) if loaded_boards is Dictionary else {}
	task_history.clear()
	var loaded_task_history: Variant = parsed.get("task_history", [])
	if loaded_task_history is Array:
		for task_id in loaded_task_history:
			task_history.append(str(task_id))
	var loaded_rotation_history: Variant = parsed.get("task_rotation_history", {})
	task_rotation_history = loaded_rotation_history.duplicate(true) if loaded_rotation_history is Dictionary else {}
	if not unlocked_regions.has("shadow_valley"):
		unlocked_regions.push_front("shadow_valley")
	inventory_changed.emit()
	progression_changed.emit()
	if is_instance_valid(MissionDirector):
		MissionDirector.ensure_task_board(active_region_id)
	return true


func _read_save(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return null
	return parser.data
