# Plugin Registry and Comparison

**Project baseline:** Godot 4.8 stable, Compatibility renderer, Windows 11, Intel integrated graphics, 16 GB RAM.  
**Status key:** Recommended = suitable to evaluate; Optional = defer until needed; Incompatible = conflicts with present constraints; Further review = unknown/maturity/engine-version gap. “Not installed” means no addon files are in `addons/`; none has been tested in a sample project.

## Godot plugins and engine features

| Candidate | Repository | Purpose | License | Latest stable / compatibility | Dependencies / renderer / Windows | Status and reason |
|---|---|---|---|---|---|---|
| Godot NavigationServer3D, NavigationRegion3D, NavigationAgent3D | [Godot 4.8 docs](https://docs.godotengine.org/en/4.8/tutorials/navigation/index.html) | NPC pathfinding, links, obstacles | Godot MIT | Built into current engine | No plugin/native dependency; project renderer independent | **Recommended**: use built-in navigation when wildlife/NPC pathfinding is designed. No install. |
| Built-in particles and shaders | [Godot 4.8 docs](https://docs.godotengine.org/en/4.8/tutorials/3d/particles/index.html) | Fireflies, restoration sparks, water/fog materials | Godot MIT | Built in | Use CPUParticles3D and Compatibility-safe ShaderMaterial where appropriate; validate shaders on target GPU | **Recommended**: enough for first slice; no addon. |
| Terrain3D | [GitHub](https://github.com/TokisanGames/Terrain3D) | Editable terrain, painting, foliage/LOD workflows | MIT; retain the release license notice | **v1.1.0-stable** release notes list support for Godot 4.5–4.8+ (checked 2026-12-12); see [release](https://github.com/TokisanGames/Terrain3D/releases/) and [installation requirements](https://github.com/TokisanGames/Terrain3D/blob/main/doc/docs/installation.md) | GDExtension/native C++ binaries are provided for supported builds; source builds need a C++ toolchain, SCons, godot-cpp. Compatibility renderer support is documented; large terrain performance on this PC is unverified. | **Defer**. It now meets the stated engine version, but this compact procedural terrain has no demonstrated need for an editor terrain dependency. Not installed/tested. |
| Gaea | [GitHub](https://github.com/gaea-godot/gaea) | Procedural terrain graphs | MIT | Current 2.0 line is pre-release/beta; verify release page [here](https://github.com/gaea-godot/gaea/releases). | Godot addon; no confirmed need for native C++ in the candidate workflow; project scale/performance still uncertain. | **Further review**: beta maturity and breaking-change risk; not needed for one compact slice. |
| Phantom Camera | [GitHub](https://github.com/ramokz/phantom-camera) | Camera rigs, damping, transitions | MIT; preserve copyright and license | Current v0.11 release line; see [releases](https://github.com/ramokz/phantom-camera/releases). The project README states an AI/LLM use restriction. | GDScript addon, no native extension expected; current camera already provides basic follow/rotation. No renderer dependency expected. | **Do not adopt for this project**: no demonstrated need, and its repository policy disallows AI/LLM use. Not installed/tested. |
| Dialogic 2 | [GitHub](https://github.com/dialogic-godot/dialogic) | Timeline dialogue and narrative events | MIT; preserve project notices | 2.0 Alpha 20 release notes say Godot 4.5+ and recommend 4.6+; it remains alpha. [Release](https://github.com/dialogic-godot/dialogic/releases) | Godot addon; GDScript/editor tooling, no paid service/native dependency identified. Windows support follows Godot; renderer independent. | **Optional, defer**: authored dialogue is not a current V1 dependency; alpha and save/API churn are avoidable. Not installed/tested. |
| Beehave | [GitHub](https://github.com/bitbrain/beehave) | Behavior trees | MIT; preserve included notices | Latest stable release shown is v2.9.3 and says Godot 4.7; repository compatibility table points to 2.10+ for Godot 4.5+. [Releases](https://github.com/bitbrain/beehave/releases) | GDScript addon, no native extension; Windows/renderer-neutral in principle. | **Defer**: current wildlife does not need behavior trees; the mismatch between stable tag and stated newer-engine branch needs a pinned compatibility check first. Not installed/tested. |
| Godot Asset Library | [Asset Library](https://godotengine.org/asset-library/) | Browse plugins and examples | Per asset | Varies | Per asset | **Optional**: every item needs its own license/version/dependency check; catalog listing is not a license. |

## Other resource and utility registries

| Category | Candidate | Category | License/compatibility check | Status |
|---|---|---|---|---|
| Blender add-ons | Blender built-in modeling, UV, rigging, glTF exporter | Tool built-in | Blender GPL; exporter is built-in | **Recommended**, no external addon. |
| Blender add-ons | Poly Haven Blender add-on | Asset browser integration | Review its current repo license and asset service behavior before use | **Optional**, do not enable until useful. |
| Asset repositories | Poly Haven / ambientCG / Kenney | Models, PBR, HDRI, prototypes | CC0 per site license; still retain source URL and asset ID in ledger | **Recommended sources**, but download specific assets only after selection. |
| Asset repositories | OpenGameArt / Sketchfab / Godot Asset Library | Mixed assets | Per-asset license, creator, source, redistribution and attribution required | **Further review** per file. |
| Material libraries | Material Maker | Procedural PBR textures | MIT tool; generated outputs may have separate source dependencies; verify project graph | **Optional**, no external installation yet. |
| Audio | Audacity | Sound editing | GPL application; source audio licensing remains separate | **Optional**. |
| Audio assets | Freesound / Sonniss / OpenGameArt audio | Sound libraries | Per-file terms; Freesound includes multiple CC options and attribution differs | **Further review** per asset. |
| Development utility | Git + Git LFS | Versioning | GPLv2 Git; MIT Git LFS | Git **in use**; LFS **conditional**. |
| Development utility | Python scripts | Data conversion/validation | PSF-licensed runtime; each package separately licensed | **Optional**, avoid unpinned pip dependencies. |

## Adoption procedure

For any selected addon, create a disposable Godot sample on the pinned version and Compatibility renderer. Check import/enable/disable, restart, packaged export if relevant, error log, and a short performance baseline. Record the exact tag/commit, license file, required external tools, tested Godot/Windows versions, and result here before integrating it into LIGHTBORN. No candidate has passed that test yet.
