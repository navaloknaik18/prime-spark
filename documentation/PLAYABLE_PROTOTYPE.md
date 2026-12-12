# LIGHTBORN playable build status

## Build state

LIGHTBORN is a complete, playable small game journey built with Godot 4.8. The game is a third-person exploration and restoration experience across seven regions. The visual direction is stylized and original; this is an indie-scale finished gameplay loop, not an AAA asset-production claim.

## Implemented

- Main menu with New Journey, Continue, region selection, LUMI profile, settings, and quit.
- Third-person movement, camera look, walking/running/jumping, and LUMI light ability.
- Original rigged LUMI model with Idle, Walk, Run, and Jump animation clips, authored in Blender and exported as GLB.
- Seven separate region scenes with distinct palettes, procedural low-cost shaped terrain, landmarks, regional resource objectives, pickups, discovery markers, restoration patches, and World Hearts.
- Planting and watering as separate interactions; growing trees persist with saved growth time and contribute to regional restoration.
- Region hearts unlock the next region. The seventh heart completes the journey while leaving regions explorable.
- Inventory, resource gathering, rotating side contracts, build recipes for a bridge and shelter, and saved building placements.
- Day/night color profile, nighttime stars and moon, returning wildlife, restoration color shifts, and a HUD showing objective, progress, resources, and controls.
- Versioned JSON save with temporary-write replacement, backup recovery, and migration from the previous save layout.
- Compatibility renderer for broad hardware support; no third-party Godot addons.

## Play

Open the project in Godot 4.8 and run it. Choose **New Journey** and use the controls listed on the main screen and in the README. The project uses the imported GLB at runtime and does not require Blender to launch.

## Verification completed

Using the bundled Godot 4.8 executable:

- Editor filesystem import and project initialization completed.
- All seven region scenes loaded and joined the expected runtime group.
- LUMI's GLB loaded and exposed the four expected animation clips.
- The normal main menu project started and ran headless without an engine error.
- Progression smoke test verified resource costs, saved patch stages, heart unlock progression, and recovery from a malformed primary save using the backup.

These checks validate project loading and core state flow; they are not a benchmark across different PCs or a substitute for a full manual playthrough of the entire seven-region journey.

## Scope and limitations

The game is playable from start to completion and saves progress. Landscapes and most regional set pieces are generated from low-poly shapes and shared gameplay systems. Contracts rotate from a small data-defined set. Building placement is intentionally simple. The project does not include authored voice acting, cinematic sequences, a full narrative campaign, extensive bespoke architecture per region, or a composed soundtrack. The Blender source is included for the original LUMI model; the generated GLB is sufficient for gameplay.
