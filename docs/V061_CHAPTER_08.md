# Chapter 8 · Raayan’s Kitchen

After completing The Missing Train, open the journal and choose **Start Chapter 8**. Find Raayan inside the restaurant east of the square. Walk beyond the dining room into the kitchen. Raayan asks Leo to make tomato soup for his friends, then asks him to put the instructions back in order.

## Playing the chapter

1. Talk to Raayan, then inspect nine tools. Each counter gives the German article, an English meaning and a German example. The journal tracks the tools you have found.
2. Open **Rezept** in the journal or speak to Raayan. The recipe gives the amounts and all six instructions before the shopping and cooking tasks. The translation preference controls the English steps. **Anhören** replays the German recipe on devices with speech support.
3. At the pantry counters, add or remove portions. Collect two tomatoes, one onion, 500 ml of water, one tablespoon of oil and a pinch of salt. Show the basket to Raayan. His feedback identifies a wrong ingredient or quantity.
4. Work at the sink, cutting board, pot, water station, stove and serving counter in order. A premature action gives a hint and leaves the current step open.
5. Return to Raayan to arrange four recipe lines. Undo removes the most recent line. Reset clears the sequence. Answer the three finale questions and assemble *Zum Schluss servieren wir die Suppe*. Elisa joins the kitchen after the soup is ready.
6. Continue exploring after dinner. Chapter 9, *Where Is Tiger?*, appears as a future chapter.

## Architecture and learning content

| File | Responsibility |
| --- | --- |
| `SoupRecipe.gd` | Stable recipe and ingredient IDs, portion sizes, required quantities, ordered station IDs, German instructions, translations and accepted answers. `QuantityBasket` validates stored counts and adjusts portions. `SentenceBuilder` restores unique selections and checks authored text. |
| `RestaurantKitchen.gd` | Walkable extension of the existing restaurant, licensed Kenney models, work surfaces, interaction points and the finished meal. |
| `CookingQuest.gd` | Raayan’s dialogue, discovery cards, recipe, ingredient feedback, station actions, recipe reconstruction, finale and journal shortcuts. |
| `Adventure.gd`, `story/catalog.json` | World and HUD integration, seven objective IDs, chapter activation, rewards, dinner guest and future unlock. |
| `ChapterState.gd` | Initialization and validated restoration of the active cooking payload. |
| `tests/chapter_test.gd`, `tools/browser/chapter-08-test.cjs` | Native chapter transitions, curriculum mappings and real Chromium interactions from a completed Chapter 7 fixture. |

The kitchen reuses the food, house and supplementary world vocabulary IDs. Examples include *die Tomate* (`src-11-027`), *das Wasser* (`a1-11-004`), *der Topf* (`world-supp-016`) and *die Spüle* (`world-supp-015`). The native suite resolves all 15 tool and pantry mappings against the existing catalog. Repeat discoveries use the same vocabulary ID across rooms. The finale records answers against existing learning records. Journal shortcuts open Academy food practice, Wortopedia grammar and a contextual Ask John prompt.

The kitchen instructions and sequencing sentences are authored story dialogue. Independent linguistic review remains outstanding. The chapter covers one recipe with game-defined portions. Speech depends on the device; reading, cooking and assessment work offline.

## Saving and rewards

The save path and schema remain version 5. The existing migration handles versions 2–4. A Chapter 7 save can start the kitchen through its existing unlock. Activation preserves the earlier chapter history and creates a separate cooking basket. The normal player checkpoint retains position and room.

Restoration validates the recipe ID, ingredient IDs and whole portion counts. It accepts only the completed prefix of the cooking instructions, derives the last station from that prefix and sanitizes the selected recipe or sentence tiles. Finale question progress is bounded. An unknown recipe cannot import basket contents. The existing story engine records the seven objective rewards once. They total 90 XP and 20 coins. Individual vocabulary discoveries award XP only the first time that vocabulary ID is discovered.


## Validation and gameplay captures

The Godot 4.7.2 web export of `a63b03842888637149904bdc2eb1b5ea03f9496a` completed the local Chromium journey using keyboard and mouse controls. Raayan was reachable from the restaurant entrance and after returning from the pantry and cooking stations. The chef, journal guidance and native focus regression share the same kitchen entrance position.

The Chapter 7 fixture started with 661 XP, 165 coins and 43 story reward claims. Chapter 8 restored three tomatoes and an extra potato after reload, accepted the corrected basket, and gave the next instruction when Leo tried to cook too early. Reload also preserved two completed cooking steps and the first line of the mixed-up recipe. After dinner, Continue and another visit to Raayan preserved 790 XP, 185 coins and 50 claims. The 129 XP gain comprised 90 objective XP and 39 first-discovery XP on this fixture. Chapter 9 was unlocked for a future update.

The local suites passed 152 native story checks, 17 railway checks, 63 curriculum checks, 16 backend tests and 5 grounded evaluations. The Chromium journey recorded zero page, request or Godot script errors. It exercised the walkable aisles and rotated the camera at each of the three graphics presets.

| Stage | Gameplay evidence |
| --- | --- |
| Getting started | [Chapter activation](screenshots/v061-chapter-08-start.png) · [Meet Raayan](screenshots/v061-chapter-08-raayan.png) · [Kitchen tour](screenshots/v061-chapter-08-kitchen.png) |
| Recipe and pantry | [Recipe card](screenshots/v061-chapter-08-recipe.png) · [Restored ingredient quantities](screenshots/v061-chapter-08-ingredients.png) · [Wrong ingredient feedback](screenshots/v061-chapter-08-incorrect-ingredients.png) |
| Preparation | [Wrong station](screenshots/v061-chapter-08-wrong-station.png) · [Cooking station](screenshots/v061-chapter-08-cooking.png) · [Restored recipe ordering](screenshots/v061-chapter-08-sequence.png) |
| Dinner | [Final challenge](screenshots/v061-chapter-08-final.png) · [Completion](screenshots/v061-chapter-08-completed.png) · [Restored journal](screenshots/v061-chapter-08-reloaded.png) |
| Kitchen camera | [Low](screenshots/v061-chapter-08-kitchen-low.png) · [Medium](screenshots/v061-chapter-08-kitchen-medium.png) · [High](screenshots/v061-chapter-08-kitchen-high.png) |

The hosted validation job passed in 45m 43s. Its Chromium journeys completed Chapters 2–8 against one export. Chapter 8 restored 790 XP, 185 coins and 50 claims on the hosted runner as well. [GitHub Actions validation](https://github.com/arjunselvakumar93/Wortopia/actions/runs/49911562718)
