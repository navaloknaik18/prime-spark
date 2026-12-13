extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://assets/characters/kuren/scenes/KUREN.tscn") as PackedScene
	if packed == null:
		push_error("Could not load the KUREN gameplay scene.")
		quit(1)
		return
	var character := packed.instantiate()
	root.add_child(character)
	await process_frame
	var animation_player := character.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var skeleton := character.find_child("Skeleton3D", true, false) as Skeleton3D
	var mesh := character.find_child("MeshInstance3D", true, false) as MeshInstance3D
	if not character is CharacterBody3D or animation_player == null or skeleton == null or mesh == null:
		push_error("KUREN must import as a CharacterBody3D with a rig, mesh and AnimationPlayer.")
		print(character.get_tree_string_pretty())
		quit(1)
		return
	if skeleton.get_bone_count() < 16:
		push_error("KUREN's imported skeleton is missing expected humanoid bones.")
		quit(1)
		return
	var animations := animation_player.get_animation_list()
	for required in ["Idle", "Walk", "Run", "Jump", "Land", "Turn", "Look", "Sword_Hold"]:
		if not animations.has(required):
			push_error("Missing KUREN animation: %s" % required)
			quit(1)
			return
	if mesh.mesh == null or mesh.mesh.get_surface_count() == 0:
		push_error("KUREN must import visible 3D mesh surfaces.")
		quit(1)
		return
	print("KUREN_ASSET_OK bones=%d surfaces=%d animations=%s" % [skeleton.get_bone_count(), mesh.mesh.get_surface_count(), animations])
	quit(0)
