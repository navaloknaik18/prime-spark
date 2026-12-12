extends CanvasLayer

var objective_label: Label
var contract_label: Label
var inventory_label: Label
var message_label: Label
var progress_label: Label
var map_panel: PanelContainer
var inventory_panel: PanelContainer
var _message_timer := 0.0


func _ready() -> void:
	_build_hud()
	GameState.inventory_changed.connect(_update_inventory)
	GameState.progression_changed.connect(_update_objective)
	GameState.message_requested.connect(_show_message)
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
	inventory_panel = PanelContainer.new()
	inventory_panel.position = Vector2(22, 132)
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
	var hint := Label.new()
	hint.text = "WASD Move  ·  Mouse Look  ·  Space Jump  ·  Shift Run\nE Interact  ·  Q Light  ·  Tab Inventory  ·  M Regions\nB Build  ·  R Change Structure  ·  Left Click Place  ·  Esc Menu"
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


func _update_objective() -> void:
	if is_instance_valid(objective_label):
		objective_label.text = GameState.get_objective_text(GameState.active_region_id)
	if is_instance_valid(contract_label):
		contract_label.text = "Contract: " + MissionDirector.get_contract_text(GameState.active_region_id)
	if is_instance_valid(progress_label):
		var progress := GameState.get_progress(GameState.active_region_id)
		progress_label.text = "WORLD HEARTS  %d / %d     GROWN TREES  %d" % [GameState.get_restored_region_count(), RegionCatalog.REGIONS.size(), int(progress.restored)]
	if is_instance_valid(map_panel):
		for child in map_panel.get_child(0).get_children():
			if child is Button:
				var region_id: String = str(child.get_meta("region_id", ""))
				if not region_id.is_empty():
					child.disabled = not GameState.unlocked_regions.has(region_id)


func _toggle_inventory() -> void:
	inventory_panel.visible = not inventory_panel.visible
	map_panel.visible = false
	GameState.interface_open = inventory_panel.visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if inventory_panel.visible else Input.MOUSE_MODE_CAPTURED


func _toggle_map() -> void:
	map_panel.visible = not map_panel.visible
	inventory_panel.visible = false
	GameState.interface_open = map_panel.visible
	if map_panel.visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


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
