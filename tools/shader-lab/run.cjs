const {chromium}=require('../browser/node_modules/playwright');
const fs=require('node:fs');
const assert=require('node:assert/strict');

function record(){
  const gl=WebGL2RenderingContext.prototype;
  const source=gl.shaderSource,attach=gl.attachShader,query=gl.getProgramParameter;
  const shaders=new WeakMap(),programs=new WeakMap();
  const data=window.lab={links:[],tasks:[],polls:0,beats:[]};
  let prev=performance.now();
  setInterval(()=>{
    const now=performance.now();
    data.beats.push([prev,now-prev]);
    prev=now;
  },100);
  new PerformanceObserver(list=>data.tasks.push(...list.getEntries().map(e=>[e.startTime,e.duration]))).observe({type:'longtask',buffered:true});
  gl.shaderSource=function(shader,code){
    shaders.set(shader,{length:code.length,instanced:code.includes('#define USE_INSTANCING'),vertex:code.includes('#define USE_VERTEX_LIGHTING'),lambert:code.includes('#define DIFFUSE_LAMBERT')});
    return source.apply(this,arguments);
  };
  gl.attachShader=function(program,shader){
    if(!programs.has(program))programs.set(program,[]);
    programs.get(program).push(shaders.get(shader));
    return attach.apply(this,arguments);
  };
  gl.getProgramParameter=function(program,param){
    if(param===0x91B1)data.polls++;
    if(data.khr===undefined)data.khr=this.getSupportedExtensions().includes('KHR_parallel_shader_compile');
    const start=performance.now();
    const result=query.apply(this,arguments);
    if(param===this.LINK_STATUS)data.links.push({start,ms:performance.now()-start,ok:result,shaders:programs.get(program)});
    return result;
  };
}

async function trial(name){
  const [build,mode]=name.split('-');
  const browser=await chromium.launch({channel:'chrome'});
  try{
    const cdp=await browser.newBrowserCDPSession();
    const renderer=(await cdp.send('SystemInfo.getInfo')).gpu.auxAttributes.glRenderer;
    assert.match(renderer,/Iris.*Xe.*Direct3D11/);
    const page=await browser.newPage({viewport:{width:960,height:540}});
    page.setDefaultTimeout(180000);
    await page.addInitScript(record);
    const errors=[];
    let inventory;
    page.on('console',m=>{
      if(m.text().startsWith('LAB '))inventory=JSON.parse(m.text().slice(4));
      if(m.type()==='error'||/SCRIPT ERROR|^ERROR:/.test(m.text()))errors.push(m.text().slice(0,200));
    });
    page.on('pageerror',e=>errors.push(String(e)));
    const url='http://127.0.0.1:8812/'+build+'/index.html';
    await page.route(url,async route=>{
      const response=await route.fetch();
      const body=(await response.text()).replace('"args":[]','"args":["--","--observe-browser-test","probe='+mode+'"]');
      await route.fulfill({response,body});
    });
    const screen=s=>page.waitForFunction(v=>window.wortopiaObservation?.screen===v,s);
    const start=Date.now();
    await page.goto(url,{waitUntil:'commit'});
    await screen('menu');
    const menu=Date.now()-start;
    if(name.includes('-high')){
      for(const [x,y] of [[340,520],[760,243],[760,353],[860,594]]){
        await page.mouse.click(x*0.75,y*0.75);
        await page.waitForTimeout(500);
      }
      await screen('menu');
      assert.equal(await page.evaluate(()=>window.wortopiaObservation.quality),'High');
    }
    await page.mouse.click(165,263);
    await screen('mood');
    const world=Date.now();
    const split=await page.evaluate(()=>performance.now());
    await page.mouse.click(480,323);
    await page.waitForFunction(()=>['cinema','play'].includes(window.wortopiaObservation?.screen));
    if(await page.evaluate(()=>window.wortopiaObservation.screen==='cinema'))await page.keyboard.press('Escape');
    await screen('play');
    const control=Date.now()-world;
    await page.waitForTimeout(500);
    await page.screenshot({path:'build/shader-lab/'+name+'.png'});
    const move=Date.now();
    const z=await page.evaluate(()=>window.wortopiaObservation.z);
    await page.keyboard.down('w');
    await page.waitForFunction(z=>window.wortopiaObservation.z<z-0.2,z);
    await page.keyboard.up('w');
    const movement=Date.now()-move;
    const callbacks=await page.evaluate(()=>new Promise(resolve=>{
      let n=0,first;
      function frame(t){first??=t;if(t-first>=3000)resolve(n*1000/(t-first));else{n++;requestAnimationFrame(frame)}}
      requestAnimationFrame(frame);
    }));
    const data=await page.evaluate(()=>window.lab);
    const town=data.links.filter(l=>l.start>=split);
    const peak=after=>Math.max(0,...data.tasks.filter(([t])=>(t>=split)===after).map(r=>r[1]));
    const metrics={name,menu,menuTask:peak(false),control,task:peak(true),movement,callbacks:+callbacks.toFixed(2),links:town.length,slow:town.filter(l=>l.ms>500).length,wait:Math.round(town.reduce((a,l)=>a+l.ms,0)),khr:data.khr,polls:data.polls};
    metrics.maxTownGap=Math.round(Math.max(...data.beats.filter(([t,d])=>t+d>split).map(b=>b[1])));
    console.log(JSON.stringify(metrics),errors.slice(0,2));
    fs.writeFileSync('build/shader-lab/'+name+'.json',JSON.stringify({metrics,renderer,version:browser.version(),split,inventory,errors,data},null,2));
    if(['control','vertex','lambert'].includes(build))assert.ok(inventory);
    assert.deepEqual(errors,[]);
    assert.ok(data.links.every(l=>l.ok));
  }finally{await browser.close()}
}
(async()=>{for(const name of process.argv.slice(2))await trial(name)})().catch(e=>{console.error(e);process.exitCode=1});
