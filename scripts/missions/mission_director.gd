extends Node

const CONTRACTS_PATH := "res://data/missions/contracts.json"
var _contracts: Array[Dictionary] = []


func _ready() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(CONTRACTS_PATH))
	if parsed is Array:
		for entry in parsed:
			if entry is Dictionary:
				_contracts.append(entry)


func get_active_contract(region_id: String) -> Dictionary:
	if _contracts.is_empty():
		return {}
	var progress := GameState.get_progress(region_id)
	var region_index := 0
	for index in range(RegionCatalog.REGIONS.size()):
		if RegionCatalog.REGIONS[index].id == region_id:
			region_index = index
			break
	var contract_index := int(progress.get("contract_index", 0))
	var contract: Dictionary = _contracts[(contract_index + region_index) % _contracts.size()].duplicate(true)
	if contract.target == "region_resource":
		contract.target = str(RegionCatalog.get_region(region_id).resource)
	return contract


func get_contract_text(region_id: String) -> String:
	var contract := get_active_contract(region_id)
	if contract.is_empty():
		return "No active contract"
	var progress := GameState.get_progress(region_id)
	var current := int(progress.get("contract_progress", 0))
	var target_text := ""
	if str(contract.target) != "any":
		target_text = " (%s)" % str(contract.target).capitalize()
	return "%s%s  (%d/%d)" % [str(contract.title), target_text, current, int(contract.amount)]


func record_event(region_id: String, category: String, target: String, amount: int = 1) -> void:
	var contract := get_active_contract(region_id)
	if contract.is_empty() or str(contract.category) != category:
		return
	if str(contract.target) != "any" and str(contract.target) != target:
		return
	var progress := GameState.get_progress(region_id)
	progress.contract_progress = int(progress.get("contract_progress", 0)) + amount
	if int(progress.contract_progress) >= int(contract.amount):
		progress.contract_index = int(progress.get("contract_index", 0)) + 1
		progress.contract_progress = 0
		GameState.add_resource(str(contract.reward), int(contract.reward_amount))
		GameState.request_message("Contract complete: %s (+%d %s)" % [str(contract.title), int(contract.reward_amount), str(contract.reward)])
	GameState.progression_changed.emit()
	GameState.save_game()
