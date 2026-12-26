// Fresh-save attempt at the uninterrupted story route. No fixture is injected.
const assert = require('node:assert/strict');
async function attempt({page,click,walk,interact,persisted}) {
  await walk(-4,7);
  await walk(-13,7);
  await interact(-13,-4.5,/^apartment /i);
  await persisted(s=>s.room==='home');
  await page.screenshot({path:'test-results/world-original-home.png'});
  await interact(64.2,-2.5,/^bed /);
  await interact(66.9,-1.3,/^table /);
  await interact(69,-3,/^fridge /);
  await walk(69,-1.6);
  await walk(66,-1.6);
  await walk(66,4);
  await interact(66,4,/^exit_home /);
  await page.screenshot({path:'test-results/world-town-square.png'});
  await interact(-9,-1,/^angel /i);
  await click(480,633);
  await walk(-4,8);
  await walk(13,8);
  await interact(13,-4.5,/^bakery /i);
  await page.screenshot({path:'test-results/world-original-bakery.png'});
  await interact(96,-0.65,/^joseph /i);
  await click(480,633);
  await click(480,633);
  await click(480,633);
  const completed = await persisted(s=>s.completed_chapters?.includes('chapter-01'));
  assert.equal(completed.xp,125);
  assert.equal(completed.coins,55);
  await page.keyboard.press('j');
  await page.waitForFunction(()=>window.wortopiaObservation?.screen==='overlay');
  await click(815,594);
  await persisted(s=>s.story.chapter_id==='chapter-02');
  console.log('Continuous fresh-save Chapter 1 to 2 transition verified');
}
require('./chapter-02-test.cjs')(1,attempt).catch(error=>{console.error(error);process.exitCode=1;});
