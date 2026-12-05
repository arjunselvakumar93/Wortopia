# Wortopia v0.4.0 issue ledger

Last updated: 2026-12-05

This ledger records independently reproduced behavior. A passing export or unit-style callback is not treated as proof of a working player journey.

| ID | Reproduction and observation | Root cause | Repair / status | Verification |
|---|---|---|---|---|
| V040-000 | Start a new game, skip the arrival, and walk forward from the station. A large dark-green rectangle enters the lower-right viewport. | MSD's translucent 3D nameplate billboard was close enough to the camera to expand across the near plane; static sign boards were also allowed to intersect camera paths. | Added near-camera visibility ranges to both nameplate layers and camera collision to overhead sign boards, then regenerated the baked village. | Reproduced before repair in the packaged v0.4.0 build; repeated the same Chromium keyboard journey after repair and visually confirmed an unobstructed viewport. |
| V040-001 | Open the public game at 960×600, start a story, press `J`. Location rows draw through the Return button and HUD panels remain visually busy behind the modal. | The journal used one fixed-height `Label` for content taller than its panel. | Replaced the body with a bounded `ScrollContainer`; HUD layering remains under review for smaller aspect ratios. | Godot chapter suite passes; packaged browser screenshot gate added. |
| V040-002 | Start a new game and skip the arrival. Monica's notification is white text directly over a bright town background. | Toast text had outline only and no backing surface. | Added an opaque, high-contrast toast panel with guarded timeout behavior. | Packaged Chromium journey passes with no page/runtime errors. |
| V040-003 | In gameplay, inspect the upper-right HUD below Menu. The small build label overlaps nearby content and is difficult to read. | Version text occupied a narrow fixed rectangle beneath the menu. | Removed redundant in-game version text; the version remains prominent on the main menu and runtime log. | Screenshot inspection at 1280×720. |
| V040-004 | Run the headless suites where `user://` is not writable. Tests abort after null `FileAccess` calls even though Godot can return a nominal process status. | Test setup assumed the OS profile directory was writable. CI also matched exact count strings instead of relying on suite exit status plus a generic zero-failure result. | Test execution now uses explicit writable profiles locally; CI accepts expanding check totals and still requires zero failures. Additional defensive file handling is pending. | 37 chapter and 44 curriculum checks pass with an isolated writable profile. |
| V040-005 | Review the deployment workflow. It exports WebAssembly but never drives the exported package. | Browser journeys existed only as ignored local tooling. | Added a tracked Playwright smoke gate that opens the package over HTTP, waits for the v0.4.0 runtime signal, uses mouse/keyboard input, and uploads screenshots/logs. | Final local Chromium package: 3.100 s to ready, 12.561 s full journey, 0 page errors, 0 failed requests, 0 runtime errors. |
| V040-006 | Load the current public v0.3.1 build and complete the existing scripted journey. | No deployment failure reproduced; package is valid but first-load time and frame pacing are weaker than the release report conveyed. | Performance and loading UX remain active v0.4.0 work. | Public Chromium run: ready signal 13.05 s; journey completion 69.94 s; median frame 33.2 ms (~30 FPS); 0 failed requests. |
| V040-007 | Export the 535-object expansion and start it in Chromium. Three dynamically selected character variants emit resource-loader errors although source/headless tests pass. | Models referenced only through runtime filename strings were not dependency-discovered by the Godot exporter. The original smoke test did not fail on Godot console errors. | Reused character variants already present in the export dependency graph and made any browser console `ERROR:` / `SCRIPT ERROR` fail the workflow. | Corrected local package: 0 page errors, 0 failed requests, 0 Godot runtime errors. |
| V040-008 | Run the full packaged story journey at the expanded build's browser frame pacing. The player stops about two metres from Monica but the prompt can miss the old 2.65 m threshold. | Frame-time-dependent stopping and path curvature left too little interaction tolerance for NPCs and doors. | Increased only general NPC/door reach to 3.2 m; vocabulary objects retain their 2.8 m physical range. | Regenerated package passed the full story/save/reload journey: schema-4 stage 1 restored, 0 page errors, 0 failed requests. |

## Confirmed preserved systems

- Public main menu, mood choice, arrival, movement, Monica interaction, save reload, Academy entry, and WebGL initialization.
- 1,017 catalog entries; all 960 supplied source rows accounted for across 26 categories.
- 150 listening, 150 reading, 100 writing, 20 grammar, and four mini-game definitions.
- 535 registered and reachable vocabulary objects: 215 across the apartment, bakery, supermarket, and station plus 320 across ten new town learning locations.
- Schema-4 saves and migration coverage from schema 2.

## Honest release boundary

The ten additional town interiors now have physical entrances, inspectable catalog-backed objects, location-specific missions, return routes, finalized named characters where specified, save integration, and rendered inspection evidence. Their furnishings use the current licensed CC0 library; some abstract concepts still use consistent teaching markers rather than bespoke literal meshes. Chapters 2–10 do not yet have complete physical mission chains and must not be reported as complete.
