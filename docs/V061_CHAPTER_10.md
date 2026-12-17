# Chapter 10 · The Town Festival

After reuniting with Tiger, activate The Town Festival in the journal and meet Micheal near the square. Five preparations can be done in any order. Collect bread and apples for Joseph, deliver David’s invitations, give MSD’s visitors directions, visit Raayan’s kitchen and arrange a time with Elisa. John’s revision challenge opens once all five preparations are recorded. Return to Micheal to celebrate and view the campaign summary.

`FestivalTasks.gd` holds stable objective IDs, quantities, prices, assessment prompts and save restoration. `FestivalQuest.gd` connects town interactions to those records. It uses QuantityBasket, RailTimetable, SoupRecipe station descriptions and SentenceBuilder. Parallel task completion is stored independently and credited through the existing ordered, one-time reward system. The summary checks the ten validated chapter history records and reads the learner’s actual save totals.

The assessment has twelve choices and one invitation assembled from phrase tiles. Listening prompts have a readable alternative. Saved results distinguish unassisted first answers, retries and hints on the choice questions. Phrase construction uses authored accepted answers. These results describe play in Wortopia.

## Validation checkpoint

Chapter 9 baseline and Chapter 10 story suites passed 164 and 176 checks respectively. Railway passed 17 checks and curriculum passed 63. Native coverage includes parallel completion, quantity correction, assisted assessment restoration, the future Chapter 11 reservation and duplicate reward prevention.

The backend passed 16 tests and five grounded evaluations. The local export files total 49,330,323 bytes, compared with 49,315,963 bytes for the Chapter 9 export in the same workspace. Startup timing and frame rate have yet to be measured.

## Browser evidence

The local journey passed the eight objectives on the relocated-Raayan export and restored 995 XP, 230 coins and 65 reward claims. The Chapter 9 starting fixture held 885 XP, 205 coins and 57 claims. A fresh Chapter 1 browser profile reached Monica during onboarding and saved the first objective and one set of apartment keys. Chapters 2–10 use independent saves produced by the native suite.

A subsequent run exercised the wrong cooking order, restored all five preparation flags, saved three kitchen graphics presets and verified ten unassisted first answers, one retry and one assisted answer. After the celebration, Tiger opened his usual Academy activity. The test now waits for that screen and closes it before town-square camera checks. The final local replay opened Ask John and Wortopedia, returned to free exploration after the Academy activity and passed the square camera checks. Chromium recorded zero page, request or Godot script errors.

- [Activation](screenshots/v061-chapter-10-start.png), [Micheal](screenshots/v061-chapter-10-mayor.png), [task board](screenshots/v061-chapter-10-board.png)
- [Market quantity correction](screenshots/v061-chapter-10-incorrect-market.png), [market total](screenshots/v061-chapter-10-market.png), [invitations](screenshots/v061-chapter-10-invitation.png), [transport](screenshots/v061-chapter-10-transport.png), [activity planning](screenshots/v061-chapter-10-activities.png)
- [Wrong cooking step](screenshots/v061-chapter-10-incorrect-cooking.png), [kitchen](screenshots/v061-chapter-10-kitchen.png), [Low](screenshots/v061-chapter-10-kitchen-low.png), [Medium](screenshots/v061-chapter-10-kitchen-medium.png), [High](screenshots/v061-chapter-10-kitchen-high.png)
- [Assessment](screenshots/v061-chapter-10-assessment.png), [wrong answer](screenshots/v061-chapter-10-incorrect-answer.png), [restored assessment](screenshots/v061-chapter-10-restored-assessment.png), [invitation phrase](screenshots/v061-chapter-10-phrase.png)
- [Celebration](screenshots/v061-chapter-10-celebration.png), [campaign summary](screenshots/v061-chapter-10-campaign.png), [restored journal](screenshots/v061-chapter-10-reloaded.png)

The revised export still totals 49,330,323 bytes, 14,360 bytes more than Chapter 9 under the same file-count method. Startup timing and frame rate were not measured. Voice playback depends on the device. Independent German-language review remains outstanding.

- [Ask John](screenshots/v061-chapter-10-ask-john.png), [Wortopedia](screenshots/v061-chapter-10-wortopedia.png), [Academy activity](screenshots/v061-chapter-10-tiger-academy.png)
- Town square after rotation and zoom at [Low](screenshots/v061-chapter-10-square-low.png), [Medium](screenshots/v061-chapter-10-square-medium.png) and [High](screenshots/v061-chapter-10-square-high.png).

GitHub Actions passed Chapter 1 onboarding and all nine fixture-based Chromium journeys for Chapters 2 through 10 in 1h 10m 43s on commit 2ad8b001bc805183ede3f1b169c2eaacf2031cea. [Final CI run](https://github.com/arjunselvakumar93/Wortopia/actions/runs/50128297257)
