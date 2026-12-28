const assert = require('node:assert/strict');

const publicAreas = [
    {id:'hospital', entry:[-20,-10], center:370, exitZ:8.25, npc:'doctor_angel', objects:35, word:'der Kopf', at:[363.8,-6.2]},
    {id:'post_office', entry:[28,-2], center:508, exitZ:8.25, npc:'david', objects:25, word:'die Welt', at:[508,0]},
    {id:'police_station', entry:[12,-14], center:692, exitZ:7, npc:'alex', objects:20, word:'die Welt', at:[692,1.55]},
];

async function visitRooms({page,click,walk,interact,checkpoint,persisted,load,continueGame,seed},areas) {
  for (const area of areas) {
    // Isolated fixture starts at each town entrance, then ordinary gameplay
    // controls enter the building, meet the NPC, inspect a word and exit.
    await click(1180,46);
    await click(810,410);
    await page.waitForFunction(()=>window.wortopiaObservation?.screen==='menu');
    const startRoom = area.startRoom || 'town';
    const position = area.position || [area.entry[0],0,area.entry[1]+2];
    const fixture = {...seed,room:startRoom,position};
    // The menu can still be flushing the previous room to IndexedDB.
    const matches = saved => saved?.room === startRoom &&
      saved.position?.every((value,i)=>value===position[i]) && saved.xp===seed.xp;
    let seeded = false;
    for(let attempt=0;attempt<10 && !seeded;attempt++) {
      await page.waitForTimeout(700);
      if(await checkpoint(page,JSON.stringify(fixture))) {
        await page.waitForTimeout(500);
        seeded = matches(await checkpoint(page));
      }
    }
    assert.ok(seeded,'Retained entry fixture for '+area.id);
    await load(true);
    await persisted(matches);
    await continueGame();
    await interact(position[0],position[2],new RegExp(area.entryId || 'enter_location:'+area.id));
    await persisted(s=>s.room===area.id);
    const at = await page.evaluate(()=>window.wortopiaObservation);
    assert.equal(at.loadedAreas,1);
    assert.equal(at.vocabularyObjects,area.objects);
    await page.screenshot({path:`test-results/world-${area.id}-entered.png`});
    if (area.npc) {
      await interact(area.center-6,5,new RegExp('^'+area.npc+' '));
      await page.screenshot({path:`test-results/world-${area.id}-npc.png`});
      await click(860,633);
    }
    if(area.path) for(const [x,z] of area.path) await walk(x,z);
    await interact(area.at[0],area.at[1],new RegExp(area.word,'i'));
    await page.screenshot({path:`test-results/world-${area.id}-word.png`});
    await click(850,554);
    await interact(area.center,area.exitZ,new RegExp(area.exitId || 'exit_location:'+area.id));
    await persisted(s=>s.room===(area.exitRoom || 'town'));
    console.log('World room passed',area.id);
  }
}
module.exports = visitRooms;
if(require.main===module) require('./chapter-02-test.cjs')(1,context=>visitRooms(context,publicAreas)).catch(error=>{console.error(error);process.exitCode=1;});
