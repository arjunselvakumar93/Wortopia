const { chromium } = require('playwright');
const assert = require('node:assert/strict');
const fs = require('node:fs');

async function main() {
  const browser = await chromium.launch(process.env.AUDIT_D3D11==='1'
    ? {channel:'chromium',args:['--use-angle=d3d11','--ignore-gpu-blocklist']} : {});
  const page = await browser.newPage({ viewport: { width: 960, height: 540 } });
  const errors = [];
  fs.mkdirSync('test-results', { recursive: true });
  try {
    await page.route(/\/$/, async route => {
      const response = await route.fetch();
      const html = await response.text();
      await route.fulfill({ response, body: html.replace('"args":[]', '"args":["--","--observe-browser-test"]') });
    });
    page.on('pageerror', error => errors.push(String(error)));
    page.on('requestfailed', request => errors.push(request.url()));
    page.on('console', message => {
      if (message.type() === 'error' || message.text().includes('SCRIPT ERROR')) errors.push(message.text());
    });
    const observation = () => page.evaluate(() => window.wortopiaObservation);
    const screen = value => page.waitForFunction(value => window.wortopiaObservation?.screen === value, value, { timeout: 120000 });
    const click = async (x, y) => {
      await page.mouse.click(x * 0.75, y * 0.75);
      await page.waitForTimeout(700);
    };
    const screenshot = name => page.screenshot({path:`test-results/responsiveness-${name}.png`});
    const start = Date.now();
    await page.goto(process.env.GAME_URL || 'http://127.0.0.1:8765/');
    await screen('menu');
    const menuMs = Date.now() - start;
    assert.equal((await observation()).worldReady, false);
    assert.equal((await observation()).vocabularyObjects, 0);
    await screenshot('menu');
    const heartbeat = await page.evaluate(async () => {
      const gaps = [];
      let previous = performance.now();
      await new Promise(resolve => {
        const timer = setInterval(() => {
          const now = performance.now();
          gaps.push(now - previous);
          previous = now;
          if (gaps.length === 30) { clearInterval(timer); resolve(); }
        }, 100);
      });
      return gaps;
    });
    assert.ok(Math.max(...heartbeat) < 2000, 'Main menu must service browser timers regularly');
    await click(340, 520); // Settings from the main menu.
    await screen('overlay');
    await click(760, 243);
    await click(760, 285);
    await page.waitForFunction(() => window.wortopiaObservation?.quality === 'Low');
    assert.equal((await observation()).worldReady, false);
    await screenshot('low-settings');
    await click(860, 594);
    await screen('menu');
    await click(160, 520); // Wortopedia without the 3D world.
    await screen('learning');
    assert.equal((await observation()).worldReady, false);
    await page.keyboard.press('Escape');
    await screen('menu');
    await click(220, 350);
    await screen('mood');
    const worldStart = Date.now();
    await click(640, 430);
    await page.waitForFunction(() => ['cinema','play'].includes(window.wortopiaObservation?.screen), null, {timeout:120000});
    if ((await observation()).screen === 'cinema') await page.keyboard.press('Escape');
    await screen('play');
    const worldMs = Date.now() - worldStart;
    const materialFrames = await page.evaluate(() => performance.getEntriesByType('mark')
      .filter(e=>e.name.startsWith('wortopia:Preparing town materials '))
      .map(e=>({label:e.name,ms:e.startTime})));
    assert.ok(materialFrames.length > 1, 'Town materials must load in separate batches');
    assert.ok(materialFrames.every((entry,i)=>entry.label.endsWith(' '+(i+1)+' / '+materialFrames.length)),
      'Every material batch must finish before play');
    assert.ok((await observation()).worldReady);
    assert.equal((await observation()).loadedAreas, 0);
    assert.equal((await observation()).quality, 'Low');
    await screenshot('town');
    await page.keyboard.down('s');
    try { await page.waitForFunction(() => window.wortopiaObservation?.z >= 20.5, null, {timeout:45000}); }
    finally { await page.keyboard.up('s'); }
    await page.waitForFunction(() => window.wortopiaObservation?.nearest === 'station_learning');
    const areaStart = Date.now();
    await page.keyboard.press('e');
    await page.waitForFunction(() => window.wortopiaObservation?.screen === 'play' && window.wortopiaObservation?.room === 'railway_learning', null, {timeout:120000});
    assert.equal((await observation()).loadedAreas, 1);
    assert.equal((await observation()).vocabularyObjects, 30);
    const areaMs = Date.now() - areaStart;
    const interiorSample = await page.evaluate(async () => {
      const start = performance.now();
      const frames = [];
      let previous = start;
      await new Promise(resolve => {
        function frame(now) {
          frames.push(now - previous);
          previous = now;
          if (now-start < 5000) requestAnimationFrame(frame);
          else resolve();
        }
        requestAnimationFrame(frame);
      });
      return {callbacksPerSecond:1000*frames.length/(previous-start),jsHeapBytes:performance.memory?.usedJSHeapSize ?? null};
    });
    await screenshot('first-interior');
    await page.waitForTimeout(2500);
    await page.reload();
    await screen('menu');
    assert.equal((await observation()).worldReady, false);
    assert.equal((await observation()).quality, 'Low');
    await click(220, 414);
    await screen('mood');
    await click(640, 430);
    await page.waitForFunction(() => window.wortopiaObservation?.screen === 'play' && window.wortopiaObservation?.room === 'railway_learning', null, {timeout:120000});
    assert.equal((await observation()).loadedAreas, 1);
    assert.equal((await observation()).vocabularyObjects, 30);
    await screenshot('restored-interior');
    assert.deepEqual(errors, []);
    const result = {menuMs,worldMs,materialFrames,areaMs,interiorSample,menuHeartbeatMaxMs:Math.max(...heartbeat),restored:await observation(),errors};
    fs.writeFileSync('test-results/responsiveness.json', JSON.stringify(result,null,2));
    console.log(JSON.stringify(result));
  } catch (error) {
    await page.screenshot({path:'test-results/responsiveness-failure.png'}).catch(()=>{});
    console.error('Observation:',await page.evaluate(()=>window.wortopiaObservation).catch(()=>null),errors);
    throw error;
  } finally { await browser.close(); }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
