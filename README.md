# Wortopia

The v0.6.1 development branches contain the ten-chapter A1 adventure and schema 5 save support. The quality branch adds a Study Library and reproducible study exports. GitHub Pages was restored on 20 December 2026 with the existing v0.5.0 preview. [Development learning resources](docs/learning/a1/README.md) · [Performance audit](docs/V061_PERFORMANCE_AUDIT.md) · [Release readiness](docs/V061_RELEASE_READINESS.md)

The [world design review](docs/V061_WORLD_DESIGN_POLISH.md) covers 14 learning areas and all 535 discoveries. The development build still has a [cold startup and first-town rendering issue](docs/V061_PERFORMANCE_AUDIT.md#hardware-startup-investigation) on the tested Intel Iris Xe laptop.

> **Don't just learn German. Live it.**

[![Play Wortopia](https://img.shields.io/badge/PLAY-WORTOPIA-2e6254?style=for-the-badge)](https://arjunselvakumar93.github.io/Wortopia/)
[![Version](https://img.shields.io/badge/version-0.5.0--preview-d8ab56)](CHANGELOG.md)
[![Validate and export Wortopia](https://github.com/arjunselvakumar93/Wortopia/actions/workflows/build-and-deploy.yml/badge.svg)](https://github.com/arjunselvakumar93/Wortopia/actions/workflows/build-and-deploy.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-2e6254.svg)](LICENSE)

Wortopia is a cozy, browser-playable 3D German-learning adventure built with Godot. Walk through Lindenhof, meet its residents, inspect objects in context, and turn vocabulary practice into physical missions. Core play needs no account or backend; progress stays on the player's device. The v0.5.0 preview adds an optional, privacy-minimizing Ask John tutor gateway while retaining a reviewed offline reference.

**[Play the public v0.5.0 preview](https://arjunselvakumar93.github.io/Wortopia/)** · [Release evidence](docs/RELEASE_0_4_2.md) · [Curriculum reconciliation](docs/CURRICULUM_RECONCILIATION.md) · [Asset licenses](docs/ASSET_LICENSES.md)

![Wortopia town square with Leo, Monica, Angel, Joseph and Tiger](docs/screenshots/v031-web-gameplay.png)

## Last published preview (v0.5.0)

- An opening story chapter: arrive by train, meet Monica, explore Leo's home, introduce yourself to Angel, and order from Joseph.
- Physical vocabulary discovery across a four-room apartment, bakery, supermarket, railway station, school, hospital, restaurant, library, post office, town hall, clothing shop, workplace, police station, and park.
- 535 reachable vocabulary objects with saved location progress and anti-farming physical missions.
- 1,017 catalog entries, including every row in the supplied 960-row, 26-topic source document.
- 150 listening, 150 reading, 100 structured writing, and 20 grammar activities.
- Multi-question Academy sessions, bookmarks, a mistake notebook, revision state, location journals, and four reusable mini-game mechanics.
- German pronunciation through 60 prerecorded clips plus browser/device speech when available.
- Schema-4 local saves for story state, inventory, rewards, learning history, graphics preferences, and discoveries.
- An Ask John preview at the German school and Academy: cited vocabulary/grammar help, supported sentence corrections, contextual exercise suggestions, and an offline Wortopedia fallback.

The public preview covers an A1 foundation and one complete opening chapter. Ask John provides a constrained reference and correction workflow. Speaking assessment, cloud accounts, independent linguistic sign-off and advanced analytics remain roadmap work.

## v0.6.1 development

The ten completed story chapters span arrival in Lindenhof, bakery and shopping missions, grammar and friendships, postal delivery, train travel, cooking, the search for Tiger and the town festival. The schema 5 save stores chapter history and one-time rewards. The Study Library allows topic and word-type filtering, German and English search, grammar and chapter revision, persistent bookmarks and contextual tutor prompts. Vocabulary CSV and Anki TSV downloads are created on demand from the runtime catalog. The final development regression suite passed all ten Chromium chapter journeys and the Study Library. [Validation](https://github.com/arjunselvakumar93/Wortopia/actions/runs/50627915570) · [Release readiness](docs/V061_RELEASE_READINESS.md).

![Study Library navigation](docs/screenshots/v061-study-library.png)

[Browse A1 learning materials](docs/learning/a1/README.md) · [Study architecture](docs/LEARNING_RESOURCES.md) · [A1 coverage matrix](docs/V061_A1_COVERAGE_MATRIX.md) · [Technical interview guide](docs/TECHNICAL_GUIDE.md)

The world polish branch is improving the existing interiors while preserving lazy web loading and the ten chapters. [World audit and visual checkpoints](docs/V061_WORLD_DESIGN_POLISH.md).

## See the world

| Physical discovery | Learning Academy |
|---|---|
| ![Discovering a vocabulary object in Leo's apartment](docs/screenshots/v031-discovery-card.png) | ![Academy learning interface](docs/screenshots/v031-web-academy.png) |
| ![Exploring Regina's supermarket](docs/screenshots/v031-supermarket.png) | ![Answer feedback in a learning session](docs/screenshots/v031-web-feedback.png) |

These are screenshots from the running Godot web export. Additional viewport and location evidence is kept in [`docs/screenshots/`](docs/screenshots/).

## Learning design

Wortopia connects four layers instead of presenting an isolated quiz bank:

1. **Encounter** — see a German word on an object, sign, document, or in dialogue.
2. **Interact** — physically approach it and inspect its article, meaning, pronunciation, and example.
3. **Practice** — answer varied listening, reading, writing, vocabulary, grammar, or mini-game questions.
4. **Revise** — mistakes and learning state persist for later sessions without allowing repeat-reward farming.

The curriculum uses original exercises. Goethe-Institut A1 materials inform coverage review, but Wortopia is not endorsed by Goethe-Institut and does not guarantee examination success. See [curriculum provenance and reconciliation](docs/CURRICULUM_RECONCILIATION.md).

## Controls

| Input | Action |
|---|---|
| WASD / arrow keys | Walk |
| Shift | Run |
| Hold right mouse | Rotate the camera |
| Mouse wheel | Zoom |
| E | Interact / inspect |
| V | Toggle Vocabulary Vision |
| Tab | Inventory |
| J | Quest and discovery journal |
| M | Town guide |
| Esc | Pause, close a panel, or skip the arrival |

## Architecture

```mermaid
flowchart LR
    Browser[Browser · WebGL 2] --> Export[Godot 4 web export]
    Export --> World[3D world + story]
    Export --> Academy[Learning Academy]
    World --> Catalog[Validated A1 catalog]
    Academy --> Catalog
    Academy -->|minimal context| Tutor[Optional FastAPI Ask John]
    Tutor --> RAG[LangGraph + Chroma retrieval]
    RAG --> Catalog
    World --> Save[Local save · schema 5 in development]
    Academy --> Save
    Source[960-row source] --> Reconcile[Import + reconciliation]
    Reconcile --> Catalog
    Catalog --> Library[Study Library and generated notes]
    Actions[GitHub Actions] --> Tests[Godot + browser gates]
    Tests --> Pages[GitHub Pages]
```

The shipped core remains client-only. Ask John uses a separate FastAPI gateway so credentials never enter the browser. Its default grounded provider runs locally, makes no paid calls, and retrieves from the reviewed catalog with deterministic semantic embeddings and Chroma. An opt-in LangChain model adapter is available only on the backend; the public static build falls back to local Wortopedia when no gateway is configured.

### Repository map

```text
godot_project/
  assets/          licensed models, fonts, and German audio
  curriculum/a1/   reconciled vocabulary and original exercises
  scenes/          game and optimized village scenes
  scripts/         world, player, state, curriculum, and UI systems
  tests/           headless chapter and curriculum integration checks
backend/ask_john/  FastAPI, LangGraph RAG, Chroma index, schemas and evaluations
docs/              GitHub Pages export, reports, licenses, screenshots
tools/browser/     packaged-build Chromium smoke test
A1_VOCABULARY_SOURCE.txt
```

## Local development

Use Godot **4.7.2** with matching web export templates. The project uses GDScript and the Compatibility renderer.

```sh
godot --headless --path godot_project --editor --import --quit
godot --headless --path godot_project --script tests/chapter_test.gd
godot --headless --path godot_project --script tests/curriculum_test.gd
godot --path godot_project
```

Build and serve the browser edition:

```sh
mkdir -p build/web
godot --headless --path godot_project --export-release Web ../build/web/index.html
python -m http.server 8765 --directory build/web
```

Then open `http://127.0.0.1:8765/`. Do not open the generated HTML directly from disk; WebAssembly resources require HTTP.

Run the optional Ask John gateway without model charges:

```sh
cd backend/ask_john
uv sync --extra test
uv run pytest
uv run python evaluate.py
uv run uvicorn app.main:app --host 127.0.0.1 --port 8000
```

For a local game build, set `ask_john/backend_url` to `http://127.0.0.1:8000` or launch with `--ask-john-url=http://127.0.0.1:8000`. Only the question, optional short sentence, room/stage, and a bounded list of learning IDs are sent. The complete save, name, and conversation history are not uploaded. The optional OpenAI adapter requires the `provider-openai` extra, `ASK_JOHN_PROVIDER=openai`, and a server-side credential; it is never enabled by CI or the public web package.

### Browser smoke test

```sh
cd tools/browser && npm ci && npx playwright install chromium && cd ../..
GAME_URL=http://127.0.0.1:8765/ node tools/browser/smoke.cjs
```

For visual-quality regression evidence at the supported viewport sizes, run `tools/browser/sharpness-test.cjs`. The v0.4.2 web presets are Low (62.5%, capped at 960×540), Medium (75%, capped at 1280×720), and High (87.5%, capped at 1600×900, 2× MSAA and detailed shadows). Interface text always renders at the full browser canvas resolution.

The validation workflow imports and compiles the project, runs both Godot suites, creates the release export, drives the packaged game with Chromium, captures diagnostics, and compares the validated package with the checked-in Pages build. Exact test totals are not hardcoded, so adding a legitimate check does not break CI.

## Deployment

```text
feature branch → Godot tests → web export → browser smoke test
               → reviewed docs/ package → main → GitHub Pages
```

The live site publishes the validated static Godot files in `docs/`. A green export job alone is not considered gameplay verification; release acceptance also uses keyboard/mouse journeys, screenshots, runtime logs, resource checks, and save migration tests.

## Current limitations and roadmap

- The v0.4.x town interiors are functional learning spaces built from the current CC0 asset library; bespoke medical, postal, civic, and clothing models remain a visual-art refinement opportunity.
- The public preview has Chapter 1. The development branch completes the A1 storyline through Chapter 10, with fixture-based regression coverage.
- Browser speech availability varies by operating system and installed voices; prerecorded audio covers 60 listening prompts.
- Writing evaluation is deterministic and structured. It is not comprehensive free-form or AI assessment.
- Speaking practice and assessment are not implemented.
- Ask John’s public Pages build currently operates in reviewed offline-reference mode because GitHub Pages cannot host the FastAPI gateway. Hosting region, quotas, retention policy, model choice, and human linguistic acceptance remain explicit release decisions.
- The zero-cost grounded provider supports a conservative correction set; broad free-form correction requires the optional backend model and formal linguistic evaluation.
- The first load includes the Godot WebAssembly runtime and game package; later visits normally benefit from browser caching.

See the [development roadmap](docs/DEVELOPMENT_ROADMAP.md) and [game design](docs/GAME_DESIGN.md) for the longer-term direction.

## Assets, license, and contributions

Wortopia is available under the [MIT License](LICENSE). Shipped models are selected from CC0 Kenney packs; Noto fonts retain their SIL Open Font License notices; Godot's MIT and third-party notices are included. The complete register is in [docs/ASSET_LICENSES.md](docs/ASSET_LICENSES.md).

Contributions are welcome when they preserve save compatibility, curriculum provenance, licenses, and the no-fabricated-claims standard. Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a change.
