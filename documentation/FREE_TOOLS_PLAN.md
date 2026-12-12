# Free Software Plan

A tool being free to download does not mean all its components or hosted services are unrestricted. Verify current installer, license, Windows support, and requirements at the official links before use. None of the optional tools below is a runtime dependency for LIGHTBORN.

| Tool | Role | License | Windows 11 / requirements note | Plan |
|---|---|---|---|---|
| Godot 4.8 stable | Engine, editor, scripting, import/export | MIT | Project already runs with Compatibility renderer; system needs vary by renderer/GPU. [Official archive](https://godotengine.org/download/archive/4.8-stable/) and [requirements](https://docs.godotengine.org/en/4.8/about/system_requirements.html). | **Essential**, already available locally; keep pinned for project baseline. |
| Blender | Modeling, retopology, UVs, rigging, animation | GPL-2.0-or-later | Windows supported. Current requirements list 8 GB RAM/2 GB VRAM minimum and OpenGL 4.3; integrated GPU may constrain sculpting and rendering. [Requirements](https://www.blender.org/download/requirements/), [license](https://www.blender.org/about/license/). | **Essential for original 3D art; installed on this machine as Blender 5.3.1 (Windows x64).** The executable reports the stable `blender-v5.3-release` branch. |
| Krita | Concept art, hand-painted textures, UI paintovers | GPL-3.0-or-later | Windows supported; official page lists 4 GB minimum and 16 GB recommended RAM. [Download](https://krita.org/en/download/). | **Optional**, useful for paint work. |
| Material Maker | Node-based procedural materials/textures | MIT | Standalone Godot-based tool; check current build requirements and export behavior before adopting. [Repo](https://github.com/RodZill4/material-maker), [site](https://www.materialmaker.org/). | **Optional**, wait until a material workflow needs it. |
| Audacity | Record/edit original ambience and sound | GPL-3.0-or-later | Windows builds are published by project; confirm current release requirements at the [official release page](https://github.com/audacity/audacity/releases). | **Optional**, install when audio work begins. |
| Git | Source control | GPL-2.0 | Official Windows installer/portable packages. [Download](https://git-scm.com/download/win). | **Essential**, repository already uses Git. |
| Git LFS | Track large binary art/audio | MIT | Windows supported; bundled with Git for Windows on many installs. [Project/releases](https://github.com/git-lfs/git-lfs/releases). | **Conditional**: enable only when binaries justify it; avoid tracking generated caches. |
| VS Code | Code editing and Git UI | Microsoft product license (source code repo is MIT; binaries have Microsoft terms) | Windows 10/11 64-bit supported; modest editor requirements. [Requirements](https://code.visualstudio.com/docs/supporting/requirements), [license](https://code.visualstudio.com/License/). | **Optional**; Godot script editor is enough initially. |
| Python 3 | Small asset/data pipeline utilities | PSF license | Windows installer available. Use a maintained stable Python 3 release, not a prerelease. [Windows downloads](https://www.python.org/downloads/windows/), [license](https://docs.python.org/3/license.html). | **Optional**; only for a specific repeatable utility. |
| GIMP | Raster editing/export fallback | GPL-3.0-or-later | Current official Windows builds support Windows 10+; [download](https://www.gimp.org/downloads/), [FAQ/license](https://www.gimp.org/docs/userfaq.html). | **Optional**; overlaps Krita, so choose one per task. |

## Minimal staged setup

1. Keep the Godot baseline already in use and Git already in the repository.
2. Blender is installed at `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`; use it for original 3D models/rigging. The installed 5.3.1 build is on Blender’s stable release branch.
3. Use Krita only if concept art/painted textures become part of the workflow.
4. Add Git LFS only when source art files make ordinary Git impractical.
5. Defer the rest until a task needs them. Material Maker, Audacity, GIMP, Python, and VS Code are not prerequisites.

Do not bundle tool installers into the repository. Record the exact version and official source in project notes when installed.
