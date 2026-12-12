# REA Compatibility Report

**Decision:** Do not install yet. REA is optional and unrelated to normal Godot game development; it is not an asset extractor or game-building dependency.

## What it is

REA is an MIT-licensed agent-connected analysis toolkit. Its README describes an MCP server and CLI that coordinate coding agents with evidence-producing tools for application behavior, JavaScript/Electron, .NET, websites, Android, firmware/runtime/network traces, and native binaries. Native binary analysis uses a provider such as Ghidra, IDA, Hopper, or Kuna; REA itself does not grant licenses for commercial providers. REA-authored code is MIT, while bundled third-party tools retain their own terms. See the [official repository](https://github.com/morluto/rea) and [installation guide](https://github.com/morluto/rea/blob/main/docs/installation.md).

## Codex, Windows, and setup

- **Codex:** listed among supported clients in the installation documentation. This confirms a configuration route, not that this user’s current Codex desktop session has been set up.
- **Windows:** repository includes Windows-specific native components, but the documentation identifies Windows Ghidra support as experimental. Provider support differs by analysis target; treat the Windows native-analysis path as a trial, not a guaranteed capability.
- **Setup:** guided setup uses the `rea-agents` npm package and registers an MCP server with the selected agent. Node.js/npm are therefore part of the expected setup path. Native decompilation adds provider-specific installs and requirements. The README says setup can configure an existing provider and may offer Hopper installation after prompting.
- **Permissions:** setup changes agent configuration (with backup per docs); analysis opens selected targets and can inspect processes/files/network traces depending on provider. Use only on software you own or are authorized to inspect. Review each setup plan before applying it.
- **Limits:** REA can help explain behavior and produce evidence from authorized targets. It does not automatically grant access to source code, bypass DRM, or authorize extracting/redistributing commercial game assets.

## Fit for LIGHTBORN

For this project, REA adds no value to writing GDScript, importing Blender assets, or testing the game’s own code. Its possible future use is authorized research into public/open-source software or compatibility/debugging of a binary whose analysis is permitted. Do not point it at commercial game binaries or assets without clear authorization and a lawful purpose.

## Compatibility gate before any installation

Before adopting it, confirm current Windows requirements for the selected provider, Node/npm version, Codex client registration support in the installed release, network and configuration changes, all provider licenses, and rollback behavior. Start with a target-free readiness/doctor check, then use a small authorized sample. No REA files were downloaded, executed, cloned, or installed for this report.
