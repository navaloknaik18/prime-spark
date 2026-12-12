# Performance Strategy: Windows 11, Intel Integrated Graphics, 16 GB RAM

## Baseline and target

- Keep Godot Compatibility renderer and 1280×720 initial resolution.
- Use a small Shadow Valley play space first. Do not attempt a seamless seven-region world until streaming, memory, and frame-time evidence exists.
- Set a measured initial target of stable 30 FPS on the user's hardware, then raise it only if representative gameplay supports 60 FPS. The current prototype has not been benchmarked on representative hardware, so no frame-rate guarantee is claimed.
- Pin and test the current Godot 4.8 stable Compatibility build; renderer and GPU driver combinations should be measured on the actual PC. [Godot requirements](https://docs.godotengine.org/en/4.8/about/system_requirements.html).

## Main costs and controls

| Cost | First strategy | Measure before adding |
|---|---|---|
| Real-time shadows | One directional sun, short shadow distance, low shadow map settings, shadows on hero/major structures only | GPU frame time and visible shadow quality |
| Vegetation | Shared meshes/materials, distance culling, MultiMesh for non-interactive patches, density masks around player | Instance count, draw calls, frame time |
| Materials/textures | Reuse tileable materials; 1K prop / 2K hero surface ceiling initially; compress textures | VRAM/system memory and import footprint |
| Terrain/world | One compact zone; staged region loading; LOD or chunk simplification when needed | CPU/GPU frame time at far views |
| Lighting/fog | Small number of lights; avoid many overlapping real-time point shadows; use baked/static lighting where it improves cost and is compatible with dynamic restoration | Scene-specific GPU cost and bake iteration |
| Particles | Short-lived, low-count particles; test CPUParticles3D for Compatibility baseline | Particle count and frame time |
| Meshes | Low/medium poly, shared materials, LOD for major assets, simple collision proxies | Triangles, draw calls, collision complexity |
| Save/loading | Save compact region state, not generated mesh data; load only active region content | Load hitch and save size |

## Measurement loop

1. Record baseline FPS/frame time, memory, draw calls and active object counts in a fixed camera route at 1280×720.
2. Repeat after adding one art/system category; compare the same route, same weather, same view.
3. Profile CPU and GPU separately. Reduce the category causing the largest measured cost before broad quality changes.
4. Test a worst-case restored scene with vegetation, effects, structures, wildlife, and sun shadows active.
5. Recheck after Windows export; editor performance is not a substitute for a shipped build.

Use Godot's built-in monitors/profiler first. Do not add an optimization plugin before profiling.

## Limits

The exact Intel GPU model, driver, shared memory, and thermals are not in the project brief. Blender's stated minimum includes 8 GB RAM and a 2 GB VRAM/OpenGL 4.3 class GPU; integrated graphics vary substantially and may borrow system memory. Treat Blender sculpting, high-poly scenes, and GPU rendering as uncertain until checked locally. The project can still use Blender for low-poly modeling and baked/lightweight workflows. [Blender system requirements](https://www.blender.org/download/requirements/).
