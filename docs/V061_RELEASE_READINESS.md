# v0.6.1 release readiness

## Package for PR #2

The last public version observed during preparation was the v0.5.0 Ask John preview. Pages reads `main` at `/docs`. The validation workflow exported to `build/web` and uploaded an artifact, leaving the previous checked-in package intact. PR #2 stages the new package on `fix/v061-shader-startup`. No Pages settings change is required.

The **source commit** is `579e62f9252db90ce74d03fa4f7c53dd4421fd1c`. [Branch run 52153772536](https://github.com/arjunselvakumar93/Wortopia/actions/runs/52153772536) exported the single-threaded Web preset with Godot 4.7.2 and passed the campaign. The later **package commit** adds those exact files, documentation and verification. Find it with `git log -1 -- docs/build.json`. Its own hash never goes into the manifest. Preserve the source commit in main history with a regular merge commit. Squashing or rebasing could break the ancestry check.

## Reproduce the checks

From a full checkout, run the following while the artifact is retained.

```sh
gh run download 52153772536 -n wortopia-web -D build/source-579e62f
node tools/verify-pages.cjs build/source-579e62f
node tools/verify-pages.cjs
```

Both directories must match the SHA-256 inventory in `tools/pages-package.json`, including the manifest and empty `.nojekyll`. The verifier checks the HTML version, PCK and WASM sizes, source ancestry and unchanged game tree. The committed files and inventory remain available after artifact expiry. Independent exports can differ in PCK bytes. CI compares the pinned WASM with a fresh export and smoke-tests that export separately. The integration journeys run against the checked-in package at `/Wortopia/`, including Chapters 1–10 and the Study Library. Chapter fixtures are supplemented by a continuous Chapter 1 to 2 journey.

Keep [downloads](learning/a1/README.md) and [asset licenses](ASSET_LICENSES.md) alongside the game. For a future source change, validate the new source first, then promote its matching branch artifact and review refreshed hashes in a separate package commit.

## Merge decision

Require explicit approval before merging. Pages can publish the entire docs directory on a main update, independently of the validation job. A failed main check cannot prevent or roll back that publication. After authorized deployment, compare the [live manifest](https://arjunselvakumar93.github.io/Wortopia/build.json) with the source above, check all payloads and study downloads, then exercise New Game and Continue from an existing save. Pages hosts the static offline reference. It does not host the Ask John API.

Independent German and final art reviews remain open. The ten-chapter campaign does not establish full A1 proficiency coverage. Broader hardware and first-use input checks are still recommended. See the [chapter report](V061_CHAPTER_10.md) and [quality register](V061_QUALITY_REGISTER.md).


## Public preview restoration, 20 December 2026

GitHub Pages was restored after the repository returned to public visibility. The branch-based `main` / `docs` deployment succeeded at `f8143e346e7ec49f871dd2b8905193eeac4d56eb` and served the existing v0.5.0 Ask John preview. Public HTML, WASM, PCK and JavaScript returned HTTP 200. A Chromium journey verified the menu, New Game, Monica interaction and saved Continue. [Restored public deployment](https://github.com/arjunselvakumar93/Wortopia/actions/runs/50664690530). The world polish branch remains a development checkpoint subject to approval and its own validation. [World polish report](V061_WORLD_DESIGN_POLISH.md).

## World polish decision

Hold public release. The world branch retains the ten chapters and 535 discovery mappings. The [world review](V061_WORLD_DESIGN_POLISH.md#final-validation) documents the kitchen, journal and bakery fixes. The [final hardware samples](V061_PERFORMANCE_AUDIT.md#final-gameplay-revision-66a1168) show a first-town main-thread task of 33.5–40.5 seconds on Intel Iris Xe. Cached menus and steady-state callbacks do not resolve this blocker. Further work needs representative device testing, investigation of renderer-level asynchronous shader linking or worker support and compatibility with the actual hosting headers. Independent German and final art reviews remain open. No publication or merge is part of this verification.

[Hosted source 66a1168 passed](https://github.com/arjunselvakumar93/Wortopia/actions/runs/51254064308) including the ten chapter journeys, Study Library, all 535 native discovery targets and web artifact upload. The remaining release hold concerns first-use responsiveness and review, not a failing automated suite.

## Shader branch decision

The [shader investigation](V061_SHADER_STARTUP.md) mitigated the 33–40 s single town stall on the measured Iris Xe. Medium reached control in 6.38–7.55 s across three fresh Chrome sessions. The High preset took up to 11.44 s with a 2.16 s blocking task. Retain the release hold for broader hardware and first-use input checks. This branch is separate from the published preview.
