# Wortopia v0.6.1 browser performance audit

The optimisation branch starts at Chapter 10 revision `f147d26d88d7f49d21f6dbd60eb42164d9dd1b0a`. Both builds use Godot 4.7.2, single-threaded WebAssembly and the same art, curriculum and campaign data.

## Measured comparison

Local Playwright Chromium, 960 × 540 and the same loopback server and cache headers for both exports. Chromium reported ANGLE Vulkan with SwiftShader, so these are software-rendered results. Cold means a new browser context. Warm means a reload in that context. The test server sends `no-store`, so both measured runs fetched the WebAssembly and game pack again. Browser hardware, WAN throughput and production caching can yield different results.

| Metric | Baseline cold | Optimised cold | Baseline reload | Optimised reload |
| --- | ---: | ---: | ---: | ---: |
| Navigation to game-ready signal | 5.74 s | 3.66 s | 5.66 s | 5.29 s |
| Menu frame callbacks per second | 3.58 | 26.64 | 3.47 | 35.73 |
| Long tasks observed by end of menu sample | 33 | 11 | 31 | 14 |
| Longest task observed by end of menu sample | 7.05 s | 4.80 s | 6.63 s | 5.88 s |
| Browser JS heap at game-ready signal | 8.68 MB | 8.64 MB | 9.12 MB | 11.36 MB |
| Browser main-thread task time at game-ready signal | 4.48 s | 3.40 s | 4.76 s | 4.80 s |

This is one instrumented pair. An earlier baseline pair measured 3.70 s cold and 3.17 s on reload, so startup timings vary substantially between runs. Reduced menu rendering demand is the clearest result. An eight-second playable town sample measured 3.38 frame callbacks per second before and 2.92 after. The test establishes no gameplay FPS gain on this software renderer. Callback rate is distinct from rendered GPU frames. JavaScript heap excludes WebAssembly linear memory, graphics allocations and other browser processes. No full-process or dedicated GPU memory measurement was obtained. Firefox’s test process crashed while creating a page, before loading either export.

Both samples retain the first full town render. The long task trace showed stalls overlapping or following the game-ready signal, and it cannot attribute those stalls to specific driver or Wasm functions. A representative physical GPU and a shipping-browser trace are still needed to separate shader warm-up, rendering, compilation and CPU contention. The combined export was 49,330,323 bytes before and 49,329,668 after. The 39,514,754-byte WebAssembly file is unchanged and accounts for about 80% of the export. The game pack is about 9.49 MB.

## Changes and trade-offs

- The web shell gives download progress and names the engine and world preparation phases. It keeps the loading panel visible until the game signals that its UI is ready. World preparation yields between the large room-building batches on web, avoiding one uninterrupted script call through all interiors. Godot loads the pack before scene construction and the game still constructs the same locations in the original order. This preserves world discovery IDs.
- The web menu keeps its 3D town backdrop as a rendered frame. It resumes continuous 3D rendering for the arrival cinematic and gameplay and refreshes the frame when graphics settings resize the viewport. The idle camera pan remains available in native builds.
- World object construction indexes vocabulary by its existing normalised display string and retains the first match. Repeated imported assets reuse their packed scene and bounds, so repeated props keep their geometry and placement without repeating model traversal.
- Gameplay indexes stationary vocabulary objects in 16-metre cells. The nearest-object and Vocabulary Vision checks examine nearby cells and clear labels and focus when objects leave range. Settlement geometry, NPC definitions and story logic remain in place. Inactive NPC animation and visibility updates remain candidates for targeted profiling.
- Resource reads and instantiation are still synchronous within each construction batch. Web startup uses cooperative frame yields. A future lazy-loading design needs to preserve save re-entry, object identifiers, discovery totals and inter-room transitions. A smaller WebAssembly template or server-side compression could reduce delivery time, but changing template features or hosting cache policy needs separate validation.

## Validation and evidence

Local checks passed 176 native story, 17 railway and 63 curriculum checks, 16 Ask John backend tests and five grounded evaluations. Chromium packaged smoke and fresh Chapter 1 onboarding passed. The local fixture-based Chromium Chapters 2–10 regression is running against the optimised export. Results are in `build/perf-regression`.

Run `node tools/browser/startup-audit.cjs` with `GAME_URL` pointing to the served export. `AUDIT_OUTPUT` selects the output directory and `AUDIT_BROWSER` selects Chromium or Firefox. The tool writes resource timing, long tasks, frame intervals, Chromium process metrics and renderer information. Keep other browser jobs idle during the timing run.

- [Loading screen](screenshots/performance-loading.png), captured while the actual Wasm request was held in the local browser to keep the panel visible.
- [Baseline menu](screenshots/performance-baseline-menu.png) and [optimised menu](screenshots/performance-optimized-menu.png).
- [Optimised town gameplay](screenshots/performance-optimized-town.png).
