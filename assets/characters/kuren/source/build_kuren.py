"""Build the original, game-ready LIGHTBORN character KUREN and export GLB.

Run with Blender 5.x in background mode. The model is a stylized, low-poly
prototype assembled from original meshes and procedural PBR materials; it is
not a photoreal sculpt. All geometry is rigged to a compact humanoid skeleton.
"""

from pathlib import Path
import math

import bpy
from mathutils import Vector


ROOT = next(p for p in Path(__file__).resolve().parents if (p / "project.godot").exists())
OUT = ROOT / "assets" / "characters" / "kuren"
BLEND = OUT / "source" / "KUREN.blend"
GLB = OUT / "models" / "KUREN.glb"
RIG = None
PARTS = []


def mat(name, color, metallic=0.0, roughness=0.7, emission=None, energy=0.0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value = (*color, 1)
    p.inputs["Metallic"].default_value = metallic
    p.inputs["Roughness"].default_value = roughness
    if emission:
        p.inputs["Emission Color"].default_value = (*emission, 1)
        p.inputs["Emission Strength"].default_value = energy
    return m


M = {
    "armor": mat("KUREN | lacquered obsidian armor", (0.018, 0.025, 0.045), 0.72, 0.3),
    "armor2": mat("KUREN | smoked iron edges", (0.095, 0.12, 0.16), 0.8, 0.27),
    "red": mat("KUREN | crimson woven silk", (0.38, 0.018, 0.042), 0.05, 0.62),
    "red_dark": mat("KUREN | oxblood cloth", (0.13, 0.008, 0.022), 0.12, 0.72),
    "red_glow": mat("KUREN | ember inlay", (0.55, 0.015, 0.035), 0.2, 0.32, (0.65, 0.012, 0.025), 1.4),
    "skin": mat("KUREN | warm skin", (0.63, 0.38, 0.28), 0.0, 0.76),
    "hair": mat("KUREN | raven hair", (0.012, 0.015, 0.025), 0.04, 0.42),
    "hair_glint": mat("KUREN | blue-black hair glints", (0.055, 0.07, 0.11), 0.12, 0.35),
    "gold": mat("KUREN | aged brass ornaments", (0.46, 0.25, 0.075), 0.72, 0.3),
    "eye": mat("KUREN | dark eyes", (0.025, 0.012, 0.012), 0.0, 0.25),
    "steel": mat("KUREN | katana steel", (0.45, 0.53, 0.61), 0.88, 0.2),
}


def bind(obj, bone):
    if bone:
        group = obj.vertex_groups.new(name=bone)
        group.add([v.index for v in obj.data.vertices], 1.0, "REPLACE")
        mod = obj.modifiers.new("KUREN humanoid skin", "ARMATURE")
        mod.object = RIG
        obj.parent = RIG
    PARTS.append(obj)
    return obj


def apply_transform(obj):
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    obj.select_set(False)


def ellipsoid(name, pos, size, material, bone, segments=14, rings=10):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, radius=1, location=pos)
    o = bpy.context.object
    o.name = name
    o.scale = size
    apply_transform(o)
    o.data.materials.append(material)
    for face in o.data.polygons:
        face.use_smooth = True
    return bind(o, bone)


def box(name, pos, size, material, bone, bevel=0.035, rotation=None):
    bpy.ops.mesh.primitive_cube_add(size=1, location=pos)
    o = bpy.context.object
    o.name = name
    o.dimensions = size
    if rotation:
        o.rotation_euler = rotation
    apply_transform(o)
    o.data.materials.append(material)
    if bevel:
        mod = o.modifiers.new("Soft forged edges", "BEVEL")
        mod.width = bevel
        mod.segments = 2
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier=mod.name)
        norm = o.modifiers.new("Weighted plate normals", "WEIGHTED_NORMAL")
        bpy.ops.object.modifier_apply(modifier=norm.name)
    return bind(o, bone)


def beam(name, start, end, width, depth, material, bone, bevel=0.015):
    a, b = Vector(start), Vector(end)
    middle = (a + b) * 0.5
    direction = b - a
    bpy.ops.mesh.primitive_cube_add(size=1, location=middle)
    o = bpy.context.object
    o.name = name
    o.dimensions = (width, depth, direction.length)
    o.rotation_mode = "QUATERNION"
    o.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(direction.normalized())
    apply_transform(o)
    o.data.materials.append(material)
    if bevel:
        mod = o.modifiers.new("Rounded forged edge", "BEVEL")
        mod.width = bevel
        mod.segments = 2
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return bind(o, bone)


def torus(name, pos, major, minor, material, bone):
    bpy.ops.mesh.primitive_torus_add(major_segments=24, minor_segments=8, location=pos, major_radius=major, minor_radius=minor)
    o = bpy.context.object
    o.name = name
    o.data.materials.append(material)
    for face in o.data.polygons:
        face.use_smooth = True
    return bind(o, bone)


def ribbon(name, points, width, material, bone):
    verts = []
    for i, point in enumerate(points):
        p = Vector(point)
        direction = Vector(points[min(i + 1, len(points) - 1)]) - Vector(points[max(0, i - 1)])
        side = direction.cross(Vector((0, 1, 0)))
        if side.length < 0.001:
            side = Vector((1, 0, 0))
        side.normalize()
        taper = 1.0 if i < len(points) - 1 else 0.38
        verts.extend([p - side * width * taper, p + side * width * taper])
    faces = [(i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2) for i in range(len(points) - 1)]
    mesh = bpy.data.meshes.new(name + " mesh")
    mesh.from_pydata(verts, [], faces)
    mesh.materials.append(material)
    o = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(o)
    return bind(o, bone)


def build_rig():
    global RIG
    data = bpy.data.armatures.new("KUREN animation skeleton")
    RIG = bpy.data.objects.new("KUREN_Rig", data)
    bpy.context.collection.objects.link(RIG)
    bpy.context.view_layer.objects.active = RIG
    RIG.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    spec = {
        "root": ((0, 0, 0), (0, 0, .42), None),
        "pelvis": ((0, 0, .42), (0, 0, .84), "root"),
        "spine": ((0, 0, .76), (0, 0, 1.38), "pelvis"),
        "neck": ((0, 0, 1.34), (0, 0, 1.52), "spine"),
        "head": ((0, 0, 1.48), (0, 0, 1.91), "neck"),
        "upper_arm.L": ((.23, 0, 1.3), (.46, 0, 1.05), "spine"),
        "forearm.L": ((.46, 0, 1.05), (.52, 0, .78), "upper_arm.L"),
        "hand.L": ((.52, 0, .78), (.53, -.02, .62), "forearm.L"),
        "upper_arm.R": ((-.23, 0, 1.3), (-.46, 0, 1.05), "spine"),
        "forearm.R": ((-.46, 0, 1.05), (-.52, 0, .78), "upper_arm.R"),
        "hand.R": ((-.52, 0, .78), (-.53, -.02, .62), "forearm.R"),
        "thigh.L": ((.13, 0, .55), (.14, 0, .3), "pelvis"),
        "shin.L": ((.14, 0, .3), (.14, 0, .1), "thigh.L"),
        "foot.L": ((.14, 0, .1), (.14, -.18, .07), "shin.L"),
        "thigh.R": ((-.13, 0, .55), (-.14, 0, .3), "pelvis"),
        "shin.R": ((-.14, 0, .3), (-.14, 0, .1), "thigh.R"),
        "foot.R": ((-.14, 0, .1), (-.14, -.18, .07), "shin.R"),
        "scarf_tail.L": ((.18, .13, 1.51), (.32, .44, 1.62), "spine"),
        "scarf_tip.L": ((.32, .44, 1.62), (.46, .76, 1.68), "scarf_tail.L"),
        "scarf_tail.R": ((-.18, .13, 1.51), (-.34, .42, 1.59), "spine"),
        "scarf_tip.R": ((-.34, .42, 1.59), (-.49, .75, 1.66), "scarf_tail.R"),
    }
    edit = {}
    for name, (head, tail, parent) in spec.items():
        b = data.edit_bones.new(name)
        b.head, b.tail = head, tail
        if parent:
            b.parent = edit[parent]
        edit[name] = b
    bpy.ops.object.mode_set(mode="OBJECT")
    RIG.show_in_front = True
    RIG.display_type = "WIRE"
    return spec


def build_body():
    # Lower body and hakama trousers.
    ellipsoid("Hakama | left leg", (.14, 0, .43), (.17, .18, .31), M["armor"], "thigh.L")
    ellipsoid("Hakama | right leg", (-.14, 0, .43), (.17, .18, .31), M["armor"], "thigh.R")
    ellipsoid("Shin wraps | left", (.14, 0, .2), (.105, .12, .22), M["red_dark"], "shin.L")
    ellipsoid("Shin wraps | right", (-.14, 0, .2), (.105, .12, .22), M["red_dark"], "shin.R")
    for s, side in ((1, "L"), (-1, "R")):
        box("Waraji boot " + side, (s*.14, -.045, .075), (.19, .34, .14), M["armor"], "foot."+side, .045)
        box("Boot toe guard " + side, (s*.14, -.19, .12), (.18, .09, .075), M["armor2"], "foot."+side, .025)
        for z in (.16, .26):
            beam("Scarlet boot cord " + side, (s*.045, -.115, z), (s*.235, -.115, z+.025), .025, .025, M["red"], "shin."+side, .006)
        # Hakama pleats and articulated shin guards.
        for dx in (-.08, 0, .08):
            beam("Hakama pleat " + side, (s*.14+dx, -.166, .33), (s*.14+dx*.7, -.16, .57), .018, .012, M["armor2"], "thigh."+side, .004)
        box("Shin plate " + side, (s*.14, -.115, .265), (.13, .045, .22), M["armor"], "shin."+side, .02)
        box("Shin plate red ridge " + side, (s*.14, -.143, .265), (.018, .014, .18), M["red"], "shin."+side, .006)

    # Torso base, overlapping chest lames, belt and skirt panels.
    ellipsoid("Padded black under-robe", (0, 0, 1.06), (.31, .20, .39), M["armor"], "spine")
    box("Left chest cuirass", (.105, -.166, 1.19), (.23, .075, .28), M["armor2"], "spine", .045, (0, -.16, -.06))
    box("Right chest cuirass", (-.105, -.166, 1.19), (.23, .075, .28), M["armor2"], "spine", .045, (0, .16, .06))
    for row, z in enumerate((1.29, 1.20, 1.11)):
        for s in (-1, 1):
            box("Chest lacing plate %d %d" % (row, s), (s*.12, -.212, z), (.19, .025, .035), M["armor"], "spine", .009)
            box("Crimson stitch %d %d" % (row, s), (s*.12, -.23, z), (.11, .009, .009), M["red"], "spine", .003)
    box("Cross-body sash", (-.035, -.236, 1.08), (.075, .022, .66), M["red_dark"], "spine", .015, (0, 0, -.22))
    box("Brass sash clasp", (.02, -.255, .92), (.12, .035, .11), M["gold"], "spine", .018)
    torus("Oxblood waist wrap", (0, 0, .79), .25, .055, M["red"], "pelvis")
    torus("Black segmented belt", (0, 0, .84), .245, .034, M["armor"], "pelvis")
    box("Belt buckle", (0, -.278, .84), (.15, .035, .12), M["gold"], "pelvis", .025)
    ellipsoid("Buckle | crimson enamel", (0, -.301, .84), (.037, .014, .037), M["red_glow"], "pelvis", 12, 8)
    for s in (-1, 1):
        # Four articulated red-edged sode plates per shoulder.
        for row in range(3):
            z = 1.39 - row*.095
            x = s*(.34 + row*.027)
            box("Sode plate %d %d" % (s, row), (x, -.012, z), (.22-row*.018, .24, .095), M["armor"], "upper_arm."+("L" if s > 0 else "R"), .03, (0, 0, -s*.12))
            box("Sode vermilion rim %d %d" % (s, row), (x, -.139, z-.027), (.15, .018, .018), M["red"], "upper_arm."+("L" if s > 0 else "R"), .005)
        # Long kusazuri tassets: black lames and separate red fabric tabs.
        side = "L" if s > 0 else "R"
        for col in range(2):
            x = s*(.12 + col*.1)
            box("Kusazuri lame %s %d" % (side, col), (x, -.168, .63), (.09, .035, .31), M["armor"], "pelvis", .018, (0, 0, s*.07))
            box("Kusazuri red edge %s %d" % (side, col), (x, -.19, .63), (.012, .012, .24), M["red"], "pelvis", .004)
    for i, x in enumerate((-.16, -.055, .055, .16)):
        box("Haidate front panel %d" % i, (x, -.218, .50), (.075, .035, .39), M["red_dark"] if i == 1 else M["armor"], "pelvis", .02, (0, 0, (i-1.5)*.035))
    box("Long crimson waist cloth", (0, -.244, .47), (.105, .032, .47), M["red"], "pelvis", .02, (0, 0, -.015))
    for z in (.54, .38):
        box("Waist-cloth embroidered bar", (0, -.265, z), (.067, .014, .016), M["gold"], "pelvis", .004)

    # Arms, articulated sleeves and lacquered kote gauntlets.
    for s, side in ((1, "L"), (-1, "R")):
        arm = "upper_arm."+side
        fore = "forearm."+side
        hand = "hand."+side
        ellipsoid("Black sleeve " + side, (s*.39, 0, 1.08), (.14, .15, .25), M["red_dark"], arm)
        ellipsoid("Forearm bracer " + side, (s*.50, -.018, .88), (.105, .105, .21), M["armor"], fore)
        for i in range(3):
            z = .78 + i*.09
            beam("Kote plate %s %d" % (side, i), (s*.41, -.086, z), (s*.58, -.086, z+.025), .045, .03, M["armor2"], fore, .009)
        beam("Forearm crimson binding " + side, (s*.42, -.105, .85), (s*.58, -.095, .91), .025, .02, M["red"], fore, .006)
        ellipsoid("Glove " + side, (s*.53, -.015, .67), (.095, .09, .11), M["armor"], hand)
        for finger in range(3):
            ellipsoid("Glove finger %s %d" % (side, finger), (s*(.48+finger*.045), -.04, .60), (.022, .035, .065), M["armor2"], hand, 10, 6)

    # Head, original face, tied topknot and flowing layered locks.
    ellipsoid("Neck", (0, 0, 1.48), (.115, .12, .15), M["skin"], "neck")
    ellipsoid("KUREN face", (0, -.015, 1.68), (.17, .145, .235), M["skin"], "head", 18, 12)
    for s in (-1, 1):
        ellipsoid("Ear %d" % s, (s*.165, -.008, 1.69), (.045, .055, .075), M["skin"], "head")
        ellipsoid("Eye socket %d" % s, (s*.064, -.148, 1.72), (.044, .018, .024), M["armor"], "head", 12, 8)
        ellipsoid("Eye %d" % s, (s*.064, -.163, 1.718), (.025, .012, .012), M["eye"], "head", 12, 8)
        beam("Brow %d" % s, (s*.025, -.16, 1.756), (s*.105, -.145, 1.766), .022, .015, M["hair"], "head", .005)
        beam("Side lock %d" % s, (s*.16, -.04, 1.84), (s*.12, -.03, 1.57), .075, .09, M["hair"], "head", .018)
    ellipsoid("Nose bridge", (0, -.158, 1.68), (.028, .027, .075), M["skin"], "head")
    beam("Mouth", (-.035, -.153, 1.615), (.035, -.153, 1.615), .035, .012, M["red_dark"], "head", .005)
    ellipsoid("Raven hair cap", (0, .005, 1.865), (.19, .18, .15), M["hair"], "head")
    ellipsoid("Topknot tie", (0, .05, 2.01), (.055, .055, .055), M["red"], "head")
    ellipsoid("Topknot bun", (0, .055, 2.105), (.09, .105, .16), M["hair"], "head")
    for i in range(7):
        x = (i-3)*.045
        beam("Wind-swept crown lock %02d" % i, (x, .05, 1.88), (x*.8, .18+(i%2)*.06, 2.02+(i%3)*.035), .055, .06, M["hair_glint"] if i%3 == 0 else M["hair"], "head", .016)
    for i in range(5):
        x = (i-2)*.055
        beam("Fringe %02d" % i, (x*.6, -.125, 1.91), (x, -.151, 1.70+(i%2)*.035), .04, .045, M["hair"], "head", .014)

    # Wrapped scarf collar and two separate tapered tails, ready for bone animation.
    torus("Layered crimson scarf collar", (0, 0, 1.47), .195, .09, M["red"], "spine")
    ribbon("Scarf tail | left", [(.11, .12, 1.53), (.19, .37, 1.62), (.31, .57, 1.66), (.39, .82, 1.69)], .075, M["red"], "scarf_tail.L")
    ribbon("Scarf tail | right", [(-.11, .13, 1.52), (-.23, .36, 1.59), (-.39, .60, 1.64), (-.47, .82, 1.67)], .065, M["red_dark"], "scarf_tail.R")
    # Distinct narrow red trim over each flying scarf end.
    ribbon("Scarf piping | left", [(.11, .11, 1.59), (.19, .36, 1.68), (.31, .56, 1.72), (.39, .80, 1.75)], .009, M["red_glow"], "scarf_tail.L")

    # Sheathed katana across the back, rigid with the torso. Blade is a separate steel mesh.
    beam("Katana lacquer sheath", (-.28, .17, .55), (.30, .17, 1.53), .075, .07, M["armor"], "spine", .018)
    beam("Katana red sheath seam", (-.29, .132, .58), (.285, .132, 1.50), .012, .01, M["red"], "spine", .004)
    beam("Katana steel glint", (-.24, .125, .61), (.26, .125, 1.48), .018, .012, M["steel"], "spine", .004)
    beam("Katana grip", (-.36, .15, .39), (-.25, .15, .58), .055, .055, M["red_dark"], "spine", .01)
    for i in range(5):
        t = i/5
        x = -.35 + .10*t
        z = .41 + .18*t
        beam("Katana grip wrap %d" % i, (x-.018, .115, z-.025), (x+.018, .115, z+.025), .062, .012, M["red"], "spine", .003)
    ellipsoid("Katana tsuba", (-.28, .14, .57), (.09, .035, .07), M["gold"], "spine")
    # Small ember talisman glows at the center of the breastplate.
    ellipsoid("Crimson ember crest", (0, -.253, 1.31), (.032, .012, .055), M["red_glow"], "spine", 12, 8)


def animate(name, end, poses, cyclic=False):
    action = bpy.data.actions.new(name)
    RIG.animation_data_create()
    RIG.animation_data.action = action
    for frame, pose in poses:
        for bone_name, rotation in pose.items():
            bone = RIG.pose.bones[bone_name]
            bone.rotation_mode = "XYZ"
            bone.rotation_euler = rotation
            bone.keyframe_insert(data_path="rotation_euler", frame=frame, group=bone_name)
    action.frame_range = (1, end)
    if hasattr(action, "use_cyclic"):
        action.use_cyclic = cyclic
    return action


def build_animations():
    arms = ("upper_arm.L", "forearm.L", "upper_arm.R", "forearm.R")
    legs = ("thigh.L", "shin.L", "thigh.R", "shin.R")
    base = {n: (0, 0, 0) for n in arms + legs + ("spine", "head", "scarf_tail.L", "scarf_tail.R")}
    animate("Idle", 48, [(1, base), (24, {**base, "spine": (.012, 0, 0), "head": (0, .015, 0), "scarf_tail.L": (.025, 0, .025), "scarf_tail.R": (-.02, 0, -.02)}), (48, base)], True)
    walk_a = {**base, "upper_arm.L": (.34, 0, 0), "upper_arm.R": (-.34, 0, 0), "thigh.L": (-.42, 0, 0), "thigh.R": (.42, 0, 0), "scarf_tail.L": (.1, 0, .09), "scarf_tail.R": (-.08, 0, -.08)}
    walk_b = {**base, "upper_arm.L": (-.34, 0, 0), "upper_arm.R": (.34, 0, 0), "thigh.L": (.42, 0, 0), "thigh.R": (-.42, 0, 0), "scarf_tail.L": (-.08, 0, -.08), "scarf_tail.R": (.1, 0, .09)}
    animate("Walk", 24, [(1, walk_a), (13, walk_b), (25, walk_a)], True)
    run_a = {**base, "upper_arm.L": (.58, 0, 0), "upper_arm.R": (-.58, 0, 0), "forearm.L": (-.2, 0, 0), "forearm.R": (.2, 0, 0), "thigh.L": (-.68, 0, 0), "thigh.R": (.68, 0, 0), "scarf_tail.L": (.22, 0, .16), "scarf_tail.R": (-.18, 0, -.15)}
    run_b = {**base, "upper_arm.L": (-.58, 0, 0), "upper_arm.R": (.58, 0, 0), "forearm.L": (.2, 0, 0), "forearm.R": (-.2, 0, 0), "thigh.L": (.68, 0, 0), "thigh.R": (-.68, 0, 0), "scarf_tail.L": (-.18, 0, -.14), "scarf_tail.R": (.22, 0, .16)}
    animate("Run", 18, [(1, run_a), (10, run_b), (19, run_a)], True)
    jump = {**base, "upper_arm.L": (-.55, 0, 0), "upper_arm.R": (-.55, 0, 0), "thigh.L": (.3, 0, 0), "thigh.R": (.3, 0, 0), "spine": (-.12, 0, 0)}
    animate("Jump", 18, [(1, base), (6, jump), (18, base)])
    land = {**base, "spine": (.18, 0, 0), "thigh.L": (-.18, 0, 0), "thigh.R": (-.18, 0, 0), "upper_arm.L": (.28, 0, 0), "upper_arm.R": (-.28, 0, 0)}
    animate("Land", 12, [(1, land), (12, base)])
    turn = {**base, "spine": (0, .32, 0), "head": (0, .24, 0)}
    animate("Turn", 16, [(1, base), (8, turn), (16, base)])
    look = {**base, "head": (.18, .18, 0)}
    animate("Look", 32, [(1, base), (12, look), (24, {**base, "head": (-.1, -.18, 0)}), (32, base)])
    sword = {**base, "upper_arm.L": (-.65, 0, -.48), "forearm.L": (-.34, 0, -.2), "upper_arm.R": (-.72, 0, .55), "forearm.R": (-.38, 0, .18), "spine": (.02, .08, 0)}
    animate("Sword_Hold", 36, [(1, sword), (36, sword)], True)
    RIG.animation_data.action = bpy.data.actions.get("Idle")


def combine_rigid_parts():
    """Join components that share one rigid bone to limit draw-call count."""
    groups = {}
    for part in PARTS:
        bone_name = part.vertex_groups[0].name if part.vertex_groups else "unweighted"
        groups.setdefault(bone_name, []).append(part)
    combined = []
    for bone_name, objects in groups.items():
        bpy.ops.object.select_all(action="DESELECT")
        for obj in objects:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = objects[0]
        if len(objects) > 1:
            bpy.ops.object.join()
        result = bpy.context.view_layer.objects.active
        result.name = "KUREN mesh | " + bone_name
        combined.append(result)
    PARTS[:] = combined


def export():
    for directory in (OUT/"models", OUT/"textures", OUT/"materials", OUT/"animations", OUT/"references", OUT/"scenes"):
        directory.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    RIG.select_set(True)
    for part in PARTS:
        part.select_set(True)
    bpy.context.view_layer.objects.active = RIG
    bpy.ops.wm.save_as_mainfile(filepath=str(BLEND))
    bpy.ops.object.select_all(action="DESELECT")
    RIG.select_set(True)
    for part in PARTS:
        part.select_set(True)
    bpy.context.view_layer.objects.active = RIG
    bpy.ops.export_scene.gltf(filepath=str(GLB), export_format="GLB", export_animations=True,
        export_animation_mode="ACTIONS", export_skins=True, export_materials="EXPORT",
        export_apply=True, export_yup=True, export_cameras=False, export_lights=False)
    print("KUREN_GLB_EXPORTED", GLB)


def main():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    build_rig()
    build_body()
    build_animations()
    combine_rigid_parts()
    export()


if __name__ == "__main__":
    main()
