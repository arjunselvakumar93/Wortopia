# Chapter 10 · The Town Festival

After reuniting with Tiger, activate The Town Festival in the journal and meet Micheal near the square. Five preparations can be done in any order. Collect bread and apples for Joseph, deliver David’s invitations, give MSD’s visitors directions, visit Raayan’s kitchen and arrange a time with Elisa. John’s revision challenge opens once all five preparations are recorded. Return to Micheal to celebrate and view the campaign summary.

`FestivalTasks.gd` holds stable objective IDs, quantities, prices, assessment prompts and save restoration. `FestivalQuest.gd` connects town interactions to those records. It uses QuantityBasket, RailTimetable, SoupRecipe station descriptions and SentenceBuilder. Parallel task completion is stored independently and credited through the existing ordered, one-time reward system. The summary checks the ten validated chapter history records and reads the learner’s actual save totals.

The assessment has twelve choices and one invitation assembled from phrase tiles. Listening prompts have a readable alternative. Saved results distinguish unassisted first answers, retries and hints on the choice questions. Phrase construction uses authored accepted answers. These results describe play in Wortopia.

## Validation checkpoint

Chapter 9 baseline and Chapter 10 story suites passed 164 and 176 checks respectively. Railway passed 17 checks and curriculum passed 63. Native coverage includes parallel completion, quantity correction, assisted assessment restoration, the future Chapter 11 reservation and duplicate reward prevention.

The backend passed 16 tests and five grounded evaluations. The local export files total 49,330,323 bytes, compared with 49,315,963 bytes for the Chapter 9 export in the same workspace. Startup timing and frame rate have yet to be measured.

The Chromium driver is `tools/browser/chapter-10-test.cjs`. Its starting fixture is `.test-profile/phase10/Wortopia/completed_chapter_09_fixture.json`. Serve the pinned Godot export at `build/phase10`, set `GAME_URL` and `WORTOPIA_CHAPTER_FIXTURE`, and run the driver. Inspect its actual failures and capture results before publishing evidence. The Chapter 10 browser journey, Chapter 1 web regression, final hosted run, camera presets and performance comparison still need verification.

The first browser run tried to walk directly to town from the fixture’s saved restaurant position. The corrected route reached Micheal, fixed the market quantities, delivered both invitations, reloaded and completed MSD’s activity. It stopped when festival Raayan took focus from the restaurant entrance. His outdoor marker has moved from (25, 12) to (28, 12). Replay on the fresh `build/phase10-v2` export served at port 8792. Continue through the kitchen, assessment, celebration and post-reload revisit, then finish the remaining regression and documentation work.
