extends Node


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var failures := 0
	GameState.begin_new_game()
	if GameState.get_lumi_tier() != "Dormant":
		push_error("A new journey did not begin with dormant LUMI.")
		failures += 1
	if int(GameState.inventory.get("seeds", 0)) != 2 or int(GameState.inventory.get("water", 0)) != 2:
		push_error("New journey did not provide the expected seed and water supply.")
		failures += 1
	var tasks := MissionDirector.get_tasks("shadow_valley")
	if tasks.size() < 5:
		push_error("The regional board did not generate daily, weekly, and regional tasks.")
		failures += 1
	var seen_task_ids: Array[String] = []
	for task in tasks:
		if seen_task_ids.has(str(task.id)):
			push_error("The task generator emitted a duplicate task instance.")
			failures += 1
		seen_task_ids.append(str(task.id))
	if not MissionDirector.get_tasks("forgotten_forest").any(func(task): return str(task.get("target", "")) == "seeds"):
		push_error("The regional objective did not use the active region's resource.")
		failures += 1
	var first_daily_templates: Array[String] = []
	for task in tasks:
		if str(task.period) == "daily":
			first_daily_templates.append(str(task.template_id))
	var saved_board: Dictionary = GameState.task_boards["shadow_valley"]
	saved_board.day_cycle = int(saved_board.day_cycle) - 1
	GameState.task_boards["shadow_valley"] = saved_board
	var second_daily_templates: Array[String] = []
	for task in MissionDirector.get_tasks("shadow_valley"):
		if str(task.period) == "daily":
			second_daily_templates.append(str(task.template_id))
	for template_id in first_daily_templates:
		if second_daily_templates.has(template_id):
			push_error("The daily task rotation repeated a task from the previous day.")
			failures += 1
			break
	if not GameState.grant_credits(20, "smoke_once") or GameState.grant_credits(20, "smoke_once"):
		push_error("Unique credit transactions did not prevent duplicate rewards.")
		failures += 1
	if not GameState.purchase(15, {"seeds": 1}) or GameState.credit_balance != 5 or int(GameState.inventory.seeds) != 1:
		push_error("A valid shop transaction did not deduct credits and inventory together.")
		failures += 1
	if GameState.purchase(10, {"seeds": 2}) or GameState.credit_balance != 5 or int(GameState.inventory.seeds) != 1:
		push_error("An invalid shop transaction partially deducted its costs.")
		failures += 1
	var board: Dictionary = GameState.task_boards["shadow_valley"]
	var task_list: Array = board.tasks
	task_list.append({
		"id": "smoke_task_once", "template_id": "smoke_task", "period": "daily",
		"region_id": "shadow_valley", "category": "collect", "target": "smoke_item",
		"amount": 2, "progress": 0, "title": "Smoke task", "credits": 17, "completed": false
	})
	board.tasks = task_list
	GameState.task_boards["shadow_valley"] = board
	MissionDirector.record_event("shadow_valley", "collect", "smoke_item", 2)
	var earned_after_task := GameState.credit_balance
	MissionDirector.record_event("shadow_valley", "collect", "smoke_item", 2)
	if earned_after_task != 22 or GameState.credit_balance != earned_after_task:
		push_error("Task rewards were not granted once on completion.")
		failures += 1
	var river_tasks := MissionDirector.get_tasks("silent_river")
	if not river_tasks.any(func(task): return str(task.get("category", "")) == "water_restore"):
		push_error("Silent River did not receive its regional water-restoration task.")
		failures += 1
	GameState.record_river_restoration("silent_river", "smoke_channel")
	var river_balance := GameState.credit_balance
	GameState.record_river_restoration("silent_river", "smoke_channel")
	if GameState.get_progress("silent_river").river_channels.size() != 1 or GameState.credit_balance != river_balance:
		push_error("Water-channel restoration or its task reward was not idempotent.")
		failures += 1
	if not GameState.spend({"seeds": 1}):
		push_error("A valid seed cost was rejected.")
		failures += 1
	GameState.set_patch_stage("shadow_valley", "smoke_patch", "seeded")
	GameState.set_patch_stage("shadow_valley", "smoke_patch", "growing", int(Time.get_unix_time_from_system()))
	GameState.set_patch_stage("shadow_valley", "smoke_patch", "mature")
	if GameState.get_patch_stage("shadow_valley", "smoke_patch") != "mature":
		push_error("Mature restoration state was not recorded.")
		failures += 1
	var progress: Dictionary = GameState.get_progress("shadow_valley")
	progress.collected = 2
	GameState.record_discovery("shadow_valley", "smoke_landmark")
	var discovery_balance := GameState.credit_balance
	var seed_count_after_cache := int(GameState.inventory.seeds)
	GameState.record_discovery("shadow_valley", "smoke_landmark")
	if GameState.credit_balance != discovery_balance or int(GameState.inventory.seeds) != seed_count_after_cache:
		push_error("The surprise discovery cache could be claimed more than once.")
		failures += 1
	if not GameState.can_activate_heart("shadow_valley"):
		push_error("Heart prerequisites did not pass after gathering, growth, and discovery.")
		failures += 1
	if not GameState.activate_heart("shadow_valley"):
		push_error("World Heart did not activate after prerequisites passed.")
		failures += 1
	if not GameState.unlocked_regions.has("forgotten_forest"):
		push_error("Activating the first heart did not unlock the next region.")
		failures += 1
	if GameState.get_lumi_tier() != "Awakened":
		push_error("Awakening the first World Heart did not advance LUMI's appearance tier.")
		failures += 1
	GameState.inventory.crystal = 9
	GameState.save_game()
	var primary := FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
	if primary == null:
		push_error("Could not open isolated test save for recovery check.")
		failures += 1
	else:
		primary.store_string("broken-json")
		primary = null
		if not GameState.load_game():
			push_error("Save backup did not recover from a malformed main save.")
			failures += 1
		elif int(GameState.inventory.get("crystal", 0)) != 0:
			push_error("Backup did not restore its earlier inventory state.")
			failures += 1
	if failures == 0:
		print("PROGRESSION_SMOKE_OK: task rotation, credit ledger, shop costs, patch growth, heart unlock, LUMI tier, save recovery")
	else:
		print("PROGRESSION_SMOKE_FAILED: ", failures, " failure(s)")
	GameState.begin_new_game()
	get_tree().quit(0 if failures == 0 else 1)
