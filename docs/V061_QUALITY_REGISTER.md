# v0.6.1 quality and learning resources checkpoint

Starting revision: `4ace5124ab9a773e70b24f28ad14389d1a8bf2b4`, the verified optimisation branch. The ten chapters are the feature freeze.

| Priority | Observed evidence | Work | Validation |
|---|---|---|---|
| High | Performance audit measured multi-second main-thread stalls and no demonstrated SwiftShader gameplay FPS gain | Retain staged loading and model caching. Profile the new build before any further renderer change. | Same startup audit and physical-GPU testing |
| High | Academy lists all topics and grammar but lacks searchable reference pages | Study Library with local search, topic and word-type filters, twelve results per page and existing bookmarks | Native filter checks and browser study journey |
| High | README describes schema 4 and one chapter for the public preview | Separate public preview and development branch state | Compare with current catalog and release reports |
| Medium | Vocabulary has 1,017 IDs and some blank plurals, generic examples and review-pending entries | Generate reference material directly from canonical records, preserving review flags | Generator freshness and CSV/TSV checks |
| Medium | Festival actors were created separately from ordinary placements | Reuse ordinary NPC instances, switch their positions on town/interior transitions, and gate ordinary target IDs while festival positions are active | Three native placement checks and browser festival journey |
| High | Pages root and game payloads returned HTTP 404 on 19 December 2026 | Verify Pages availability and delivered headers during approved release integration | HTTP responses, actual browser load and cache timing |

The Study Library uses the existing catalog and save bookmarks. Reading or exporting a note does not grant story rewards. The backend index remains based on the canonical sources, without generated notes duplicated in retrieval.

## Status

The initial local suites passed 179 story checks, 17 railway checks, 63 curriculum checks, 16 backend tests and five grounded evaluations. Resource generation now produces 51 files and passed the deterministic freshness check and three generator tests. Subsequent validation and matched performance samples are recorded below. The hosted optimisation baseline passed all ten Chromium chapter checks. The new branch requires its own full validation.

The first local quality export measured 49,338,860 bytes (9,192 bytes above the performance export). The documentation and pre-generated downloads live outside the PCK. A concurrent no-store Chromium audit reached the ready signal at 3.27 s cold and 7.44 s on reload, with about 25 and 24 frame callbacks per second on the menu. The concurrent workload and variance prevent claiming an improvement or regression in startup. The existing performance audit remains the stronger paired comparison. Hardware GPU, full browser memory and real hosting response headers remain unverified in this checkpoint.

The expanded build is 49,345,264 bytes. A separate local no-store Chromium sample, after the study journey finished, reached ready at 2.91 s cold and 2.31 s on reload. Menu frame callbacks averaged 36.6 and 36.2 per second. The town sample measured 4.62 callbacks per second and the cold JavaScript heap was 9.31 MB. These samples are on SwiftShader with substantial timing variability compared with the earlier performance audit. They establish the bounded library does not require rendering every vocabulary entry at startup, and do not establish a hardware GPU gain.

The festival now aliases eight existing actors in place of eight additional instantiated NPCs. Ordinary room positions return when leaving the festival town. This avoids visible duplicate festival actors while preserving earlier chapter models and interaction IDs. Native checks now pass 182 assertions. The updated festival browser replay passed as recorded below. Remaining engineering work includes a continuous campaign test and representative device and accessibility review. No historical assets, license notices or prior evidence were removed.

The fresh-save continuous browser attempt reached Monica, entered the apartment and inspected the bed, table and refrigerator. Corrected approach points avoid the solid table and bakery counter while remaining within interaction range. The final replay completed Chapter 1 at the original 125 XP and 55 coins and activated Chapter 2 from the journal without injecting a fixture. Chapters 2–10 remain unverified as a single uninterrupted campaign.

The latest placement export is 49,346,080 bytes. The local Chapter 10 replay initially reached the town but stopped on the path from the restaurant at x=3.58, z=12.13. The approach now uses z=13. The revised full festival journey passed with 995 XP, 230 coins and 65 claims. [Festival mayor and reused actors](screenshots/v061-quality-mayor.png) · [Free exploration at High](screenshots/v061-quality-festival.png) · [Restored campaign](screenshots/v061-quality-campaign.png).

## Matching cached-profile comparison

| Chromium SwiftShader metric | Chapter 10 freeze | Performance branch | Quality branch |
|---|---:|---:|---:|
| Cold game-ready time | 3.54 s | 3.00 s | 3.03 s |
| Warm cached revisit | 3.28 s | 2.85 s | 3.06 s |
| Longest warm task | 4.24 s | 3.33 s | 4.08 s |
| Cold menu callbacks per second | 5.03 | 37.14 | 36.55 |
| Warm menu callbacks per second | 4.93 | 37.35 | 36.35 |
| Export size | 49,330,323 B | 49,329,668 B | 49,346,080 B |

These are individual local samples using the same audit and 960×540 viewport, with verified zero payload transfer bytes on each cached revisit. The quality sample's playable town callback rate was 4.64 per second and cold JavaScript heap was 10.97 MB (excluding Wasm linear memory and GPU allocations). Warm-ready time and longest task were slightly higher than the earlier optimised sample. Timing variation prevents a universal performance claim. The menu gains are retained and the added transfer package is about 16 KB larger than the performance revision. Study Library opening/search timing was exercised functionally; its precise response latency was not instrumented.

## Final validation checkpoint

The previous hosted run 50553506906 passed native, backend, curriculum and browser Chapters 1–7 before Chapter 8 navigation stopped near the restaurant approach. The revised Chapter 8 route uses the clear lane at z=12; the full local replay passed with 790 XP, 185 coins and 50 claims. The first rerun retained all existing coverage. [Hosted run](https://github.com/arjunselvakumar93/Wortopia/actions/runs/50621785642).

A fresh Godot 4.7.2 web export completed successfully with the 0.6.1 HTML build metadata, a 39,514,754-byte WASM and a 9,502,572-byte PCK. The generator verified all 51 files and its three tests passed. A scan of 90 Markdown documents found zero missing local link targets. The feature branch preserves the canonical vocabulary and story catalogs and the tutor backend.

Hosted run 50621785642 passed the compile, backend, resource, native, curriculum, export, smoke and Chapters 1–5 checks, then exceeded the 45-second movement timeout during Chapter 6 on the 18-unit town crossing. The player was still moving in diagnostics. Splitting the crossing into shorter waypoints preserved the normal keyboard controls and all assertions. The complete local Chapter 6 replay passed with 552 XP, 145 coins and no browser errors. The subsequent full hosted run retained every journey and allowed 120 minutes for the chapter step, given the observed 48-minute runtime before the Chapter 6 timeout.

The final local Chapter 9 Chromium replay passed on the versioned export with 885 XP, 205 coins and 57 claims. Combined with earlier hosted Chapter 1–7 results and the corrected local Chapters 6 and 8, the local Chapter 10 and Study Library replays, each chapter has passing evidence. The final full regression run (50627915570, source revision 9d25d6ddc98824d5a47771aef90dc5a3a1986bb5) passed. [Current hosted validation](https://github.com/arjunselvakumar93/Wortopia/actions/runs/50627915570).

## Hosted release validation

Run 50627915570 completed successfully in 1h 30m 5s on source commit `9d25d6ddc98824d5a47771aef90dc5a3a1986bb5`. It passed 182 story, 17 railway, 63 curriculum, 16 backend, five grounded evaluation and three generator checks, verified 51 generated files, compiled and exported the game, passed browser smoke, all ten independent Chromium chapter journeys, the Study Library replay, and the fresh-save Chapter 1 to Chapter 2 transition. Chapter 10 and the Study Library ended at 995 XP, 230 coins and 65 claims. [Successful workflow](https://github.com/arjunselvakumar93/Wortopia/actions/runs/50627915570).

The downloaded hosted web artifact contains 48,905,063 bytes uncompressed, including its manifest and .nojekyll. Its manifest records v0.6.1 and the validated source commit. The WASM SHA-256 is FC74679E3B97F76878947FCD4FBE1268CBFA6188182A2E33BBC3F5DC9BFA57D0, which matches the local pinned export. Its PCK is 9,061,480 bytes; the corresponding Windows export PCK is 9,502,572 bytes. Both were tested in their respective browser environments. [Hosted web artifact](https://github.com/arjunselvakumar93/Wortopia/actions/runs/50627915570/artifacts/17370333031) and [browser diagnostics](https://github.com/arjunselvakumar93/Wortopia/actions/runs/50627915570/artifacts/17369848698).

The full regression gate is green. Release integration still requires approval, an eligible and configured Pages source, public smoke and existing-save verification, representative hardware/browser performance testing, and independent linguistic review. Continuous campaign coverage ends at Chapter 2 activation; fixture-based coverage verifies the remaining chapter journeys.
