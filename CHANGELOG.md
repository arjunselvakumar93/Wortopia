# Changelog

Notable Wortopia changes follow [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/).

## [0.6.1] — Release candidate

- Staged the Godot 4.7.2 web package from source `579e62f` for review. The manifest records the source revision and build run. CI checks the staged files and exercises the Pages subpath before integration.
- Restored the camera heading through Continue in the Chapter 10 browser journey and checked that the kitchen save survives intact.
- Reduced first-town blocking on the tested Iris Xe. High settings and broader hardware coverage remain review items.

- Kept Tiger's delayed mini-game from replacing an open journal or menu. Added a Chapter 9 regression alongside the Chapter 10 mini-game journey.
- Moved five off-floor discovery targets back into reach by fitting the 35 kitchen items into five rows. Added a collision and interaction check for all 535 discoveries.
- Added opt-in D3D11 diagnostics and an engine startup trace. Shader link waits still block first use on the tested Intel laptop.
- Began environment polish with a complete discovery mapping audit, genuine interior baselines and meaningful bakery and supermarket props. Preserved original discovery IDs, quest interaction coordinates and lazy room construction.
- Extended contextual environmental learning to civic and medical areas, Academy, station, restaurant, library, apartment, clothing, workplace, town hall and park. Corrected the inaccessible library entrance and added explicit exit markers. All 535 original discovery-to-curriculum mappings remain intact.

- Added the Study Library with catalog search, topic and word-type filters, vocabulary bookmarks, grammar and chapter revision, contextual Ask John prompts and on-demand UTF-8 vocabulary downloads.
- Added reproducible study documents and CSV/TSV exports generated from the existing curriculum and chapter catalog.

- Added The Town Festival with five parallel preparations, John’s cumulative challenge and an A1 storyline completion summary.

- Added the Where Is Tiger? investigation with a missing-cat poster, witness interviews, physical clues and a garden reunion.

- Added Raayan’s Kitchen after The Missing Train. Players gather measured ingredients, prepare soup at six restaurant stations and rebuild the recipe in German. Cooking checkpoints share the existing schema 5 save.

- Added The Missing Train with station discoveries, a fictional timetable, ticket purchase, platform reassignment and a sentence-building finale.

- Added The Lost Postman with structured address cards, a guided walk, retryable physical deliveries and saved route progress.

- Added The New Friends with Elisa and Victor, branching invitations, structured appointment planning and a physical park task.

- Added The Master, with John’s Academy lessons, sentence tiles, a town grammar task and a final A1 challenge.
- Added saved lesson and tile progress, Wortopedia reference links and optional contextual Ask John prompts.

- Added Shopping Disaster with physical grocery collection, an integer-cent checkout and a retryable A1 challenge.
- Added explicit Chapter 3 activation with saved basket contents, checkout progress, chapter history and one-time rewards.
- Extended Chromium gameplay validation for the bakery and supermarket chapters.

## [0.5.0] — Preview

### Added

- Ask John tutor panel available from John at the German school and from the Academy.
- FastAPI gateway with strict request/response schemas, bounded progress context, CORS controls, rate limiting, privacy checks, and an operational kill switch.
- LangGraph intent/retrieval/response flow over all 1,017 vocabulary records and 20 reviewed grammar lessons.
- Deterministic private semantic embeddings with an in-process Chroma vector index, cited answers, supported sentence corrections, and contextual exercise recommendations.
- Optional server-only LangChain OpenAI adapter; the default provider is zero-cost and makes no external model call.
- Automated API, security, linguistic-regression, retrieval-evaluation, and Godot offline-fallback tests.

### Preserved

- Schema-4 saves, story progress, all 535 physical objects, graphics presets, and existing Academy features.
- Offline gameplay and Wortopedia remain available when the gateway is absent, slow, or unavailable.

### Not yet complete

- A hosted public AI gateway, provider selection, operational monitoring, and human linguistic sign-off remain release decisions. The GitHub Pages build uses the reviewed offline fallback.

## [0.4.2] — 2026-12-06

### Changed

- Replaced the fixed low-resolution web world buffer with aspect-correct adaptive Low, Medium, and High presets.
- Raised the new-player web default from 640×360 Low to a balanced Medium preset that renders at 960×540 on a 1280×720 canvas.
- Kept interface text at full canvas resolution and documented render scale, caps, anti-aliasing, shadows, and disabled post-processing in Settings.
- Added resize-aware quality updates and a multi-resolution, multi-browser visual regression runner.

### Fixed

- Soft 3D edges and unreadable distant signs caused by stretching a 640×360 world buffer over desktop browser canvases.
- Preset behavior that did not respond to the real browser window size.

### Preserved

- Schema-4 saves and existing Low/Medium/High choices remain compatible.
- Startup, story, Academy, vocabulary, missions, camera controls, and the 535-object world are unchanged.

## [0.4.0] — 2026-12-05

### Added

- Ten accessible town learning locations: German school, hospital, restaurant, library, post office, town hall, clothing shop, workplace, police station, and park.
- 320 new physical vocabulary interactions, bringing the reachable world total to 535.
- Physical entrances, return routes, discovery journals, saved clue missions, and named location characters.
- Tracked Playwright packaged-build gate with screenshots, request diagnostics, and Godot console-error enforcement.
- Professional project README and an evidence-backed v0.4.0 issue ledger.

### Changed

- Furnished the expanded locations with reusable licensed assets and contextual layouts.
- Made the journal discovery list scrollable and improved notification contrast.
- Replaced exact CI test-count matching with expandable zero-failure checks.
- Extended save validation across schemas 2, 3, and 4 and corrupt/incomplete data.

### Fixed

- Dark-green camera obstruction caused by an NPC billboard intersecting the near plane.
- Camera intersection with overhead sign boards.
- Web-export omissions for dynamically selected character models.
- Overlapping in-game version text and journal content.

### Known limitations

- Chapters 2–10 do not yet have complete physical mission chains.
- Speaking assessment and comprehensive free-form writing evaluation are not implemented.
- Some non-literal concepts use consistent teaching markers where the licensed asset library has no meaningful physical mesh.

## [0.3.1] — 2026-12-04

- Integrated all 960 supplied vocabulary/expression rows into a 1,017-entry catalog.
- Added 215 physical vocabulary objects, four furnished apartment rooms, expanded bakery, supermarket, and station.
- Added 150 listening, 150 reading, 100 structured writing, 20 grammar, and four mini-game definitions.
- Added schema-4 learning, discovery, bookmark, revision, and mission persistence.

## [0.3.0] — 2026-12-03

- Added the A1 Academy, curriculum validation, prerecorded German audio, grammar reference, and learning progress systems.

## [0.2.1] — 2026-12-02

- Rebuilt the opening as a Godot 3D adventure with the first story chapter and browser deployment.
