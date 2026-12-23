const {chromium, firefox} = require('playwright');
const fs = require('node:fs');
const path = require('node:path');

async function main() {
  const url = process.env.GAME_URL || 'http://127.0.0.1:8793/';
  const output = process.env.AUDIT_OUTPUT || 'build/perf-audit';
  const engine = process.env.AUDIT_BROWSER || 'chromium';
  fs.mkdirSync(output,{recursive:true});
  const browserType = engine==='firefox' ? firefox : chromium;
  const profile = process.env.AUDIT_PROFILE;
  const viewport = {width:960,height:540};
  const hardware = engine==='chromium' && process.env.AUDIT_D3D11==='1'
    ? {channel:'chromium',args:['--use-angle=d3d11','--ignore-gpu-blocklist']} : {};
  const persistent = profile ? await browserType.launchPersistentContext(profile,{viewport,...hardware}) : null;
  const browser = persistent ? persistent.browser() : await browserType.launch(hardware);
  try {
    const system = engine==='chromium' && browser ? await browser.newBrowserCDPSession() : null;
    const gpu = system ? (await system.send('SystemInfo.getInfo')).gpu : null;
    const page = persistent ? await persistent.newPage() : await browser.newPage({viewport});
    await page.addInitScript(()=>{
      window.auditLongTasks = [];
      window.auditHeartbeat = [];
      let previous = performance.now();
      setInterval(() => {
        const now = performance.now();
        window.auditHeartbeat.push({start:previous,ms:now-previous});
        previous = now;
      },100);
      if (PerformanceObserver.supportedEntryTypes.includes('longtask')) {
        new PerformanceObserver(list=>window.auditLongTasks.push(...list.getEntries().map(e=>({start:e.startTime,ms:e.duration})))).observe({type:'longtask',buffered:true});
      }
    });
    const cdp = engine==='chromium' ? await page.context().newCDPSession(page) : null;
    if(cdp) await cdp.send('Performance.enable');
    const tracing = cdp && process.env.AUDIT_TRACE==='1';
    if(tracing) await cdp.send('Tracing.start',{categories:'devtools.timeline,v8,blink.user_timing,disabled-by-default-v8.compile',transferMode:'ReturnAsStream'});
    let messages = [], errors = [];
    page.on('console',message=>{
      messages.push(message.text());
      if(message.type()==='error' || message.text().includes('SCRIPT ERROR')) errors.push(message.text());
    });
    page.on('pageerror',error=>errors.push(String(error)));
    page.on('requestfailed',request=>errors.push(request.url()));
    const results = [];
    for (const phase of ['cold','warm']) {
      const revisit = phase==='warm' && process.env.WORTOPIA_AUDIT_CACHE==='1';
      if(revisit) await page.goto('about:blank');
      messages = []; errors = [];
      const start = Date.now();
      const before = cdp ? await cdp.send('Performance.getMetrics') : null;
      const ready = page.waitForEvent('console',{predicate:m=>m.text().includes('WORTOPIA_READY'),timeout:180000});
      const navigation = phase==='cold' || revisit ? page.goto(url,{waitUntil:'commit'}) : page.reload({waitUntil:'commit'});
      await Promise.all([navigation,ready]);
      const menuMs = Date.now()-start;
      const after = cdp ? await cdp.send('Performance.getMetrics') : null;
      const sampleFrames = async () => {
        const metricsBefore = cdp ? await cdp.send('Performance.getMetrics') : null;
        const processBefore = system ? await system.send('SystemInfo.getProcessInfo') : null;
        const result = await page.evaluate(async duration=>{
        const frames=[];
        const started=performance.now();
        await new Promise(resolve=>{
          let previous;
          function frame(now) {
            if(previous!==undefined) frames.push(now-previous);
            previous=now;
            if(now-started<duration) requestAnimationFrame(frame);
            else resolve();
          }
          requestAnimationFrame(frame);
        });
        const resources = performance.getEntriesByType('resource').map(e=>({
          name:e.name.split('/').pop(),start:e.startTime,end:e.responseEnd,transfer:e.transferSize,encoded:e.encodedBodySize
        }));
        return {resources,longTasks:window.auditLongTasks,heartbeat:window.auditHeartbeat,frames,marks:performance.getEntriesByType('mark').map(e=>({name:e.name,start:e.startTime}))};
        },8000);
        const metricsAfter = cdp ? await cdp.send('Performance.getMetrics') : null;
        const processAfter = system ? await system.send('SystemInfo.getProcessInfo') : null;
        return {...result,metricsBefore,metricsAfter,processBefore,processAfter};
      };
      const browserData = await sampleFrames();
      await page.screenshot({path:path.join(output,`${engine}-${phase}-menu.png`)});
      let gameplay;
      if(phase==='cold') {
        await page.mouse.click(165,263);
        await page.waitForTimeout(800);
        const worldStart=Date.now();
        await page.mouse.click(480,323);
        await page.waitForTimeout(1200);
        await page.waitForFunction(()=>!document.getElementById('loading') || document.getElementById('loading').hidden,null,{timeout:180000});
        await page.keyboard.press('Escape');
        await page.waitForTimeout(1000);
        gameplay = {...await sampleFrames(),worldStartToSampleMs:Date.now()-worldStart};
        await page.screenshot({path:path.join(output,`${engine}-town.png`)});
      }
      results.push({phase,menuMs,before,after,browserData,gameplay,messages,errors});
    }
    if(tracing) {
      const complete = new Promise(resolve=>cdp.once('Tracing.tracingComplete',resolve));
      await cdp.send('Tracing.end');
      const {stream} = await complete;
      const tracePath = path.join(output,'chromium-trace.json');
      fs.writeFileSync(tracePath,'');
      for (;;) {
        const chunk = await cdp.send('IO.read',{handle:stream});
        fs.appendFileSync(tracePath,chunk.base64Encoded?Buffer.from(chunk.data,'base64'):chunk.data);
        if(chunk.eof) break;
      }
      await cdp.send('IO.close',{handle:stream});
    }
    fs.writeFileSync(path.join(output,`${engine}.json`),JSON.stringify({engine,version:browser?.version(),url,gpu,results},null,2));
    if(results.some(result=>result.errors.length)) process.exitCode=1;
    console.log(JSON.stringify(results.map(({phase,menuMs,browserData,messages,errors})=>({
      phase,menuMs,longTasks:browserData.longTasks?.length,maxLongTask:Math.max(0,...browserData.longTasks.map(e=>e.ms)),
      rafFps:1000*browserData.frames.length/browserData.frames.reduce((a,b)=>a+b,0),
      render:messages.filter(m=>m.startsWith('RENDER_METRICS')),errors
    }))));
  } finally {
    if(persistent) await persistent.close();
    else await browser.close();
  }
}
main().catch(error=>{console.error(error);process.exitCode=1;});
