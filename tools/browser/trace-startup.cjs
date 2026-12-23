const {chromium}=require('playwright');
const fs=require('node:fs');
async function trace(){
  const output=process.argv[2];
  if(!output || fs.existsSync(output))throw Error('Provide a fresh output directory for an uncached profile');
  fs.mkdirSync(output,{recursive:true});
  const context=await chromium.launchPersistentContext(output+'/profile',{channel:'chromium',args:['--use-angle=d3d11','--ignore-gpu-blocklist'],viewport:{width:960,height:540}});
  try{
    const page=await context.newPage();
    const session=await context.newCDPSession(page);
    const system=await context.browser().newBrowserCDPSession();
    console.log((await system.send('SystemInfo.getInfo')).gpu.auxAttributes.glRenderer);
    await page.addInitScript(()=>{
      const stats=window.timings={};
      const gl=WebGL2RenderingContext.prototype;
      const source=gl.shaderSource, attach=gl.attachShader;
      const shaders=new WeakMap(), programs=new WeakMap();
      gl.shaderSource=function(shader,code){
        shaders.set(shader,{length:code.length,defines:code.match(/^#define .{1,60}$/gm)?.slice(0,12)});
        return source.apply(this,arguments);
      };
      gl.attachShader=function(program,shader){
        if(!programs.has(program))programs.set(program,[]);
        programs.get(program).push(shaders.get(shader));
        return attach.apply(this,arguments);
      };
      window.waits=[];
      for(const key of ['compile','instantiate','compileStreaming','instantiateStreaming']){
        const original=WebAssembly[key];
        WebAssembly[key]=function(...args){
          performance.mark(key+' start');
          const result=original.apply(this,args);
          result.then(()=>performance.mark(key+' end'),()=>performance.mark(key+' failed'));
          return result;
        };
      }
      for(const [proto,keys] of [[HTMLCanvasElement.prototype,['getContext']],[WebGL2RenderingContext.prototype,['compileShader','linkProgram','getProgramParameter','getShaderParameter','getParameter','getUniformLocation','texImage2D','texSubImage2D','texStorage2D','bufferData','readPixels','finish','getError','getExtension']]]){
        for(const key of keys){
          const original=proto[key];
          proto[key]=function(...args){
            const start=performance.now();
            const result=original.apply(this,args);
            const duration=performance.now()-start;
            const item=stats[key]??={first:start,calls:0,total:0,max:0};
            item.calls++;
            item.total+=duration;
            item.max=Math.max(duration,item.max);
            if(duration>15)performance.measure(key,{start,duration});
            if(key==='getProgramParameter' && duration>50)
              window.waits.push({start,duration,parameter:args[1],shaders:programs.get(args[0])});
            return result;
          };
        }
      }
    });
    await session.send('Tracing.start',{categories:'devtools.timeline,v8,blink.user_timing,gpu,disabled-by-default-gpu.service,disabled-by-default-v8.compile,toplevel',transferMode:'ReturnAsStream'});
    const ready=page.waitForEvent('console',{predicate:m=>m.text().includes('WORTOPIA_READY'),timeout:90000});
    page.on('console',m=>console.log(m.text().slice(0,120)));
    await page.goto(process.env.GAME_URL);
    await ready;
    if(process.env.TRACE_TOWN==='1'){
      await page.waitForTimeout(1000);
      await page.mouse.click(165,263);
      await page.waitForTimeout(800);
      await page.mouse.click(480,323);
      await page.waitForFunction(()=>performance.getEntriesByName('wortopia:ready').length>=2,null,{timeout:120000});
      await page.waitForTimeout(1000);
      await page.keyboard.press('Escape');
      await page.waitForTimeout(1500);
      await page.screenshot({path:output+'/town.png'});
    }
    const data=await page.evaluate(()=>({waits:window.waits,stats:window.timings,events:performance.getEntries().filter(e=>['measure','mark','resource'].includes(e.entryType)).map(e=>[e.name,e.startTime,e.duration])}));
    fs.writeFileSync(output+'/summary.json',JSON.stringify(data,null,2));
    const done=new Promise(resolve=>session.once('Tracing.tracingComplete',resolve));
    await session.send('Tracing.end');
    const {stream}=await done;
    for(;;){
      const chunk=await session.send('IO.read',{handle:stream});
      fs.appendFileSync(output+'/trace.json',chunk.base64Encoded?Buffer.from(chunk.data,'base64'):chunk.data);
      if(chunk.eof)break;
    }
  }finally{await context.close();}
}
trace().catch(e=>{console.error(e);process.exitCode=1;});
