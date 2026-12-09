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
    const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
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
      await page.mouse.click(x, y);
      await page.waitForTimeout(700);
    }
    async function continueGame() {
      await click(220, 414);
      await click(640, 430);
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
    await page.keyboard.press('e');
    await page.waitForTimeout(1100);
    await page.screenshot({path:'test-results/v061-chapter-02-joseph.png'});
    await click(480, 633);
    let saved;
    for (let attempt = 0; attempt < 20; attempt++) {
      await page.waitForTimeout(700);
      saved = await checkpoint(page);
      if (saved?.story.completed_objectives.includes('meet-joseph')) break;
    }
    assert.equal(saved.story.chapter_id, 'chapter-02');
    assert.deepEqual(saved.story.completed_objectives, ['meet-joseph']);
    await load(true);
    await continueGame();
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
