extends CanvasLayer

var objective_label: Label
var contract_label: Label
var task_label: Label
var inventory_label: Label
var message_label: Label
var progress_label: Label
var credit_label: Label
var lumi_tier_label: Label
var map_panel: PanelContainer
var inventory_panel: PanelContainer
var task_panel: PanelContainer
var shop_panel: PanelContainer
var _message_timer := 0.0


func _ready() -> void:
	_build_hud()
	GameState.inventory_changed.connect(_update_inventory)
	GameState.progression_changed.connect(_update_objective)
	GameState.message_requested.connect(_show_message)
	MissionDirector.task_board_changed.connect(_on_task_board_changed)
	_update_inventory()
	_update_objective()


func _process(delta: float) -> void:
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0 and is_instance_valid(message_label):
			message_label.text = ""


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo:
		return
	if event.is_action_pressed("open_world_map"):
		_toggle_map()
	elif event.is_action_pressed("open_inventory"):
		_toggle_inventory()
	elif event is InputEventKey and event.keycode == KEY_T and event.pressed and not event.echo:
		_toggle_task_board()
	elif event is InputEventKey and event.keycode == KEY_O and event.pressed and not event.echo:
		_toggle_shop()
	elif event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed and not event.echo:
		GameState.interface_open = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")


func _build_hud() -> void:
	var info_panel := PanelContainer.new()
	info_panel.position = Vector2(22, 20)
	info_panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(info_panel)
	var info := VBoxContainer.new()
	info_panel.add_child(info)
	var region := RegionCatalog.get_region(GameState.active_region_id)
	var region_label := Label.new()
	region_label.text = str(region.name).to_upper()
	region_label.add_theme_font_size_override("font_size", 16)
	region_label.add_theme_color_override("font_color", Color(0.65, 0.87, 1.0))
	info.add_child(region_label)
	progress_label = Label.new()
	progress_label.add_theme_font_size_override("font_size", 12)
	progress_label.add_theme_color_override("font_color", Color(0.77, 0.83, 0.94))
	info.add_child(progress_label)
	credit_label = Label.new()
	credit_label.add_theme_font_size_override("font_size", 13)
	credit_label.add_theme_color_override("font_color", Color(0.98, 0.83, 0.46))
	info.add_child(credit_label)
	lumi_tier_label = Label.new()
	lumi_tier_label.add_theme_font_size_override("font_size", 12)
	lumi_tier_label.add_theme_color_override("font_color", Color(0.61, 0.88, 1.0))
	info.add_child(lumi_tier_label)
	objective_label = Label.new()
	objective_label.custom_minimum_size = Vector2(310, 42)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.add_theme_font_size_override("font_size", 15)
	info.add_child(objective_label)
	contract_label = Label.new()
	contract_label.custom_minimum_size = Vector2(290, 38)
	contract_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contract_label.add_theme_font_size_override("font_size", 13)
	info.add_child(contract_label)
	task_label = Label.new()
	task_label.custom_minimum_size = Vector2(300, 40)
	task_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	task_label.add_theme_font_size_override("font_size", 12)
	task_label.add_theme_color_override("font_color", Color(0.95, 0.83, 0.58))
	info.add_child(task_label)
	inventory_panel = PanelContainer.new()
	inventory_panel.position = Vector2(22, 250)
	inventory_panel.visible = false
	inventory_panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(inventory_panel)
	inventory_label = Label.new()
	inventory_label.custom_minimum_size = Vector2(260, 180)
	inventory_panel.add_child(inventory_label)
	map_panel = PanelContainer.new()
	map_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	map_panel.position = Vector2(-300, -210)
	map_panel.custom_minimum_size = Vector2(270, 420)
	map_panel.visible = false
	map_panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(map_panel)
	var map_list := VBoxContainer.new()
	map_panel.add_child(map_list)
	var map_heading := Label.new()
	map_heading.text = "WORLD REGIONS"
	map_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	map_heading.add_theme_color_override("font_color", Color(0.65, 0.87, 1.0))
	map_list.add_child(map_heading)
	for region_data in RegionCatalog.REGIONS:
		var button := Button.new()
		button.text = str(region_data.name)
		button.disabled = not GameState.unlocked_regions.has(str(region_data.id))
		button.set_meta("region_id", str(region_data.id))
		button.pressed.connect(_travel_to_region.bind(str(region_data.id)))
		map_list.add_child(button)
	var close_map := Button.new()
	close_map.text = "Close [M]"
	close_map.pressed.connect(_toggle_map)
	map_list.add_child(close_map)
	task_panel = PanelContainer.new()
	task_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	task_panel.position = Vector2(-230, -220)
	task_panel.custom_minimum_size = Vector2(460, 440)
	task_panel.visible = false
	task_panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(task_panel)
	shop_panel = PanelContainer.new()
	shop_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	shop_panel.position = Vector2(-240, -250)
	shop_panel.custom_minimum_size = Vector2(480, 500)
	shop_panel.visible = false
	shop_panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(shop_panel)
	_build_task_board()
	_build_shop()
	var hint := Label.new()
	hint.text = "WASD Move  ·  Mouse Look  ·  Space Jump  ·  Shift Run\nE Interact  ·  Q Light  ·  Tab Inventory  ·  M Regions\nT Tasks  ·  O Shop  ·  B Build  ·  R Select  ·  F Rotate  ·  Z Undo  ·  Esc Menu"
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	hint.position = Vector2(22, -82)
	hint.add_theme_font_size_override("font_size", 12)
	add_child(hint)
	message_label = Label.new()
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	message_label.offset_top = -126
	message_label.offset_bottom = -90
	message_label.add_theme_font_size_override("font_size", 18)
	message_label.add_theme_color_override("font_color", Color(0.78, 0.94, 1.0))
	add_child(message_label)
	var reticle := Label.new()
	reticle.text = "+"
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	reticle.position = Vector2(-7, -13)
	reticle.add_theme_font_size_override("font_size", 18)
	reticle.add_theme_color_override("font_color", Color(0.75, 0.92, 1.0, 0.8))
	add_child(reticle)


func _update_inventory() -> void:
	if not is_instance_valid(inventory_label):
		return
	var lines := PackedStringArray(["INVENTORY"])
	for resource_id in ["seeds", "water", "wood", "stone", "bricks", "metal", "energy", "sunlight", "crystal"]:
		lines.append("%s: %d" % [str(resource_id).capitalize(), int(GameState.inventory.get(resource_id, 0))])
	inventory_label.text = "\n".join(lines)
	_update_credits()


func _update_credits() -> void:
	if is_instance_valid(credit_label):
		credit_label.text = "CREDITS  %d   ·   Earned %d   ·   Spent %d" % [GameState.credit_balance, GameState.credits_earned, GameState.credits_spent]
	if is_instance_valid(lumi_tier_label):
		var character_name := "KUREN" if GameState.selected_character_id == "kuren" else "LUMI"
		lumi_tier_label.text = "%s  ·  %s" % [character_name, GameState.get_lumi_tier()]


func _update_objective() -> void:
	if is_instance_valid(objective_label):
		objective_label.text = GameState.get_objective_text(GameState.active_region_id)
	if is_instance_valid(contract_label):
		contract_label.text = "Contract: " + MissionDirector.get_contract_text(GameState.active_region_id)
	if is_instance_valid(task_label):
		task_label.text = "Task: " + MissionDirector.get_task_text(GameState.active_region_id)
	if is_instance_valid(progress_label):
		var progress := GameState.get_progress(GameState.active_region_id)
		progress_label.text = "WORLD HEARTS  %d / %d     GROWN TREES  %d" % [GameState.get_restored_region_count(), RegionCatalog.REGIONS.size(), int(progress.restored)]
	_update_credits()
	_update_shop_balance()
	if is_instance_valid(task_panel) and task_panel.visible:
		_refresh_task_board()
	if is_instance_valid(map_panel):
		for child in map_panel.get_child(0).get_children():
			if child is Button:
				var region_id: String = str(child.get_meta("region_id", ""))
				if not region_id.is_empty():
					child.disabled = not GameState.unlocked_regions.has(region_id)


func _toggle_inventory() -> void:
	inventory_panel.visible = not inventory_panel.visible
	_close_other_panels(inventory_panel)
	_set_interface(inventory_panel.visible)


func _toggle_map() -> void:
	map_panel.visible = not map_panel.visible
	_close_other_panels(map_panel)
	_set_interface(map_panel.visible)


func _toggle_task_board() -> void:
	task_panel.visible = not task_panel.visible
	_close_other_panels(task_panel)
	if task_panel.visible:
		_refresh_task_board()
	_set_interface(task_panel.visible)


func _toggle_shop() -> void:
	shop_panel.visible = not shop_panel.visible
	_close_other_panels(shop_panel)
	_set_interface(shop_panel.visible)


func _close_other_panels(keep_open: Control) -> void:
	for panel in [map_panel, inventory_panel, task_panel, shop_panel]:
		if panel != keep_open:
			panel.visible = false


func _set_interface(open: bool) -> void:
	GameState.interface_open = open
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED


func _build_task_board() -> void:
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	task_panel.add_child(stack)
	var heading := Label.new()
	heading.text = "RESTORATION TASKS"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 20)
	heading.add_theme_color_override("font_color", Color(0.72, 0.9, 1.0))
	stack.add_child(heading)
	var hint := Label.new()
	hint.text = "Complete tasks to earn credits. Tasks refresh by region and time period."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(hint)
	var list := VBoxContainer.new()
	list.name = "TaskList"
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(list)
	var close_button := Button.new()
	close_button.text = "Close [T]"
	close_button.pressed.connect(_toggle_task_board)
	stack.add_child(close_button)
	_refresh_task_board()


func _refresh_task_board() -> void:
	if not is_instance_valid(task_panel):
		return
	var list := task_panel.find_child("TaskList", true, false) as VBoxContainer
	if not is_instance_valid(list):
		return
	for child in list.get_children():
		child.queue_free()
	for task in MissionDirector.get_tasks(GameState.active_region_id):
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _panel_style())
		var text := Label.new()
		var status := "COMPLETE" if bool(task.completed) else "%d / %d" % [int(task.progress), int(task.amount)]
		text.text = "%s  ·  %s\n%s\nReward: %d credits" % [str(task.period).to_upper(), status, str(task.title), int(task.credits)]
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(text)
		list.add_child(card)


func _build_shop() -> void:
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 9)
	shop_panel.add_child(stack)
	var heading := Label.new()
	heading.text = "RESTORATION & BUILD SHOP"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 19)
	heading.add_theme_color_override("font_color", Color(0.98, 0.83, 0.46))
	stack.add_child(heading)
	var placement_note := Label.new()
	var character_name := "KUREN" if GameState.selected_character_id == "kuren" else "LUMI"
	placement_note.text = "Purchased objects are placed on nearby clear ground in front of %s." % character_name
	placement_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(placement_note)
	var balance := Label.new()
	balance.name = "ShopBalance"
	stack.add_child(balance)
	var shop_items: Array[Dictionary] = []
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/recipes/restoration_shop.json"))
	if parsed is Array:
		for item in parsed:
			if item is Dictionary:
				shop_items.append(item)
	for item in shop_items:
		var button := Button.new()
		var region_note := ""
		if item.has("region") and str(item.region) != GameState.active_region_id:
			region_note = "  ·  %s only" % str(item.region).replace("_", " ").capitalize()
			button.disabled = true
		button.text = "%s   ·   %d credits + %s%s" % [str(item.name), int(item.credits), _format_cost(item.resources), region_note]
		button.custom_minimum_size = Vector2(420, 42)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.pressed.connect(_purchase_shop_item.bind(item))
		stack.add_child(button)
	var close_button := Button.new()
	close_button.text = "Close [O]"
	close_button.pressed.connect(_toggle_shop)
	stack.add_child(close_button)
	_update_shop_balance()


func _update_shop_balance() -> void:
	if not is_instance_valid(shop_panel):
		return
	var balance := shop_panel.find_child("ShopBalance", true, false) as Label
	if is_instance_valid(balance):
		balance.text = "Available: %d credits  ·  Lifetime earned: %d" % [GameState.credit_balance, GameState.credits_earned]


func _purchase_shop_item(item: Dictionary) -> void:
	var region := get_tree().get_first_node_in_group("region_root")
	if region == null or not region.has_method("purchase_shop_item"):
		GameState.request_message("The restoration shop is unavailable here.")
		return
	var result: Dictionary = region.purchase_shop_item(str(item.id), int(item.credits), item.resources, item.footprint)
	if bool(result.get("success", false)):
		GameState.request_message("Restored %s. The world remembers." % str(item.name))
	else:
		GameState.request_message(str(result.get("message", "This restoration cannot be placed here.")))
	_update_shop_balance()
	_update_inventory()


func _format_cost(cost: Dictionary) -> String:
	var parts := PackedStringArray()
	for resource_id in cost:
		parts.append("%d %s" % [int(cost[resource_id]), str(resource_id)])
	return ", ".join(parts)


func _on_task_board_changed(region_id: String) -> void:
	if region_id == GameState.active_region_id:
		_update_objective()


func _travel_to_region(region_id: String) -> void:
	if not GameState.unlocked_regions.has(region_id):
		return
	GameState.interface_open = false
	GameState.set_active_region(region_id)
	get_tree().change_scene_to_file(RegionCatalog.get_region_scene(region_id))


func _show_message(message: String) -> void:
	message_label.text = message
	_message_timer = 3.0


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.045, 0.09, 0.86)
	style.border_color = Color(0.25, 0.62, 0.82, 0.72)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	return style
