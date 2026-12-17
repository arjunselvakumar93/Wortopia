# Wortopia v0.6.1 · The New Friends

After The Master, use the journal to start Chapter 5. Meet Elisa and her brother Victor near the square, choose a hobby, and find the book and cup. Accept Saturday’s café invitation or suggest Sunday. Both routes converge on the same afternoon plan. A message from Victor sends Leo to the park lawn to redirect him to the café. The finale revisits the conversation and closes with sentence tiles.

## Architecture and saves

- `FriendshipQuest.gd` holds the character dialogue, chapter rules, leisure targets, assessment feedback and finale. The square and park use the existing Kenney assets and the leisure props reference the existing book and cup entries.
- `ConversationEngine.gd` displays authored nodes through the existing dialogue interface and checks that option destinations resolve. Preference and invitation choices are separate from assessed answers.
- `AppointmentPlanner.gd` compares a structured day, minute of day and location. *Halb vier* is 930 minutes after midnight, or 15:30. Accepting schedules Saturday. The polite alternative schedules Sunday. Both routes use the café.
- The finale reuses `SentenceBuilder.gd` and accepts *Wir treffen uns im Café* and *Im Café treffen wir uns*. The journal opens Academy leisure practice and Ask John with a time-expression prompt. Required answers are checked locally. Audio depends on device speech support.
- `ChapterState.gd` keeps schema 5 and the same save file. It validates preferences, invitation branch, discovery flags, meeting slot and finale tiles before restoring them. Previous chapter objectives and the Chapter 1 stage stay intact. The chapter catalog appends seven objectives and reserves Chapter 6, The Lost Postman.

## Validation checkpoint

The Chapter 4 baseline passed 84 story checks, 63 curriculum checks, 16 backend tests and 5 grounded evaluations. Chapter 5 adds native coverage for eligibility, refusal and Sunday planning, incorrect answers, conversation and appointment reload, physical discovery, the park visit, and one-time rewards. The separate Chromium journey exercises the Saturday acceptance route using a completed Chapter 4 fixture produced by native gameplay.

These are authored A1 teaching examples. Independent linguistic review remains outstanding.

## Completed validation

The local final build passed 98/98 native story checks, including the Sunday alternative and the cumulative finale. Curriculum checks passed 63/63. The backend passed 16/16 tests and 5/5 grounded evaluations at the Phase 4 baseline. The Chapter 5 implementation leaves the backend unchanged.

The Godot 4.7.2 web export passed the full local Chromium journey at 960×540. The run accepted Saturday, reloaded between the invitation and its reply, corrected an incorrect day, reloaded the agreed day, chose 15:30 at the café, walked to Victor and back, and completed the recap and closing sentence. The reloaded journal showed five completed chapters, 29 claims, 462 XP, 125 coins, and Chapter 6 as future content. Revisiting Elisa left the balances unchanged. The run reported zero page, request or Godot runtime errors.

- [Activation](screenshots/v061-chapter-05-start.png), [Elisa](screenshots/v061-chapter-05-elisa.png) and [Victor’s hobby choices](screenshots/v061-chapter-05-hobbies.png)
- [Leisure object](screenshots/v061-chapter-05-leisure.png), [invitation](screenshots/v061-chapter-05-invitation.png), [retry feedback](screenshots/v061-chapter-05-feedback.png) and [meeting planner](screenshots/v061-chapter-05-planner.png)
- [Victor at the park](screenshots/v061-chapter-05-park.png), [finale](screenshots/v061-chapter-05-finale.png), [completion](screenshots/v061-chapter-05-completed.png) and [restored journal](screenshots/v061-chapter-05-reloaded.png)

The first hosted run passed the bakery regression and stopped at a market-wall collision in the supermarket fixture. The first spawn adjustment reproduced the problem locally. The verified entrance route now starts farther into the open square, walks to the market, and enters using the normal prompt. [Initial run](https://github.com/arjunselvakumar93/Wortopia/actions/runs/48427553582) · [Revised route run](https://github.com/arjunselvakumar93/Wortopia/actions/runs/48429534820)
