const assert = require('node:assert/strict');

async function kitchenJourney({page, click, interact, walk, persisted, checkpoint, load, continueGame, snapshot, seed}) {
  const close = () => click(383,594);
  const chef = () => interact(410,12,/raayan/i);
  const aisles = { tools:15, pantry:21, back:29 };
  const xs = [406,410,414,418,422,426];
  async function cross(z) {
    // The west aisle runs along all three rows of kitchen counters.
    await walk(404.3,z);
  }
  async function counter(x,z,id) {
    await walk(x,z);
    await interact(x,z,new RegExp(id));
  }
  async function reload() {
    await load(true);
    await continueGame();
  }
  async function basket(id,x,changes) {
    await counter(x,aisles.pantry,'pantry-'+id);
    for(const delta of changes) await click(delta>0 ? 445 : 785,491);
    await close();
  }
  const action = () => click(790,491);
  const tile = i => click(i%2 ? 808 : 460,i<2 ? 345 : 408);
  await walk(0,12);
  await walk(21,12);
  await walk(25,12);
  await interact(25,10,/enter_location:restaurant/);
  await snapshot('interior');
  await chef();
  await snapshot('raayan');
  await click(480,633);
  await walk(410,12);
  for(const [i,id] of ['sink','knife','pot','jug','stove','serve'].entries()) {
    await counter(xs[i],aisles.tools,'cook-'+id);
    await close();
  }
  await cross(aisles.tools);
  await cross(aisles.back);
  for(const [i,id] of ['pan','fridge','spoon'].entries()) {
    await counter(408+8*i,aisles.back,'cook-'+id);
    await close();
  }
  await snapshot('kitchen');
  await page.keyboard.press('j');
  await page.waitForFunction(()=>window.wortopiaObservation?.screen==='overlay');
  await click(570,594);
  await snapshot('recipe');
  await click(835,594);
  await cross(aisles.back);
  await cross(aisles.pantry);
  await basket('potato',426,[1]);
  await basket('tomato',406,[1,1,1]);
  await persisted(s=>s.cooking_quest.basket.tomato===3 && s.cooking_quest.basket.potato===1);
  await reload();
  await counter(406,aisles.pantry,'pantry-tomato');
  await snapshot('ingredients');
  assert.equal((await checkpoint(page)).cooking_quest.basket.tomato,3);
  await close();
  await cross(aisles.pantry);
  await cross(12);
  await walk(410,12);
  await chef();
  await snapshot('incorrect-ingredients');
  assert.equal((await checkpoint(page)).story.completed_objectives.length,3);
  await click(480,633);
  await walk(410,12);
  await cross(12);
  await cross(aisles.pantry);
  await basket('tomato',406,[-1]);
  for(const [i,id] of ['onion','water','oil','salt'].entries()) await basket(id,xs[i+1],[1]);
  await basket('potato',426,[-1]);
  await cross(aisles.pantry);
  await cross(12);
  await walk(410,12);
  await chef();
  await persisted(s=>s.story.completed_objectives.includes('stock-pot'));
  await walk(410,12);
  await counter(422,aisles.tools,'cook-stove');
  await action();
  await snapshot('wrong-station');
  await click(480,633);
  for(const [i,id] of ['sink','knife','pot','jug','stove','serve'].entries()) {
    await counter(xs[i],aisles.tools,'cook-'+id);
    if(i===2) await snapshot('cooking');
    await action();
    if(i===1) {
      await persisted(s=>s.cooking_quest.station==='knife');
      await reload();
      assert.deepEqual((await checkpoint(page)).cooking_quest.done,['sink','knife']);
    }
  }
  await walk(410,12);
  await chef();
  await tile(0);
  await click(375,490); // Undo.
  await tile(1);
  await click(530,490); // Reset.
  await tile(2);
  await persisted(s=>JSON.stringify(s.cooking_quest.sequence)==='[2]');
  await reload();
  await chef();
  await snapshot('sequence');
  for(const i of [3,0,1]) await tile(i);
  await action();
  await chef();
  await snapshot('final');
  for(const x of [465,810,465]) await click(x,457);
  for(const i of [2,1,3,0]) await tile(i);
  await action();
  await snapshot('completed');
  await click(480,633);
  const final = await persisted(s=>s.completed_chapters.includes('chapter-08'));
  assert.ok(final.unlocked_story_chapters.includes('chapter-09'));
  assert.equal(final.claimed_story_rewards.length,seed.claimed_story_rewards.length+7);
  assert.equal(final.coins,seed.coins+20);
  assert.deepEqual(final.completed_chapters.slice(0,-1),seed.completed_chapters);
  await reload();
  await chef();
  await page.keyboard.press('Escape');
  await page.keyboard.press('j');
  await page.waitForTimeout(600);
  await snapshot('reloaded');
  const restored = await checkpoint(page);
  assert.equal(restored.xp,final.xp);
  assert.equal(restored.coins,final.coins);
  assert.deepEqual(restored.claimed_story_rewards,final.claimed_story_rewards);
  await close();
  await walk(410,12);
  await walk(412,12);
  await walk(412,18.5);
  await walk(416,18.5);
  for(const [quality,y] of [['Low',285],['High',353],['Medium',319]]) {
    await page.keyboard.press('Escape');
    await click(450,410);
    await click(760,243);
    await click(760,y);
    await persisted(s=>s.graphics_quality===quality);
    await close();
    await page.mouse.move(480,258);
    await page.mouse.down({button:'right'});
    await page.mouse.move(500,254,{steps:6});
    await page.mouse.up({button:'right'});
    await page.waitForTimeout(600);
    await snapshot('kitchen-'+quality.toLowerCase());
  }
  console.log(JSON.stringify({chapter:restored.story.chapter_id,xp:restored.xp,coins:restored.coins,claims:restored.claimed_story_rewards.length}));
}

module.exports = kitchenJourney;
if(require.main===module) require('./chapter-02-test.cjs')(8).catch(error=>{console.error(error);process.exitCode=1;});

