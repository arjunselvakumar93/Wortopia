const { chromium, firefox } = require('playwright');
const fs = require('fs');

const defaultSizes = [
  { width: 1024, height: 768 },
  { width: 1280, height: 720 },
  { width: 1366, height: 768 },
  { width: 1920, height: 1080 },
];
const sizes = process.env.SHARPNESS_SIZES
  ? process.env.SHARPNESS_SIZES.split(',').map(value => {
      const [width, height] = value.split('x').map(Number);
      return { width, height };
    })
  : defaultSizes;
const url = process.env.GAME_URL || 'http://127.0.0.1:8765/';
const output = process.env.SHARPNESS_OUTPUT || 'evidence/sharpness';
const browserName = process.env.BROWSER || 'chromium';

(async () => {
  fs.mkdirSync(output, { recursive: true });
  const browserType = browserName === 'firefox' ? firefox : chromium;
  const launch = { headless: true };
  if (browserName === 'chrome') launch.channel = 'chrome';
  if (browserName === 'edge') launch.channel = 'msedge';
  if (browserName === 'chromium') {
    launch.channel = 'chromium';
    launch.args = ['--ignore-gpu-blocklist', '--use-angle=d3d11'];
  }
  const browser = await browserType.launch(launch);
  const results = [];

  for (const viewport of sizes) {
    const page = await browser.newPage({ viewport, deviceScaleFactor: 1 });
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
    const started = Date.now();
    await page.goto(url, { waitUntil: 'networkidle', timeout: 120000 });
    await ready;
    await page.waitForTimeout(1200);
    const canvas = await page.evaluate(() => {
      const element = document.querySelector('canvas');
      if (!element) return { missing: true, body: document.body.innerHTML.slice(0, 300) };
      const rect = element.getBoundingClientRect();
      return {
        backingWidth: element.width,
        backingHeight: element.height,
        cssWidth: rect.width,
        cssHeight: rect.height,
        devicePixelRatio: window.devicePixelRatio,
        imageRendering: getComputedStyle(element).imageRendering,
      };
    });
    const name = `${viewport.width}x${viewport.height}`;
    await page.screenshot({ path: `${output}/${name}-menu.png` });
    await page.mouse.click(viewport.width * 0.18, viewport.height * 0.49);
    await page.waitForTimeout(600);
    await page.mouse.click(viewport.width * 0.49, viewport.height * 0.59);
    await page.waitForTimeout(600);
    await page.keyboard.press('Escape');
    await page.waitForTimeout(500);
    await page.screenshot({ path: `${output}/${name}-world.png` });
    const frames = await page.evaluate(() => new Promise(resolve => {
      const samples = [];
      const start = performance.now();
      let previous = start;
      function frame(now) {
        samples.push(now - previous);
        previous = now;
        if (now - start < 3000) requestAnimationFrame(frame);
        else resolve(samples);
      }
      requestAnimationFrame(frame);
    }));
    const sorted = [...frames].sort((a, b) => a - b);
    const performance = {
      samples: frames.length,
      medianFrameMs: sorted[Math.floor(sorted.length * 0.5)],
      p95FrameMs: sorted[Math.floor(sorted.length * 0.95)],
      meanFrameMs: frames.reduce((sum, value) => sum + value, 0) / frames.length,
    };
    results.push({ browser: browserName, viewport, canvas, quality, performance, readyMs: Date.now() - started, errors, failed });
    await page.close();
  }

  await browser.close();
  fs.writeFileSync(`${output}/report.json`, JSON.stringify(results, null, 2));
  console.log(JSON.stringify(results, null, 2));
  if (results.some(result => result.errors.length || result.failed.length)) process.exitCode = 1;
})();
