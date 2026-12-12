extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://assets/characters/lumi.glb")
	if packed == null:
		push_error("Could not import the original LUMI GLB.")
		quit(1)
		return
	var character := packed.instantiate()
	root.add_child(character)
	await process_frame
	var animation_player := character.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if animation_player == null:
		push_error("Imported LUMI has no AnimationPlayer.")
		print(character.get_tree_string_pretty())
		quit(1)
		return
	print(character.get_tree_string_pretty())
	print("ANIMATION_PLAYER_PATH ", animation_player.get_path())
	var animations := animation_player.get_animation_list()
	for required in ["Idle", "Walk", "Run", "Jump"]:
		if not animations.has(required):
			push_error("Missing LUMI animation: %s" % required)
			quit(1)
			return
	print("LUMI_ASSET_OK ", animations)
	quit(0)
