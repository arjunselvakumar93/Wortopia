# Wortopia

A German A1–A2 learning adventure built with Godot 4.7.2. The `feature/3d-visual-gameplay-overhaul` branch develops the Lindenhof 3D vertical slice. The previously deployed game remains in place until the replacement clears its release checks.

[Public game](https://arjunselvakumar93.github.io/Wortopia/) · [Baseline audit](docs/OVERHAUL_AUDIT.md) · [Asset licenses](docs/ASSET_LICENSES.md) · [Architecture and roadmap](docs/OVERHAUL_ROADMAP.md)

## The opening chapter

Arrive at the station, find Monica's keys, explore Leo's apartment, introduce yourself to Angel and order a bread roll from Joseph. The new scene uses licensed animated characters, modular timber buildings, a planted square, a passenger train, furnished interiors and a redesigned interface. Listening, reading and writing each have a small taught activity. Speaking is a future feature.

Story checkpoints, inventory, vocabulary, activities, mistakes, coins and XP save locally on the device. Repeating an interaction does not duplicate its reward. No remote account or learning backend is connected.

## Controls

| Input | Action |
|---|---|
| WASD / arrow keys | Walk |
| Shift | Run |
| Hold right mouse and move | Rotate camera |
| Mouse wheel | Zoom |
| E | Interact with nearby character, door or vocabulary object |
| Tab | Inventory |
| M | Town guide |
| J | Quest journal |
| Esc | Pause / close panel / skip arrival |

Autosaves run at story checkpoints and every ten seconds during play. Pause includes save and load controls. `S` only moves backward.

## Run and validate

Open `godot_project/project.godot` with standard Godot 4.7.2 (GDScript, Compatibility renderer). Install the matching web export templates for browser builds.

```sh
godot --headless --path godot_project --editor --import --quit
godot --headless --path godot_project --script tests/chapter_test.gd
godot --path godot_project
mkdir -p build/web
godot --headless --path godot_project --export-release Web ../build/web/index.html
python -m http.server 8765 --directory build/web
```

After changing village composition, regenerate the optimized scene before testing/exporting:

```sh
godot --headless --path godot_project --script tests/bake_village.gd -- --bake-village
```

The chapter test exercises the actual scene and UI callbacks, rewards, activities, save/load, movement and floor collision. Browser exports are single-threaded WebGL 2 and do not require cross-origin isolation headers. The browser profile reduces 3D resolution and defaults to contact shadows; detailed sun shadows can be enabled in Settings.

One GitHub Actions workflow imports, tests and exports feature branches. Only a validated `main` build is eligible to deploy through GitHub Pages. Browser performance and visual acceptance are separate gates; a successful export alone does not establish release quality.

## Scope

The long-term plan remains twenty A1/A2 chapters, Goethe-oriented skills, Wortopedia, Ask John tutoring, adaptive revision, examinations and analytics. Those systems are documented roadmap items. This release work implements one small opening adventure, rather than the whole curriculum. It does not claim visual parity with large commercial games.
