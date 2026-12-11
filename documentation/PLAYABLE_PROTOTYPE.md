# LIGHTBORN prototype status

## What is implemented

- A Godot 4 project configured for the Compatibility renderer.
- Main menu with New Journey, Continue, region selection, LUMI profile, Settings, and Quit.
- LUMI movement with camera look, walk/run, jump, and simple procedural arm/leg swing.
- Seven separate region scenes with distinct color palettes, regional resource goals, and region-specific architectural silhouettes.
- Floating resource pickups for seeds, water, wood, stone, bricks, metal, energy, sunlight, and crystals.
- Inventory display and save/load of resources, unlocks, regional progress, restored patches, and placed structures.
- Region-specific main objectives and rotating side contracts loaded from `data/missions/contracts.json`.
- Nature restoration that consumes seeds and water, changes local growth, and shifts the region after its World Heart awakens.
- Discovery markers and one World Heart in each region. Hearts unlock regions in sequence; the last region remains explorable after its heart is restored.
- Placeable bridge and shelter recipes loaded from `data/recipes/recipes.json`.
- A day/night color cycle, compatibility-friendly fog, a single directional shadow light, luminous pickups without per-pickup lights, and lightweight returning wildlife.

## How to play

1. Open the project in Godot 4 and run it.
2. Choose **New Journey**. If a save exists, confirm before replacing it.
3. In each region, gather the resource named in the main objective, restore at least one patch with E, and walk through the ancient landmark area.
4. Face the World Heart and press E to restore the region and unlock the next one.
5. Use M to travel among unlocked regions. Side contracts reward extra resources.
6. Gather wood and stone for a bridge, or wood and bricks for a shelter. Press B to enter build mode, R to switch structure, and left click to place on the ground.

## Prototype art limits

The current landscapes, landmarks, character, pickups, and constructions are made from primitive meshes and GDScript. The seven regions have separate scene files and palette/landmark variants, but they do not yet have authored terrain, detailed temples, real waterfalls, wildlife AI, production character art, skeletal animation, music, or cinematic set pieces. The game should be treated as a functional systems prototype, not a finished commercial game.

## Verification status

Static checks confirmed all referenced `res://` files exist and text files have no trailing whitespace. Runtime import, GDScript parsing, movement, rendering, saving, and performance have not been verified because a Godot executable could not be made available in this environment.
