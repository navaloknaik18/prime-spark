# Prime Spark Repository Audit

## Summary

Prime Spark is a Godot 4 project with a working third-person prototype. It is not yet an open-world production foundation: seven scene files feed one procedural region controller, and most visible content is built from primitive meshes at runtime. The core “player changes the world” restoration loop is present in a rough form and is worth extending.

## What exists

- Godot project configured for 1280×720 and the Compatibility renderer.
- Main menu, preferences, new journey, save/load, profile/settings surfaces.
- LUMI graybox controller with walking, running, jump, mouse camera, light toggle, interaction, and simple procedural limb swing.
- Seven region scene entry points and a shared data catalog.
- Pickups, one-cost restoration patches, landmark discovery, World Heart gating/unlock, simple contract rotation, and placeable bridge/shelter grayboxes.
- Region lighting, fog, palette variation, a basic day phase, and post-heart changes to plants/water/wildlife.
- JSON data for contracts and recipes. No production art imported.

## Findings

| Priority | Finding | Evidence / effect | Recommendation |
|---|---|---|---|
| High | README runtime status is stale | It says Godot could not be downloaded and runtime checks remain outstanding; later Godot 4.8 import and short runtime smoke checks succeeded after two parser fixes. | Update README when the next code milestone is approved. |
| High | “Seven maps” are currently seven entries over one shared generated layout | Each small `.tscn` assigns `region_id`; `region_controller.gd` builds the ground and most systems. Distinct content is only a small match block/palette. | Deliver Shadow Valley first; keep separate scenes but extract reusable systems and region data before adding six bespoke maps. |
| High | Asset folders and tests are placeholders | `assets/**` contain `.gitkeep`; `tests/` contains `.gitkeep`; no plugin addons are present. | Track each external asset in the license ledger; add targeted automated checks before expanding content. |
| Medium | Save structure is unversioned and writes directly to one JSON file | `GameState.save_game()` writes a payload without schema version or backup/atomic swap. | Add schema version and resilient migration/backup before relying on saves across releases. |
| Medium | Contracts are deterministic rotation, not dynamic mission generation | `MissionDirector` advances through a fixed JSON list and region offset. | Call these rotating contracts until varied generation, pacing, and repetition controls are implemented. |
| Medium | Restoration is a global regional toggle plus one-off local patch record | A completed patch is tracked, but region-level `refresh_restoration()` recolors all flora after heart activation; patch-specific growth stages are absent. | Add patch states (seeded → watered → growth stages) with persistent visual changes. |
| Medium | Construction is two fixed recipes and ray placement | `recipes.json` lists bridge and shelter; collision/placement checks and meaningful free placement constraints are minimal. | Add preview, collision/terrain validation, rotation/snapping options, and scene-based blueprints. |
| Low | Procedural repeated visuals and runtime material creation | Fast to iterate, but current primitive shapes, disabled tree shadows, and generated geometry are graybox content. | Keep graybox for gameplay validation; replace selectively with optimized original or licensed assets. |

## Verification record

After Godot 4.8 was made available locally in the preceding play-test, editor import and a short headless runtime launch completed without script errors after fixing the indentation error in `region_controller.gd` and the untyped saved array in `restoration_patch.gd`. A manual game launch reached the Shadow Valley HUD. Full progression, edge cases, export, and performance were not verified. The source fixes and generated `.uid` files are still uncommitted in the working tree.

## Immediate technical priorities

1. Preserve a reproducible engine version and update stale setup instructions.
2. Build one complete Shadow Valley slice with a seed-and-water growth loop and visible persistent tree stages.
3. Add versioned save data and focused tests for gathering, restoration, unlocks, and reload persistence.
4. Measure frame time and memory on the stated Intel integrated graphics; tune from measurements.
5. Add external plugins only after a separate Compatibility-renderer sample passes on this machine.

## Audit snapshot note

This report records the initial repository audit and its recommendations. Since that snapshot, the restoration stages, versioned saves, LUMI model, and core smoke checks listed in [Playable build status](PLAYABLE_PROTOTYPE.md) have been implemented. Its initial prototype findings should be read as historical observations; the current status and remaining scope are documented in the README and playable-build report.

## Current inspection: 2026-12-12

### Repository status

- Working directory: `outputs/LIGHTBORN`; Git branch: `main`; remote `origin`: `https://github.com/navaloknaik18/prime-spark.git`.
- The existing checkout has three prior commits, with `bb5b1e2` (`feat: complete seven-region restoration journey`) at the current branch head before the latest local economy/shop/doc changes.
- Existing work was retained. The active project configuration points to `scenes/main_menu/main_menu.tscn`; Godot 4.8 stable is bundled locally for development (excluded from Git), and the project uses the Compatibility renderer.
- Current source already contains seven map entry scenes, an original LUMI rig/GLB and Blender source, task and recipe data, versioned save logic, and focused smoke test scenes. It is a small stylized indie game, not a realistic AAA world.

### Current implementation report

The current code adds a saved credit ledger, curated rotating regional/daily/weekly task instances, one-time discovery caches, an economy HUD/task board, data-driven restoration-shop costs, terrain/overlap validation, supported build undo with partial refunds, a Silent River restoration activity, and heart-driven LUMI light tiers. The editor import and smoke suite now passes after adding two explicit GDScript type annotations uncovered by the test run. See [Test Report](TEST_REPORT.md) for the evidence and the acceptance items still requiring manual verification.

### Remaining V1 gaps

- Full manual testing of the menu, camera collision, movement across each region, placement UX, and visible sunlight/water/tree transitions.
- A save/load round trip that rebuilds placed objects and proves every required field survives a process restart.
- Distinct persistent grass/flower restoration content, richer water mechanisms, bespoke regional routes/architecture, and authored interaction animations.
- Fresh Windows export/launch and measurements on the specified Intel integrated graphics. No FPS or memory certification has been made.
- Original audio, more detailed terrain/architecture, wildlife behavior, cinematic effects, and polished accessibility/settings remain future production work.

### Plugins and tools recommendation

Keep the current project dependency-free. Use Godot built-ins and the current camera/terrain systems for V1; create a small, separate sample before adopting any plugin. Terrain3D 1.1.0-stable now lists Godot 4.5–4.8+, but its native extension and integration complexity are unnecessary for the current compact zones. Gaea 2.0 is early development; Dialogic 2 is alpha and only useful once authored dialogue is scheduled; Beehave is not needed for simple wildlife and stable Godot support is unclear. Phantom Camera has overlapping camera behavior with existing code and states an AI/LLM restriction in its repository README, so do not adopt it for this work. See [Plugin Registry](PLUGIN_REGISTRY.md) for checked sources and status.

### Asset strategy and implementation phases

Keep the original LUMI model, script-generated geometry, and Compatibility-safe materials. When Shadow Valley art is improved, add a small number of original Blender models and carefully selected CC0 surfaces only after recording asset IDs/license copies. Build V1 in testable slices: (1) save/task/economy and main menu reliability, (2) Shadow Valley visual and traversal pass, (3) persistent nature/water/construction pass, (4) manual QA and Windows export, then (5) profile and tune on target hardware before broadening the bespoke regions.

**Complexity:** The current gameplay systems are moderate in code complexity and are verified at smoke-test level. Completing the remaining requested visual, animation, audio, QA, and target-hardware requirements is high complexity and requires substantial authored content and manual playtesting; the acceptance checklist is not currently all-green.
