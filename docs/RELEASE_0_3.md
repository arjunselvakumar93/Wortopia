# Wortopia 0.3.0 — A1 Learning Expansion

## Release scope

Version 0.3.0 expands the existing 3D Chapter 1 without replacing the town. It adds Wortopia Academy, readable NPC nameplates and interaction prompts, persistent per-word learning progress, multi-question sessions, a grammar library, Mein Deutsch, Mein Fehlerbuch and world-linked learning routes.

The referenced external vocabulary document was not present in the session attachments. The shipped 130-entry catalog is clearly marked supplementary Wortopia starter material, not the supplied source and not an official Goethe transcription. See the [reconciliation report](CURRICULUM_RECONCILIATION.md).

## Accessible content

| Content | Validated count |
|---|---:|
| Topic categories | 26 |
| Supplementary starter vocabulary | 130 |
| Listening activities with MP3 audio | 60 |
| Reading activities | 60 |
| Structured writing activities | 50 |
| Grammar lessons | 20 |
| Mini-game definitions | 4 |

Sessions support 5, 10 or 20 questions, revision prioritization, randomized ordering and answers, deterministic writing normalization, capped first-completion XP, summaries, bookmarks, mistakes and per-entry review scheduling. Save schema 3 migrates schema 2 story saves in place.

## Visual evidence

- [Academy home](screenshots/after-academy-home.png)
- [Academy at 1024×768](screenshots/after-academy-home-1024x768.png)
- [Listening session](screenshots/after-academy-listening.png)
- [Grammar lesson](screenshots/after-academy-grammar.png)
- [Mein Deutsch dashboard](screenshots/after-mein-deutsch.png)
- [Readable NPC nameplate and E prompt](screenshots/after-readable-nameplate.png)

The interaction prompt is screen-space, separated from the HUD, and combines a gold `E` key badge with cream text on a dark translucent panel. Named NPCs use occlusion-respecting, distance-faded dark billboard plates with outlined text.

## Validation

- Existing chapter suite: 37 checks, zero failures.
- Curriculum suite: 29 checks, zero failures.
- Curriculum startup validation: 26 topics, 130 unique IDs, 170 learning exercises, 20 grammar lessons, four mini-game definitions and 60 playable audio references.
- Responsive renders inspected at 1280×720, 1366×768, 1920×1080 and 1024×768.

## Limitations

The writing evaluator is deterministic and structured; it is not represented as comprehensive AI grammar assessment. John presents a static reviewed grammar library, not the future Ask John AI tutor. The initial reading documents use reusable visual templates but remain short starter texts. Speaking, the remaining story chapters and formal Goethe coverage validation remain future work. The missing supplied vocabulary source must still be attached and reconciled row-for-row.
