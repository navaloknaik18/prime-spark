# LIGHTBORN V1 Test Report

**Test date:** 2026-12-12

**Engine:** Godot 4.8 stable, Windows console build

**Configuration:** Headless smoke checks, Compatibility renderer project configuration, isolated test save under `.godot/sandbox-user`
**Result:** Core project/import/region/progression/shop smoke checks passed after fixing two GDScript type inference errors. This is not a full manual playthrough or target-GPU performance certification.

## Executed checks

| Check | Result | Evidence |
| --- | --- | --- |
| Godot editor import / project initialization | Pass | `Godot --headless --path . --editor --quit` completed with no script errors after fixes. |
| Main scene startup | Pass | Headless configured project ran for 120 frames without a reported script/engine error. |
| Seven region scene initialization | Pass | `tests/runtime_smoke.gd`; all seven region roots initialized. |
| LUMI model and locomotion clip import | Pass | `tests/lumi_asset_smoke.gd`; GLB exposes Idle, Walk, Run, Jump. |
| Task generation, rotation, and unique task IDs | Pass | `tests/progression_smoke.tscn`; checks daily rotation and task IDs. |
| Credit reward uniqueness and shop atomicity | Pass | Progression smoke verifies unique transaction IDs and no partial deduction on failed purchase. |
| Task completion payout idempotency | Pass | Progression smoke repeats the event and confirms one payout. |
| Silent River water task/restoration idempotency | Pass | Progression smoke records a channel twice and checks single channel/reward. |
| Discovery cache idempotency | Pass | Progression smoke repeats a landmark and checks no second reward. |
| Heart requirements, unlock, and LUMI tier | Pass | Progression smoke checks prerequisites, first Heart activation, next-region unlock, and Awakened tier. |
| Save backup recovery | Pass | Progression smoke corrupts the isolated primary JSON and confirms backup recovery. |
| Shop placement, overlap rejection, costs, persistence record, and undo refund | Pass | `tests/shop_smoke.tscn` prints `SHOP_SMOKE_OK`. |

## Acceptance checklist

The brief lists 28 V1 acceptance items. “Implemented; smoke-tested” means the listed automated checks directly exercise the behavior; it does not imply a complete manual QA session. “Implemented; not fully verified” means code or project flows exist but this test pass did not prove the full player-facing condition. “Open” means the specified complete version is not present.

| # | Acceptance item | Status |
| ---: | --- | --- |
| 1 | Game launches successfully | Implemented; headless main-scene startup passed. Desktop launch on this machine was previously opened, but this pass was not a fresh visual QA. |
| 2 | Main menu works | Implemented; not fully verified through button-by-button UI automation. |
| 3 | New Game works | State reset tested; menu button/input flow not fully verified. |
| 4 | Continue works | Implemented save flow; continue menu interaction not fully verified. |
| 5 | LUMI moves correctly | Controller exists; not covered by this automated suite. |
| 6 | Camera works and collides correctly | Follow camera exists; collision coverage remains open. |
| 7 | Shadow Valley is explorable | Region initializes; complete traversal/manual route is not verified. |
| 8 | Day/night cycle works | Implemented; cycle timing/transitions not asserted in smoke tests. |
| 9 | Colourful night works | Implemented palette/sky effects; visual QA not recorded in this pass. |
| 10 | Resources can be collected | Implemented; not directly exercised by this test suite. |
| 11 | Credits can be earned | Pass through unique task/discovery rewards. |
| 12 | Credits and materials can be spent | Pass for successful and rejected shop purchases. |
| 13 | Inventory works | Persistent resource state is used by tests; full UI behavior not verified. |
| 14 | Task board works | Task generation and persisted rotation passed; visual UI not automated. |
| 15 | Missions can be completed | Pass for a controlled task event and reward. |
| 16 | Duplicate rewards are prevented | Pass for unique transaction/task/discovery/water event paths. |
| 17 | Seeds can be planted | Patch state/cost path exists; scene interaction not fully tested here. |
| 18 | Trees grow through visible stages | Growth data is persisted; visual stage transitions/reload need manual confirmation. |
| 19 | Grass and flowers can be restored | Partial; regional appearance changes exist, full distinct persistent patch types are open. |
| 20 | Water systems can be restored | Channel state and task idempotency passed; extended water puzzle/falls are open. |
| 21 | Construction placement works | Pass for terrain placement, overlap rejection, shop cost, and supported undo. |
| 22 | Buildings persist after loading | Structure state is saved; post-process reload/reconstruction is not asserted by current smoke test. |
| 23 | World Heart requirements work | Pass for prerequisite check in progression smoke. |
| 24 | World Heart can be activated | Pass for first Heart state transition. |
| 25 | Sunlight changes the environment | Region response is implemented; before/after rendered scene is not asserted. |
| 26 | LUMI progresses visually | Tier state and model import passed; rendered tier comparison is not automated. |
| 27 | Save/load preserves important progress | Backup recovery and selected state passed; full round-trip coverage of every data field remains open. |
| 28 | No critical errors remain | No critical errors in the listed successful smoke runs; broader playthrough and target hardware remain unverified. |

## Failures found and fixed in this pass

1. `region_controller.gd`: explicit `float` annotation added for dynamic child distance during undo lookup.
2. `shop_smoke.gd`: explicit `Dictionary` annotation added for the undo return value.

The first test attempt failed to compile these paths. After both fixes, editor import, seven-region initialization, GLB animation inspection, main-scene startup, progression/save recovery, and the full shop smoke scenario passed. Shell automation must check the test marker because Godot may return a successful process code even when a GDScript parse error prevents a smoke scene from running.

## Not performed

- Full manual playthrough of all regions and all menu/HUD interactions.
- Fresh desktop visual review of day/night and restoration changes.
- Exported Windows build launch/recovery.
- Performance, memory, or FPS measurements on the exact Intel integrated GPU.
- Long-session save corruption/load stress testing.
