# LIGHTBORN — Rebirth of a Dark World

LIGHTBORN is an original, single-player third-person exploration and world-restoration game built with Godot 4.8. Travel with LUMI across seven connected regions, gather natural materials, bring abandoned places back to life, and awaken each World Heart.

## Play the game

1. Install [Godot 4.8](https://godotengine.org/download/) for Windows, Linux, or macOS.
2. Open this folder in Godot and press **F6/F5** (or the Play button) to run the project.
3. Select **New Journey**. Progress is stored in Godot's per-user data folder; Continue resumes the saved journey.

The project uses Godot's built-in Compatibility renderer and has no third-party Godot plugins. The runtime uses the included GLB character; Blender is only needed to edit or regenerate the original character source.

## Restoration journey

Every region has a resource objective, discoverable landmark, restoration patches, and a World Heart. Gather seeds and water to plant and grow trees, restore a patch, and meet the heart's resource requirement. Awakening hearts unlocks the regions in sequence. Region progress, mature planted trees, resources, unlocks, and placed structures persist in the save file. The final region remains available after the journey is complete.

Optional rotating contracts grant resources. Gather wood and stone to build a bridge, or wood and bricks to build a shelter.

## Controls

- **WASD** move · **Mouse** look · **Space** jump · **Shift** run
- **E** interact · **Q** LUMI's light · **Tab** inventory · **M** region map
- **B** build mode · **R** select structure · **Left click** place
- **Escape** close a panel or return to the menu

## Project and tests

- `scenes/` — menu, player, maps, and UI scenes
- `scripts/` — movement, restoration, region logic, save state, missions, and interface
- `assets/characters/lumi.glb` — original rigged and animated LUMI model
- `assets/characters/source/` — editable Blender source and source-folder import exclusion
- `data/` — region, contract, and building recipe definitions
- `documentation/` — setup, asset/license notes, audits, and current project scope
- `tests/` — region, progression/save recovery, and character import smoke checks

Run the smoke checks from a terminal with Godot 4.8:

```powershell
$godot = '.\tools\godot-4.8\Godot_v4.8-stable_win64_console.exe'
& $godot --headless --path . --editor --quit
& $godot --headless --path . --script tests\runtime_smoke.gd
& $godot --headless --path . --script tests\lumi_asset_smoke.gd
```

The progression smoke scene can be run by temporarily selecting `res://tests/progression_smoke.tscn` as the main scene; see the test script and current verification notes in [Playable build status](documentation/PLAYABLE_PROTOTYPE.md).

## Scope

This is a complete, playable small game journey, not an AAA production. It has seven traversable region scenes and a full restoration/progression loop, with stylized procedural terrain and landmarks. It does not claim photorealistic production art, cinematic story sequences, voice acting, or a composed soundtrack. See [current build status](documentation/PLAYABLE_PROTOTYPE.md), [roadmap](documentation/DEVELOPMENT_ROADMAP.md), and [asset license notes](documentation/ASSET_LICENSES.md).
