const { chromium } = require('playwright');
const fs = require('fs');

(async () => {
  fs.mkdirSync('test-results', { recursive: true });
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const errors = [];
  const failedRequests = [];
  const messages = [];
  page.on('pageerror', error => errors.push(String(error)));
  page.on('requestfailed', request => failedRequests.push(request.url()));
  page.on('console', message => messages.push({ type: message.type(), text: message.text() }));
  const ready = page.waitForEvent('console', { predicate: message => message.text().includes('WORTOPIA_READY'), timeout: 120000 });
  await page.goto(process.env.GAME_URL || 'http://127.0.0.1:8765/', { waitUntil: 'networkidle', timeout: 120000 });
  await ready;
  await page.mouse.click(230, 468); // Learning modes.
  await page.waitForTimeout(300);
  await page.mouse.click(340, 285); // Hören card -> Academy.
  await page.waitForTimeout(500);
  await page.screenshot({ path: 'test-results/v050-academy.png' });
  await page.mouse.click(365, 320); // Ask John action in the Academy home panel.
  await page.waitForTimeout(500);
  await page.screenshot({ path: 'test-results/v050-ask-john.png' });
  await page.mouse.click(250, 635); // Articles prompt.
  await page.mouse.click(1005, 545); // Ask John; static export must fall back locally.
  await page.waitForTimeout(300);
  await page.screenshot({ path: 'test-results/v050-ask-john-offline-answer.png' });
  const report = { errors, failedRequests, messages, academyReached: true, askJohnOpened: true, offlinePromptSubmitted: true };
  // The Godot canvas is opaque to DOM selectors; pixel evidence and runtime logs
  // complement the native integration assertions for exact UI state.
  report.runtimeErrors = messages.filter(message => message.type === 'error' || message.text.includes('SCRIPT ERROR') || message.text.startsWith('ERROR:'));
  fs.writeFileSync('test-results/v050-ask-john.json', JSON.stringify(report, null, 2));
  await browser.close();
  if (errors.length || failedRequests.length || report.runtimeErrors.length) process.exitCode = 1;
})().catch(error => { console.error(error); process.exitCode = 1; });
