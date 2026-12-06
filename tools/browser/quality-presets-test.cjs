const { chromium } = require('playwright');
const fs = require('fs');

(async () => {
  const browser = await chromium.launch({ channel: 'chromium', headless: true });
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const errors = [];
  const failed = [];
  const quality = [];
  page.on('pageerror', error => errors.push(String(error)));
  page.on('requestfailed', request => failed.push({ url: request.url(), error: request.failure() }));
  page.on('console', message => {
    if (message.text().includes('GRAPHICS_QUALITY')) quality.push(message.text());
  });
  const ready = page.waitForEvent('console', {
    predicate: message => message.text().includes('WORTOPIA_READY'),
    timeout: 120000,
  });
  await page.goto(process.env.GAME_URL || 'http://127.0.0.1:8765/', {
    waitUntil: 'networkidle',
    timeout: 120000,
  });
  await ready;
  await page.waitForTimeout(500);
  await page.mouse.click(342, 520); // Settings on the main menu.
  await page.waitForTimeout(500);
  fs.mkdirSync('evidence', { recursive: true });
  await page.screenshot({ path: 'evidence/v042-settings.png' });

  async function choose(y) {
    await page.mouse.click(760, 243);
    await page.waitForTimeout(150);
    await page.mouse.click(760, y);
    await page.waitForTimeout(400);
  }

  await choose(285); // Low.
  await choose(353); // High.
  await choose(319); // Medium.

  const required = [
    'Low resolution=(800, 450) shadows=false aa=off',
    'High resolution=(1120, 630) shadows=true aa=MSAA 2x',
    'Medium resolution=(960, 540) shadows=false aa=off',
  ];
  const result = { quality, required, errors, failed };
  fs.writeFileSync('evidence/v042-quality-presets.json', JSON.stringify(result, null, 2));
  console.log(JSON.stringify(result, null, 2));
  await browser.close();
  if (errors.length || failed.length || required.some(expected => !quality.some(line => line.includes(expected)))) process.exitCode = 1;
})();
