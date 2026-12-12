# LIGHTBORN — Game Architecture and Vertical Slice Plan

## Game intent

LIGHTBORN is a third-person exploration and restoration game. LUMI changes the world by gathering resources, discovering places, growing plants, repairing infrastructure, and awakening World Hearts. The game does not use combat or real-money purchases as its central progression.

The current project is an indie-scale stylized game. The designs below describe an attainable expansion path for the current Godot 4.8 project, not a claim of AAA realism.

## Architecture

| System | Owner | Responsibility |
| --- | --- | --- |
| Player and camera | `scenes/player/lumi_graybox.tscn`, `scripts/player/lumi_controller.gd` | Third-person input, traversal, animation, interaction, build placement |
| Region content | `scenes/maps/*.tscn`, `RegionCatalog`, `region_controller.gd` | Independent entry scenes, regional palette/resources/landmarks, active-region loading |
| Inventory and save state | `GameState` autoload | Resource balance, credits ledger, regional progress, schema migration, atomic save and recovery |
| Contracts and task board | `MissionDirector` autoload and `data/missions/task_templates.json` | Existing rotating resource contracts plus persisted daily, regional, and weekly tasks |
| Restoration | `restoration_patch.gd`, World Heart | Seed/water growth, patch persistence, unlocks, environment changes |
| Construction | `data/recipes/recipes.json`, player controller, `built_structure.gd` | Data-defined costs, placement validation, scene persistence |
| Interface | `game_hud.gd` | Objective, inventory, credits, task board, region map, shop and feedback |

`GameState` is the authority for persistent balances and progress. Gameplay systems emit events to `MissionDirector`; it updates matching tasks and awards one-time credits through the state ledger. The shop validates and spends credits and inventory atomically before asking the active region to place a saved restoration item.

## LUMI art plan

The playable build includes the original rigged GLB and Blender source. Keep the silhouette readable at gameplay camera distance: a youthful light-being with human-like proportions, layered travel robes, boots, a chest crystal, and cyan/gold accents. Improve the existing model in measured passes: face and hand topology, clothing layers and material definition, secondary accessories, then animation coverage. Do not use recognizable commercial character designs.

The existing Idle, Walk, Run, and Jump clips are the first animation set. The current game advances LUMI through Dormant, Awakened, Radiant, and Luminary as World Hearts are restored; the chest light changes at each tier and small emissive motes appear from Radiant onward. Add interaction, planting, watering, construction, landing, turning, look-around, and restoration-celebration clips as separate authored actions, then connect them to named player states. Do not duplicate the whole rig for each tier.

## Shadow Valley environment plan

Keep the starting region compact and traversable. Organize the playable route as a sheltered spawn clearing, a crystal gathering trail, a dead grove with restoration patches, a broken crossing, one discoverable ruin, and the World Heart beyond. Use terrain height, composition, and landmarks to guide the player. Add environment detail in scalable layers: authored terrain silhouette, shared low-poly rocks and tree clusters, original ruined-village modular pieces, river materials, then limited particles and atmospheric accents. The Compatibility renderer and 1280×720 view remain the baseline.

## Seven region design matrix

| Region | Identity | Core resource | Restoration focus |
| --- | --- | --- | --- |
| Shadow Valley | Blue night, broken crossing, abandoned hamlet | Crystal | Replant dead grove and awaken first Heart |
| Forgotten Forest | Tall canopy, root monuments, bioluminescent flora | Seeds | Restore ancient-tree habitats |
| Silent River | Water temples, channels and falls | Water | Clear and reconnect water paths |
| Broken Lands | Quarries, buried roads, fractured settlements | Stone | Repair crossings and community structures |
| Ancient Heights | Cloud stairs, monasteries and beacons | Sunlight | Reconnect mountain light stations |
| Lost Civilization | Courtyards, archives and gardens | Bricks | Restore civic spaces and historic sites |
| Moonlit Gardens | Purple night flora, glowing pools and lantern paths | Energy | Restore night-blooming ecosystems |

The current implementation reuses shared generation systems and gives each scene independent palette, resources, objectives, and persistence. Bespoke set pieces, routes, water puzzles, secret passages, and temple layouts are staged future content; each should be built and profiled one region at a time.

## Credit economy and task generation

Credits are earned only from completed gameplay tasks. They have no real-money purchase path. The persisted ledger tracks available balance, lifetime earned, lifetime spent, and unique reward transaction IDs. Shop operations verify the full credit and material cost before deducting either.

The task board combines time-bounded daily tasks, region-specific tasks, and weekly challenges. Templates are selected from a data file using region, restoration progress, inventory thresholds, level, previous template history, and period seed. Task instances are saved per region and period. Matching a task event completes it once; its unique ID is recorded before the reward is granted, preventing reload or duplicate-event farming. Starter rewards follow the supplied tuning examples: 10 resource collection, 20 discovery, 35 plant restoration, 75 small construction, and 250 Heart completion credits. These values are balancing inputs, not a promise that every planned activity already exists.

## Construction and restoration

The shop places tangible restoration assets on sampled region terrain with collision checks and saved transforms. Trees, gardens, bridges, houses, beacons, and a Silent River water-restoration beacon use data-defined costs. Restoring a river channel clears the regional water material and advances a water task. Existing seed-and-water patch growth and bridge/shelter recipes remain available. Free build mode shows a rotation-capable preview and rejects blocked placements. Larger water mechanisms, puzzles, removal, undo, and restoration statistics remain staged expansion work.

## Scene layout

```text
project.godot
scenes/
  main_menu/
  player/
  maps/                 # seven separately loadable regions
  ui/                   # runtime HUD shell
scripts/
  player/ resources/ restoration/ missions/ ui/ world/
data/
  missions/task_templates.json
  recipes/recipes.json
assets/characters/      # GLB runtime model and Blender source
tests/                  # headless region, economy, task, save smoke checks
```

## Performance strategy

Continue using the Compatibility renderer, 1280×720 logical viewport, one active region, low polygon shared meshes, a single directional shadow light, and MultiMesh for repeated small visuals. Avoid per-object lights and large texture packs. Profile a fixed camera route before increasing density; do not claim frame-rate support without measurements on the target Intel GPU. The Windows project override selects Godot's ANGLE compatibility driver because native Intel OpenGL crashed on the current test machine.

## Delivery sequence

1. Add a safe credit ledger and persisted non-repeating task board.
2. Surface credits and task access in the game HUD; validate rewards and saves.
3. Add a small purchase path that consumes credits and resources and persists placed restoration assets.
4. Grow task/event coverage and world content one region at a time.
5. Add the rest of LUMI's interaction animations and visual tiers after the gameplay states stabilize.
6. Profile and package a release build only after target-device checks.
