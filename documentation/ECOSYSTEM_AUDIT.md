# LIGHTBORN Ecosystem Audit

**Audit date:** 2026-12-12  
**Repository:** Prime Spark / LIGHTBORN  
**Engine baseline:** Godot 4.8 stable (Compatibility renderer; local smoke check)  
**Scope:** Requested phase-one ecosystem research and audit. No REA, plugins, asset packs, or external dependencies were installed by this audit.

## Reports

1. [Repository audit](REPOSITORY_AUDIT.md)
2. [REA compatibility](REA_COMPATIBILITY.md)
3. [Free software plan](FREE_TOOLS_PLAN.md)
4. [Plugin comparison and registry](PLUGIN_REGISTRY.md)
5. [Asset sources and license policy](ASSET_LICENSES.md)
6. [Blender-to-Godot pipeline](BLENDER_GODOT_PIPELINE.md)
7. [Performance strategy](PERFORMANCE_REPORT.md)
8. [Development roadmap](DEVELOPMENT_ROADMAP.md)
9. [Third-party notices policy](THIRD_PARTY.md)

## Recommendation in brief

Keep the current prototype separate and use its installed local Godot 4.8 Compatibility baseline. Build and verify the first vertical slice with built-in engine features before adding terrain, dialogue, or behavior-tree addons. Blender 5.3.1 is now installed on this machine for original art; Git is already in use, and Git LFS is conditional on large binary assets. Krita remains optional. VS Code, Python, Material Maker, Audacity, and GIMP are optional workflow tools, not runtime requirements.

The first approval gate should cover a small, explicit set of software installations and one or two test assets. The project currently has no imported art or addons. Every download should be selected and logged individually, rather than treating a source website as one blanket license.

## Status and limits

The working tree already contains two local fixes from the preceding play-test: a GDScript indentation correction in `scripts/world/region_controller.gd` and a typed save-array correction in `scripts/restoration/restoration_patch.gd`. Godot 4.8 headless import and short runtime smoke checks passed after those fixes; this was not a complete progression, save-corruption, performance, or Windows export test. `tests/` contains only `.gitkeep`.

The reports describe recommendations, not approvals or installations. Plugin compatibility is a research assessment; no addon was tested in a separate sample project. Asset sources are candidates only; nothing was downloaded. Current versions and requirements can change; recheck primary sources before installation.
