const fs = require('node:fs');
const {spawnSync} = require('node:child_process');
const path = require('node:path');
const root = path.resolve('build/shader-lab');
const project = path.join(root,'probe-project');
if (fs.existsSync(project)) throw Error('Use a clean lab directory to avoid mixing exports.');
fs.cpSync('godot_project',project,{recursive:true});
const script = path.join(project,'scripts/Adventure.gd');
const config = path.join(project,'project.godot');
const baseline = '6d6dbdc412e4490fb11d1d3dbf8401ab6ed2d48d';
function readBase(file) {
  const result=spawnSync('git',['show',baseline+':godot_project/'+file],{encoding:'utf8'});
  if(result.status!==0) throw Error('Fetch the world-design baseline before measuring');
  return result.stdout;
}
const original = readBase('project.godot');
const source = readBase('scripts/Adventure.gd');
if (!source.includes('setup_browser_viewport()')) throw Error('Viewport entry point changed');
const hook = source.replace('\t\tsetup_browser_viewport()', '\t\tsetup_browser_viewport()\n\t\tprobe_materials()');
fs.writeFileSync(script,hook+'\n'+fs.readFileSync(path.join(__dirname,'probe.gd'),'utf8'));
for(const [name,setting] of [['control',''],['vertex','force_vertex_shading'],['lambert','force_lambert_over_burley']]){
  fs.writeFileSync(config,original+(setting?'\nshading/overrides/'+setting+'.web=true\n':''));
  const out=path.join(root,name);
  fs.mkdirSync(out,{recursive:true});
  const result=spawnSync(process.env.GODOT || 'godot',['--headless','--path',project,'--export-release','Web',path.join(out,'index.html')],{encoding:'utf8'});
  const log=result.stdout+'\n'+result.stderr;
  fs.writeFileSync(path.join(root,name+'.log'),log);
  if(result.status!==0 || /SCRIPT ERROR|ERROR:/.test(log))throw Error('Check '+name+'.log');
  console.log(name,fs.statSync(path.join(out,'index.pck')).size);
}
