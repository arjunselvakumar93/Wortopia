# Lindenhof 0.2.1 — implementation and validation

## Verified public build

[Play Wortopia](https://arjunselvakumar93.github.io/Wortopia/?release=dc78f58) · [Successful Pages deployment](https://github.com/arjunselvakumar93/Wortopia/actions/runs/46801963323) · [Successful main validation](https://github.com/arjunselvakumar93/Wortopia/actions/runs/46801964916)

The live manifest reports `0.2.1-lindenhof`, built from game source `2927eb780474a0862c3cdbec6b710d40a9147a02` and published by commit `dc78f5863c18ed54d7d51c22a52947837954e7e2`. The actual live PCK and WebAssembly SHA-256 hashes match the validated files exactly:

```text
index.pck   324d7530947cc1b87436b718e84be415353316fbfc2045d3b0097b68a7859622
index.wasm  fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0
```

Actual deployed screenshots: [menu](screenshots/deployed-menu.png), [mood selection](screenshots/deployed-mood.png), [arrival](screenshots/deployed-cinematic.png), [gameplay](screenshots/deployed-gameplay.png), [Monica dialogue](screenshots/deployed-monica-dialogue.png), [inventory](screenshots/deployed-inventory.png), [journal](screenshots/deployed-journal.png), [Continue after reload](screenshots/deployed-continued.png).

The live browser journey passed actual input, key receipt, inventory/journal, IndexedDB checkpoint inspection and reload/Continue. The saved checkpoint retained stage 1, the apartment key, 25 coins, 25 XP and position. There were **zero console errors, JavaScript exceptions or failed network requests**.

Live timing on the Windows/Intel Iris Xe Chromium test host with the new Low preset: engine-ready signal **13.8 s** after navigation; **161** frame samples, mean **31.26 ms** (about **32.0 FPS**), median **33.3 ms**, 95th percentile **49.9 ms**. The first captured menu arrived at 83.7 s including explicit waits and screenshot readback; that is not the engine-ready time. This clears the 30 FPS target on this test host, but is not a universal hardware guarantee. Final visual acceptance remains with the project owner.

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

The scene-based Godot suite passes **37 checks with zero failures**, including main menu, mood selection, skippable arrival, locked apartment, keys, unique rewards, household vocabulary, greeting, incorrect order and retry, chapter completion, inventory, coins/XP, checkpoint round-trip, all three activities, reward duplication prevention, floor collision, physical movement, skeletal locomotion, malformed-save rejection and all three graphics presets. Walking through either interior's doorway automatically returns to town, and opening a panel stops movement immediately. The Wortopedia notebook scrolls to accommodate longer mistake histories.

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

The browser offers Low (640×360), Medium (800×450) and High (960×540) 3D profiles while retaining full-resolution interface text. Low is the web default and keeps the complete scene while disabling MSAA and detailed sun shadows; High enables detailed shadows. Performance measurements are taken from requestAnimationFrame samples in Chromium on this Windows/Intel Iris Xe host and describe that test environment only. They are not a universal laptop FPS guarantee. Cold-start time and slower browser/driver combinations remain optimization work.

Performance comparison using the same hardware-accelerated browser harness:

| Measurement | Actual result |
|---|---|
| Browser | Chromium new headless, Direct3D 11, Intel Iris Xe |
| Before optimization | 86 live samples; 58.32 ms mean (about 17.1 FPS); ready in 15.3 s |
| After optimization | 161 live samples; 31.26 ms mean (about 32.0 FPS); ready in 13.8 s |
| After median / 95th percentile | 33.3 ms / 49.9 ms |
| Navigation to first captured menu | 83.7 s, including deliberate waits and screenshot readback; not a pure network/loading measurement |
| JavaScript exceptions / failed resource requests | 0 / 0 |
| Reloaded checkpoint | Stage 1, key, 25 coins, 25 XP, saved position |

The Low preset clears the 30 FPS target on the test host without removing the authored town, characters or gameplay. The build remains a playable visual-review milestone, not a claim that every device will achieve that rate or that the final art bar is finished.

Listening, reading and writing each have one small functional taught exercise. Speaking, the remaining nineteen chapters, full Goethe examination coverage, Ask John AI tutoring and adaptive analytics are future work. Device/browser speech voices vary; the first listening order is bundled audio.

All model and font sources, license notices and customizations are listed in [the asset register](ASSET_LICENSES.md). No external paid service or learner backend is connected.
