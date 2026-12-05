# Wortopia v0.4.0 — Stable World Expansion

Release date: 2026-12-05  
Live target: <https://arjunselvakumar93.github.io/Wortopia/>

## Verified scope

Wortopia v0.4.0 repairs the reproduced viewport obstruction, strengthens packaged-browser validation, and expands the physical learning world. It preserves the 1,017-entry reconciled curriculum and schema-4 progress model from v0.3.1.

| Location | Interactive vocabulary |
|---|---:|
| Apartment living room | 20 |
| Apartment bedroom | 20 |
| Apartment kitchen | 35 |
| Apartment bathroom | 20 |
| Bakery | 30 |
| Supermarket | 60 |
| Railway station | 30 |
| German school | 35 |
| Hospital | 35 |
| Raayan's restaurant | 40 |
| Library | 25 |
| Post office | 25 |
| Town hall | 25 |
| Clothing shop | 40 |
| Workplace | 35 |
| Police station | 20 |
| Park and town streets | 40 |
| **Total** | **535** |

Each new location has a physical town portal, interior, return route, catalog-backed objects, saved discovery progress, and a non-farmable physical clue mission. Doctor Angel, Raayan, David, Micheal, and Alex are present in their specified locations; John Durairaj remains the grammar teacher.

## Curriculum and activities

- 960 / 960 supplied source rows reconciled across 26 categories and 30 source tables.
- 1,017 accessible catalog entries; 102 prior stable IDs preserved; 0 unresolved source rows.
- 150 listening, 150 reading, 100 structured writing, 20 grammar, and four reusable mini-game definitions.
- 60 prerecorded German MP3 activities plus 90 browser/device German speech activities.
- The project uses original exercises and does not claim Goethe-Institut endorsement or guaranteed exam success.

## Repaired defects

- Reproduced the dark-green obstruction with normal keyboard movement and traced it to a 3D NPC nameplate billboard crossing the camera near plane.
- Added near-camera visibility safety for both nameplate layers and camera collision for overhead sign boards.
- Replaced the overflowing journal body with a scroll container.
- Added an opaque notification panel and removed redundant overlapping version text.
- Detected and fixed three web-only missing-character resources caused by dynamic export dependencies.
- Made browser console errors fail CI.

The detailed reproduction ledger is in [V040_ISSUE_LEDGER.md](V040_ISSUE_LEDGER.md).

## Validation evidence

- Godot story/integration suite: **37 checks, 0 failures**.
- Curriculum/world/save suite: **55 checks, 0 failures**.
- Packaged Chromium smoke: **0 page errors, 0 failed requests, 0 Godot runtime errors**.
- Local expanded package Chromium: **3.100 seconds to the Godot ready signal** and **12.561 seconds for the complete mouse/keyboard smoke journey**.
- Final packaged story/save/reload journey: **11.749 seconds to ready**, **70.405 seconds end-to-end**, schema-4 save restored at story stage 1, 0 page errors, and 0 failed requests.
- Frame sampling: **200 samples**, median **33.3 ms**, p95 **33.4 ms**, mean **30.16 ms** (about 30–33 FPS in Chromium headless on Intel Iris Xe).
- Ten native-rendered location screenshots were captured and visually inspected after furnishing.
- README local links: **24 checked, 0 missing** before final packaging.

These measurements describe the actual test environment and are not generalized hardware claims.

## Save compatibility

Schemas 2, 3, and 4 load into schema 4 while retaining tested story, inventory, and currency state. Incomplete saves are rejected without replacing the current valid in-memory state. The release does not require clearing browser storage.

## Asset and license status

No new third-party pack was introduced. The expanded rooms reuse the registered CC0 Kenney town, furniture, food, train, and character assets. Noto font, Godot, and asset notices remain intact in [ASSET_LICENSES.md](ASSET_LICENSES.md).

## Honest limitations

- Chapter 1 remains the only complete physical story chain. Chapters 2–10 are not represented as finished.
- Speaking remains unimplemented.
- Writing assessment is deterministic and structured, not comprehensive AI evaluation.
- Some abstract words use consistent teaching markers because no literal mesh is appropriate or available in the licensed library.
- Firefox completes the same mouse/keyboard smoke journey with 0 page, request, or Godot runtime errors. Headless screenshot readback is substantially slower than Chromium in this environment and is not used as a performance comparison.
