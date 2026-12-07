# Wortopia v0.4.2 — Sharpness Update

Release date: 2026-12-06  
Live target: <https://arjunselvakumar93.github.io/Wortopia/>

## Root cause

The deployed HTML canvas already matched its CSS size exactly at 100% browser zoom, and native Godot output was sharp. The web-only world renderer instead used a fixed 640×360 `SubViewport` on the default Low preset and linearly enlarged it to the full canvas. That meant 2× enlargement at 1280×720 and 3× at 1920×1080. The full-resolution CanvasLayer UI was not the source of the blur. TAA, FXAA, FSR, dynamic resolution, depth of field, motion blur, and blur post-processing were not enabled.

## Implemented quality model

| Preset | Window scale | Web cap | Web AA | Detailed sun shadows | Purpose |
|---|---:|---:|---|---|---|
| Low | 62.5% | 960×540 | Off | Off | Stable play on slower hardware while remaining clearer than the old 640×360 default |
| Medium | 75% | 1280×720 | Off | Off | Balanced default; 960×540 at a 1280×720 browser window |
| High | 87.5% | 1600×900 | 2× MSAA | On | Sharpest practical browser output |

The world buffer now follows the real 16:9 game-content rectangle inside the browser window and updates on resize. Godot's intended letterboxing is retained for other window shapes, without stretching world geometry. UI and fonts continue to render at the full canvas backing resolution. Native rendering continues at the window resolution with its existing Low/Medium/High MSAA ladder. The stylized nearest-filtered model atlases are preserved; the final world composite uses linear filtering to avoid pixel shimmer when a performance preset is enlarged.

## Before and after

| v0.4.0 public default — 640×360 world | v0.4.2 Medium — 960×540 world |
|---|---|
| ![Before sharpness pass](screenshots/v042-before-1280x720.png) | ![After sharpness pass](screenshots/v042-after-1280x720.png) |

![Native Godot bakery validation](screenshots/v042-native-bakery.png)

The comparison uses the same 1280×720 browser viewport. The after image has clearer roof, paving, character, lamppost, and distant building-sign edges without changing the full-resolution HUD layout.

## Validation

- Native Godot 4.7.2 Compatibility renderer on Intel Iris Xe: startup and QA capture route completed, including main menu, HUD, interaction surfaces, Academy-related screens, apartment, and bakery.
- Story/integration suite: **37 checks, 0 failures**.
- Curriculum/world/save suite: **55 checks, 0 failures** when run in isolation. Schemas 2, 3, and 4 remain compatible.
- Chrome 1280×720: exact backing/CSS canvas match, Medium 960×540, 0 page errors, 0 failed resources, median 33.3 ms.
- Edge 1280×720: exact backing/CSS canvas match, Medium 960×540, 0 page errors, 0 failed resources, median 33.3 ms.
- Firefox 1280×720: exact backing/CSS canvas match, Medium 960×540, 0 page errors, 0 failed resources, median 33.3 ms.
- Chromium readability captures completed at 1024×768, 1280×720, 1366×768, and 1920×1080 at browser zoom 100%.
- Full Chromium story journey completed with keyboard and mouse input, interaction, inventory, journal, responsive resize, schema-4 IndexedDB checkpoint, reload, and Continue.

Chromium Medium performance on this test host:

| Browser viewport | World buffer | Median frame | p95 frame |
|---|---:|---:|---:|
| 1024×768 | 768×432 | 33.3 ms | 33.4 ms |
| 1280×720 | 960×540 | 33.3 ms | 50.0 ms |
| 1366×768 | 1024×576 | 33.4 ms | 66.6 ms |
| 1920×1080 | 1280×720 cap | 50.0 ms | 83.3 ms |

Measurements are from headless browser automation on this Windows/Intel Iris Xe host and are not universal hardware guarantees. High is intentionally opt-in. The first cold browser run also includes WebAssembly compilation and shader preparation.

## Preserved behavior and limitations

- No save reset or schema change is required. Existing quality preferences are respected; new web saves start on Medium.
- The startup repair, camera safety, 535 physical objects, reconciled curriculum, Academy, story, controls, and progress model are preserved.
- Chapter 1 remains the only complete physical story chain. Speaking and comprehensive free-form writing evaluation remain unimplemented.
- Some abstract vocabulary concepts still use teaching markers rather than bespoke meshes.
- Godot reports resource-leak diagnostics when the screenshot QA route force-quits immediately after capture; the process exits successfully and this behavior predates the sharpness change.

The next-milestone design is in [V050_ASK_JOHN_PLAN.md](V050_ASK_JOHN_PLAN.md).

## Public deployment verification

Verified on 2026-12-07 at <https://arjunselvakumar93.github.io/Wortopia/?release=218efda>:

- Main release commit: `218efda805c5016e80c386d424341ffaa1c56543`.
- Validated Godot source commit recorded by the live manifest: `6c33de97ef0e362d9c2d42460d2f37cf4a0b7ec8`.
- Live/local PCK SHA-256: `E58BA925DFC8511A4214A2F2DF02A6E6DE98EAF74163016D5767CAB799D18385` (exact match).
- [Main validation workflow](https://github.com/arjunselvakumar93/Wortopia/actions/runs/47681743235): passed native suites, export, packaged-browser smoke, artifact preservation, and static-export comparison.
- [Pages deployment](https://github.com/arjunselvakumar93/Wortopia/actions/runs/47681742548): passed.
- Public keyboard/mouse story journey: ready signal in 12.804 seconds; movement, camera path, story interaction, inventory, journal, responsive resize, checkpoint, reload, and Continue passed.
- Restored checkpoint: schema 4, story stage 1, room `town`.
- Public Academy route: listening/audio interaction completed, one learning record persisted, and Academy restored after reload.
- Public graphics selector: Low 800×450/off/off, Medium 960×540/off/off, and High 1120×630/2× MSAA/shadows at a 1280×720 browser window.
- Public page errors: 0. Failed resource requests: 0.
- Public story frame sample on this host: median 33.3 ms; p95 133.3 ms. This includes automation and public-network stalls and is recorded as observed rather than generalized.
