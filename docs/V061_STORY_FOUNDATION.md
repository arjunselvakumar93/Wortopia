# Wortopia v0.6.1 story foundation

Chapter 8 extends schema 5 with a separate ingredient basket, ordered preparation steps and saved recipe selections. [Kitchen architecture and save behavior](V061_CHAPTER_08.md)

Chapter 7 uses the schema 5 active objective and a validated train quest payload to preserve travel progress. [Railway architecture and save behavior](V061_CHAPTER_07.md)

The original foundation checkpoint is described below. Chapter 6 extends the same schema with an objective-scoped delivery payload. Its issued inventory is determined by the story objective, and restored deliveries are filtered against stable catalog IDs. [Chapter 6 architecture and validation](V061_CHAPTER_06.md)

The feature starts from v0.5.0 commit `f8143e346e7ec49f871dd2b8905193eeac4d56eb`. The catalog defines Chapter 1 and five ordered objectives using stable IDs. Chapter 2 has a reserved ID and an unlock condition. Its scenes, quests and dialogue are future work.

- `godot_project/story/catalog.json` defines chapter text, objective order, rewards and the next unlock.
- `StoryEngine.gd` validates the catalog and calculates the next progress state. It accepts only the current objective ID, so a repeated or out-of-order interaction cannot pay out.
- `ChapterState.gd` applies progress, XP, coins and inventory rewards together. Schema 5 stores the active chapter, completed objective IDs and unlocked chapter IDs. The numeric stage remains available to Chapter 1 navigation and Ask John.
- `Adventure.gd` keeps the existing gameplay triggers and renders catalog-driven objectives in the HUD and journal. The journal marks Chapter 2 as a future update after the unlock.
- The project and export configuration identify the feature build and include the JSON catalog in the web package.

Versions 2–4 load via the same save path. The old stage maps to the original Chapter 1 objective prefix, with stage 5 also unlocking Chapter 2. Migration copies the existing rewards and other player data without replaying objective completion. The original Chapter 1 order and IDs form part of the migration contract.

Chapter 1 still finishes with 125 XP and 55 coins in the chapter test. Academy and discovery missions continue through their existing systems.

## Validation

| Suite | v0.5.0 baseline | v0.6.1 branch |
|---|---:|---:|
| Native chapter | 37/37 | 40/40 |
| Native curriculum and migration | 58/58 | 63/63 |
| Ask John backend | 16/16 | 16/16 |
| Grounded evaluation | 5/5 | 5/5 |

The local Godot 4.7.2 web export loaded in Chromium. Keyboard movement and interaction reached Monica, and the dialogue click advanced the HUD to the apartment objective. The IndexedDB save contained schema 5, stage 1, `meet-monica`, 25 XP and 25 coins. Reload and Continue restored the objective and player position. Right-button camera drag, wheel zoom and viewport resizing left the scene and objective text visible. The final run logged zero page errors, failed requests or Godot script errors. The full five-objective route and Chapter 2 unlock passed in the native suite. Browser gameplay coverage reached the first objective.

- [Journal after Monica](screenshots/v061-story-journal.png)
- [Camera and objective HUD](screenshots/v061-story-camera.png)
- [Continued browser save](screenshots/v061-story-reloaded.png)

The next chapter will need objective triggers, world and dialogue content, an explicit chapter activation transition, and coverage for retaining completed chapter history during that transition.
