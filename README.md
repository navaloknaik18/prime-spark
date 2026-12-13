# LIGHTBORN — Rebirth of a Dark World

LIGHTBORN is an original, single-player third-person exploration and world-restoration game built with Godot 4.8. Travel with LUMI across seven connected regions, gather natural materials, bring abandoned places back to life, and awaken each World Heart.

## Play the game

1. Install [Godot 4.8](https://godotengine.org/download/) for Windows, Linux, or macOS.
2. Open this folder in Godot and press **F6/F5** (or the Play button) to run the project.
3. Select **New Journey**. Progress is stored in Godot's per-user data folder; Continue resumes the saved journey.

### Play in a browser

The Web export and GitHub Pages deployment are configured in [Web Deployment](documentation/WEB_DEPLOYMENT.md). After the first successful Pages workflow, open [LIGHTBORN Web](https://navaloknaik18.github.io/prime-spark/). Browser saves stay local to that browser and do not sync with the desktop build.

To host the browser build as a Gunicorn web service on Render, use the included [`render.yaml`](render.yaml) Blueprint or follow the [Render deployment steps](documentation/WEB_DEPLOYMENT.md#render-gunicorn-web-service). The Docker build exports the Godot project and runs Gunicorn to serve the files.

The project uses Godot's built-in Compatibility renderer and has no third-party Godot plugins. Choose either LUMI or KUREN from the main menu. KUREN is an original, rigged low-poly samurai prototype; see [KUREN character notes](assets/characters/kuren/README.md) for its limits and Blender polish steps. Blender is only needed to edit or regenerate the character sources.

## Restoration journey

Every region has a resource objective, discoverable landmarks, restoration patches, and a World Heart. Gather seeds and water to plant and grow trees, restore a patch, and meet the heart's resource requirement. Awakening hearts unlocks regions in sequence and advances LUMI's Dormant → Awakened → Radiant → Luminary appearance tiers. Daily, regional, and weekly tasks pay credits; first-time landmark discoveries also grant a one-time seed cache. Spend credits and materials in the restoration shop to place trees, gardens, bridges, houses, beacons, and water-restoration structures in Silent River. Region progress, task rotation, credit totals, resources, unlocks, and placed structures persist in the save file.

Optional rotating contracts grant resources. Gather wood and stone to build a bridge, or wood and bricks to build a shelter.

## Controls

- **WASD** move · **Mouse** look · **Space** jump · **Shift** run
- **E** interact · **Q** LUMI's light · **Tab** inventory · **M** region map
- **T** task board · **O** restoration shop
- **B** build mode · **R** select structure · **F** rotate preview · **Left click** place · **Z** undo last build
- **Escape** close a panel or return to the menu

## Project and tests

- `scenes/` — menu, player, maps, and UI scenes
- `scripts/` — movement, restoration, region logic, save state, missions, and interface
- `assets/characters/lumi.glb` — original rigged and animated LUMI model
- `assets/characters/source/` — editable Blender source and source-folder import exclusion
- `data/` — region, contract, task, shop, and building recipe definitions
- `documentation/` — setup, asset/license notes, audits, and current project scope
- `tests/` — region, progression/save recovery, and character import smoke checks

For the game vision and scope see [Game Design Document](documentation/GAME_DESIGN_DOCUMENT.md). The exact status of the requested V1 acceptance checks is recorded in [Test Report](documentation/TEST_REPORT.md); unverified visual, manual, export, and hardware checks are explicitly called out there.

Run the smoke checks from a terminal with Godot 4.8:

```powershell
$godot = '.\tools\godot-4.8\Godot_v4.8-stable_win64_console.exe'
& $godot --headless --path . --editor --quit
& $godot --headless --path . --script tests\runtime_smoke.gd
& $godot --headless --path . --script tests\lumi_asset_smoke.gd
```

The progression smoke scene can be run by temporarily selecting `res://tests/progression_smoke.tscn` as the main scene; see the test script and current verification notes in [Playable build status](documentation/PLAYABLE_PROTOTYPE.md).

## Game architecture

See [Game Architecture](documentation/GAME_ARCHITECTURE.md) for the system layout, LUMI and Shadow Valley art plans, economy and task-generation rules, region identities, and the staged content plan.

## Scope

This is a complete, playable small game journey, not an AAA production. It has seven traversable region scenes and a full restoration/progression loop, with stylized procedural terrain and landmarks. It does not claim photorealistic production art, cinematic story sequences, voice acting, or a composed soundtrack. See [current build status](documentation/PLAYABLE_PROTOTYPE.md), [roadmap](documentation/DEVELOPMENT_ROADMAP.md), and [asset license notes](documentation/ASSET_LICENSES.md).
