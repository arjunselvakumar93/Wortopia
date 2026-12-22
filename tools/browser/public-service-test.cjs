const assert = require('node:assert/strict');

async function visit({page,click,interact,checkpoint,persisted,load,continueGame,seed}) {
  const areas = [
    {id:'hospital', entry:[-20,-10], center:370, exitZ:8.25, npc:'doctor_angel', objects:35, word:'der Kopf', at:[363.8,-6.2]},
    {id:'post_office', entry:[28,-2], center:508, exitZ:8.25, npc:'david', objects:25, word:'die Welt', at:[508,0]},
    {id:'police_station', entry:[12,-14], center:692, exitZ:7, npc:'alex', objects:20, word:'die Welt', at:[692,1.55]},
  ];
  for (const area of areas) {
    // Isolated fixture starts at each town entrance, then ordinary gameplay
    // controls enter the building, meet the NPC, inspect a word and exit.
    await click(1180,46);
    await click(810,410);
    await page.waitForFunction(()=>window.wortopiaObservation?.screen==='menu');
    const fixture = {...seed,room:'town',position:[area.entry[0],0,area.entry[1]+2]};
    await checkpoint(page,JSON.stringify(fixture));
    await load(true);
    await continueGame();
    await interact(area.entry[0],area.entry[1]+2,new RegExp('enter_location:'+area.id));
    await persisted(s=>s.room===area.id);
    const at = await page.evaluate(()=>window.wortopiaObservation);
    assert.equal(at.loadedAreas,1);
    assert.equal(at.vocabularyObjects,area.objects);
    await page.screenshot({path:`test-results/world-${area.id}-entered.png`});
    await interact(area.center-6,5,new RegExp('^'+area.npc+' '));
    await page.screenshot({path:`test-results/world-${area.id}-npc.png`});
    await click(860,633);
    await interact(area.at[0],area.at[1],new RegExp(area.word,'i'));
    await page.screenshot({path:`test-results/world-${area.id}-word.png`});
    await click(850,554);
    await interact(area.center,area.exitZ,new RegExp('exit_location:'+area.id));
    await persisted(s=>s.room==='town');
    console.log('Public service room passed',area.id);
  }
}
require('./chapter-02-test.cjs')(1,visit).catch(error=>{console.error(error);process.exitCode=1;});
