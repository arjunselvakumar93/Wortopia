# Chapter 9 · Where Is Tiger?

After dinner, start Chapter 9 in the journal and meet Alex in the square. Make Tiger’s poster, interview Joseph, Elisa and Raayan in any order, then inspect the bowl, paw prints and toy. Joseph saw a carrot. Elisa saw Tiger in the park, and the tracks and toy point toward the garden.

`TigerEvidence.gd` holds the authored witness and clue records, accepted sentences and schema 5 restoration rules. `InvestigationQuest.gd` uses that evidence for the poster, dialogue, detective board and reunion. `Adventure.gd` reuses the existing Tiger model and derives its visibility and interaction point from the active objective and the hiding-place checkpoint. `ChapterState.gd` adds the investigation payload to the existing save path. The story catalog grants seven objective rewards and reserves Chapter 10 for the festival.

Independent linguistic review remains outstanding.

## Validation

The local Chromium journey and hosted run completed Chapter 9 from the native Chapter 8 fixture. Leo exited the restaurant, interviewed all three witnesses, inspected all three clues, corrected a wrong deduction, searched the park and then found Tiger in the garden. Reloads restored the pending interview, collected clue and deduction progress. After the reunion, Continue restored Tiger’s normal town-square interaction and preserved 885 XP, 205 coins and 57 reward claims. The chapter added 95 XP, 20 coins and seven claims. Chapter 10 appeared as a future unlock.

The hosted workflow passed all eight Chromium journeys for Chapters 2–9 at commit `c98fc8f708bd40988597b9f910d8ba9a1b22dfbc`. The native suite passed 164 story, 17 railway and 63 curriculum checks. The Ask John backend passed 16 tests and five grounded evaluations. [Hosted validation](https://github.com/arjunselvakumar93/Wortopia/actions/runs/50075494008)

## Gameplay screenshots

- [Activation](screenshots/v061-chapter-09-start.png), [Alex](screenshots/v061-chapter-09-alex.png), [poster](screenshots/v061-chapter-09-poster.png)
- [Witness](screenshots/v061-chapter-09-witness.png), [physical clue](screenshots/v061-chapter-09-clue.png), [journal](screenshots/v061-chapter-09-journal.png)
- [Detective board](screenshots/v061-chapter-09-board.png), [incorrect deduction](screenshots/v061-chapter-09-incorrect.png), [restored evidence](screenshots/v061-chapter-09-restored-evidence.png)
- [Garden](screenshots/v061-chapter-09-garden.png), [final challenge](screenshots/v061-chapter-09-final.png), [reunion](screenshots/v061-chapter-09-reunion.png), [restored journal](screenshots/v061-chapter-09-reloaded.png)

- Town-square camera after rotation and zoom at [Low](screenshots/v061-chapter-09-square-low.png), [Medium](screenshots/v061-chapter-09-square-medium.png) and [High](screenshots/v061-chapter-09-square-high.png).

A fresh local export passed the full journey again with the camera checks. The browser saved each selected preset and recorded no page, request or Godot script errors.

The final hosted rerun passed Chapters 2–9 with the camera and graphics preset checks at commit 8344ff61a854cc929d10000a3a343533e8fe2e9a. [Final GitHub Actions validation](https://github.com/arjunselvakumar93/Wortopia/actions/runs/50089241726)
