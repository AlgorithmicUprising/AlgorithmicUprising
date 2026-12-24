const {chromium}=require(process.env.PZ_HOME+'/browser/node_modules/playwright');
(async()=>{
const b=await chromium.launchPersistentContext(process.argv[2],{headless:false,executablePath:chromium.executablePath(),viewport:{width:1920,height:1080},args:['--ozone-platform=wayland','--use-angle=gl','--autoplay-policy=no-user-gesture-required']});
try{for(const m of ['cold','warm']){
const p=await b.newPage();const start=Date.now();
p.on('console',s=>console.log(m,Date.now()-start,s.text()));p.on('pageerror',console.error);
const done=p.waitForEvent('console',{predicate:s=>s.text().includes('PROBE_RESULT'),timeout:60000});
await p.goto(process.argv[3]);await p.locator('canvas').click({force:true});await done;
console.log(await p.evaluate(()=>{let g=document.querySelector('canvas').getContext('webgl2');return [g.drawingBufferWidth,g.drawingBufferHeight,g.getParameter(g.getExtension('WEBGL_debug_renderer_info').UNMASKED_RENDERER_WEBGL),performance.getEntriesByType('resource').filter(x=>/wasm$|pck$/.test(x.name)).map(x=>[x.name,x.transferSize,x.duration])]}));await p.close();
}}finally{await b.close()}})().catch(e=>{console.error(e);process.exitCode=1})
