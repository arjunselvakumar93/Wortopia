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

async function run(chapter = 2, libraryJourney = null) {
  const fixture = chapter === 1 ? null : fs.readFileSync(process.env.WORTOPIA_CHAPTER_FIXTURE, 'utf8');
  const browser = await chromium.launch();
  const errors = [];
  let page;
  fs.mkdirSync('test-results', { recursive: true });
  try {
    page = await browser.newPage({ viewport: { width: 960, height: 540 } });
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
      await page.waitForFunction(() => window.wortopiaObservation?.screen !== 'loading', null, {timeout: 120000});
    }
    async function continueGame() {
      await click(220, 414);
      await click(640, 430);
      await page.waitForFunction(() => window.wortopiaObservation?.screen === 'play', null, {timeout: 120000});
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
      let at = await page.evaluate(() => window.wortopiaObservation);
      if(!expected.test(at.nearest+' '+at.title)) {
        await walk(x,z);
        at = await page.evaluate(() => window.wortopiaObservation);
      }
      assert.match(at.nearest+' '+at.title,expected);
      await page.keyboard.press('e');
      await page.waitForTimeout(550);
      await page.waitForFunction(() => window.wortopiaObservation?.screen !== 'loading', null, {timeout: 120000});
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
    const snapshot = name => page.screenshot({path:`test-results/v061-chapter-${String(chapter).padStart(2,'0')}-${name}.png`});
    await load();
    await click(220, 350);
    await click(640, 430);
    await page.keyboard.press('Escape');
    await page.waitForFunction(() => ['play','overlay'].includes(window.wortopiaObservation?.screen));
    if(chapter===1) {
      if(await page.evaluate(()=>window.wortopiaObservation.screen==='overlay')) await page.keyboard.press('Escape');
      await walk(0,8);
      await walk(-4,8);
      await interact(-3.8,2.4,/^monica /i);
      await snapshot('monica');
      await click(480,633);
      const saved = await persisted(s=>s.story.chapter_id==='chapter-01' && s.story.completed_objectives.length===1);
      assert.equal(saved.items.filter(item=>item==='Key: Apartment keys').length,1);
      if(libraryJourney) await libraryJourney({page,click,interact,walk,persisted,checkpoint,load,continueGame,seed:saved});
      assert.deepEqual(errors,[]);
      console.log(JSON.stringify({chapter:saved.story.chapter_id,objectives:saved.story.completed_objectives,errors}));
      return;
    }
    if (await page.evaluate(() => window.wortopiaObservation.screen === 'play')) {
      await page.keyboard.press('Escape');
    }
    await page.waitForFunction(() => window.wortopiaObservation?.screen === 'overlay');
    await click(810,410);
    await page.waitForFunction(() => window.wortopiaObservation?.screen === 'menu');
    const seed = JSON.parse(fixture);
    const matchesFixture = saved => saved?.story.chapter_id === seed.story.chapter_id
      && saved.story.completed_objectives.join(',') === seed.story.completed_objectives.join(',')
      && saved.xp === seed.xp && saved.coins === seed.coins;
    let seeded;
    for (let attempt = 0; attempt < 20 && !seeded; attempt++) {
      await page.waitForTimeout(700);
      if (await checkpoint(page, fixture)) {
        await page.waitForTimeout(500);
        seeded = matchesFixture(await checkpoint(page));
      }
    }
    assert.ok(seeded, 'Browser save slot retains the completed-chapter fixture');
    await load(true);
    await persisted(matchesFixture);
    await continueGame();
    if(libraryJourney) {
      await libraryJourney({page,click,interact,walk,persisted,checkpoint,load,continueGame,seed});
      assert.deepEqual(errors,[]);
      return;
    }
    await page.keyboard.press('j');
    await page.waitForTimeout(900);
    await click(815, 594);
    await persisted(saved => saved.story.chapter_id === `chapter-${String(chapter).padStart(2,'0')}`);
    await snapshot('start');
    await click(383, 594);
    if(chapter===10) {
      await require('./chapter-10-test.cjs')({page,click,interact,walk,persisted,checkpoint,load,continueGame,snapshot,seed});
      assert.deepEqual(errors, []);
      return;
    }
    if(chapter===9) {
      await require('./chapter-09-test.cjs')({page,click,interact,walk,persisted,checkpoint,load,continueGame,snapshot,seed});
      assert.deepEqual(errors, []);
      return;
    }
    if(chapter===8) {
      await require('./chapter-08-test.cjs')({page,click,interact,walk,persisted,checkpoint,load,continueGame,snapshot,seed});
      assert.deepEqual(errors, []);
      return;
    }
    if(chapter===7) {
      await trainJourney();
      assert.deepEqual(errors, []);
      return;
    }
    if(chapter===6) {
      await postalJourney();
      assert.deepEqual(errors, []);
      return;
    }
    if(chapter===5) {
      await friendshipJourney();
      assert.deepEqual(errors, []);
      return;
    }
    if(chapter===4) {
      await masterJourney();
      assert.deepEqual(errors, []);
      return;
    }
    if(chapter===3) {
      await shoppingJourney();
      assert.deepEqual(errors, []);
      return;
    }
    await walk(101,4);
    await walk(101,-4.6);
    await interact(96,-4.6,/bakery_learning/);
    await snapshot('interior');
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

    async function friendshipJourney() {
      const elisa = () => interact(-4,9.5,/\belisa\b/i);
      const first = () => click(480,633);
      const second = () => click(860,633);
      const back = () => click(383,594);
      await elisa();
      await snapshot('elisa');
      await first();
      await first();
      await interact(4,9.5,/\bvictor\b/i);
      await snapshot('hobbies');
      await first();
      await snapshot('victor');
      await first();
      await interact(-2,12,/friend_book/);
      await snapshot('leisure');
      await back();
      await interact(2,12,/friend_cup/);
      await back();
      await elisa();
      await snapshot('invitation');
      await first();
      await persisted(s=>s.friendship_quest?.branch==='accept');
      await load(true);
      await continueGame();
      await elisa();
      await first();
      await elisa();
      await second();
      await snapshot('feedback');
      await first();
      await first();
      const mid = await persisted(s=>s.friendship_quest?.planning===1 && s.mistakes.some(m=>m.id==='friend-day'));
      await snapshot('planner');
      await load(true);
      await continueGame();
      await elisa();
      await first();
      await first();
      await walk(4,8.5);
      await walk(11,8.5);
      await interact(12,14.5,/victor_park/);
      await snapshot('park');
      await first();
      await walk(11,8.5);
      await walk(4,8.5);
      await elisa();
      await snapshot('finale');
      await first();
      await first();
      await first();
      for (const index of [2,1,3,0]) await click(375+165*index,266);
      await click(815,442);
      await snapshot('completed');
      await first();
      const final = await persisted(s=>s.completed_chapters?.includes('chapter-05'));
      assert.equal(final.coins,mid.coins+20);
      assert.equal(final.xp,mid.xp+50);
      assert.equal(final.friendship_quest.meeting.minute,930);
      assert.equal(final.friendship_quest.meeting.day,'Samstag');
      assert.equal(final.claimed_story_rewards.length,29);
      assert.ok(final.unlocked_story_chapters.includes('chapter-06'));
      await load(true);
      await continueGame();
      await elisa();
      await first();
      const restored = await checkpoint(page);
      assert.deepEqual(restored.completed_chapters,['chapter-01','chapter-02','chapter-03','chapter-04','chapter-05']);
      assert.equal(restored.coins,final.coins);
      assert.equal(restored.xp,final.xp);
      await page.keyboard.press('j');
      await page.waitForTimeout(700);
      await snapshot('reloaded');
      console.log(JSON.stringify({chapter:restored.story.chapter_id,completed:restored.completed_chapters,coins:restored.coins,xp:restored.xp,errors}));
    }

    async function trainJourney() {
      const conductor = () => interact(3.2,19.5,/\bmsd\b/i);
      const enter = async () => {
        await walk(0,20.8);
        await interact(0,20.8,/station_learning/);
      };
      const leave = () => interact(276,9,/exit_station_learning/);
      const first = () => click(480,633);
      const answer = i => click(i%2 ? 785 : 455,465);
      const ticket = i => click(i ? 785 : 455,420);
      const baseline = JSON.parse(fixture);
      await conductor();
      await snapshot('msd');
      await first();
      await enter();
      await snapshot('interior');
      for (const [index,word] of [[0,'Bahnhof'],[1,'Zug'],[2,'Gleis'],[4,'Fahrplan'],[5,'Uhr'],[6,'Koffer'],[8,'Automat'],[12,'Information']]) {
        const x = 276 + ((index%6)-2.5)*3.1;
        const z = (Math.floor(index/6)-2)*3.1;
        await interact(x,z,new RegExp(word,'i'));
        if(index===1) await snapshot('vocabulary');
        await click(850,554);
      }
      await leave();
      await conductor();
      await snapshot('timetable');
      await answer(1);
      await first();
      for(let i=0;i<5;i++) await answer(i);
      await conductor();
      await snapshot('ticket-machine');
      await ticket(1);
      for(let i=0;i<4;i++) await ticket(0);
      await click(760,470);
      await snapshot('ticket-feedback');
      await first();
      await ticket(0);
      await persisted(s=>s.train_quest?.draft.route==='re-202');
      await load(true);
      await continueGame();
      await conductor();
      assert.equal((await checkpoint(page)).train_quest.draft.route,'re-202');
      for(let i=0;i<4;i++) await ticket(0);
      await click(760,470);
      const bought = await persisted(s=>s.story.completed_objectives.includes('buy-tickets'));
      assert.equal(bought.coins,baseline.coins);
      assert.deepEqual(bought.train_quest.draft,{route:'re-202',kind:'one-way',passengers:3,day:'saturday',payment:'card'});
      await page.keyboard.press('j');
      await page.waitForTimeout(700);
      await snapshot('ticket-purchased');
      await page.mouse.move(510,290);
      await page.mouse.wheel(0,305);
      await page.waitForTimeout(700);
      await snapshot('updated-board');
      await click(383,594);
      await conductor();
      await snapshot('announcement');
      await answer(0);
      await persisted(s=>s.train_quest.cursor===1);
      await load(true);
      await continueGame();
      await conductor();
      await answer(1);
      await answer(2);
      await conductor();
      await first();
      await enter();
      await interact(284,6,/rail-platform-2/);
      await snapshot('wrong-platform');
      assert.equal((await checkpoint(page)).story.completed_objectives.length,5);
      await interact(288,6,/rail-platform-3/);
      await snapshot('train');
      await first();
      await leave();
      await conductor();
      for(let i=0;i<3;i++) await answer(i);
      await snapshot('final');
      for(const i of [2,3,0,1]) await click(375+165*i,350);
      await click(780,455);
      await snapshot('completed');
      await first();
      const final = await persisted(s=>s.completed_chapters?.includes('chapter-07'));
      assert.equal(final.claimed_story_rewards.length,baseline.claimed_story_rewards.length+7);
      assert.equal(final.coins,baseline.coins+20);
      assert.ok(final.unlocked_story_chapters.includes('chapter-08'));
      await load(true);
      await continueGame();
      await conductor();
      await first();
      const restored = await checkpoint(page);
      assert.equal(restored.xp,final.xp);
      assert.equal(restored.coins,final.coins);
      await page.keyboard.press('j');
      await page.waitForTimeout(700);
      await snapshot('reloaded');
      await click(383,594);
      await enter();
      for (const [quality,y] of [['Low',285],['High',353],['Medium',319]]) {
        await page.keyboard.press('Escape');
        await click(450,410);
        await click(760,243);
        await click(760,y);
        await persisted(s=>s.graphics_quality===quality);
        await click(383,594);
        await page.mouse.move(480,258);
        await page.mouse.down({button:'right'});
        await page.mouse.move(505,253,{steps:8});
        await page.mouse.up({button:'right'});
        await page.mouse.wheel(0,-100);
        await page.waitForTimeout(600);
        await snapshot('station-'+quality.toLowerCase());
      }
      console.log(JSON.stringify({chapter:restored.story.chapter_id,xp:restored.xp,coins:restored.coins,errors}));
    }

    async function postalJourney() {
      const first = () => click(480,633);
      const second = () => click(860,633);
      const david = () => interact(0,12.5,/david_square/);
      const monica = () => interact(-3.8,3.8,/\bmonica\b/);
      const baseline = JSON.parse(fixture);
      await david();
      await snapshot('david');
      await first();
      await david();
      await snapshot('address');
      for (let i=0;i<6;i++) await (i%2 ? second() : first());
      await david();
      await snapshot('directions');
      await first();
      await interact(0,8,/postal-sign/);
      await snapshot('sign');
      await david();
      for (let i=0;i<3;i++) await (i%2 ? second() : first());
      await page.keyboard.press('j');
      await page.waitForTimeout(700);
      await snapshot('inventory');
      await click(580,184);
      await snapshot('notes');
      await click(580,594);
      await click(383,594);
      await walk(0,6);
      await monica();
      await click(480,647);
      await snapshot('incorrect');
      await first();
      await click(480,602);
      await snapshot('delivered');
      await first();
      const mid = await persisted(s=>s.postal_quest?.completed.join(',')==='monica-letter');
      assert.equal(mid.coins,baseline.coins);
      await load(true);
      await continueGame();
      assert.deepEqual((await checkpoint(page)).postal_quest.completed,['monica-letter']);
      await walk(-18,0);
      await walk(-23,0);
      await interact(-23,1.2,/supermarket_learning/);
      await walk(232,7.1);
      await walk(227,7.1);
      await interact(227,9,/regina_checkout/);
      await click(860,602);
      await first();
      await persisted(s=>s.postal_quest?.completed.join(',')==='monica-letter,regina-letter');
      await interact(232,11,/exit_supermarket/);
      await walk(-18,0);
      await walk(-18,6);
      await walk(-10,6);
      await walk(-5,6);
      await walk(0,6);
      await walk(13,2);
      await interact(13,-4.5,/\bbakery\b/i);
      await walk(101,4);
      await walk(101,-4.6);
      await interact(96,-4.6,/bakery_learning/);
      await interact(183,6.8,/joseph_workbench/);
      await first();
      await first();
      await persisted(s=>s.story.completed_objectives.includes('deliver-mail'));
      await interact(188,8,/exit_bakery_learning/);
      await walk(13,4);
      await walk(0,8.5);
      await david();
      await snapshot('missing-parcel');
      await first();
      await walk(0,6);
      await monica();
      await first();
      await first();
      await walk(4,8.5);
      await walk(11,8.5);
      await interact(12,14.5,/victor_postal/);
      await first();
      await first();
      await walk(11,8.5);
      await walk(4,8.5);
      await david();
      await snapshot('final');
      for (let i=0;i<4;i++) await (i%2 ? second() : first());
      for (const index of [3,2,1,0]) await click(375+165*index,266);
      await click(815,442);
      await first();
      const final = await persisted(s=>s.completed_chapters?.includes('chapter-06'));
      assert.equal(final.coins,baseline.coins+20);
      assert.equal(final.xp,baseline.xp+90);
      assert.equal(final.claimed_story_rewards.length,36);
      assert.ok(final.unlocked_story_chapters.includes('chapter-07'));
      await page.keyboard.press('j');
      await page.waitForTimeout(700);
      await snapshot('completed');
      await load(true);
      await continueGame();
      await david();
      await first();
      const restored = await checkpoint(page);
      assert.deepEqual(restored.completed_chapters,final.completed_chapters);
      assert.equal(restored.coins,final.coins);
      assert.equal(restored.xp,final.xp);
      await page.keyboard.press('j');
      await page.waitForTimeout(700);
      await snapshot('reloaded');
      console.log(JSON.stringify({chapter:restored.story.chapter_id,completed:restored.completed_chapters,coins:restored.coins,xp:restored.xp,errors}));
    }

    async function masterJourney() {
      const option = index => click(395+225*index,411);
      const tile = index => click(375+165*index,400);
      const check = () => click(855,475);
      const john = async () => {
        await walk(318,8.5);
        await interact(318,8.5,/john_academy/);
      };
      const school = () => interact(20,-9,/enter_location:school/);
      await school();
      await snapshot('interior');
      await john();
      await snapshot('john');
      await click(480,633);
      await john();
      await snapshot('pronouns');
      await option(0);
      await option(1);
      await snapshot('verbs');
      await option(0);
      await snapshot('verb-feedback');
      await option(1);
      await option(2);
      await option(0);
      for (const index of [2,3,1,0]) await tile(index);
      await check();
      await snapshot('sentence-feedback');
      await click(500,477);
      await tile(3);
      await tile(1);
      const middle = await persisted(s=>s.grammar_quest?.tiles.join(',')==='3,1' && s.mistakes.some(m=>m.id==='master-order-v2'));
      await snapshot('sentence');
      await load(true);
      await continueGame();
      await john();
      await tile(2);
      await tile(0);
      await check();
      for(const index of [2,1,0]) await tile(index);
      await check();
      await click(480,633);
      await walk(318,8);
      await interact(324,8.2,/exit_location:school/);
      await walk(20,-3);
      await walk(10,-3);
      await walk(0,-3);
      await walk(-9,-3);
      await interact(-9,-1.7,/\bangel\b/i);
      await snapshot('angel');
      await click(480,633);
      await click(480,633);
      await walk(-9,-3);
      await walk(0,-3);
      await walk(10,-3);
      await walk(20,-3);
      await walk(20,-8);
      await school();
      await john();
      await snapshot('final');
      await option(1);
      await option(2);
      for(const index of [2,1,0]) await tile(index);
      await check();
      await snapshot('completed');
      await click(480,633);
      const saved = await persisted(s=>s.completed_chapters?.includes('chapter-04'));
      assert.equal(saved.coins,middle.coins+20);
      assert.equal(saved.xp,middle.xp+55);
      assert.equal(saved.claimed_story_rewards.length,22);
      assert.ok(saved.unlocked_story_chapters.includes('chapter-05'));
      await load(true);
      await continueGame();
      await john();
      await click(480,633);
      const restored = await checkpoint(page);
      assert.deepEqual(restored.completed_chapters,['chapter-01','chapter-02','chapter-03','chapter-04']);
      assert.equal(restored.coins,saved.coins);
      assert.equal(restored.xp,saved.xp);
      await page.keyboard.press('j');
      await page.waitForTimeout(700);
      await snapshot('reloaded');
      console.log(JSON.stringify({chapter:restored.story.chapter_id,completed:restored.completed_chapters,coins:restored.coins,xp:restored.xp,errors}));
    }

    async function shoppingJourney() {
      const products = {
        bread:[230.45,-4.65,/das Brot/],
        apple:[236.65,-4.65,/der Apfel/],
        banana:[239.75,-4.65,/die Banane/],
        milk:[236.65,-1.55,/die Milch/],
        tomato:[218.05,-1.55,/die Tomate/],
      };
      async function regina() {
        const at = await page.evaluate(() => window.wortopiaObservation);
        if(at.x<226) {
          await walk(at.x,7.1);
          await walk(227,7.1);
        }
        await interact(227,9,/regina_checkout/);
      }
      async function grab(name, adds=0, removes=0, screenshot='') {
        await interact(...products[name]);
        for(let i=0;i<adds;i++) await click(872,595);
        for(let i=0;i<removes;i++) await click(945,595);
        if(screenshot) await snapshot(screenshot);
        await click(850,554);
      }
      await walk(-23,0);
      await interact(-23,1.2,/supermarket_learning/);
      await snapshot('interior');
      await regina();
      await snapshot('regina');
      await click(480,633);
      for (const word of ['bread','apple','banana','milk']) await grab(word);
      await regina();
      await snapshot('list');
      await click(480,633);
      await grab('tomato',1);
      await regina();
      await click(480,633);
      await snapshot('retry');
      await click(480,633);
      await grab('bread',1);
      await grab('apple',3);
      await grab('banana',2);
      await grab('milk',1,0,'basket');
      const mid = await persisted(s=>s.shopping_quest?.basket['die Milch']===1 && s.shopping_quest.basket['die Tomate']===1);
      assert.equal(mid.shopping_quest.basket['der Apfel'],3);
      await load(true);
      await continueGame();
      await grab('tomato',0,1);
      await regina();
      await click(480,633);
      await snapshot('checkout');
      await click(860,633);
      await click(480,633);
      await click(480,633);
      await click(480,633);
      await click(480,633);
      await click(480,633);
      await click(480,633);
      const final = await persisted(s=>s.completed_chapters?.includes('chapter-03'));
      assert.equal(final.coins,mid.coins+15);
      assert.equal(final.xp,mid.xp+45);
      assert.equal(final.claimed_story_rewards.length,16);
      assert.ok(final.unlocked_story_chapters.includes('chapter-04'));
      await snapshot('completed');
      await load(true);
      await continueGame();
      await regina();
      await click(480,633);
      const restored = await checkpoint(page);
      assert.deepEqual(restored.completed_chapters,['chapter-01','chapter-02','chapter-03']);
      assert.equal(restored.xp,final.xp);
      assert.equal(restored.coins,final.coins);
      await page.keyboard.press('j');
      await page.waitForTimeout(600);
      await snapshot('reloaded');
      console.log(JSON.stringify({chapter:restored.story.chapter_id,completed:restored.completed_chapters,coins:restored.coins,xp:restored.xp,errors}));
    }
  } catch (error) {
    if (page && !page.isClosed()) {
      await page.screenshot({path:`test-results/v061-chapter-${String(chapter).padStart(2,'0')}-failure.png`}).catch(()=>{});
      console.error('Browser diagnostics',errors,await page.evaluate(()=>window.wortopiaObservation).catch(()=>null));
    }
    throw error;
  } finally {
    await browser.close();
  }
}

module.exports = run;
if(require.main===module) run().catch(error => { console.error(error); process.exitCode = 1; });
