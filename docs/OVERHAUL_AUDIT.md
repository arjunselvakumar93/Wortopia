# Independent baseline audit — 1 December 2026

Baseline: commit `a90443d`, matched to `origin/main` before changes. Local working tree was clean. Development uses `feature/3d-visual-gameplay-overhaul`; the deployed version is preserved while validation runs.

| Claim / area | Observed evidence | Finding |
|---|---|---|
| Playable Godot 3D game | Godot 4.7.2 startup: `main_menu.tscn:3 - Parse Error: Missing 'id' in external resource tag` | The project cannot start. Both scenes also use nonexistent subresources and executable expressions where serialized resources are required. |
| Deployed 3D version | Public URL returned HTTP 200; browser title `Wortopia - Learn German, Live It!`; actual screenshots show a flat canvas menu and 2D world | The public game is a separate JavaScript canvas implementation, not the claimed Godot 3D export. |
| Third-person player | `Player3D.gd` requests animation nodes with no authored animations; fallback creation calls nonexistent `add_script` | Not a working animated controller. Acceleration and camera-relative movement are absent. |
| World collisions | Ground collision shape is parented to a `MeshInstance3D`, without a static collision body | The visible ground is not a reliable physics floor. |
| Town and NPC visuals | Generator constructs boxes; imported placeholder models are not integrated; NPC animation template inserts identical positions at both keys | Primitive blockout with no meaningful animation. |
| Browser save/load | Raw JSON interpolated into a quoted JavaScript string; `.to_lower()` applied to entire payload; dictionary merge omits overwrite | Invalid JavaScript quoting, lost capitalization, and defaults that can win over loaded values. |
| Mission rewards | Repeating `complete_mission` unconditionally grants coins and XP | Rewards can be duplicated. |
| UI and controls | Main-menu settings/credits print TODO; HUD method calls have no implementation; `ui_menu` differs from configured `menu` | Claimed functionality exceeds implementation. |
| CI/CD | Two competing workflows; `deploy-pages.yml` repeats the top-level `jobs` key; other workflow downloads an unarchived executable URL and generates inappropriate presets | Deployment configuration is not a trustworthy Godot web build pipeline. |
| Performance | No reproducible prior FPS data found | Previous performance claims are not accepted as measurements. |

Baseline screenshots and raw runtime/browser logs are retained locally under `evidence/`. The public screenshots in the release notes are rendered gameplay, not concept art.

The replacement uses one valid Godot scene, modular state/controller/world scripts, licensed models with skeletal clips, static render batching, actual static-body collisions, checkpoint persistence through `user://`, and a gated five-objective chapter. A source-validation workflow checks the feature branch; the repository's existing Pages Actions pipeline publishes the validated static export from main.

Visual and browser performance review remains a separate release gate. Passing script tests alone is not visual acceptance.
