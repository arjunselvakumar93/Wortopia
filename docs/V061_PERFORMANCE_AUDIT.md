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

This is one instrumented pair. An earlier baseline pair measured 3.70 s cold and 3.17 s on reload, so startup timings vary substantially between runs. Reduced menu rendering demand is the clearest result. An eight-second playable town sample measured 3.38 frame callbacks per second before and 2.92 after. The test establishes no gameplay FPS gain on this software renderer. Callback rate is distinct from rendered GPU frames. JavaScript heap excludes WebAssembly linear memory, graphics allocations and other browser processes. No full-process or dedicated GPU memory measurement was obtained.

Headless Firefox first crashed when launched inside the sandbox. Both exports subsequently ran outside it with no recorded browser errors. During concurrent local regression work, the baseline and optimised builds reached the menu at 41.42 s and 33.24 s cold and at 23.03 s and 23.77 s on reload. Menu frame callbacks rose from 14.32 to 37.05 per second cold and from 17.80 to 46.56 on reload. The startup times include contention and the Firefox run did not expose Long Tasks or Chromium’s process metrics.

Both samples retain the first full town render. The long task trace showed stalls overlapping or following the game-ready signal, and it cannot attribute those stalls to specific driver or Wasm functions. A representative physical GPU and a shipping-browser trace are still needed to separate shader warm-up, rendering, compilation and CPU contention. The combined export was 49,330,323 bytes before and 49,329,668 after. The 39,514,754-byte WebAssembly file is unchanged and accounts for about 80% of the export. The game pack is about 9.49 MB.

An offline compression trial with the final export measured 10.19 MB gzip or 8.30 MB Brotli for WebAssembly, and 6.15 MB gzip or 5.41 MB Brotli for the game pack. Those byte counts indicate a possible transfer saving on a server that negotiates compressed responses. The loopback timings used the uncompressed files. The largest raw assets include the two Noto fonts at 2.05 MB and 1.23 MB and individual character models around 0.24–0.27 MB. Neither model simplification nor font subsetting was applied.

## Changes and trade-offs

- The web shell gives download progress and names the engine and world preparation phases. It keeps the loading panel visible until the game signals that its UI is ready. World preparation yields between the large room-building batches on web, avoiding one uninterrupted script call through all interiors. Godot loads the pack before scene construction and the game still constructs the same locations in the original order. This preserves world discovery IDs.
- The web menu keeps its 3D town backdrop as a rendered frame. It resumes continuous 3D rendering for the arrival cinematic and gameplay and refreshes the frame when graphics settings resize the viewport. The idle camera pan remains available in native builds.
- World object construction indexes vocabulary by its existing normalised display string and retains the first match. Repeated imported assets reuse their packed scene and bounds, so repeated props keep their geometry and placement without repeating model traversal.
- Gameplay indexes stationary vocabulary objects in 16-metre cells. The nearest-object and Vocabulary Vision checks examine nearby cells and clear labels and focus when objects leave range. Settlement geometry, NPC definitions and story logic remain in place. Inactive NPC animation and visibility updates remain candidates for targeted profiling.
- Resource reads and instantiation are still synchronous within each construction batch. Web startup uses cooperative frame yields. A future lazy-loading design needs to preserve save re-entry, object identifiers, discovery totals and inter-room transitions. A smaller WebAssembly template or server-side compression could reduce delivery time, but changing template features or hosting cache policy needs separate validation.

## Validation and evidence

Local checks passed 176 native story, 17 railway and 63 curriculum checks, 16 Ask John backend tests and five grounded evaluations. Chromium packaged smoke, fresh Chapter 1 onboarding and all nine fixture-based Chromium journeys for Chapters 2–10 passed on the optimised export. The Chapter 10 run finished with 995 XP, 230 coins and 65 reward claims, including reload and learning-access checks. Results are in `build/perf-regression`. The branch and its validation are local.

Run `node tools/browser/startup-audit.cjs` with `GAME_URL` pointing to the served export. `AUDIT_OUTPUT` selects the output directory and `AUDIT_BROWSER` selects Chromium or Firefox. The tool writes resource timing, long tasks, frame intervals, Chromium process metrics and renderer information. Keep other browser jobs idle during the timing run.

For a cache experiment, set `WORTOPIA_AUDIT_CACHE=1` for both the loopback server and audit. The server then permits caching the Wasm and pack for ten minutes and the audit revisits from a blank page. `AUDIT_PROFILE` optionally selects an isolated persistent browser profile. Confirm cache hits using the measured resource transfer sizes. The default browser regression server still uses `no-store`.

With separate fresh persistent Chromium profiles and caching enabled, both game payloads transferred zero network bytes on revisit. Game-ready time was 3.54 s cold and 3.28 s warm on the baseline, and 3.00 s cold and 2.85 s warm on the optimised build. The warm longest task fell from 4.24 s to 3.33 s. A temporary browser context still transferred both payloads in the cache-enabled experiment, which is why the verified cache-hit result uses persistent profiles.

- [Loading screen](screenshots/performance-loading.png), captured while the actual Wasm request was held in the local browser to keep the panel visible.
- [Baseline menu](screenshots/performance-baseline-menu.png) and [optimised menu](screenshots/performance-optimized-menu.png).
- [Optimised town gameplay](screenshots/performance-optimized-town.png).

## Responsiveness checkpoint

The fix branch separates the web menu and optional learning catalog from 3D world preparation. Expanded interiors materialize on first entry or save restoration, with planned stable discovery IDs and original location totals. The web loading overlay displays the active stages; vocabulary creation yields after a bounded batch. Off-screen NPC animation pauses and HUD refresh is limited on web. Low uses 50% render resolution and a 30 FPS engine cap. The menu reuses a crop of an existing genuine town capture.

The dedicated local Chromium startup regression passed with menu 2,120 ms, selected world startup 3,879 ms, maximum menu heartbeat gap 135 ms, no errors and successful Low-quality railway save restoration (one loaded area, 30 objects). Earlier local native checks passed 182 story, 63 curriculum and 17 railway checks before the final startup changes. See the hardware investigation and world report below for subsequent results. Baseline audit recorded public preview cold/warm 5.665/5.079 s and longest tasks 6.221/6.191 s; development export 16.435/3.578 s, longest tasks 5.287/4.321 s. Timing variance and software rendering limit comparisons.

## Hardware startup investigation

The earlier matched hardware pair on Intel Iris Xe contained two distinct stalls. Re-reading the raw `gameplay.longTasks` and heartbeat records uncovered a much longer first town render than the menu-only table showed. All measurements here use local single-threaded Godot 4.7.2 exports. Network delivery to a public website is outside the measurement.

| Revision | Cold / cached menu (s) | Cold menu task / heartbeat gap (s) | Longest task through town / gap (s) |
|---|---:|---:|---:|
| Responsive baseline 931e21b | 10.909 / 1.935 | 10.260 / 10.307 | 78.033 / 78.115 |
| Decorative pass dae29ee | 11.243 / 1.795 | 9.949 / 9.992 | 69.327 / 69.377 |
| Kitchen fix 2ec982d, run 1 | 4.857 / 1.274 | 4.519 / 4.624 | 40.199 / 40.273 |
| Run 2 | 4.315 / 1.223 | 3.975 / 4.075 | 39.325 / 39.378 |
| Run 3 | 4.669 / 1.506 | 4.218 / 4.239 | 39.952 / 40.001 |

These are separate sessions using the same browser build, viewport, driver, launch flags and cache policy. The fixed shader configuration is unchanged. Variation between days cannot be attributed to an application speedup. Cold means a new browser profile. Driver and OS caches were not purged. The exact historical 10-second tasks were not GPU-traced.

### Where the thread blocks

The 2ec982d CDP timeline records streaming WebAssembly instantiation from 213 to 454 ms including compilation. The PCK response finished at 209 ms and WASM at 420 ms. Streaming compilation and instantiation overlap, so separate exclusive costs cannot be assigned. The engine start mark is at 459 ms, the first application menu-preparation mark at 4,468 ms and ready at 4,620 ms. Two synchronous WebGL LINK_STATUS (35714) queries account for 2,959 ms of a 4,257 ms task before the first menu mark. These are base-pass and instanced programs. The mark follows save loading, so it is an upper bound on the beginning of application code.

The catalog starts at 6,519 ms and town construction at 6,569 ms. The world-ready mark is at 7,520 ms. The first draw then holds the main thread in a 41,359 ms animation callback. Sixteen LINK_STATUS queries over half a second account for 37,463 ms. One 2,826 ms GetProgramiv call coincides with 2,825 ms in WaitForGetOffset and 2,812 ms of ANGLE worker activity. These are overlapping intervals. The final ready event after skipping the introduction arrives at 49,896 ms. In the complete trace, context creation took 34 ms across three calls and 1,943 texImage2D calls took 42 ms of synchronous submission time. GPU completion, driver startup, pack processing and texture transfer costs are not individually isolated. The evidence identifies blocking program link checks in the graphics path. It cannot divide translation, compiler and driver costs more precisely.

Two isolated exports reduced OpenGL light limits. Two forward lights and four total light slots still yielded 21.2 seconds between world-ready and the post-intro mark. One and two slots yielded 55.6 and 56.2 seconds around a 43.3-second unchanged control. All retained 18 long program checks. These experiments used the earlier 10bb1c6 build, and the unchanged project settings were retained. Splitting more scene construction across frames does not yield inside a synchronous renderer call. The single-threaded shell cannot repaint or animate real progress during that call. Faking link completion risks invalid programs. A renderer with asynchronous link handling or worker isolation would require separate compatibility and deployment work. No engine fork or hosting change was made.

### Responsiveness and resource use

Chromium 159.0.8154.6 reported ANGLE D3D11 on Iris Xe, driver 30.0.101.3111. The three 2ec982d cold menu samples recorded 30 callbacks/s. Town samples after the stall recorded 59.51, 59.63 and 59.38 callbacks/s. Warm menu samples recorded 60.01, 30.00 and 60.01 callbacks/s with longest tasks of 1,034, 959 and 1,197 ms and heartbeat gaps of 1,091, 1,046 and 1,213 ms. Callback rates are browser scheduling measurements. Rendered FPS is unknown. Cold menu browser process CPU time summed to 9.16–9.27 CPU seconds per eight-second sample, town 7.13–7.75. JS heap snapshots were 8.97–9.24 MB and 12.82–13.74 MB respectively. Total memory and GPU utilization were not measured.

The readiness signal is earlier than a confirmed response to input. A separate observer-enabled keyboard and mouse journey opened the mood chooser at 5.961 s cold and 3.234 / 2.310 s on two returns. New Game confirmation to control took 31.632 s cold. Continue took 2.800 / 2.208 s cached. Movement registered within 226 ms of control in each case. Both return visits transferred zero WASM and PCK bytes.

Three isolated Low journeys took 42.039, 39.879 and 41.483 s from confirmation to control. Railway entry took 300, 299 and 306 ms, versus the older 359–360 ms software-rendered samples on a different renderer. All three restored Low and all 30 station objects after reload. Post-menu heartbeat gaps were under 134 ms and station samples recorded about 30 callbacks/s. Firefox smoke passed in 44.382 s including movement, with a 6.543 s ready signal, WebGL lazy-initialization warnings and no failed requests or runtime errors.

In a separate visible Chrome 159.0.8154.109 session with Playwright's hang-monitor disable flag removed, keyboard and mouse input was sent during loading. The main tasks reached 4.194 and 26.641 s. Windows accessibility polling scoped to this test browser found no Wait or Exit page controls in 83 samples. The [town appeared](screenshots/world-polish/browser/chrome-town.png). A warning was not reproduced in that sample. Other machines, input patterns or inaccessible browser UI can give different results.

### Reproduce locally

Install the locked Playwright dependencies in tools/browser and the matching Chromium and Firefox binaries. Use a fresh directory per run. In a first PowerShell terminal from the repository root run the following.

```powershell
New-Item -ItemType Directory -Force build/measurement
godot --headless --path godot_project --export-release Web ../build/measurement/index.html
$env:PORT='8802'
$env:WORTOPIA_AUDIT_CACHE='1'
node tools/browser/static-server.cjs build/measurement
```

In a second terminal run the following. Inspect the GPU renderer in chromium.json to confirm actual hardware. The trace collects shader metadata and adds overhead. Keep profile directories and raw traces local.

```powershell
$env:GAME_URL='http://127.0.0.1:8802/'
$env:WORTOPIA_AUDIT_CACHE='1'
$env:AUDIT_D3D11='1'
$env:AUDIT_OUTPUT='build/audit-run-1'
$env:AUDIT_PROFILE='build/profile-run-1'
node tools/browser/startup-audit.cjs
node tools/browser/startup-responsiveness-test.cjs
$env:TRACE_TOWN='1'
node tools/browser/trace-startup.cjs build/trace-run-1
$env:BROWSER='firefox'
node tools/browser/smoke.cjs
```

Compare browserData and gameplay in chromium.json, test-results/responsiveness.json, and the trace directory's summary.json and trace.json. Inspect the renderer main thread, GPU service and ANGLE workers together. The standard automated headless tests alone do not verify native browser warnings.
### Final gameplay revision 66a1168

The following three fresh-profile repetitions include the pastry board. The local PCK was 9,748,228 bytes and WASM 39,514,754 bytes. [Measurements and reduced trace](world-startup-measurements.json) contain the startup, process CPU, JS heap, callback, Low restore and long program-query evidence. The earlier Chrome warning and timed Continue experiments above used 2ec982d.

| Metric | Run 1 | Run 2 | Run 3 |
|---|---:|---:|---:|
| Cold menu ready (ms) | 5017 | 4803 | 5154 |
| Cold task / max heartbeat gap (ms) | 4541 / 4576 | 4306 / 4337 | 4685 / 4715 |
| Cached menu ready (ms) | 1828 | 1530 | 1524 |
| Cached task / max heartbeat gap (ms) | 1534 / 1563 | 1226 / 1246 | 1096 / 1146 |
| First town task / max heartbeat gap (ms) | 33532 / 33587 | 40454 / 40491 | 40106 / 40144 |
| Cold menu / town callbacks per second | 30 / 59.88 | 30 / 59.14 | 30 / 58.89 |
| Menu / town CPU seconds in 8 s samples | 9.15 / 5.29 | 9.27 / 7.63 | 9.33 / 7.73 |
| Menu / town JS heap (MB) | 9.18 / 13.29 | 8.98 / 13.66 | 9.24 / 12.97 |
| Low New Game confirmation to control (ms) | 42031 | 42140 | 39837 |
| Low railway entry (ms) | 324 | 300 | 312 |

All three Low journeys restored the preset, one active area and 30 station objects. Post-menu heartbeat gaps stayed under 166 ms. The [Firefox smoke journey](screenshots/world-polish/browser/firefox-town.png) reached ready at 7.795 s and finished in 46.017 s without runtime errors or failed requests.

An additional traced cold run finished PCK transfer at 221 ms and streaming WASM instantiation at 499 ms. The two large program checks took 3.029 s before the menu-preparation mark at 4.587 s. The startup task was 4.336 s. Menu ready followed at 4.752 s. Application world loading started at 6.643 s and signalled ready at 7.668 s. The first draw then blocked for 40.914 s including 36.789 s in sixteen long shader program checks. This confirms the same two bottlenecks in the final build. It remains unsafe to promise a responsive cold launch on this driver.

## Shader investigation follow-up

The [December 26 shader investigation](V061_SHADER_STARTUP.md) supersedes the world branch's first-draw measurements for the shader investigation branch. On the tested Intel Iris Xe, web-only vertex lighting and staged drawing reduced the median longest Medium town task to 1.108 s in installed Chrome. See the [per-run samples](V061_SHADER_SAMPLES.json) for the controls, timer gaps, Low restoration and High variability.
