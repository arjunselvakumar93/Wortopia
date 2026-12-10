# The Lost Postman

After The New Friends, activate Chapter 6 in the journal. Meet David in the square, read a fictional envelope, follow his directions to the postal sign, and sort three items. Deliver the letter to Monica and visit Joseph and Regina inside their shops. Ask Monica about Victor, bring his parcel to the park lawn, then return to David.

The route uses fictional Lindenhof addresses. The address activity distinguishes sender, recipient, street, house number, postal code and town. The directions begin from David facing the fountain, with the postal sign straight ahead. Practice and assessment run offline. The journal links to public-place vocabulary and offers a contextual Ask John prompt.

## Code and save behavior

- `DeliveryEngine.gd` validates structured addresses and delivery references, checks the destination and recipient, and prevents duplicate handovers.
- `PostalRoute.gd` defines the named destinations and normalizes saved progress against the active objective. `PostalQuest.gd` holds the chapter dialogue, activities and handovers.
- `StoryEngine.gd` and the existing catalog reward path advance objectives and unlock Chapter 7 as planned content. `ChapterState.gd` uses the existing save path and schema 5. The active objective determines issued items, and the payload saves valid completed deliveries and conversation or question checkpoints. Existing Chapter 1–5 payloads remain in the save.
- `Adventure.gd` integrates the Chapter 6 interactions, sign, HUD and journal with the existing world and UI.

## Validation checkpoint

The Chapter 5 gameplay commit passed [GitHub Actions](https://github.com/arjunselvakumar93/Wortopia/actions/runs/48429534820). Its final documentation checkpoint is `8caf59c682665e91ebefb64ac028848a9ba2b3a5`. The Chapter 6 native story suite passed 112 checks, the curriculum suite passed 63, and the unchanged tutor backend passed 16 tests and five grounded evaluations. Godot 4.7.2 exported the web build successfully.

The Chapter 6 Chromium journey and workflow entry are in place. Complete the browser run and address any collision or UI issues before reporting it as passed. Capture screenshots from the actual run, then verify the branch and GitHub Actions. Independent linguistic review has yet to take place.
