# Wortopia v0.6.1 · Shopping Disaster

Finish The Angry Baker, open the journal with **J**, and select **Start Chapter 3**. Regina waits at the marked checkout inside her supermarket. Inspect groceries with **E**, review the list with Regina, then use **+1** and **−1** on product cards. The journal keeps the list, basket counts and listening replay available during shopping.

The order calls for three apples at 50 cents each, two bananas at 40 cents each, one litre of milk at €1.50 and one loaf of bread at €2.00. The correct total is 580 cents. Checkout uses a fictional euro amount and keeps player coins available. Regina offers retry hints for extra products, incorrect quantities, arithmetic mistakes and the final A1 questions. The lesson and challenge cover plural forms, food descriptions, accusative *einen roten Apfel*, basic units and polite card payment. Audio uses device speech support. Independent linguistic sign-off is outstanding.

## Architecture and saves

- `QuantityBasket.gd` sanitizes quantities, adjusts product counts, validates complete orders and sums integer-cent prices. Both bakery and supermarket quests use it. The quests own their distinct dialogue, teaching and completion rules.
- `ShoppingQuest.gd` implements Regina’s quest and records practice against existing curriculum IDs. `Adventure.gd` hooks the quest into the journal, HUD, dialogue and product cards. `WorldLearning.gd` adds a checkout counter to the existing supermarket.
- `story/catalog.json` appends the six Chapter 3 objective IDs. Chapter 4, The Master, is reserved for a future update.
- `ChapterState.gd` keeps schema 5 and the existing save path. It reconstructs history and reward claims along the chapter chain from the validated active objective prefix. Versions 2–4 still map through the original Chapter 1 stage. Phase 1 and Phase 2 schema 5 saves keep their original progress and balances. During Chapter 3, the save keeps the basket, taught products and quiz index. The current objective reconstructs the fixed shopping list and the checkout phase on reload.
- Native coverage drives the in-game buttons for the complete sequence. Playwright loads a completed save from the native playthrough and drives the retail route with WASD, **E**, **J**, and normal button clicks.

## Regression results

| Suite | Chapter 2 baseline | Chapter 3 |
|---|---:|---:|
| Native story | 55/55 | 71/71 |
| Native curriculum and migration | 63/63 | 63/63 |
| Ask John backend | 16/16 | 16/16 |
| Grounded evaluation | 5/5 | 5/5 |

Chapter 2 browser evidence is recorded separately in [the bakery playthrough report](V061_CHAPTER_02_BROWSER.md).
