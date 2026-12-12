# Blender-to-Godot Pipeline

**Goal:** make original, readable, low-cost assets that suit the colorful dark-night / restored-sunlight direction and run on Intel integrated graphics.

## 1. Create and prepare in Blender

1. Start with a reusable scale rule: 1 Blender unit = 1 meter. Apply rotation/scale before export; keep object origins at a useful pivot (feet for characters, base/center for props).
2. Model with silhouette and gameplay readability first. Use modular temple/bridge pieces, shared materials, limited materials per object, and sensible polygon counts. Make a low-detail collision proxy separately.
3. UV unwrap mesh assets. Use trim sheets/tileable materials for architecture and terrain instead of unique large textures on every object. Keep texture color space correct: albedo as sRGB; normal/roughness/metallic as non-color data.
4. For LUMI, create a humanoid skeleton and a clean deformation topology. Keep the emissive core as a separate material/mesh region. Animate ordinary grounded locomotion: idle, walk, run, jump, land, interact, gather, restore and heart activation. Test feet contact and root motion before export.
5. Use a small test material and one test animation before building a full asset set. Save the `.blend` source beside exported assets in the project source-art location.

## 2. Export

- Prefer glTF 2.0 binary (`.glb`) for mesh, skeleton, animation, PBR materials, and embedded textures when convenient. Blender includes glTF export; no addon is required.
- Export only selected assets, apply transforms, include only needed cameras/lights/animations, and avoid embedding unnecessary high-resolution source textures.
- Keep a source `.blend` and a reproducible export. Do not hand-edit exported files as the source of truth.

## 3. Import and configure in Godot

1. Put source art and runtime assets in documented folders; Godot imports resources into its cache automatically. Never commit `.godot/` import cache.
2. Import the `.glb`, inspect scale/origin/materials/skeleton/animation tracks, and create a `.tscn` wrapper for collision, LOD, gameplay scripts, and interaction.
3. Use simplified collision shapes, not the render mesh, for moving bodies and broad static props. Disable shadows on small decorative foliage where it helps performance.
4. Use `StandardMaterial3D` and restrained emission for Compatibility renderer. Bloom/glow availability and visual result depend on renderer settings; verify the Compatibility output rather than assuming Forward+ parity.
5. Set texture import size/compression for target memory. Start 1K for props and 2K only for large hero surfaces; avoid unique 4K textures by default.
6. Use MultiMesh for repeated grass/flowers only after measuring culling and interaction needs; separate interactive plants from decorative instances.

## 4. Validation gate

For each asset: check normal direction, scale, pivot, material color space, skeleton rest pose, animation loop/contact, collision, import warnings, draw-call/shadow cost, and target-scene frame time. Keep the source `.blend`, exported `.glb`, and any license record together. If the source includes licensed textures/fonts/models, record their terms individually.

## 5. Suggested learning order

Make one stone prop, one modular bridge segment, one tree, then a LUMI graybox replacement. Avoid sculpt-heavy workflows and Cycles GPU rendering until hardware headroom is known. Blender's official requirements list 8 GB RAM / 2 GB VRAM minimum and OpenGL 4.3; the PC's integrated GPU may be below or near some requirements, so verify the actual GPU driver and use Eevee/low viewport samples. [Blender requirements](https://www.blender.org/download/requirements/).
