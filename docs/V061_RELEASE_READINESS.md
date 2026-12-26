# v0.6.1 release readiness

Phase 10 is tracked on `feature/v061-chapter-10`. The local native, backend and Chromium festival checks passed, and the chapter report records the export size and save totals. [Chapter report](V061_CHAPTER_10.md)

Release integration still needs a publication package review and approval, independent German-language review, and a broader device performance check. Browser coverage consists of separate chapter journeys using fixture saves after Chapter 1 onboarding. Chapter 11 is reserved as The Apartment Upgrade.

The quality branch adds the [Study Library and study exports](LEARNING_RESOURCES.md). On 19 December 2026 the public Pages root, `index.wasm` and `index.pck` returned HTTP 404. The authenticated Pages configuration endpoint also returned 404. The error page's gzip response does not establish compression for the actual game payload. Public hosting availability, compression and cache headers require rechecking during approved release integration.

## Pages diagnosis and integration

The authenticated repository API on 20 December reported private visibility, `has_pages: false`, and administrator and push permissions for the repository owner. The Pages site endpoint returned 404 and the repository's `github-pages` environment still exists with branch policies for `main` and `gh-pages`. The current authenticated account plan was not returned by the user endpoint.

The latest recorded Pages deployment (ID 8341874562) on `main` at commit `f8143e346e7ec49f871dd2b8905193eeac4d56eb` succeeded on 7 December 2026 at 08:00 UTC. Its historical environment URL matches the currently unavailable preview. The remote main tree retains `docs/index.html`, `docs/index.wasm`, `docs/index.pck`, `docs/.nojekyll` and a build manifest for v0.5.0. The HTML references the two payloads. Thus the current evidence indicates an unavailable Pages configuration rather than missing files in Git. The reason Pages became unavailable and the account's plan eligibility could not be established. [Previous deployment](https://github.com/arjunselvakumar93/Wortopia/actions/runs/47776336432)

GitHub permits Pages on public repositories with Free accounts and on private repositories with an eligible paid or enterprise plan. A visibility change to private can unpublish Pages on Free. [Pages eligibility](https://docs.github.com/en/pages/getting-started-with-github-pages) · [Visibility changes](https://docs.github.com/en/repositories/creating-and-managing-repositories/managing-repository-settings/setting-repository-visibility)

For approved release integration:

1. Review the repository privacy and account eligibility with the owner. Enabling public access or changing repository visibility requires a separate decision and a review of repository history and private information.
2. Select the publishing source in Pages settings. The existing checked-in package layout supports `main` and its `/docs` folder. The previously saved deployment environment permits main.
3. Use the validated v0.6.1 web artifact from CI for the approved release source. Copy its game files, build manifest and `.nojekyll` into the release publication directory. Preserve the existing learning resources and licenses.
4. The quality branch prepares the release metadata gate for v0.6.1. The main validation still checks the manifest, pinned WebAssembly and source revision. Integrate and publish only after approval.
5. Verify the root and payloads return HTTP 200, check the manifest against the release commit, inspect actual compression and caching headers, then test a fresh browser session and an existing save.

## Final development gate

The quality branch passed the complete hosted regression workflow on source commit `9d25d6ddc98824d5a47771aef90dc5a3a1986bb5`. The verified v0.6.1 export artifact has a matching build manifest and pinned WASM. The repository has all study resources and the recorded browser evidence. [Validation and artifact](https://github.com/arjunselvakumar93/Wortopia/actions/runs/50627915570) · [Test counts and performance comparison](V061_QUALITY_REGISTER.md). The branch is ready for release integration review. Publication remains pending the approval and Pages configuration steps above.

## Public preview restoration, 20 December 2026

GitHub Pages was restored after the repository returned to public visibility. The branch-based `main` / `docs` deployment succeeded at `f8143e346e7ec49f871dd2b8905193eeac4d56eb` and served the existing v0.5.0 Ask John preview. Public HTML, WASM, PCK and JavaScript returned HTTP 200. A Chromium journey verified the menu, New Game, Monica interaction and saved Continue. [Restored public deployment](https://github.com/arjunselvakumar93/Wortopia/actions/runs/50664690530). The world polish branch remains a development checkpoint subject to approval and its own validation. [World polish report](V061_WORLD_DESIGN_POLISH.md).

## World polish decision

Hold public release. The world branch retains the ten chapters and 535 discovery mappings. The [world review](V061_WORLD_DESIGN_POLISH.md#final-validation) documents the kitchen, journal and bakery fixes. The [final hardware samples](V061_PERFORMANCE_AUDIT.md#final-gameplay-revision-66a1168) show a first-town main-thread task of 33.5–40.5 seconds on Intel Iris Xe. Cached menus and steady-state callbacks do not resolve this blocker. Further work needs representative device testing, investigation of renderer-level asynchronous shader linking or worker support and compatibility with the actual hosting headers. Independent German and final art reviews remain open. No publication or merge is part of this verification.

[Hosted source 66a1168 passed](https://github.com/arjunselvakumar93/Wortopia/actions/runs/51254064308) including the ten chapter journeys, Study Library, all 535 native discovery targets and web artifact upload. The remaining release hold concerns first-use responsiveness and review, not a failing automated suite.

## Shader branch decision

The [shader investigation](V061_SHADER_STARTUP.md) mitigated the 33–40 s single town stall on the measured Iris Xe. Medium reached control in 6.38–7.55 s across three fresh Chrome sessions. The High preset took up to 11.44 s with a 2.16 s blocking task. Retain the release hold for broader hardware and first-use input checks. This branch is separate from the published preview.
