# LIGHTBORN Development Roadmap

Preserve the core idea: LUMI restores a dark, abandoned world, and the world visibly remembers those actions. Combat is not the central loop. Keep the game playable and original; do not add unapproved plugins or asset packs.

## Completed playable release

- Audited the repository and recorded the free-tool, plugin, and asset ecosystem.
- Implemented a playable restoration journey spanning Shadow Valley, Forgotten Forest, Silent River, Broken Lands, Ancient Heights, Lost Civilization, and Moonlit Gardens.
- Added a persistent plant → water → grow → mature restoration loop, resource goals, discoveries, World Hearts, sequential unlocks, optional contracts, and simple bridge/shelter construction.
- Added versioned save writes with backup recovery and progress migration.
- Authored and integrated an original rigged, animated LUMI model. The game runs from the GLB and does not need Blender installed.
- Completed Godot 4.8 import/startup smoke checks, all-region scene loading, character animation import, and progression/save-recovery checks.

The playable journey is complete as a small original game. The following are optional expansion work, not blockers to completing the seven-region restoration loop.

## Optional future expansion

- Add deeper bespoke level layouts, authored regional architecture, and environmental storytelling to each region.
- Add original ambience and restoration audio, accessibility options, and further menu polish.
- Improve building placement preview, collision/terrain validation, and building variety.
- Expand the data-defined rotating contract pool and tune resource pacing through longer play sessions.
- Profile and manually playtest on target integrated graphics hardware; smoke tests do not certify all devices or performance conditions.
- Create and verify release exports for Windows, Linux, and macOS when target packaging is selected.

## Asset and dependency policy

Use original or properly licensed assets. Before any external installation or large asset download, record its exact version, source, license, size, and purpose. The current project has no third-party Godot addons or downloaded asset packs.
