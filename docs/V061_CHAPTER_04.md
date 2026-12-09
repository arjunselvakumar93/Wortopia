# Wortopia v0.6.1 · The Master

After Shopping Disaster, start Chapter 4 from the journal. Enter the German school and speak with John Durairaj at the Academy. John teaches pronouns, polite address, present-tense verbs, and sentence order. Use the tiles to build a statement or question, then ask Angel where she lives and return to John for the final challenge. The final exercises revisit accusative articles, noun negation and yes/no question order.

## Implementation and compatibility

- `GrammarQuest.gd` holds authored exercises, stable IDs, Wortopedia references, optional translations, hints, feedback and story transitions. Incorrect answers enter the existing revision history. The lesson offers contextual Ask John prompts and links to the matching Wortopedia entry. Assessment uses local rules and works offline.
- `SentenceBuilder.gd` validates the selected sequence against authored variants. For example, both *Ich lerne am Montag Deutsch* and *Am Montag lerne ich Deutsch* are accepted. Selection supports Undo and Reset. The system uses curated prompts and accepted forms for these exercises.
- `Adventure.gd` connects the existing school and John model to the new lessons, the town task, HUD and journal. `story/catalog.json` appends six objectives and reserves Chapter 5, The New Friends.
- `ChapterState.gd` keeps schema 5 and the original save path. It restores the exercise index, a validated partial tile sequence, and Angel’s field-task flag. Completed objectives and reward claims follow the existing chapter chain. Previous bakery and supermarket payloads stay available when they are present in the save. Versions 2–4 still follow the existing migration path.
- The authored lessons are an A1 selection. The project checked the examples in context. Independent linguistic review remains outstanding, and audio replay depends on device speech support.

## Validation checkpoint

The Chapter 3 baseline passed 71 native story and 63 curriculum checks, 16 backend tests and 5 grounded evaluations. Chapter 4 passed 84 native story checks and 63 curriculum checks locally. The added coverage includes Chapter 4 activation, contextual tutor access, reference IDs, wrong conjugation, tile persistence, alternative order, Angel’s mission, final assessment and one-time rewards.

The complete browser journey is in `tools/browser/chapter-04-test.cjs`. Its fixture comes from the native Chapter 3 playthrough, and navigation uses the existing read-only observer. The feature workflow runs the three story browser journeys against one export and keeps the separate startup smoke test.

The local 960×540 Chromium journey passed on the Godot 4.7.2 single-threaded export. It activated Chapter 4, completed John’s lessons, corrected a verb and an incorrectly ordered sentence, restored a partial sentence after reload, and walked to Angel and back. After the final challenge, the saved state contained four completed chapters, 22 story reward claims, 366 XP and 105 coins. Chapter 5 appeared as a future update. Continue restored the journal and speaking to John again did not change rewards. There were zero reported page, request or Godot runtime errors.

- [Activation](screenshots/v061-chapter-04-start.png) and [John at the Academy](screenshots/v061-chapter-04-john.png)
- [Pronouns](screenshots/v061-chapter-04-pronouns.png), [verb workshop](screenshots/v061-chapter-04-verbs.png) and [conjugation feedback](screenshots/v061-chapter-04-verb-feedback.png)
- [Sentence tiles](screenshots/v061-chapter-04-sentence.png) and [word-order feedback](screenshots/v061-chapter-04-sentence-feedback.png)
- [Angel’s field task](screenshots/v061-chapter-04-angel.png), [final challenge](screenshots/v061-chapter-04-final.png), [completion](screenshots/v061-chapter-04-completed.png) and [restored journal](screenshots/v061-chapter-04-reloaded.png)

[Feature CI run](https://github.com/arjunselvakumar93/Wortopia/actions/runs/48418340076)
