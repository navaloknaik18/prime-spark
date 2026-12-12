"""Build LIGHTBORN's original stylized LUMI character and export a GLB."""

import bpy
import math
from pathlib import Path
from mathutils import Euler


ROOT = Path(__file__).resolve().parents[3]
BLEND_PATH = ROOT / "assets" / "characters" / "source" / "lumi.blend"
GLB_PATH = ROOT / "assets" / "characters" / "lumi.glb"


def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)


def material(name, color, metallic=0.0, roughness=0.7, emission=None, strength=0.0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1.0)
    shader.inputs["Metallic"].default_value = metallic
    shader.inputs["Roughness"].default_value = roughness
    if emission is not None:
        shader.inputs["Emission Color"].default_value = (*emission, 1.0)
        shader.inputs["Emission Strength"].default_value = strength
    return mat


MAT_ROBE = material("LUMI | deep indigo robe", (0.075, 0.13, 0.29), 0.12, 0.55)
MAT_CLOTH = material("LUMI | moon-silver cloth", (0.58, 0.74, 0.84), 0.06, 0.48)
MAT_SKIN = material("LUMI | warm porcelain", (0.94, 0.69, 0.57), 0.0, 0.68)
MAT_HAIR = material("LUMI | aurora hair", (0.12, 0.65, 0.82), 0.22, 0.3, (0.04, 0.42, 0.72), 0.45)
MAT_GOLD = material("LUMI | sun-gold details", (0.85, 0.54, 0.17), 0.62, 0.34)
MAT_CORE = material("LUMI | living light core", (0.35, 0.88, 1.0), 0.05, 0.22, (0.12, 0.78, 1.0), 3.5)
MAT_EYE = material("LUMI | deep blue eyes", (0.025, 0.09, 0.19), 0.16, 0.22)
MAT_CLOAK = material("LUMI | starlit mantle", (0.12, 0.31, 0.51), 0.24, 0.42)


def add_uv(name, loc, scale, mat, bone, segments=16, rings=10):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, radius=1.0, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    obj.data.materials.append(mat)
    for poly in obj.data.polygons:
        poly.use_smooth = True
    bind(obj, bone)
    return obj


def add_cylinder(name, loc, radius_top, radius_bottom, depth, mat, bone, vertices=12, rotation=None):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius_bottom, radius2=radius_top, depth=depth, location=loc)
    obj = bpy.context.object
    obj.name = name
    if rotation:
        obj.rotation_euler = rotation
    obj.data.materials.append(mat)
    for poly in obj.data.polygons:
        poly.use_smooth = True
    bind(obj, bone)
    return obj


def add_torus(name, loc, major_radius, minor_radius, mat, bone):
    bpy.ops.mesh.primitive_torus_add(major_segments=32, minor_segments=8, location=loc, major_radius=major_radius, minor_radius=minor_radius)
    obj = bpy.context.object
    obj.name = name
    obj.data.materials.append(mat)
    for poly in obj.data.polygons:
        poly.use_smooth = True
    bind(obj, bone)
    return obj


def bind(obj, bone_name):
    group = obj.vertex_groups.new(name=bone_name)
    if obj.data.vertices:
        group.add([vertex.index for vertex in obj.data.vertices], 1.0, "REPLACE")
    modifier = obj.modifiers.new("LUMI skeleton", "ARMATURE")
    modifier.object = ARMATURE
    obj.parent = ARMATURE


def build_rig():
    global ARMATURE
    data = bpy.data.armatures.new("LUMI skeleton")
    ARMATURE = bpy.data.objects.new("LUMI_Rig", data)
    bpy.context.collection.objects.link(ARMATURE)
    bpy.context.view_layer.objects.active = ARMATURE
    ARMATURE.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bones = {
        "root": ((0, 0, 0), (0, 0, 0.45), None),
        "pelvis": ((0, 0, 0.45), (0, 0, 0.85), "root"),
        "spine": ((0, 0, 0.75), (0, 0, 1.43), "pelvis"),
        "head": ((0, 0, 1.4), (0, 0, 1.92), "spine"),
        "upper_arm.L": ((0.3, 0, 1.28), (0.53, 0, 0.97), "spine"),
        "forearm.L": ((0.53, 0, 0.97), (0.58, -0.01, 0.68), "upper_arm.L"),
        "upper_arm.R": ((-0.3, 0, 1.28), (-0.53, 0, 0.97), "spine"),
        "forearm.R": ((-0.53, 0, 0.97), (-0.58, -0.01, 0.68), "upper_arm.R"),
        "thigh.L": ((0.16, 0, 0.55), (0.16, 0, 0.29), "pelvis"),
        "shin.L": ((0.16, 0, 0.29), (0.16, -0.02, 0.07), "thigh.L"),
        "thigh.R": ((-0.16, 0, 0.55), (-0.16, 0, 0.29), "pelvis"),
        "shin.R": ((-0.16, 0, 0.29), (-0.16, -0.02, 0.07), "thigh.R"),
    }
    for name, (head, tail, parent) in bones.items():
        bone = data.edit_bones.new(name)
        bone.head = head
        bone.tail = tail
        if parent:
            bone.parent = data.edit_bones[parent]
            bone.use_connect = bone.parent.tail == bone.head
    bpy.ops.object.mode_set(mode="OBJECT")
    ARMATURE.show_in_front = True
    return bones


def build_character():
    # Face, hair, and luminous core form a distinctive silhouette facing -Y.
    add_cylinder("Layered travelling robe", (0, 0, 0.73), 0.22, 0.44, 0.95, MAT_ROBE, "pelvis", 16)
    add_uv("Robe bodice", (0, 0, 1.15), (0.34, 0.25, 0.4), MAT_ROBE, "spine")
    add_torus("Gold waist cord", (0, 0, 0.45), 0.29, 0.035, MAT_GOLD, "pelvis")
    add_uv("Silver collar", (0, 0, 1.43), (0.36, 0.28, 0.12), MAT_CLOTH, "spine")
    add_uv("Porcelain face", (0, -0.015, 1.66), (0.225, 0.2, 0.27), MAT_SKIN, "head")
    add_uv("Aurora hair crown", (0, 0.01, 1.86), (0.25, 0.23, 0.17), MAT_HAIR, "head")
    for index in range(5):
        x = (index - 2) * 0.085
        z = 1.77 - (0.035 if index % 2 else 0.0)
        add_uv("Hair fringe %02d" % index, (x, -0.16, z), (0.075, 0.09, 0.14), MAT_HAIR, "head", 12, 8)
    for side in (-1, 1):
        add_uv("Eye %s" % side, (side * 0.084, -0.195, 1.67), (0.037, 0.025, 0.062), MAT_EYE, "head", 12, 8)
        add_uv("Eye light %s" % side, (side * 0.084 - 0.009, -0.218, 1.69), (0.012, 0.008, 0.016), MAT_CLOTH, "head", 10, 6)
        add_uv("Sleeve %s" % side, (side * 0.43, 0.005, 1.13), (0.15, 0.17, 0.29), MAT_CLOTH, "upper_arm.L" if side > 0 else "upper_arm.R")
        add_uv("Glove %s" % side, (side * 0.57, -0.01, 0.67), (0.095, 0.1, 0.11), MAT_SKIN, "forearm.L" if side > 0 else "forearm.R")
        add_uv("Boot %s" % side, (side * 0.16, -0.055, 0.065), (0.11, 0.2, 0.11), MAT_ROBE, "shin.L" if side > 0 else "shin.R")
        add_uv("Mantle clasp %s" % side, (side * 0.29, -0.16, 1.36), (0.07, 0.035, 0.07), MAT_GOLD, "spine", 12, 8)
        add_cylinder("Lower leg %s" % side, (side * 0.16, 0, 0.29), 0.09, 0.105, 0.35, MAT_ROBE, "shin.L" if side > 0 else "shin.R", 10)
        add_cylinder("Upper leg %s" % side, (side * 0.16, 0, 0.48), 0.12, 0.13, 0.3, MAT_CLOTH, "thigh.L" if side > 0 else "thigh.R", 10)
        add_cylinder("Forearm %s" % side, (side * 0.555, 0, 0.82), 0.07, 0.09, 0.28, MAT_CLOTH, "forearm.L" if side > 0 else "forearm.R", 10)
        add_cylinder("Upper arm %s" % side, (side * 0.415, 0, 1.12), 0.09, 0.12, 0.32, MAT_ROBE, "upper_arm.L" if side > 0 else "upper_arm.R", 10)
    # Short mantle hangs behind the shoulder blades without changing normal locomotion.
    add_uv("Starlit mantle", (0, 0.23, 0.96), (0.32, 0.13, 0.48), MAT_CLOAK, "spine")
    add_uv("Living light core", (0, -0.265, 1.22), (0.105, 0.045, 0.14), MAT_CORE, "spine", 16, 12)
    add_uv("Forehead crystal", (0, -0.207, 1.89), (0.05, 0.035, 0.075), MAT_GOLD, "head", 12, 8)
    # Small collar marks and hem trim give the robe readable crafted detail.
    add_torus("Hem stitching", (0, 0, 0.28), 0.365, 0.012, MAT_GOLD, "pelvis")


def animate(action_name, duration, poses):
    bpy.ops.object.select_all(action="DESELECT")
    ARMATURE.select_set(True)
    bpy.context.view_layer.objects.active = ARMATURE
    action = bpy.data.actions.new(action_name)
    ARMATURE.animation_data_create()
    ARMATURE.animation_data.action = action
    for frame, pose in poses:
        for bone_name, rotation in pose.items():
            bone = ARMATURE.pose.bones[bone_name]
            bone.rotation_mode = "XYZ"
            bone.rotation_euler = Euler(rotation, "XYZ")
            bone.keyframe_insert(data_path="rotation_euler", frame=frame, group=bone_name)
        ARMATURE.keyframe_insert(data_path="location", frame=frame, group="root")
        ARMATURE.location.z = 0.025 * math.sin(frame * math.pi / duration * 2.0) if action_name == "Idle" else 0.0
        ARMATURE.keyframe_insert(data_path="location", frame=frame, group="root")
    action.frame_range = (1, duration)
    if hasattr(action, "use_cyclic"):
        action.use_cyclic = action_name in ("Idle", "Walk", "Run")
    return action


def build_animations():
    zero = {name: (0, 0, 0) for name in ("upper_arm.L", "forearm.L", "upper_arm.R", "forearm.R", "thigh.L", "shin.L", "thigh.R", "shin.R", "spine")}
    animate("Idle", 48, [(1, zero), (24, {**zero, "spine": (0.015, 0, 0)}), (48, zero)])
    walk_a = {**zero, "upper_arm.L": (0.32, 0, 0), "upper_arm.R": (-0.32, 0, 0), "thigh.L": (-0.42, 0, 0), "thigh.R": (0.42, 0, 0), "spine": (0.025, 0, 0)}
    walk_b = {**zero, "upper_arm.L": (-0.32, 0, 0), "upper_arm.R": (0.32, 0, 0), "thigh.L": (0.42, 0, 0), "thigh.R": (-0.42, 0, 0), "spine": (-0.025, 0, 0)}
    animate("Walk", 24, [(1, walk_a), (13, walk_b), (25, walk_a)])
    run_a = {**zero, "upper_arm.L": (0.58, 0, 0), "upper_arm.R": (-0.58, 0, 0), "forearm.L": (-0.22, 0, 0), "forearm.R": (0.22, 0, 0), "thigh.L": (-0.68, 0, 0), "thigh.R": (0.68, 0, 0), "spine": (0.09, 0, 0)}
    run_b = {**zero, "upper_arm.L": (-0.58, 0, 0), "upper_arm.R": (0.58, 0, 0), "forearm.L": (0.22, 0, 0), "forearm.R": (-0.22, 0, 0), "thigh.L": (0.68, 0, 0), "thigh.R": (-0.68, 0, 0), "spine": (0.09, 0, 0)}
    animate("Run", 18, [(1, run_a), (10, run_b), (19, run_a)])
    jump_pose = {**zero, "upper_arm.L": (-0.9, 0, 0), "upper_arm.R": (-0.9, 0, 0), "thigh.L": (0.28, 0, 0), "thigh.R": (0.28, 0, 0), "spine": (-0.12, 0, 0)}
    animate("Jump", 16, [(1, zero), (6, jump_pose), (16, zero)])
    ARMATURE.animation_data.action = bpy.data.actions.get("Idle")


def export():
    BLEND_PATH.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(BLEND_PATH))
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(
        filepath=str(GLB_PATH),
        export_format="GLB",
        export_apply=True,
        export_animations=True,
        export_animation_mode="ACTIONS",
        export_skins=True,
        export_materials="EXPORT",
        export_yup=True,
        export_cameras=False,
        export_lights=False,
    )
    print("LIGHTBORN_LUMI_EXPORTED", GLB_PATH)


clear_scene()
build_rig()
build_character()
build_animations()
export()
