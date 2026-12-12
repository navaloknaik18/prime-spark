# LIGHTBORN playable build status

## Build state

LIGHTBORN is a complete, playable small game journey built with Godot 4.8. The game is a third-person exploration and restoration experience across seven regions. The visual direction is stylized and original; this is an indie-scale finished gameplay loop, not an AAA asset-production claim.

## Implemented

- Main menu with New Journey, Continue, region selection, LUMI profile, settings, and quit.
- Third-person movement, camera look, walking/running/jumping, and LUMI light ability.
- Original rigged LUMI model with Idle, Walk, Run, and Jump animation clips, authored in Blender and exported as GLB.
- Heart-driven Dormant, Awakened, Radiant, and Luminary progression tiers; the core light strengthens and low-count emissive motes appear in advanced tiers.
- Seven separate region scenes with distinct palettes, procedural low-cost shaped terrain, landmarks, regional resource objectives, pickups, discovery markers, restoration patches, and World Hearts.
- Planting and watering as separate interactions; growing trees persist with saved growth time and contribute to regional restoration.
- Region hearts unlock the next region. The seventh heart completes the journey while leaving regions explorable.
- Inventory, resource gathering, rotating side contracts, build recipes for a bridge and shelter, and saved building placements.
- Versioned credit ledger with lifetime earned/spent totals and idempotent unique reward transactions.
- Data-driven regional daily tasks, weekly challenges, a changing regional objective, recent-template rotation history, and one-time seed caches from new discoveries.
- Silent River channel restoration with a regional water task and visible water-material recovery.
- Task board (`T`) showing progress/rewards and a restoration shop (`O`) for trees, flower gardens, bridges, houses, river markers, and sunlight beacons.
- Shop validates credits and materials together, samples the region terrain for placement, rejects blocked/overlapping locations, and saves placed items and rotation.
- Build mode has a translucent green/red collision preview; `F` rotates the selected preview, `R` selects the recipe, and left click attempts placement.
- Day/night color profile, nighttime stars and moon, returning wildlife, restoration color shifts, and a HUD showing objective, progress, resources, and controls.
- Versioned JSON save with temporary-write replacement, backup recovery, and migration from the previous save layout.
- Compatibility renderer for broad hardware support; Windows selects ANGLE to avoid the reproduced native Intel OpenGL crash; no third-party Godot addons.

## Play

Open the project in Godot 4.8 and run it. Choose **New Journey** and use the controls listed on the main screen and in the README. The project uses the imported GLB at runtime and does not require Blender to launch.

## Verification completed

Using the bundled Godot 4.8 executable:

- Editor filesystem import and project initialization completed.
- All seven region scenes loaded and joined the expected runtime group.
- LUMI's GLB loaded and exposed the four expected animation clips.
- The normal main menu project started and ran headless without an engine error.
- Progression smoke test verified task generation and rotation, credit idempotency, atomic purchase costs, surprise-cache idempotency, water restoration, LUMI tier progression, saved patch stages, heart unlock progression, and recovery from a malformed primary save using the backup.
- Shop smoke test verified terrain placement, saved structures, overlap rejection, and no charge on a rejected placement.
- Native Intel OpenGL crashed during desktop startup on this machine. The game opened with the `opengl3_angle` driver; the project now selects that driver on Windows while keeping the Compatibility renderer.

These checks validate project loading and core state flow; they are not a benchmark across different PCs or a substitute for a full manual playthrough of the entire seven-region journey.

## Scope and limitations

The game is playable from start to completion and saves progress. Landscapes and most regional set pieces are generated from low-poly shapes and shared gameplay systems. The new task templates vary the activity and targets but do not perform machine-learning-based generation. The shop and build preview use simple footprints rather than production snapping tools. The project does not include authored voice acting, cinematic sequences, extensive bespoke architecture per region, realistic AAA materials, or a composed soundtrack. The Blender source is included for the original LUMI model; the generated GLB is sufficient for gameplay.
