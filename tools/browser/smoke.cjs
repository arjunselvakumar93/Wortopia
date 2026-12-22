const { chromium, firefox } = require('playwright');
const fs = require('fs');
let activeBrowser;

(async () => {
  fs.mkdirSync('test-results', { recursive: true });
  if (fs.existsSync('test-results/fatal.txt')) fs.unlinkSync('test-results/fatal.txt');
  const browserName = process.env.BROWSER === 'firefox' ? 'firefox' : 'chromium';
  const browserType = browserName === 'firefox' ? firefox : chromium;
  const browser = await browserType.launch({ headless: true });
  activeBrowser = browser;
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const errors = [];
  const failedRequests = [];
  const consoleMessages = [];
  page.on('pageerror', error => errors.push(String(error)));
  page.on('requestfailed', request => failedRequests.push({ url: request.url(), error: request.failure() }));
  page.on('console', message => consoleMessages.push({ type: message.type(), text: message.text() }));
  const started = Date.now();
  const ready = page.waitForEvent('console', {
    predicate: message => message.text().includes('WORTOPIA_READY'),
    timeout: 120000,
  });
  await page.goto(process.env.GAME_URL || 'http://127.0.0.1:8765/', { waitUntil: 'networkidle', timeout: 120000 });
  await ready;
	const readyMs = Date.now() - started;
  await page.screenshot({ path: 'test-results/menu.png', timeout: 120000 });

  await page.mouse.click(230, 352); // New game.
  await page.waitForTimeout(500);
  const worldReady = page.waitForEvent('console', {
    predicate: message => message.text().includes('WORTOPIA_WORLD_READY'),
    timeout: 120000,
  });
  await page.mouse.click(630, 427); // Adventure mood card.
  await worldReady;
  await page.waitForFunction(() => document.getElementById('loading')?.hidden, null, {timeout: 120000});
  await page.waitForTimeout(500);
  await page.keyboard.press('Escape');
  await page.waitForTimeout(500);
  await page.keyboard.down('w');
  await page.waitForTimeout(700);
  await page.keyboard.up('w');
  await page.screenshot({ path: 'test-results/gameplay.png', timeout: 120000 });

  const report = {
    url: page.url(),
	browser: browserName,
	readyMs,
	journeyMs: Date.now() - started,
    errors,
    failedRequests,
    ready: consoleMessages.some(message => message.text.includes('WORTOPIA_READY')),
    rendered: consoleMessages.some(message => message.text.includes('RENDER_METRICS')),
    consoleMessages,
  };
	const runtimeErrors = consoleMessages.filter(message =>
		message.type === 'error' || message.text.includes('SCRIPT ERROR') || message.text.startsWith('ERROR:'));
	report.runtimeErrors = runtimeErrors;
  fs.writeFileSync('test-results/smoke.json', JSON.stringify(report, null, 2));
  await browser.close();
  activeBrowser = undefined;
  if (!report.ready || !consoleMessages.some(message => message.text().includes('WORTOPIA_WORLD_READY')) || errors.length || failedRequests.length || runtimeErrors.length) process.exitCode = 1;
})().catch(error => {
  fs.mkdirSync('test-results', { recursive: true });
  fs.writeFileSync('test-results/fatal.txt', String(error && error.stack || error));
  if (activeBrowser) activeBrowser.close().catch(() => {});
  process.exitCode = 1;
});
