extends Node


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	GameState.begin_new_game()
	GameState.credit_balance = 100
	GameState.inventory.seeds = 5
	GameState.inventory.water = 3
	var region_scene: PackedScene = load("res://scenes/maps/shadow_valley.tscn")
	var region := region_scene.instantiate()
	get_tree().root.add_child(region)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var first: Dictionary = region.purchase_shop_item("small_tree", 30, {"seeds": 2, "water": 1}, [1.6, 3.4, 1.6])
	var failures := 0
	if not bool(first.get("success", false)):
		push_error("A valid shop purchase did not place: %s" % str(first.get("message", "unknown")))
		failures += 1
	var balance_after_first := GameState.credit_balance
	if GameState.credits_spent != 30 or int(GameState.inventory.seeds) != 3 or int(GameState.inventory.water) != 2:
		push_error("The successful purchase did not deduct its full credit and resource cost.")
		failures += 1
	var second: Dictionary = region.purchase_shop_item("small_tree", 30, {"seeds": 2, "water": 1}, [1.6, 3.4, 1.6])
	if bool(second.get("success", false)):
		push_error("The placement check allowed overlapping a previously placed restoration tree.")
		failures += 1
	if GameState.credit_balance != balance_after_first or GameState.credits_spent != 30 or int(GameState.inventory.seeds) != 3 or int(GameState.inventory.water) != 2:
		push_error("A rejected placement partially charged the player.")
		failures += 1
	if GameState.get_progress("shadow_valley").structures.size() != 1:
		push_error("The saved regional structure count does not match placed restoration assets.")
		failures += 1
	var undone: Dictionary = region.undo_last_structure()
	await get_tree().process_frame
	if undone.is_empty() or not GameState.get_progress("shadow_valley").structures.is_empty():
		push_error("Undo did not remove the last placed structure from the scene and save.")
		failures += 1
	if GameState.credit_balance != balance_after_first + 15 or int(GameState.inventory.seeds) != 4:
		push_error("Undo did not return half of the spent credits and materials.")
		failures += 1
	if not region.undo_last_structure().is_empty():
		push_error("Undo removed a structure when none remained.")
		failures += 1
	if failures == 0:
		print("SHOP_SMOKE_OK: valid purchase, placement checks, atomic costs, save state, half-refund undo")
	GameState.begin_new_game()
	get_tree().quit(0 if failures == 0 else 1)
