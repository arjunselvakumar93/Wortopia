# Chapter 7 · The Missing Train

Start Chapter 7 from the journal after completing David’s postal route. Meet MSD outside the railway station. Explore the learning hall, read the timetable and buy three one-way tickets to Bergdorf for Saturday. The announcement moves RE 202 to Gleis 3. Ask MSD for directions, walk to the signed platform, identify the train and finish the journey with a German sentence.

## Transportation and saves

`RailTimetable.gd` holds three fictional services. The board and ticket counter share stable route IDs. Times are minutes since midnight and prices are integer cents. RE 202 normally runs from 10:30 to 11:10. Its ten-minute delay shifts both times to 10:40 and 11:20. The trip still takes forty minutes. The €13.50 ticket transaction uses a fictional fare, separate from player coins.

`TrainQuest.gd` handles dialogue, physical discoveries, assessments, the ticket draft and sentence tiles. The chapter uses existing station vocabulary interactions and discovery rewards. The journal includes the current timetable and links to train listening and Ask John. The announcement has a written transcript, optional English and device-dependent speech replay.

`ChapterState.gd` uses the existing schema 5 save path. It restores known vocabulary references, ticket selections, question checkpoints and valid tile indices. The active objective determines the effective timetable and ticket purchase state. Existing chapter history and rewards continue through the story catalog. Chapter 8 is reserved for Raayan’s Kitchen.

## Validation checkpoint

The Chapter 6 baseline reported 113 story checks and 63 curriculum checks with zero assertion failures. The Phase 7 story suite reported 121 checks with zero failures, including mid-ticket and mid-announcement reloads. The separate timetable suite passed 12 checks. The unchanged backend passed 16 tests and five grounded evaluations.

The first local Chromium attempt activated Chapter 7 and met MSD. It reached the station prompt but tried to walk into the raised platform before pressing E. The driver now approaches from the accessible forecourt. The full Chromium journey, station-camera and preset evidence, screenshots and hosted result still need verification. Independent linguistic review remains outstanding.
