# The Lost Postman

After The New Friends, activate Chapter 6 in the journal. Meet David in the square, read a fictional envelope, follow his directions to the postal sign, and sort three items. Deliver the letter to Monica and visit Joseph and Regina inside their shops. Ask Monica about Victor, bring his parcel to the park lawn, then return to David.

The route uses fictional Lindenhof addresses. The address activity distinguishes sender, recipient, street, house number, postal code and town. The directions begin from David facing the fountain, with the postal sign straight ahead. Practice and assessment run offline. Elisa offers a spelling hint and Alex models a polite request. The journal links to public-place vocabulary, number practice and town listening. It also offers a contextual Ask John prompt and postal field notes with optional English and speech replay.

## Code and save behavior

- `DeliveryEngine.gd` validates structured addresses and delivery references, checks the destination and recipient, and prevents duplicate handovers.
- `PostalRoute.gd` defines the named destinations and normalizes saved progress against the active objective. `PostalQuest.gd` holds the chapter dialogue, activities and handovers.
- `StoryEngine.gd` and the existing catalog reward path advance objectives and unlock Chapter 7 as planned content. `ChapterState.gd` uses the existing save path and schema 5. The active objective determines issued items, and the payload saves valid completed deliveries, conversation or question checkpoints, and finale sentence tiles. Existing Chapter 1–5 payloads remain in the save.
- `Adventure.gd` integrates the Chapter 6 interactions, sign, HUD and journal with the existing world and UI.

## Validation checkpoint

The Chapter 5 gameplay commit passed [GitHub Actions](https://github.com/arjunselvakumar93/Wortopia/actions/runs/48429534820). Its final documentation checkpoint is `8caf59c682665e91ebefb64ac028848a9ba2b3a5`. The Chapter 6 native story suite passed 113 checks, the curriculum suite passed 63, and the unchanged tutor backend passed 16 tests and five grounded evaluations. Godot 4.7.2 exported the web build successfully.

The complete local Chromium route passed on the final gameplay build at 960×540. It started with a completed Chapter 5 save produced by native gameplay, opened Chapter 6 from the journal, reviewed the postal notes, corrected a failed handover, reloaded mid-route, visited all three destinations, found Victor and completed the sentence-tile finale. The run crossed the square along the open street south of the fountain. Reload and a repeat visit to David preserved six completed chapters, 36 reward claims, 552 XP and 145 coins. Chapter 7 appeared as a future unlock. The runner reported zero page, request or Godot runtime errors.

- [Activation](screenshots/v061-chapter-06-start.png), [David](screenshots/v061-chapter-06-david.png), [address card](screenshots/v061-chapter-06-address.png), [directions](screenshots/v061-chapter-06-directions.png), and [postal sign](screenshots/v061-chapter-06-sign.png)
- [Delivery inventory](screenshots/v061-chapter-06-inventory.png), [incorrect handover](screenshots/v061-chapter-06-incorrect.png), and [successful handover](screenshots/v061-chapter-06-delivered.png)
- [Postal field notes](screenshots/v061-chapter-06-notes.png)
- [Missing parcel](screenshots/v061-chapter-06-missing-parcel.png), [final challenge](screenshots/v061-chapter-06-final.png), [completion](screenshots/v061-chapter-06-completed.png), and [journal after reload](screenshots/v061-chapter-06-reloaded.png)

On the final web export, a separate Chromium run used right-mouse drag and wheel zoom. The world and HUD remained visible, and the run logged no browser errors. [Before camera input](screenshots/v061-chapter-06-camera-before.png) · [After camera input](screenshots/v061-chapter-06-camera-after.png)

[Hosted validation for the final gameplay and test source](https://github.com/arjunselvakumar93/Wortopia/actions/runs/48644155956)

The physical practice route checks a straight-ahead walk to a landmark. The other direction expressions are taught in the notes and practised through dialogue and assessment. Speech replay depends on the device’s German voice support. Independent linguistic review remains outstanding.
