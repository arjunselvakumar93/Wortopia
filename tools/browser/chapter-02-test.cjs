const { chromium } = require('playwright');
const fs = require('fs');
const assert = require('node:assert/strict');

async function checkpoint(page, replacement) {
  return page.evaluate(async (save) => {
    for (const { name } of await indexedDB.databases()) {
      const database = await new Promise((resolve, reject) => {
        const request = indexedDB.open(name);
        request.onsuccess = () => resolve(request.result);
        request.onerror = () => reject(request.error);
      });
      for (const store of database.objectStoreNames) {
        const result = await new Promise((resolve, reject) => {
          const transaction = database.transaction(store, save ? 'readwrite' : 'readonly');
          const cursor = transaction.objectStore(store).openCursor();
          let found;
          transaction.oncomplete = () => resolve(found);
          transaction.onerror = () => reject(transaction.error);
          cursor.onsuccess = () => {
            const row = cursor.result;
            if (!row) return;
            if (!String(row.key).endsWith('/chapter_one_v2.json')) return row.continue();
            if (!row.value.contents) return;
            found = JSON.parse(new TextDecoder().decode(row.value.contents));
            if (save) row.update({ ...row.value, contents: new TextEncoder().encode(save) });
          };
        });
        if (result) {
          database.close();
          return result;
        }
      }
      database.close();
    }
    return null;
  }, replacement);
}

async function run() {
  const fixture = fs.readFileSync(process.env.WORTOPIA_CHAPTER_FIXTURE, 'utf8');
  const browser = await chromium.launch();
  const errors = [];
  fs.mkdirSync('test-results', { recursive: true });
  try {
    const page = await browser.newPage({ viewport: { width: 960, height: 540 } });
    await page.route(/\/$/, async route => {
      const response = await route.fetch();
      const html = await response.text();
      await route.fulfill({response, body:html.replace('"args":[]','"args":["--","--observe-browser-test"]')});
    });
    page.on('pageerror', error => errors.push(String(error)));
    page.on('requestfailed', request => errors.push(request.url()));
    page.on('console', message => {
      if (message.type() === 'error' || message.text().includes('SCRIPT ERROR')) errors.push(message.text());
    });
    async function load(reload = false) {
      const ready = page.waitForEvent('console', {
        predicate: message => message.text().includes('WORTOPIA_READY'),
        timeout: 120000,
      });
      if (reload) await page.reload();
      else await page.goto(process.env.GAME_URL || 'http://127.0.0.1:8765/');
      await ready;
    }
    async function click(x, y) {
      await page.mouse.click(x * 0.75, y * 0.75);
      await page.waitForTimeout(700);
    }
    async function continueGame() {
      await click(220, 414);
      await click(640, 430);
    }
    async function walk(x,z) {
      for (let attempt=0; attempt<12; attempt++) {
        const at = await page.evaluate(() => window.wortopiaObservation);
        assert.equal(at.screen,'play');
        if (Math.hypot(at.x-x,at.z-z)<0.85) return;
        const horizontal = Math.abs(at.x-x)>Math.abs(at.z-z);
        const key = horizontal ? (at.x>x?'a':'d') : (at.z>z?'w':'s');
        await page.keyboard.down(key);
        try {
          await page.waitForFunction(({target,axis,greater}) => {
            const value=window.wortopiaObservation[axis];
            return greater?value>=target-0.42:value<=target+0.42;
          },{target:horizontal?x:z,axis:horizontal?'x':'z',greater:horizontal?at.x<x:at.z<z},{timeout:45000});
        } catch (error) {
          throw new Error(`Walking to ${x},${z} stopped at ${JSON.stringify(await page.evaluate(() => window.wortopiaObservation))}`,{cause:error});
        } finally {
          await page.keyboard.up(key);
        }
        await page.waitForTimeout(280);
      }
      assert.fail('Could not reach '+x+','+z);
    }
    async function interact(x,z,expected) {
      await walk(x,z);
      const at = await page.evaluate(() => window.wortopiaObservation);
      assert.match(at.nearest+' '+at.title,expected);
      await page.keyboard.press('e');
      await page.waitForTimeout(550);
      console.log('Interacted with',at.title);
    }
    async function persisted(predicate) {
      for(let attempt=0;attempt<24;attempt++) {
        await page.waitForTimeout(500);
        const saved=await checkpoint(page);
        if(saved&&predicate(saved)) return saved;
      }
      assert.fail('Expected checkpoint was not persisted');
    }
    await load();
    await click(220, 350);
    await click(640, 430);
    await page.keyboard.press('Escape');
    let existing;
    for (let attempt = 0; attempt < 20 && !existing; attempt++) {
      await page.waitForTimeout(700);
      existing = await checkpoint(page, fixture);
    }
    assert.ok(existing, 'Browser created its own save slot');
    await load(true);
    await continueGame();
    await page.keyboard.press('j');
    await page.waitForTimeout(900);
    await click(815, 594);
    await page.screenshot({path:'test-results/v061-chapter-02-start.png'});
    await click(383, 594);
    await walk(101,4);
    await walk(101,-4.6);
    await interact(96,-4.6,/bakery_learning/);
    await interact(183,6.8,/joseph_workbench/);
    await page.screenshot({path:'test-results/v061-chapter-02-joseph.png'});
    await click(480, 633);
    const products = {bread:[180.5,-5.7,/das Brot/], rolls:[183.5,-5.7,/das Brötchen/], pretzel:[186.5,-5.7,/die Brezel/]};
    async function product(name, adds=0, removes=0) {
      await interact(...products[name]);
      for(let i=0;i<adds;i++) await click(872,595);
      for(let i=0;i<removes;i++) await click(945,595);
      await click(850,554);
    }
    async function joseph() {
      const position=await page.evaluate(() => window.wortopiaObservation);
      if(position.z<5) await walk(position.x,7.3);
      await interact(182.1,6.1,/joseph_workbench/);
    }
    for (const word of ['bread','rolls','pretzel']) await product(word);
    await joseph();
    await page.screenshot({path:'test-results/v061-chapter-02-order.png'});
    await click(480,633);
    await product('rolls',1);
    await joseph();
    await click(480,633);
    await click(480,633);
    await product('bread',1);
    await product('rolls',1);
    await product('pretzel',1);
    await joseph();
    await click(480,633);
    await click(480,633);
    const mid = await persisted(s=>s.bakery_quest?.basket['das Brot']===1 && s.mistakes.filter(m=>m.id).length>=2);
    console.log('Both rejected orders persisted with the basket');
    await page.screenshot({path:'test-results/v061-chapter-02-retry.png'});
    await load(true);
    await continueGame();
    await product('bread',0,1);
    await joseph();
    await click(480,633);
    await click(480,633);
    const saved=await persisted(s=>s.completed_chapters?.includes('chapter-02'));
    assert.ok(saved.unlocked_story_chapters.includes('chapter-03'));
    assert.equal(saved.xp,mid.xp+30);
    await page.screenshot({path:'test-results/v061-chapter-02-completed.png'});
    await load(true);
    await continueGame();
    await joseph();
    await click(480,633);
    const reloaded=await checkpoint(page);
    assert.equal(reloaded.xp,saved.xp);
    assert.equal(reloaded.coins,saved.coins);
    assert.deepEqual(reloaded.completed_chapters,['chapter-01','chapter-02']);
    await page.keyboard.press('j');
    await page.waitForTimeout(900);
    await page.screenshot({path:'test-results/v061-chapter-02-reloaded.png'});
    assert.deepEqual(errors, []);
    console.log(JSON.stringify({chapter:saved.story.chapter_id, completed:saved.story.completed_objectives, room:saved.room, errors}));
  } finally {
    await browser.close();
  }
}

run().catch(error => { console.error(error); process.exitCode = 1; });
