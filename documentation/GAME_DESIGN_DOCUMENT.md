# LIGHTBORN — Game Design Document

## Vision

LIGHTBORN is a single-player third-person exploration and restoration adventure. LUMI travels through a dark world, learns what happened to its people, gathers natural materials, repairs damaged places, and awakens ancient World Hearts. The player should see persistent evidence of those actions in the regions they revisit.

The V1 target is a complete, approachable restoration journey built for Godot 4.8's Compatibility renderer. It prioritizes traversal, discovery, collection, planting, construction, and visible regional change over combat. The current art is original and stylized. The project is not a photorealistic or AAA production.

## Player loop

1. Explore a region and follow landmarks or the active task.
2. Collect regional resources and discover hidden locations.
3. Spend seeds and water on persistent restoration patches; gather materials and credits for construction.
4. Complete tasks and regional objectives for rewards.
5. Meet the World Heart's resource and restoration requirements, then activate it.
6. Observe the regional light and ecosystem response, unlock the next region, and return with new goals.

## Player character

LUMI is an original, rigged humanoid light-being wearing layered travel robes, boots, and a chest crystal. The model is authored in Blender and shipped as GLB. Existing locomotion clips are Idle, Walk, Run, and Jump. Heart count changes the core's brightness/color; later tiers add a small number of emissive motes.

| Heart progression | In-game appearance label | Effect |
| --- | --- | --- |
| 0 | Dormant | Dim core |
| 1–3 | Awakened | Clear cyan core |
| 4–6 | Radiant | Brighter core and orbiting motes |
| 7 | Luminary | Highest core intensity and motes |

Interaction-specific animation clips (planting, watering, collecting, constructing, mechanism/Heart activation, looking around, and landing) are not currently authored.

## World and regions

Seven region scenes can be entered through a shared catalog and reuse common terrain, pickup, task, restoration, and save systems. They have region-specific palettes, landmarks, resources, restoration conditions, and Hearts. They are separate playable zones, not one seamless streaming world. The V1 acceptance focus is a polished Shadow Valley; the other six regions currently provide a compact journey and system coverage, with bespoke layouts and set pieces still future work.

1. Shadow Valley — opening valley, broken crossing, crystals, first Heart.
2. Forgotten Forest — ancient trees, seeds, forest restoration.
3. Silent River — dead channels and visible water recovery.
4. Broken Lands — rocky terrain, stone and construction.
5. Ancient Heights — mountain palette and sunlight restoration.
6. Lost Civilization — ruined-city palette, bricks, civic restoration.
7. Moonlit Gardens — purple/cyan night palette and energy restoration.

## Core systems

### Traversal and interaction

WASD moves LUMI, mouse rotates the view, Shift runs, Space jumps, E interacts, and Q uses the light ability. The active region scene owns its interactables. The camera is a third-person follow camera; broad device-by-device collision validation remains open.

### Restoration

Restoration patches use seed and water interactions and record growth stages in saved region state. As a patch matures, its local tree representation grows. Shop assets are placed as world objects and saved with transforms and costs. Silent River water markers restore channel state and update the visible water treatment. A heart activation changes regional ambience/lighting and unlock progression.

### Resources, credits, and crafting

Physical resources and credits are independent. Inventory/credits are saved by `GameState`; task completion sends unique transaction IDs so repeated events cannot claim the same payout. JSON recipe/task data owns costs and rewards. Shop charges validate material and credit requirements together before changing either balance. Existing bridge/shelter recipes supplement the restoration shop.

### Tasks and discoveries

Task templates are curated JSON entries. Per-region daily, weekly, and regional instances persist; generation considers region and current state, and recent template history reduces repetition. A newly discovered landmark may grant a one-time small resource cache. This is controlled template selection, not machine-learning or unrestricted procedural mission authoring.

### Construction

The shop samples local terrain, checks a footprint for valid placement, and saves successful structures. Build mode cycles blueprints and displays a collision preview; F rotates and left click attempts placement. Z removes the most recent supported build and returns a partial refund. The preview is not a production editor and does not include snapping, roads, or a full building catalogue.

### Save state

Versioned JSON save data stores inventory, credit ledger, regional progress, patches, task boards/history, discoveries, Heart unlocks, and placed structures. Writes use a temporary file and backup recovery. Save schema changes should include an explicit migration and a recovery test.

## Interface and controls

| Input | Action |
| --- | --- |
| WASD / mouse | Move / look |
| Shift / Space | Run / jump |
| E / Q | Interact / light ability |
| Tab / M | Inventory / region map |
| T / O | Task board / restoration shop |
| B / R / F | Build mode / cycle blueprint / rotate preview |
| Left click / Z | Place / undo last build |
| Escape | Close panel or return to menu |

The main menu offers New Journey, Continue, region selection/profile/settings, and quit. The HUD shows current objective, regional progress, credits/resources, controls, and contextual task/shop panels.

## Audio and presentation

Night uses colored environment lighting, stars/moon, low-count emissive particles, and region palette changes rather than a black screen. Most terrain and structures are generated low-poly forms with shared materials. No third-party art or audio packs are currently included, and there is no composed soundtrack or authored dialogue. See `ASSET_LICENSES.md` and `THIRD_PARTY.md` before adding external content.

## Scope boundaries

- Current target: an indie-scale playable journey using original stylized content.
- Not represented as complete: photorealistic materials, seven bespoke large maps, cinematic Heart cutscenes, wildlife simulation, audio/music production, extensive character actions, seamless world streaming, or a measured Intel GPU frame-rate target.
- Avoid new plugins until a concrete system need and a separate Godot 4.8 Compatibility sample justify the dependency.

## Data and extension guide

- Add task templates in `data/missions/task_templates.json`; include a valid region/category/target and a bounded reward.
- Add shop blueprints in `data/recipes/restoration_shop.json`; include credits, material costs, region gating, and a supported visual footprint.
- Add region-specific objectives/palette/resources through `RegionCatalog` and a matching scene under `scenes/maps/`.
- Keep save data in `GameState`; use version migration and unique event IDs for rewards.
- Add original assets through the Blender/glTF workflow in `BLENDER_GODOT_PIPELINE.md`, then register licensing details.
