# WebGL shader startup investigation

Baseline [6d6dbdc](https://github.com/arjunselvakumar93/Wortopia/commit/6d6dbdc412e4490fb11d1d3dbf8401ab6ed2d48d) · Final gameplay source [99c7617](https://github.com/arjunselvakumar93/Wortopia/commit/99c7617002fc536ffef157b17c1334a7ac6ba5cd) · [Measured samples](V061_SHADER_SAMPLES.json) · [Earlier audit](V061_PERFORMANCE_AUDIT.md#hardware-startup-investigation)

## Decision

Keep the web-only vertex lighting override and stagger the first draws. The original 33–40 second single town task did not recur in the final hardware tests. The change substantially mitigates the blocker on this Iris Xe. Initial use still involves synchronous waits and the High preset remains especially costly. Retain the release hold for broader first-use testing. No engine fork, production browser flag, public deployment or save migration is included.

## What blocked

The saved 73 MB Chrome trace from the world branch contains a 40,914 ms renderer task, including 36,789 ms in 16 large link checks. The four longest GLES2Implementation::GetProgramiv calls took 2,539, 2,523, 2,482 and 2,464 ms. The longest overlaps a 2,537 ms command-buffer wait. These are nested timings. The earlier [trace summary](world-startup-measurements.json) separates the earlier pre-menu engine task, WASM and pack loading. The world signal preceded the long draw. Download and gameplay construction were not the dominant cost.

The project exports Godot 4.7.2 Compatibility, single-threaded WebAssembly, WebGL 2, standard templates and no GDExtension. In the [pinned GLES3 shader code](https://github.com/godotengine/godot/blob/4.7.2-stable/drivers/gles3/shader_gles3.cpp#L427-L430) the renderer links and immediately queries LINK_STATUS. Chrome 159.0.8154.109 returned the extension object in a separate context and the game contexts advertised KHR_parallel_shader_compile. The WebGL probe counted zero COMPLETION_STATUS_KHR queries. The [extension](https://developer.mozilla.org/en-US/docs/Web/API/KHR_parallel_shader_compile) permits checking completion without waiting. The stock path would need to defer dependent program use and revisit pending work later. Loading scripts cannot safely pretend the link has succeeded or make the engine's synchronous calls asynchronous. No return values were overridden.

The [scene shader](https://github.com/godotengine/godot/blob/4.7.2-stable/drivers/gles3/shaders/scene.glsl#L1-L8) has ordinary and instanced modes. The matched Medium control showed eight slow pairs, including eight instanced programs. The [renderer](https://github.com/godotengine/godot/blob/4.7.2-stable/drivers/gles3/rasterizer_scene_gles3.cpp#L4610-L4612) supplies the vertex-lighting define. The [material compiler](https://github.com/godotengine/godot/blob/4.7.2-stable/drivers/gles3/storage/material_storage.cpp#L1419-L1440) also supports the Lambert override.

## Inventory and controls

Before the first web draw, the probe counted 247 geometry nodes and 104 distinct active mesh materials across 201 surface assignments, including hidden nodes. Labels are geometry but do not necessarily expose a mesh surface. The counts describe the loaded graph, not simultaneous draw calls.

| Surface family | Assignments |
|---|---:|
| Textured opaque lit | 75 |
| Flat opaque lit | 64 |
| Unshaded transparent | 54 |
| Lit vertex color | 3 |
| Lit depth prepass alpha | 2 |
| Custom spatial shaders | 3 |

The custom shaders recolor the baked roof and Leo's body and face. The town uses one directional sun, procedural sky and ambient color. Dialogue portraits have a separate light. Medium starts without shadows and MSAA. High enables shadows and 2x MSAA. All existing presets, resolution caps and save keys are preserved.

The disposable experiment masks the town geometry and draws the same eight boxes under the town light, sky and camera. Each has a separate material. The first uses one shader with eight uniform values. The second uses eight shader sources with literal colors. Their PNGs are byte-identical. With one source two program queries exceeded 500 ms. With eight sources sixteen did, even without any town geometry being drawn. This isolates a substantial source-variant cost without proving every material has equal cost.

## Timings

Installed Chrome 159.0.8154.109, Intel Iris Xe ANGLE Direct3D11 30.0.101.3111, 960 × 540, loopback and a new process and isolated profile per trial. No graphics switches in this matched series. The standard test observation argument exposes screen and position. The probe times synchronous WebGL queries and browser long tasks. The game signals menu readiness, the test clicks New Game and confirms the mode, skips the introduction, waits for play and verifies movement. Control time starts at mode confirmation. Browser callbacks are sampled over three seconds after movement.

| Experiment | Menu ms | Longest town task ms | To control ms | Movement ms | Callbacks/s |
|---|---:|---:|---:|---:|---:|
| [One source](screenshots/shader-startup/control-one.png) | 4856 | 3216 | 4261 | 179 | 60.01 |
| [Eight sources](screenshots/shader-startup/control-many.png) | 4856 | 36014 | 37092 | 182 | 60.01 |
| [Town control](screenshots/shader-startup/control-town.png) | 4611 | 38547 | 39724 | 186 | 60.01 |
| Town control repeat | 4624 | 39822 | 40944 | 211 | 59.01 |
| [Force Lambert](screenshots/shader-startup/lambert-town.png) | 4982 | 40098 | 41159 | 212 | 58.35 |
| [Force vertex lighting](screenshots/shader-startup/vertex-town.png) | 2058 | 5413 | 6499 | 221 | 60.01 |
| Initial staged draw, three trials | 2010–2133 | 1093–1265 | 6160–7089 | 192–216 | 60.01 |
| [Final Medium](screenshots/shader-startup/candidate-town-final1.png), three trials | 1888–2199 | 1079–1565 | 6378–7547 | 196–200 | 60.01 |
| [High control](screenshots/shader-startup/control-town-high.png) | 4523 | 28900 | 30032 | 231 | 51.05 |
| [Final High](screenshots/shader-startup/candidate-town-high-final.png), three trials | 1849–2355 | 1161–2159 | 7376–11437 | 229–239 | 43.10–52.38 |

The final Medium median was 1,108 ms, 97.2% below the midpoint of the two controls. The number of LINK_STATUS queries in the town phase stayed at 69. Sixteen checks above 500 ms became zero. Summed waits fell from 37.3–38.7 s to 4.2–5.3 s. Lambert alone was rejected. Vertex lighting alone still left a 5.4 s task. Staging primarily improves responsiveness during the wait. It can add wall time on cached or faster devices.

The hidden town viewport draws progressively as original rendering layers are restored by material family. This leaves transforms, physics, gameplay visibility flags and resources alone. Each batch awaits post-draw. An additional idle viewport frame allows browser timers to run. The first staging attempt allowed consecutive animation frames to delay a 100 ms timer by up to 2,918 ms in a separate Chromium audit. The final pass further splits material keys by filtering, culling and lighting flags. It showed ten progress updates. The grouping uses the first mesh surface as a heuristic. Multiple variants can still occur together.

## Independent cross-checks

The existing hardware audit was repeated without WebGL wrappers or observation arguments, using the earlier diagnostic-only D3D11 launch settings in Chromium 159.0.8154.6. Renderer identity was checked. The three fresh menu times were 2,068 / 1,855 / 1,887 ms and cached revisits 1,303 / 1,204 / 1,240 ms. The longest town tasks were 1,119 / 1,775 / 1,900 ms with maximum timer gaps of 1,136 / 1,780 / 1,909 ms. The town callback samples were 59.88 / 60.01 / 59.38 per second. Browser callbacks do not measure rendered FPS. Browser profiles were fresh but OS and driver caches were not purged. These samples do not predict network latency or different drivers.

A Low journey took 10,031 ms to control, entered the station in 299 ms and restored Low and all 30 railway objects. [Firefox](screenshots/shader-startup/final-firefox.png) reached menu-ready at 2,611 ms and completed smoke and movement in 14,725 ms with zero runtime or request failures. In [visible Chrome](screenshots/shader-startup/visible.png) with hang monitoring enabled and input during loading, the largest menu and town tasks were 1,758 and 1,230 ms. No Wait or Exit page controls were detected in 31 scoped Windows accessibility samples. This does not rule out warnings on other setups.

## Visual and release limits

The same camera retained buildings, Leo, NPCs, pavement, UI and High shadows. Per-vertex lighting interpolates shading across faces. Highlights, shading on curved objects and pavement brightness differ. Across the complete 960 × 540 frames, average absolute RGB differences were 3.67/255 on Medium and 3.83/255 on High. 2.55% and 4.76% of pixels respectively differed by over 20 levels in at least one channel. The comparison includes animation timing. No missing geometry was observed. Independent visual review across devices is still warranted. A single High baseline and short callback samples cannot establish a frame-rate improvement.

Before lifting the hold, repeat first use on other integrated GPUs and test input during the worst High batches. If the remaining pauses are unacceptable, first split the slowest group using all active surface features, then remeasure. If individual synchronous links dominate again, evaluate an upstream renderer with deferred completion checks in isolation. A custom engine adds maintenance and export-template costs and is outside this change.

## Reproduction

Use an isolated checkout of this branch with Godot 4.7.2, its standard web templates, Node, the locked tools/browser dependencies, installed Chrome and the matching Playwright browser binaries. Keep the baseline commit available locally. Run from the repository root in PowerShell. Use a fresh lab directory to avoid mixing outputs. The scripts intentionally stop if a previous disposable project exists.

```powershell
$env:GODOT='godot'
npm.cmd ci --prefix tools/browser
godot --headless --path godot_project --editor --import --quit
node tools/shader-lab/export.cjs
New-Item -ItemType Directory -Force build/shader-lab/candidate
godot --headless --path godot_project --export-release Web ../build/shader-lab/candidate/index.html
$env:PORT=8812
node tools/browser/static-server.cjs build/shader-lab
```

In a second terminal run the following. The runner requires the measured Iris Xe D3D11 renderer and stops on a mismatch. Each argument starts a new browser and writes an image and JSON file to the ignored lab directory. The control export restores the baseline configuration and Adventure script in its isolated copy. The only other changes on this branch are tests, tooling, CI and documentation.

```powershell
node tools/shader-lab/run.cjs control-one control-many control-town vertex-town lambert-town control-town-repeat
node tools/shader-lab/run.cjs candidate-town-final1 candidate-town-final2 candidate-town-final3
node tools/shader-lab/run.cjs control-town-high candidate-town-high-final candidate-town-high-final2 candidate-town-high-final3
```

For the independent audit, use the [existing instructions](V061_PERFORMANCE_AUDIT.md#reproduce-locally) with the candidate directory as server root and new output and profile paths on each run. The separate lab exports are never packaged or deployed by CI. The probe's geometry masking and WebGL wrappers run only in diagnostics. In the samples file, task, wait, movement, control, menu, menuTask and gap fields are milliseconds. Initial candidate-town-1 through -3 are the first staged version. The final suffix identifies the second version with an idle frame. The first runs predate separate gap logging. The inventory includes geometry count, distinct material count, surface histogram and the two override flags.

## Validation

Local isolated native checks passed 182 story, 66 curriculum and 17 railway assertions. The collision and focus sweep found all 535 targets. The regenerated mapping had no Git diff against the verified base. Scenes, assets, study resources, story data, save schema and reward logic are unchanged. Only the web rendering override and the first viewport preparation path change game behavior.

The first installed-Chrome Chapter 1 test reached 125 XP and 55 coins but clicked Start Chapter 2 before the journal was ready. The saved failure image showed the journal open with the correct rewards. The harness now waits for the overlay in Chapters 1, 8 and 9. The fresh Chapter 1 to 2 journey passed on replay with all assertions retained.

### Hardware chapter journeys

The targeted runs used the final candidate on installed Chrome with the renderer checked through CDP. The native fixtures came from an isolated profile. All five requested journeys passed, including the corrected fresh-save test. These are separate chapter journeys. The branch does not add story content.

| Chapter | Result | Screenshot |
|---|---|---|
| 1 | Started Chapter 2 from a fresh save, 125 XP and 55 coins | [Town](screenshots/shader-startup/world-town-square.png) |
| 7 | 661 XP and 165 coins | [Station](screenshots/shader-startup/v061-chapter-07-station-high.png) |
| 8 | 790 XP, 185 coins and 50 claims | [Kitchen](screenshots/shader-startup/v061-chapter-08-kitchen-high.png) |
| 9 | 885 XP, 205 coins and 57 claims | [Square](screenshots/shader-startup/v061-chapter-09-square-medium.png) |
| 10 | 995 XP, 230 coins and 65 claims | [Completion](screenshots/shader-startup/v061-chapter-10-campaign.png) |

High retains directional shadows. The station and kitchen captures show bright surfaces and distant labels remain small. The comparison covers sampled viewpoints, not every light and camera position. Final game files are unchanged between 99c7617 and the hosted test revision 97b2a02.

### Hosted verification

[GitHub Actions 51974027274](https://github.com/arjunselvakumar93/Wortopia/actions/runs/51974027274) passed on [97b2a022aa040075a397500ffd270ec143359120](https://github.com/arjunselvakumar93/Wortopia/commit/97b2a022aa040075a397500ffd270ec143359120). This includes the journal test synchronization. Later commits only add documentation and evidence.

The job passed 182 story, 66 curriculum and 17 railway checks, 535 reachable discoveries, 16 backend tests with eight warnings, grounded evaluation 5/5, three generator tests and consistency verification of 51 learning resources. Chromium passed startup, the nine additional room routes, Chapters 1–10, the continuous fresh opening and Study Library. Chapter 10 and Study Library both reported 995 XP, 230 coins and 65 claims.

The downloaded [web build](https://github.com/arjunselvakumar93/Wortopia/actions/runs/51974027274/artifacts/17924816585) manifest matches the hosted revision and version 0.6.1. The 39,514,754-byte WASM matched the local template. The hosted PCK was 9,307,936 bytes versus 9,749,028 locally. These are separate platform exports. Hardware measurements apply to the Windows export. [Browser diagnostics](https://github.com/arjunselvakumar93/Wortopia/actions/runs/51974027274/artifacts/17924498933) were uploaded. GitHub reported a Node action-runtime deprecation warning. The published-site check was skipped by design.
