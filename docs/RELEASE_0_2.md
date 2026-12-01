# Lindenhof 0.2 — implementation and validation

## Verified public build

[Play Wortopia](https://arjunselvakumar93.github.io/Wortopia/?release=13dede2) · [Successful Pages deployment](https://github.com/arjunselvakumar93/Wortopia/actions/runs/46755512308) · [Successful main validation](https://github.com/arjunselvakumar93/Wortopia/actions/runs/46755515409)

The live manifest reports `0.2.0-lindenhof`, built from game source `6d610efba52cbeff0610a4f121eef9bcc4216cd2` and published by commit `13dede2dc974d35f5b7342e25cb5faa18d1387c4`. The actual live PCK and WebAssembly SHA-256 hashes match the validated files exactly:

```text
index.pck   2a772eeadee3ff2945ebbc6f61207b75b7a04d70821d00a092dc61eb8240a8d7
index.wasm  fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0
```

Actual deployed screenshots: [menu](screenshots/deployed-menu.png), [mood selection](screenshots/deployed-mood.png), [arrival](screenshots/deployed-cinematic.png), [gameplay](screenshots/deployed-gameplay.png), [Monica dialogue](screenshots/deployed-monica-dialogue.png), [inventory](screenshots/deployed-inventory.png), [journal](screenshots/deployed-journal.png), [Continue after reload](screenshots/deployed-continued.png).

The live browser journey passed actual input, key receipt, inventory/journal, IndexedDB checkpoint inspection and reload/Continue. The saved checkpoint retained stage 1, the apartment key, 25 coins, 25 XP and position. There were **zero console errors, JavaScript exceptions or failed network requests**.

Live timing on the Windows/Intel Iris Xe Chromium test host: engine-ready signal **15.3 s** after navigation; **86** frame samples, mean **58.32 ms** (about **17.1 FPS**), median **50.1 ms**, 95th percentile **116.7 ms**. The first captured menu arrived at 95.7 s including explicit waits and screenshot readback; that is not the engine-ready time. These results remain below the desired smoothness target. Performance and final visual acceptance remain open work, rather than being declared complete because the game renders.

## Baseline and replacement

The baseline Godot project at `a90443d` did not parse its main scene. The public website served a separate 2D canvas game. [The independent audit](OVERHAUL_AUDIT.md) records the source defects and observed deployment discrepancy.

The replacement introduces a licensed 3D neighbourhood, distinct rigged characters, a following collision-aware camera, furnished apartment and bakery, a train station, dialogue portraits, a mood screen, local checkpoints, and a complete five-objective opening chapter. The compact town includes timber facades on all sides, terracotta roofs, shutters, flower boxes, a fountain, cafe tables, benches, streetlights, gardens and a park pond.

Static geometry is generated once and saved as a compressed scene. The browser does not reconstruct hundreds of source meshes at every launch. The original source composition and a regeneration script remain in the project.

## Evidence gallery

These are actual game renders. Native captures use full-resolution 3D and detailed sun shadows. Browser captures use the browser graphics profile; they must not be confused with the native quality setting.

| Before | After |
|---|---|
| [Public menu](screenshots/before-deployed.png) | [3D main menu](screenshots/after-main-menu.png) |
| [Public mood screen](screenshots/before-mood.png) | [Illustrated mood screen](screenshots/after-mood.png) |
| [Public 2D world](screenshots/before-gameplay.png) | [3D square and HUD](screenshots/after-town-square.png) |

Additional native renders: [station and train](screenshots/after-railway-station.png), [residential street](screenshots/after-residential.png), [Leo](screenshots/after-leo.png), [Monica](screenshots/after-monica.png), [Angel](screenshots/after-angel.png), [apartment](screenshots/after-apartment.png), [bakery](screenshots/after-bakery.png), [Joseph and dialogue portrait](screenshots/after-joseph-dialogue.png), [listening activity](screenshots/after-listening.png).

Browser renders: [main menu](screenshots/web-menu.png), [mood screen](screenshots/web-mood.png), [arrival](screenshots/web-cinematic.png), [walking](screenshots/web-gameplay.png), [Monica dialogue](screenshots/web-monica-dialogue.png), [inventory](screenshots/web-inventory.png), [journal](screenshots/web-journal.png), [after reload and Continue](screenshots/web-continued.png).

## Functional validation

The scene-based Godot suite passes **34 checks with zero failures**, including main menu, mood selection, skippable arrival, locked apartment, keys, unique rewards, household vocabulary, greeting, incorrect order and retry, chapter completion, inventory, coins/XP, checkpoint round-trip, all three activities, reward duplication prevention, floor collision, physical movement, skeletal locomotion and malformed-save rejection. Walking through either interior's doorway automatically returns to town, and opening a panel stops movement immediately. The Wortopedia notebook scrolls to accommodate longer mistake histories.

The browser journey uses actual mouse and keyboard events. It starts a new story, skips the arrival, walks to Monica, interacts using E, receives keys, opens inventory and journal, checks a smaller viewport, reads the game's IndexedDB checkpoint, reloads the page and continues. The recorded checkpoint contains stage 1, apartment keys, 25 coins, 25 XP and Leo's saved position. Browser resource requests and JavaScript errors are checked separately from native script tests.

GitHub Actions imports the clean source checkout, runs the same chapter suite and exports the single-threaded web build. The source branch is validated before main is updated. The existing branch-based Pages Actions pipeline serves the validated static export from `docs/`; the repository's Pages publishing settings remain unchanged.

## Opening walkthrough

1. New game → Abenteuer. Watch the arrival or press Esc to skip.
2. Walk north from the station to Monica, left of the fountain. Press E and thank her for the key.
3. Go to Lindenhof 4 on the west side. Press E at its front door.
4. Inspect the bed, table and refrigerator using E. Exit through the foreground doorway.
5. Meet Angel near Lindenhof. Choose “Ich heiße Leo. Freut mich!”
6. Enter Joseph's bakery across the square. Walk to the counter, read his lesson and order “Ein Brötchen, bitte.”
7. Collect the chapter reward. Progress autosaves. Return later through Continue.

Controls: WASD/arrows move, Shift runs, held right mouse rotates the camera, wheel zooms, E interacts, Tab opens the bag, M opens the town guide, J opens the journal and Esc pauses/closes panels. Pause contains explicit save/load controls. S is never a save shortcut.

## Art, education and performance limits

The character models are small stylized pack characters customized with clothing materials and accessories. They are a substantial change from primitive placeholder bodies; they are not bespoke cinematic-quality rigs. Expressions and reactions use the supplied skeletal clips. The environment is stylized, rather than a photorealistic European town. Interiors use open-top camera-friendly room shells. The station train is decorative, the market is a small outdoor interaction, and the town guide is textual rather than an interactive minimap.

The browser renders 3D through a 960×540 viewport while retaining sharp interface text. Contact shadows are the default; detailed sun shadows are available in Settings and cost more GPU time. Performance measurements are taken from requestAnimationFrame samples in Chromium on this Windows/Intel Iris Xe host and describe that test environment only. They are not a universal laptop FPS guarantee. Further optimization remains necessary, particularly cold-start time and slower browser/driver combinations.

Recorded local browser journey before final live verification:

| Measurement | Actual result |
|---|---|
| Browser | Chromium new headless, Direct3D 11, Intel Iris Xe |
| Sampling | 84 frame intervals while standing in the playable scene after movement |
| Mean frame interval | 60.11 ms (about 16.6 FPS) |
| Median / 95th percentile | 66.5 ms / 83.4 ms |
| Navigation to first captured menu | 91.7 s, including a deliberate warm-up wait and screenshot readback; not a pure network/loading measurement |
| JavaScript exceptions / failed resource requests | 0 / 0 |
| Reloaded checkpoint | Stage 1, key, 25 coins, 25 XP, saved position |

These timings remain below the desired smoothness target. The build is a playable visual-review milestone, not a claim that performance or the final art bar is finished.

Listening, reading and writing each have one small functional taught exercise. Speaking, the remaining nineteen chapters, full Goethe examination coverage, Ask John AI tutoring and adaptive analytics are future work. Device/browser speech voices vary; the first listening order is bundled audio.

All model and font sources, license notices and customizations are listed in [the asset register](ASSET_LICENSES.md). No external paid service or learner backend is connected.
