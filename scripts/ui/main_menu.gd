extends Control


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_build_menu()


func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = Color(0.025, 0.035, 0.085)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(480, 520)
	center.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 16)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("margin_left", 36)
	stack.add_theme_constant_override("margin_right", 36)
	panel.add_child(stack)
	var title := Label.new()
	title.text = "LIGHTBORN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(0.84, 0.9, 1.0))
	stack.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "REBIRTH OF A DARK WORLD"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color(0.42, 0.7, 1.0))
	stack.add_child(subtitle)
	var status := Label.new()
	status.text = "Restore seven regions. Bring the sun back to a world that remembers."
	if GameState.is_journey_complete():
		status.text = "All seven World Hearts shine. The world remembers your light."
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_color_override("font_color", Color(0.72, 0.77, 0.88))
	stack.add_child(status)
	_add_button(stack, "New Journey", _start_new_game)
	var continue_button := _add_button(stack, "Continue", _continue_game)
	continue_button.disabled = not GameState.has_save()
	_add_button(stack, "Choose Region", _open_region_select)
	_add_button(stack, "Choose Character · %s" % ("KUREN" if GameState.selected_character_id == "kuren" else "LUMI"), _open_character_select)
	_add_button(stack, "LUMI Profile", _open_profile)
	_add_button(stack, "Settings", _open_settings)
	_add_button(stack, "Quit", func(): get_tree().quit())
	var footer := Label.new()
	footer.text = "A complete restoration journey  •  7 regions  •  WASD move  •  E interact"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 12)
	footer.add_theme_color_override("font_color", Color(0.5, 0.57, 0.7))
	stack.add_child(footer)


func _add_button(parent: VBoxContainer, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(300, 44)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(callback)
	parent.add_child(button)
	return button


func _start_new_game() -> void:
	if GameState.has_save():
		_confirm_new_game()
		return
	GameState.begin_new_game()
	_launch_region("shadow_valley")


func _confirm_new_game() -> void:
	_clear_modals()
	add_child(_make_backdrop())
	var center := CenterContainer.new()
	center.name = "NewGameModal"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 240)
	center.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 18)
	panel.add_child(stack)
	var warning := Label.new()
	warning.text = "Starting a new journey will replace the current saved journey."
	warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(warning)
	var replace := Button.new()
	replace.text = "Replace Save and Start"
	replace.pressed.connect(_start_confirmed_new_game)
	stack.add_child(replace)
	var cancel := Button.new()
	cancel.text = "Cancel"
	cancel.pressed.connect(_clear_modals)
	stack.add_child(cancel)


func _start_confirmed_new_game() -> void:
	_clear_modals()
	GameState.begin_new_game()
	_launch_region("shadow_valley")


func _continue_game() -> void:
	if not GameState.load_game():
		GameState.request_message("No saved journey found.")
		return
	var region_id := GameState.active_region_id
	if not GameState.unlocked_regions.has(region_id):
		region_id = "shadow_valley"
	_launch_region(region_id)


func _open_region_select() -> void:
	for child in get_children():
		if child.name == "RegionChooser":
			child.queue_free()
	var chooser := PanelContainer.new()
	chooser.name = "RegionChooser"
	chooser.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	chooser.position = Vector2(-170, -220)
	chooser.custom_minimum_size = Vector2(340, 440)
	add_child(chooser)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	chooser.add_child(list)
	var heading := Label.new()
	heading.text = "Regions"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	list.add_child(heading)
	for region in RegionCatalog.REGIONS:
		var button := Button.new()
		button.text = str(region.name)
		button.disabled = not GameState.unlocked_regions.has(str(region.id))
		button.pressed.connect(_launch_region.bind(str(region.id)))
		list.add_child(button)
	var back := Button.new()
	back.text = "Close"
	back.pressed.connect(chooser.queue_free)
	list.add_child(back)


func _open_profile() -> void:
	var restored_count := 0
	for region in RegionCatalog.REGIONS:
		if GameState.is_region_restored(str(region.id)):
			restored_count += 1
	var level := 1 + restored_count
	var body := "LUMI — a being formed from ancient light.\n\nRestoration rank: %d\nWorld Hearts awakened: %d / %d\nRegions reached: %d / %d\n\nLUMI restores living places by exploring, gathering, building, and kindling each region’s World Heart." % [level, restored_count, RegionCatalog.REGIONS.size(), GameState.unlocked_regions.size(), RegionCatalog.REGIONS.size()]
	_show_modal("LUMI", body)


func _open_character_select() -> void:
	_clear_modals()
	add_child(_make_backdrop())
	var center := CenterContainer.new()
	center.name = "CharacterSelectModal"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(440, 300)
	center.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 12)
	panel.add_child(stack)
	var heading := Label.new()
	heading.text = "CHOOSE YOUR WANDERER"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(heading)
	var lumi := Button.new()
	lumi.text = "LUMI — Living Light"
	lumi.pressed.connect(_select_character.bind("lumi"))
	stack.add_child(lumi)
	var kuren := Button.new()
	kuren.text = "KUREN — The Crimson Wanderer"
	kuren.pressed.connect(_select_character.bind("kuren"))
	stack.add_child(kuren)
	var note := Label.new()
	note.text = "Your choice applies to New Journey and Continue."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(note)
	var close := Button.new()
	close.text = "Close"
	close.pressed.connect(_clear_modals)
	stack.add_child(close)


func _select_character(character_id: String) -> void:
	GameState.selected_character_id = character_id if character_id in ["lumi", "kuren"] else "lumi"
	GameState.save_preferences()
	_clear_modals()
	get_tree().reload_current_scene()


func _open_settings() -> void:
	_clear_modals()
	var backdrop := _make_backdrop()
	add_child(backdrop)
	var center := CenterContainer.new()
	center.name = "SettingsModal"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(420, 300)
	center.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 14)
	panel.add_child(stack)
	var heading := Label.new()
	heading.text = "SETTINGS"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(heading)
	var sensitivity_label := Label.new()
	sensitivity_label.text = "Camera sensitivity"
	stack.add_child(sensitivity_label)
	var sensitivity := HSlider.new()
	sensitivity.min_value = 0.001
	sensitivity.max_value = 0.006
	sensitivity.step = 0.0001
	sensitivity.value = GameState.mouse_sensitivity
	sensitivity.value_changed.connect(_set_mouse_sensitivity)
	stack.add_child(sensitivity)
	var volume_label := Label.new()
	volume_label.text = "Master volume"
	stack.add_child(volume_label)
	var volume := HSlider.new()
	volume.min_value = 0.0
	volume.max_value = 1.0
	volume.step = 0.01
	volume.value = GameState.master_volume
	volume.value_changed.connect(_set_master_volume)
	stack.add_child(volume)
	var close := Button.new()
	close.text = "Close"
	close.pressed.connect(_clear_modals)
	stack.add_child(close)


func _show_modal(title_text: String, body_text: String) -> void:
	_clear_modals()
	add_child(_make_backdrop())
	var center := CenterContainer.new()
	center.name = "ProfileModal"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(500, 340)
	center.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 18)
	panel.add_child(stack)
	var heading := Label.new()
	heading.text = title_text
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 26)
	stack.add_child(heading)
	var body := Label.new()
	body.text = body_text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(440, 180)
	stack.add_child(body)
	var close := Button.new()
	close.text = "Close"
	close.pressed.connect(_clear_modals)
	stack.add_child(close)


func _make_backdrop() -> ColorRect:
	var backdrop := ColorRect.new()
	backdrop.name = "ModalBackdrop"
	backdrop.color = Color(0.01, 0.02, 0.05, 0.82)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return backdrop


func _clear_modals() -> void:
	for child in get_children():
		if child.name in ["ModalBackdrop", "ProfileModal", "SettingsModal", "NewGameModal", "CharacterSelectModal"]:
			child.queue_free()


func _set_mouse_sensitivity(value: float) -> void:
	GameState.mouse_sensitivity = value
	GameState.save_preferences()


func _set_master_volume(value: float) -> void:
	GameState.master_volume = value
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_volume_db(master_bus, linear_to_db(maxf(value, 0.001)))
	GameState.save_preferences()


func _launch_region(region_id: String) -> void:
	if not GameState.unlocked_regions.has(region_id):
		return
	GameState.set_active_region(region_id)
	get_tree().change_scene_to_file(RegionCatalog.get_region_scene(region_id))
