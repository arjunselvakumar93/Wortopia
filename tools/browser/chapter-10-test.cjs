const assert = require('node:assert/strict');

async function festival({page,click,walk,interact,persisted,checkpoint,load,continueGame,snapshot,seed}) {
  const first = () => click(480,633);
  const close = () => click(383,594);
  async function camera(location) {
    for (const [quality,y] of [['Low',285],['High',353],['Medium',319]]) {
      await click(1180,46);
      await page.waitForFunction(()=>window.wortopiaObservation?.screen==='overlay');
      await click(450,410);
      await click(760,243);
      await click(760,y);
      await persisted(s=>s.graphics_quality===quality);
      await close();
      await page.waitForFunction(()=>window.wortopiaObservation?.screen==='play');
      await page.mouse.move(480,258);
      await page.mouse.down({button:'right'});
      await page.mouse.move(505,253,{steps:8});
      await page.mouse.up({button:'right'});
      await page.mouse.wheel(0,-100);
      await page.waitForTimeout(600);
      await snapshot(location+'-'+quality.toLowerCase());
    }
  }
  const mayor = () => interact(1,9,/festival-mayor/);
  if (seed.room === 'restaurant') {
    await interact(416,10.5,/exit_location:restaurant/);
    await walk(22,13);
    await walk(1,13);
  }
  await mayor();
  await snapshot('mayor');
  await first();
  await mayor();
  await snapshot('board');
  await close();
  await interact(16,12,/festival-elisa/);
  await snapshot('activities');
  await click(750,599);
  for (const [x,id,count] of [[8,'bread',4],[12,'apple',2]]) {
    await interact(x,13,new RegExp('festival-stock-'+id));
    for(let i=0;i<count;i++) await click(450,490);
    await close();
  }
  await interact(10,10,/festival-joseph/);
  await snapshot('incorrect-market');
  await first();
  await interact(8,13,/festival-stock-bread/);
  await click(780,490);
  await close();
  await interact(10,10,/festival-joseph/);
  await snapshot('market');
  await first();
  await interact(-3,9,/festival-david/);
  await snapshot('invitation');
  await first();
  await interact(-5,6,/festival-monica/);
  await first();
  await interact(18,13,/festival-victor/);
  await first();
  await persisted(s=>s.festival_quest.done.includes('festival-invitations'));
  await load(true);
  await continueGame();
  assert.equal((await checkpoint(page)).festival_quest.done.length,3);
  await walk(1,13);
  await interact(3.2,19.5,/^msd /i);
  await snapshot('transport');
  await first();
  await walk(1,12);
  await walk(22,12);
  await interact(28,12,/festival-raayan/);
  await first();
  await interact(25,10,/enter_location:restaurant/);
  await walk(410,12);
  await interact(426,15,/festival-cook-serve/);
  assert.equal((await checkpoint(page)).festival_quest.cook,0);
  await snapshot('incorrect-cooking');
  for(const [x,id] of [[406,'sink'],[410,'knife'],[426,'serve']]) await interact(x,15,new RegExp('festival-cook-'+id));
  await snapshot('kitchen');
  await persisted(s=>s.festival_quest.done.length===5);
  await load(true);
  await continueGame();
  assert.equal((await checkpoint(page)).festival_quest.done.length,5);
  await camera('kitchen');
  // WASD follows camera yaw, but walk() targets world axes. Pointer lock can
  // deliver different amounts of the drag on different Chromium runners.
  // Continue from the same kitchen checkpoint to restore the default heading.
  const kitchen = await checkpoint(page);
  assert.equal(kitchen.room,'restaurant');
  assert.equal(kitchen.graphics_quality,'Medium');
  await load(true);
  await continueGame();
  const resumed = await checkpoint(page);
  for (const key of ['room','position','graphics_quality','festival_quest','claimed_story_rewards','xp','coins']) {
    assert.deepEqual(resumed[key],kitchen[key],key+' after camera reload');
  }
  const view = await page.evaluate(()=>window.wortopiaObservation);
  assert.equal(view.room,'restaurant');
  assert.equal(view.quality,'Medium');
  assert.ok(Math.hypot(view.x-kitchen.position[0],view.z-kitchen.position[2])<0.85);
  await walk(410,12);
  await interact(416,10.5,/exit_location:restaurant/);
  await walk(22,12);
  await walk(5,12);
  const john = () => interact(5,10,/festival-john/);
  await john();
  await snapshot('assessment');
  await click(800,490);
  await snapshot('incorrect-answer');
  await click(560,380);
  await click(450,490);
  await persisted(s=>s.festival_quest.answers[0]==='assisted');
  await load(true);
  await continueGame();
  await john();
  await snapshot('restored-assessment');
  await click(450,490);
  await click(800,490);
  for(let i=2;i<12;i++) await click(i%2 ? 800 : 450,490);
  await persisted(s=>s.festival_quest.answers.length===12 && s.festival_quest.answers[1]==='retry' && s.festival_quest.answers.filter(a=>a==='first').length===10);
  for(const i of [2,0,1]) await click(405+220*i,360);
  await snapshot('phrase');
  await click(800,490);
  await mayor();
  await snapshot('celebration');
  await first();
  await snapshot('campaign');
  const final = await persisted(s=>s.completed_chapters.length===10);
  assert.ok(final.unlocked_story_chapters.includes('chapter-11'));
  assert.equal(final.claimed_story_rewards.length,seed.claimed_story_rewards.length+8);
  assert.equal(final.coins,seed.coins+25);
  await load(true);
  await continueGame();
  await mayor();
  await close();
  await john();
  await click(810,633);
  await page.keyboard.press('j');
  await page.waitForFunction(()=>window.wortopiaObservation?.screen==='overlay');
  await snapshot('reloaded');
  const restored = await checkpoint(page);
  for(const key of ['xp','coins','claimed_story_rewards']) assert.deepEqual(restored[key],final[key]);
  await click(850,594);
  await page.waitForFunction(()=>window.wortopiaObservation?.screen==='ask_john');
  await snapshot('ask-john');
  await click(1025,103);
  await page.waitForFunction(()=>window.wortopiaObservation?.screen==='play');
  await click(1180,46);
  await click(810,340);
  await page.waitForFunction(()=>window.wortopiaObservation?.screen==='learning');
  await snapshot('wortopedia');
  await page.keyboard.press('Escape');
  await page.waitForFunction(()=>window.wortopiaObservation?.screen==='play');
  await interact(3,4,/^tiger Tiger/);
  await page.waitForFunction(()=>window.wortopiaObservation?.screen==='learning');
  await snapshot('tiger-academy');
  await page.keyboard.press('Escape');
  await page.waitForFunction(()=>window.wortopiaObservation?.screen==='play');
  await camera('square');
  console.log(JSON.stringify({chapter:restored.story.chapter_id,xp:restored.xp,coins:restored.coins,claims:restored.claimed_story_rewards.length}));
}

module.exports = festival;
if(require.main===module) require('./chapter-02-test.cjs')(10).catch(error=>{console.error(error);process.exitCode=1;});
