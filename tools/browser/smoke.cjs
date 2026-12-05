const { chromium } = require('playwright');
const fs = require('fs');

(async () => {
  fs.mkdirSync('test-results', { recursive: true });
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const errors = [];
  const failedRequests = [];
  const consoleMessages = [];
  page.on('pageerror', error => errors.push(String(error)));
  page.on('requestfailed', request => failedRequests.push({ url: request.url(), error: request.failure() }));
  page.on('console', message => consoleMessages.push({ type: message.type(), text: message.text() }));
  const started = Date.now();
  const ready = page.waitForEvent('console', {
    predicate: message => message.text().includes('WORTOPIA_READY 0.4.0'),
    timeout: 120000,
  });
  await page.goto(process.env.GAME_URL || 'http://127.0.0.1:8765/', { waitUntil: 'networkidle', timeout: 120000 });
  await ready;
  await page.screenshot({ path: 'test-results/menu.png' });

  await page.mouse.click(230, 352); // New game.
  await page.waitForTimeout(500);
  await page.mouse.click(630, 427); // Adventure mood card.
  await page.waitForTimeout(500);
  await page.keyboard.press('Escape');
  await page.waitForTimeout(500);
  await page.keyboard.down('w');
  await page.waitForTimeout(700);
  await page.keyboard.up('w');
  await page.screenshot({ path: 'test-results/gameplay.png' });

  const report = {
    url: page.url(),
    startupMs: Date.now() - started,
    errors,
    failedRequests,
    ready: consoleMessages.some(message => message.text.includes('WORTOPIA_READY 0.4.0')),
    rendered: consoleMessages.some(message => message.text.includes('RENDER_METRICS')),
    consoleMessages,
  };
	const runtimeErrors = consoleMessages.filter(message =>
		message.type === 'error' || message.text.includes('SCRIPT ERROR') || message.text.startsWith('ERROR:'));
	report.runtimeErrors = runtimeErrors;
  fs.writeFileSync('test-results/smoke.json', JSON.stringify(report, null, 2));
  await browser.close();
  if (!report.ready || errors.length || failedRequests.length || runtimeErrors.length) process.exitCode = 1;
})().catch(error => {
  fs.mkdirSync('test-results', { recursive: true });
  fs.writeFileSync('test-results/fatal.txt', String(error && error.stack || error));
  process.exitCode = 1;
});
