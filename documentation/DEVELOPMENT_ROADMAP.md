# LIGHTBORN Development Roadmap

Preserve the core idea: LUMI restores a dark, abandoned world, and the world visibly remembers those actions. Combat is not the central loop. Keep the game playable and original; do not add unapproved plugins or asset packs.

## Completed playable release

- Audited the repository and recorded the free-tool, plugin, and asset ecosystem.
- Implemented a playable restoration journey spanning Shadow Valley, Forgotten Forest, Silent River, Broken Lands, Ancient Heights, Lost Civilization, and Moonlit Gardens.
- Added a persistent plant → water → grow → mature restoration loop, resource goals, discoveries, World Hearts, sequential unlocks, optional contracts, and simple bridge/shelter construction.
- Added versioned save writes with backup recovery and progress migration.
- Added an idempotent credit ledger, per-region task boards with daily/weekly rotations, regional objective tasks, and one-time discovery caches.
- Added a data-defined restoration shop with atomic credit/material charges, terrain-following placement, collision/overlap checks, saved structures, and a green/red placement preview for free construction mode.
- Added a Silent River channel-restoration activity and heart-driven Dormant/Awakened/Radiant/Luminary core-light tiers.
- Added a data-driven restoration shop with saved placement records, overlap rejection, build preview/rotation, and undo with a partial refund.
- Ran the expanded editor, seven-region, LUMI asset, progression/save-recovery, and shop smoke suite; results and unverified acceptance items are tracked in `TEST_REPORT.md`.
- Authored and integrated an original rigged, animated LUMI model. The game runs from the GLB and does not need Blender installed.
- Corrected two GDScript type annotations found by the expanded test pass.

The playable journey is complete as a small original game. The following are optional expansion work, not blockers to completing the seven-region restoration loop.

## Optional future expansion

- Add deeper bespoke level layouts, authored regional architecture, and environmental storytelling to each region.
- Add original ambience and restoration audio, accessibility options, and further menu polish.
- Improve building placement preview, collision/terrain validation, and building variety.
- Add environmental puzzles, guilds/settlements, and richer region-specific mission chains.
- Add task/shop pacing through longer manual play sessions.
- Add interaction-specific LUMI animations and improve the existing visual progression tiers.
- Build bespoke environmental set pieces, terrain, water, and architecture for each region, one region at a time.
- Complete manual playtest, save/load round-trip coverage, export testing, and performance profiling on target integrated graphics hardware; smoke tests do not certify all devices or performance conditions.
- Create and verify release exports for Windows, Linux, and macOS when target packaging is selected.

## Asset and dependency policy

Use original or properly licensed assets. Before any external installation or large asset download, record its exact version, source, license, size, and purpose. The current project has no third-party Godot addons or downloaded asset packs.
