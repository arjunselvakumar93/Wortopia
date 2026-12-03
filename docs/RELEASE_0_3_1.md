# Wortopia 0.3.1 — Immersive World Learning

## Delivered scope

Version 0.3.1 preserves the v0.3.0 story and Academy while introducing schema-4 world discovery, reusable `VocabularyObject` components, Vocabulary Vision (`V`), compact discovery cards, pronunciation, bookmarks, first-discovery XP, replay-safe physical missions and dynamic per-location journals.

The camera now excludes broad floor colliders—including legacy baked floors—from SpringArm obstruction, uses explicit near/far clipping, and has a below-surface recovery guard. Native regression views cover town, the original apartment and the four new learning locations without a dark-green viewport obstruction.

## Physical learning locations

| Location | Interactive objects |
|---|---:|
| Apartment living room | 20 |
| Apartment bedroom | 20 |
| Apartment kitchen | 35 |
| Apartment bathroom | 20 |
| Joseph's bakery | 30 |
| Regina's supermarket | 60 |
| Railway station | 30 |
| **Total** | **215** |

Selected Kenney furniture and food models provide recognizable beds, sofas, chairs, tables, appliances, bathroom fixtures, shelves, plants, food, crockery and utensils. Procedural markers remain for abstract concepts that have no appropriate supplied model. The reusable system ensures repeated physical instances of one concept do not duplicate vocabulary discovery rewards.

Replayable physical find-and-inspect missions are available in the apartment, bakery, supermarket and station. Their active clue and location progress survive save/load. The broader hospital, town hall, post office, school, library, restaurant, clothing shop and workplace remain Academy-backed future physical expansions and are not falsely presented as completed interiors.

## Curriculum

See [CURRICULUM_RECONCILIATION.md](CURRICULUM_RECONCILIATION.md). All 960 supplied rows are accounted for. The catalog contains 1,017 entries after retaining 27 earlier non-equivalent entries and adding 30 separately provenanced physical-world concepts.

## Visual evidence

- [Four-room apartment](screenshots/v031-apartment.png)
- [Expanded bakery](screenshots/v031-bakery.png)
- [Supermarket](screenshots/v031-supermarket.png)
- [Railway learning hall](screenshots/v031-station.png)
- [Physical discovery card](screenshots/v031-discovery-card.png)
- [Readable object interaction prompt](screenshots/v031-object-prompt.png)
- [Academy at 1024×768](screenshots/v031-academy-1024x768.png)
- [Exported browser gameplay](screenshots/v031-web-gameplay.png)
- [Exported browser Academy](screenshots/v031-web-academy.png)
- [Exported browser feedback](screenshots/v031-web-feedback.png)
- [Exported responsive view](screenshots/v031-web-responsive.png)

## Validation

- Existing chapter suite: 37 checks.
- Expanded curriculum/world suite: 44 checks.
- Native visual suite: 215 registered vocabulary objects and five captured regression views.
- Academy layouts inspected at 1024×768, 1280×720, 1366×768 and 1920×1080.
- Local exported-browser learning flow: schema-4 save persisted across reload, no page errors or failed resources, ready in 5.911 seconds.
- Local exported-browser story flow: story state and inventory persisted across reload, no page errors or failed resources, ready in 7.209 seconds.
- Browser performance on the headless Intel Iris Xe test environment: 194 samples, 33.2 ms median frame time (about 30 FPS), 33.4 ms p95; Godot reported 38 FPS, 72 draw calls and 93,312 primitives on the Low preset.

Machine-readable evidence: [learning flow](v031-browser-learning-test.json) and [story/performance flow](v031-browser-story-test.json).

The original dark-green obstruction could not be reproduced in the native or exported-browser regression paths. The identified floor/SpringArm failure mode is guarded, but this release does not claim conclusive reproduction of the original report.

## Published release

- Live game: https://arjunselvakumar93.github.io/Wortopia/
- Source commit: `08ff692588b27e0ac1924c98adbceba4e71691d0`
- Packaged main commit: `5a101799f48ce50f173006abfed357fa308a7895`
- Feature validation: https://github.com/arjunselvakumar93/Wortopia/actions/runs/47193479860
- Main validation: https://github.com/arjunselvakumar93/Wortopia/actions/runs/47193638866
- Pages deployment: https://github.com/arjunselvakumar93/Wortopia/actions/runs/47193635922
- Export PCK SHA-256: `02A3B78A41B3C6E23C5E361D3754DE3942DE2526881C5FFEB867A203412D1407`

The deployed public build visibly reports v0.3.1, loaded the 1,017-entry catalog, completed a source-derived listening exercise, persisted schema-4 progress across reload, and produced no page errors or failed resource requests. Public startup reached `WORTOPIA_READY` in 9.847 seconds on the headless verification host. Evidence: [deployed learning test](v031-deployed-learning-test.json).
