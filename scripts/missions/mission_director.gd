extends Node

signal task_board_changed(region_id: String)

const CONTRACTS_PATH := "res://data/missions/contracts.json"
const TASKS_PATH := "res://data/missions/task_templates.json"
var _contracts: Array[Dictionary] = []
var _task_templates: Dictionary = {}


func _ready() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(CONTRACTS_PATH))
	if parsed is Array:
		for entry in parsed:
			if entry is Dictionary:
				_contracts.append(entry)
	var task_data = JSON.parse_string(FileAccess.get_file_as_string(TASKS_PATH))
	if task_data is Dictionary:
		_task_templates = task_data


func ensure_task_board(region_id: String) -> void:
	var day_cycle := int(floor(float(Time.get_unix_time_from_system()) / 86400.0))
	var week_cycle := int(floor(float(day_cycle) / 7.0))
	var saved_value: Variant = GameState.task_boards.get(region_id, {})
	var saved: Dictionary = saved_value if saved_value is Dictionary else {}
	var task_value: Variant = saved.get("tasks", [])
	var tasks: Array = task_value if task_value is Array else []
	var old_day := int(saved.get("day_cycle", -1))
	var old_week := int(saved.get("week_cycle", -1))
	if tasks.is_empty():
		old_day = -1
		old_week = -1
	if old_day == day_cycle and old_week == week_cycle and not tasks.is_empty():
		return
	var updated: Array[Dictionary] = []
	if old_week == week_cycle:
		for task in tasks:
			if task is Dictionary and str(task.get("period", "")) == "weekly":
				updated.append(task.duplicate(true))
	if old_day != day_cycle:
		updated.append_array(_generate_tasks(region_id, "daily", day_cycle, 3))
	if old_week != week_cycle:
		updated.append_array(_generate_tasks(region_id, "weekly", week_cycle, 1))
	if not _has_incomplete_regional_task(updated):
		updated.append(_make_regional_task(region_id))
	if region_id == "silent_river" and GameState.get_progress(region_id).river_channels.is_empty() and not _has_river_task(updated):
		updated.append(_make_task(region_id, "regional", day_cycle, "restore_river_channel", "water_restore", "any", 1, "Restore a blocked channel in Silent River", 60))
	GameState.task_boards[region_id] = {
		"day_cycle": day_cycle,
		"week_cycle": week_cycle,
		"tasks": updated
	}
	GameState.save_game()
	task_board_changed.emit(region_id)


func get_tasks(region_id: String) -> Array[Dictionary]:
	ensure_task_board(region_id)
	var board: Dictionary = GameState.task_boards.get(region_id, {})
	var result: Array[Dictionary] = []
	for task in board.get("tasks", []):
		if task is Dictionary:
			result.append(task.duplicate(true))
	return result


func get_task_text(region_id: String) -> String:
	var tasks := get_tasks(region_id)
	for task in tasks:
		if not bool(task.get("completed", false)):
			return "%s  (%d/%d)" % [str(task.title), int(task.progress), int(task.amount)]
	return "All local tasks complete — explore another region"


func record_surprise_discovery(region_id: String, marker_id: String) -> void:
	var task_id := "surprise:%s:%s" % [region_id, marker_id]
	if GameState.credit_transactions.has(task_id):
		return
	ensure_task_board(region_id)
	var board: Dictionary = GameState.task_boards.get(region_id, {})
	var tasks: Array = board.get("tasks", [])
	tasks.append({
		"id": task_id, "template_id": "surprise_discovery", "region_id": region_id,
		"period": "surprise", "category": "discover", "target": marker_id,
		"amount": 1, "progress": 1, "title": "Surprise find: forgotten seed cache",
		"credits": 20, "completed": true
	})
	board.tasks = tasks
	GameState.task_boards[region_id] = board
	GameState.task_history.append("surprise_discovery")
	GameState.grant_credits(20, task_id)
	GameState.add_resource("seeds", 1)
	GameState.request_message("Surprise find: +20 credits and 1 seed.")
	task_board_changed.emit(region_id)
	GameState.save_game()


func _has_incomplete_regional_task(tasks: Array[Dictionary]) -> bool:
	for task in tasks:
		if str(task.get("period", "")) == "regional" and not bool(task.get("completed", false)):
			return true
	return false


func _has_river_task(tasks: Array[Dictionary]) -> bool:
	for task in tasks:
		if str(task.get("category", "")) == "water_restore" and not bool(task.get("completed", false)):
			return true
	return false


func _make_regional_task(region_id: String) -> Dictionary:
	var region := RegionCatalog.get_region(region_id)
	var progress := GameState.get_progress(region_id)
	var category := "collect"
	var target := str(region.resource)
	var amount := int(region.mission_target)
	var title := "Gather %s for %s" % [str(region.resource).capitalize(), str(region.name)]
	var reward := 20
	if int(progress.collected) >= int(region.mission_target):
		if int(progress.restored) < 1:
			category = "restore"
			target = "any"
			amount = 1
			title = "Grow the first tree in %s" % str(region.name)
			reward = 35
		elif not bool(progress.discovered):
			category = "discover"
			target = "any"
			amount = 1
			title = "Find a landmark in %s" % str(region.name)
			reward = 20
		elif not bool(progress.heart_active):
			category = "heart"
			target = region_id
			amount = 1
			title = "Awaken the World Heart of %s" % str(region.name)
			reward = 250
		else:
			category = "discover"
			target = "any"
			amount = 1
			title = "Uncover another secret in %s" % str(region.name)
			reward = 20
	return _make_task(region_id, "regional", day_cycle_id(), "regional_%s" % category, category, target, amount, title, reward)


func day_cycle_id() -> int:
	return int(floor(float(Time.get_unix_time_from_system()) / 86400.0))


func _generate_tasks(region_id: String, period: String, cycle: int, count: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var pool: Array = _task_templates.get(period, [])
	if pool.is_empty():
		return result
	var candidates: Array[Dictionary] = []
	for entry in pool:
		if entry is Dictionary and str(entry.get("region", region_id)) == region_id and not _recently_used(region_id, period, str(entry.get("id", ""))):
			if str(entry.get("category", "")) == "collect":
				var owned_resource := str(entry.get("target", ""))
				if owned_resource == "region_resource":
					owned_resource = str(RegionCatalog.get_region(region_id).resource)
				var held := int(GameState.inventory.get(owned_resource, 0))
				if held >= maxi(5, int(entry.get("amount", 1)) * 3):
					continue
			candidates.append(entry)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s:%s:%d" % [region_id, period, cycle])
	var amount_to_make := mini(count, candidates.size())
	for index in range(amount_to_make):
		var chosen_index := rng.randi_range(0, candidates.size() - 1)
		var template: Dictionary = candidates.pop_at(chosen_index)
		var template_id := str(template.get("id", "task_%d" % index))
		var rotation: Variant = GameState.task_rotation_history.get(region_id, [])
		var rotation_history: Array = rotation.duplicate() if rotation is Array else []
		rotation_history.append("%s:%s" % [period, template_id])
		if rotation_history.size() > 128:
			rotation_history.pop_front()
		GameState.task_rotation_history[region_id] = rotation_history
		var target := str(template.get("target", "any"))
		if target == "region_resource":
			target = str(RegionCatalog.get_region(region_id).resource)
		var title := str(template.get("title", "Restore the world"))
		title = title.replace("this region’s", str(RegionCatalog.get_region(region_id).name) + "’s")
		var reward := int(round(float(template.get("credits", 10)) * _reward_multiplier()))
		result.append(_make_task(
			region_id, period, cycle, template_id, str(template.category), target,
			int(template.amount), title, reward
		))
	return result


func _make_task(region_id: String, period: String, cycle: int, template_id: String, category: String, target: String, amount: int, title: String, reward: int) -> Dictionary:
	return {
		"id": "%s:%s:%d:%s" % [region_id, period, cycle, template_id],
		"template_id": template_id,
		"region_id": region_id,
		"period": period,
		"category": category,
		"target": target,
		"amount": maxi(1, amount),
		"progress": 0,
		"title": title,
		"credits": maxi(1, reward),
		"completed": false
	}


func _recently_used(region_id: String, period: String, template_id: String) -> bool:
	var rotation: Variant = GameState.task_rotation_history.get(region_id, [])
	if not rotation is Array:
		return false
	var recent: Array[String] = []
	for entry in rotation:
		var key := str(entry)
		if key.begins_with(period + ":"):
			recent.append(key)
	var avoid_last := 18 if period == "daily" else 3
	for index in range(maxi(0, recent.size() - avoid_last), recent.size()):
		if recent[index] == "%s:%s" % [period, template_id]:
			return true
	return false


func _reward_multiplier() -> float:
	var level := 1 + int(floor(float(GameState.credits_earned) / 500.0))
	return minf(2.0, 1.0 + float(level - 1) * 0.1)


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
	_record_task_events(region_id, category, target, amount)
	var contract := get_active_contract(region_id)
	if contract.is_empty():
		return
	if str(contract.category) == category and (str(contract.target) == "any" or str(contract.target) == target):
		var progress := GameState.get_progress(region_id)
		progress.contract_progress = int(progress.get("contract_progress", 0)) + amount
		if int(progress.contract_progress) >= int(contract.amount):
			progress.contract_index = int(progress.get("contract_index", 0)) + 1
			progress.contract_progress = 0
			GameState.add_resource(str(contract.reward), int(contract.reward_amount))
			GameState.request_message("Contract complete: %s (+%d %s)" % [str(contract.title), int(contract.reward_amount), str(contract.reward)])
	GameState.progression_changed.emit()
	GameState.save_game()


func _record_task_events(region_id: String, category: String, target: String, amount: int) -> void:
	ensure_task_board(region_id)
	var board: Dictionary = GameState.task_boards.get(region_id, {})
	var tasks: Array = board.get("tasks", [])
	var changed := false
	for index in range(tasks.size()):
		var task: Dictionary = tasks[index]
		if bool(task.get("completed", false)):
			continue
		if str(task.get("category", "")) != category:
			continue
		if str(task.get("target", "any")) != "any" and str(task.get("target", "")) != target:
			continue
		task.progress = mini(int(task.get("amount", 1)), int(task.get("progress", 0)) + amount)
		if int(task.progress) >= int(task.amount):
			task.completed = true
			var task_id := str(task.id)
			GameState.task_history.append(str(task.template_id))
			if GameState.task_history.size() > 64:
				GameState.task_history.pop_front()
			GameState.grant_credits(int(task.credits), task_id)
			GameState.request_message("Task complete: %s  +%d credits" % [str(task.title), int(task.credits)])
		changed = true
	if changed:
		board.tasks = tasks
		GameState.task_boards[region_id] = board
		task_board_changed.emit(region_id)
		GameState.save_game()
