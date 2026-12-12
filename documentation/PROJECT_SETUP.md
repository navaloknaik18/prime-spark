# Project Setup Report

## Repository and engine

LIGHTBORN is a Godot 4.8 project using the built-in Compatibility renderer. It targets a 1280×720 logical viewport and has no third-party Godot addons. Open this directory in Godot 4.8 and run the configured main scene to play.

## Current implementation

The project contains the seven-region playable restoration journey described in [Playable build status](PLAYABLE_PROTOTYPE.md): LUMI's third-person controller and animated model, gathering, planting and tree growth, regional objectives, discoveries, World Hearts, unlocks, rotating contracts, simple building recipes, save recovery, and menu/HUD flows. The terrain uses lightweight generated meshes to keep the Compatibility renderer practical on integrated graphics.

## Runtime architecture

- Each region has its own scene and palette while reusing shared terrain, interaction, objective, restoration, and save systems.
- `RegionCatalog`, `MissionDirector`, and `GameState` are autoloads for shared region data, contracts, and persistent journey state.
- Resource costs and contracts are data-driven where their definitions are shared across regions.
- The original LUMI GLB is loaded at runtime. The Blender `.blend` source is excluded from Godot's import scan; editing the model requires Blender, but playing does not.

## Asset pipeline and licensing

Original character geometry is authored in Blender and exported as glTF binary (GLB). The game uses original generated geometry and project-owned assets; there are no downloaded asset packs. See [Blender/Godot pipeline](BLENDER_GODOT_PIPELINE.md), [asset licenses](ASSET_LICENSES.md), and [third-party notices](THIRD_PARTY.md) for details.

## Local verification

The project was opened through Godot 4.8's editor import path. Headless smoke tests loaded each region, checked the imported LUMI animation clips, started the main project, and exercised restoration costs, heart unlock progression, and save backup recovery. These are core smoke checks, not broad device/performance certification.
