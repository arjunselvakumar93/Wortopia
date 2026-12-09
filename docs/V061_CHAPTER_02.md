# Wortopia v0.6.1 · The Angry Baker

Phase 2 branches from `b21dfee8de991d0e90628cea1e1b33dca93bb890`. Finish Chapter 1, press **J**, and select **Start Chapter 2** when ready. Enter the expanded bakery through the original bakery and speak to Joseph at the workbench.

Joseph asks for help with mixed-up orders. Inspect bread, bread rolls and pretzels using **E** to review their articles and plurals. Read the order or use **Listen**. Open the product cards and use **+1** and **−1** to prepare the basket. Joseph checks quantities as well as products. An incorrect submission leaves the basket available for correction. The final question contrasts *das Brot* with *ein Brot*. The journal holds the order summary and a shortcut to Academy food listening.

## Code and save format

- The story catalog contains five stable Chapter 2 objective IDs and reserves Chapter 3 as a planned chapter. The Chapter 1 entries and rewards remain the same.
- `BakeryQuest.gd` manages the dialogue, accepts quantities separately from discovery, and records mistakes against existing vocabulary IDs. `Adventure.gd` connects it to Joseph, the product cards, the HUD and the journal.
- `ChapterState.gd` keeps the save path `user://chapter_one_v2.json` and schema version 5. The existing active chapter and objective prefix still define progression. New fields record completed chapters, claimed reward IDs, unlocked chapters, and the bakery basket and teaching progress. The chapter history and reward ledger are reconstructed from the validated linear story on load. The legacy `stage` stays at 5 after Chapter 1, including during Chapter 2.
- Legacy versions 2–4 still map through the original Chapter 1 objective order. Phase 1 schema 5 saves gain history and claim fields when loaded. Neither migration nor activation pays rewards again. Checkpoints retain their world position and the existing inventory, settings and learning data.

## Validation

| Suite | Phase 1 baseline | Phase 2 |
|---|---:|---:|
| Native chapter | 40/40 | 55/55 |
| Native curriculum and migration | 63/63 | 63/63 |
| Ask John backend | 16/16 | 16/16 |
| Grounded evaluation | 5/5 | 5/5 |

The native Chapter 2 journey drives the actual dialogue and product-card buttons. It covers early activation rejection, both kinds of incorrect basket, correction, mid-order reload, a retryable article mistake, completion and reward replay protection.

The Godot 4.7.2 single-threaded web package passed the Chromium smoke test. The dedicated local Playwright journey loaded a completed Chapter 1 fixture produced by the native playthrough, started Chapter 2 via the journal, spoke to Joseph with **E**, accepted the quest, and reloaded through **Continue**. The browser saved `meet-joseph` in `bakery_learning` and reported zero page, request or Godot runtime errors. Quantity correction, chapter completion and post-completion reload were exercised in the native suite. Browser coverage stopped after the opening objective.

- [Chapter 2 activation](screenshots/v061-chapter-02-start.png)
- [Joseph in the expanded bakery](screenshots/v061-chapter-02-joseph.png)
- [Journal after browser reload](screenshots/v061-chapter-02-reloaded.png)

The preview uses device speech synthesis for the customer order where available. English translations follow the existing translation setting. The German lines were checked in project context. Independent linguistic sign-off remains outstanding.
