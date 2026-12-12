extends Node


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var failures := 0
	GameState.begin_new_game()
	if int(GameState.inventory.get("seeds", 0)) != 2 or int(GameState.inventory.get("water", 0)) != 2:
		push_error("New journey did not provide the expected seed and water supply.")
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
	if not GameState.can_activate_heart("shadow_valley"):
		push_error("Heart prerequisites did not pass after gathering, growth, and discovery.")
		failures += 1
	if not GameState.activate_heart("shadow_valley"):
		push_error("World Heart did not activate after prerequisites passed.")
		failures += 1
	if not GameState.unlocked_regions.has("forgotten_forest"):
		push_error("Activating the first heart did not unlock the next region.")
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
		print("PROGRESSION_SMOKE_OK: costs, patch state, heart unlock, save recovery")
	else:
		print("PROGRESSION_SMOKE_FAILED: ", failures, " failure(s)")
	GameState.begin_new_game()
	get_tree().quit(0 if failures == 0 else 1)
