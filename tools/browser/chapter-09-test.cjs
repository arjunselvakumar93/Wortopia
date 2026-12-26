const assert = require('node:assert/strict');

async function investigate({page,click,walk,interact,persisted,checkpoint,load,continueGame,snapshot,seed}) {
  const alex = () => interact(1,9,/investigation-alex/);
  const first = () => click(480,633);
  const close = () => click(383,594);
  const placeTiles = async order => {
    for (const index of order) await click(400+220*index,420);
    await click(785,491);
  };
  const reload = async () => { await load(true); await continueGame(); };
  await interact(416,10.5,/exit_location:restaurant/);
  await walk(22,12);
  await walk(1,12);
  await alex();
  await snapshot('alex');
  await first();
  await alex();
  await snapshot('poster');
  await placeTiles([2,1,0]);
  await interact(10,10,/witness-joseph/);
  await first();
  await snapshot('witness');
  await first();
  await interact(16,12,/witness-elisa/);
  await first();
  await persisted(s=>s.tiger_quest.pending==='elisa');
  await reload();
  await interact(16,12,/witness-elisa/);
  await first();
  await interact(25,12,/witness-raayan/);
  await first();
  await first();
  for (const [x,z,id] of [[24,14,'bowl'],[0,13,'prints'],[-6,15,'toy']]) {
    await interact(x,z,new RegExp('clue-'+id));
    if(id==='bowl') {
      await snapshot('clue');
      await persisted(s=>s.tiger_quest.clues.includes(id));
      await reload();
      assert.deepEqual((await checkpoint(page)).tiger_quest.clues,['bowl']);
    } else await close();
  }
  await page.keyboard.press('j');
  await page.waitForFunction(()=>window.wortopiaObservation?.screen==='overlay');
  await snapshot('journal');
  await close();
  await alex();
  await snapshot('board');
  await click(785,502);
  await snapshot('incorrect');
  await first();
  await click(450,502);
  await persisted(s=>s.tiger_quest.deduction===1);
  await reload();
  await alex();
  await snapshot('restored-evidence');
  await click(450,502);
  await click(450,502);
  await interact(17,15,/tiger-park/);
  await walk(1,13);
  await interact(-8,16,/tiger-garden/);
  await snapshot('garden');
  await interact(-8,16,/tiger-found/);
  await walk(1,13);
  await alex();
  await snapshot('final');
  await placeTiles([1,2,0]);
  await snapshot('reunion');
  await first();
  const final = await persisted(s=>s.completed_chapters.includes('chapter-09'));
  assert.ok(final.unlocked_story_chapters.includes('chapter-10'));
  assert.equal(final.claimed_story_rewards.length,seed.claimed_story_rewards.length+7);
  assert.equal(final.coins,seed.coins+20);
  await reload();
  await alex();
  await first();
  await interact(3,4,/^tiger Tiger/);
  await page.keyboard.press('j');
  await page.waitForFunction(()=>window.wortopiaObservation?.screen==='overlay');
  // Keep the journal open past Tiger's 2.1 s invitation. Chapter 10 covers accepting it.
  await page.waitForTimeout(2600);
  assert.equal(await page.evaluate(()=>window.wortopiaObservation.screen),'overlay');
  await snapshot('reloaded');
  const restored = await checkpoint(page);
  assert.equal(restored.xp,final.xp);
  assert.equal(restored.coins,final.coins);
  assert.deepEqual(restored.claimed_story_rewards,final.claimed_story_rewards);
  await page.keyboard.press('Escape');
  await page.waitForFunction(()=>window.wortopiaObservation?.screen==='play');
  for (const [quality,y] of [['Low',285],['High',353],['Medium',319]]) {
    await click(1180,46);
    await page.waitForFunction(()=>window.wortopiaObservation?.screen==='overlay');
    await click(450,410);
    await click(760,243);
    await click(760,y);
    await persisted(saved=>saved.graphics_quality===quality);
    await close();
    await page.waitForFunction(()=>window.wortopiaObservation?.screen==='play');
    await page.mouse.move(480,258);
    await page.mouse.down({button:'right'});
    await page.mouse.move(505,253,{steps:8});
    await page.mouse.up({button:'right'});
    await page.mouse.wheel(0,-100);
    await page.waitForTimeout(600);
    await snapshot('square-'+quality.toLowerCase());
  }
  console.log(JSON.stringify({chapter:restored.story.chapter_id,xp:restored.xp,coins:restored.coins,claims:restored.claimed_story_rewards.length}));
}

module.exports = investigate;
if(require.main===module) require('./chapter-02-test.cjs')(9).catch(error=>{console.error(error);process.exitCode=1;});
