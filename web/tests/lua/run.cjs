// Runs the resource's Lua against a mocked game, and feeds its messages to the page's own code.
const {LuaFactory}=require('wasmoon');const fs=require('fs');const root=require('path').resolve(__dirname,'../../..').replaceAll('\\','/')+'/';
(async()=>{
const f=new LuaFactory();
const files=['shared/config','shared/framework','shared/bridge/init','shared/bridge/client/esx','shared/bridge/client/qb','shared/bridge/client/standalone','shared/bridge/server/esx','shared/bridge/server/qb','shared/bridge/server/standalone','client/nui','client/player','client/vehicle','client/minimap','client/marker','client/signals','client/init','server/init'];
// Like ox_lib's require: a.lua, then a/init.lua. The client only has what the manifest lists.
const listed=[...fs.readFileSync(root+'fxmanifest.lua','utf8').match(/files \{([^}]*)\}/)[1].matchAll(/'([^']+)'/g)].map(m=>new RegExp('^'+m[1].replace(/\./g,'\\.').replace(/\*/g,'[^/]*')+'$'));
const src=(n,client)=>{const p=[n+'.lua',n+'/init.lua'].find(p=>fs.existsSync(root+p));if(client&&!listed.some(r=>r.test(p)))throw Error(p+' is not in files');return fs.readFileSync(root+p,'utf8')};
// layout through the real page maths
const L=await import('file:///'+root+'web/src/lib/logic.ts');
const mk=async()=>{const lua=await f.createEngine();lua.global.set('readfile',(n,client)=>src(n,client));lua.global.set('out',s=>console.log(s));await lua.doString(fs.readFileSync(__dirname+'/mock.lua','utf8'));return lua};
let lua=await mk();
for(const n of files){const r=await lua.doString(`local ok,e=load(readfile('${n}'),'@${n}') return ok and 'ok' or e`);if(r!=='ok')throw Error(r)}console.log('parse ok',files.length);
const test=n=>fs.readFileSync(__dirname+'/'+n+'.lua','utf8');
await lua.doString(test('natives'));await lua.doString(test('client_test'));
const sent=JSON.parse(await lua.doString('return dumpSent()'));
for(const fw of ['qbcore','qbcore old','qbox','standalone']){const l=await mk();await l.doString(`FW='${fw}'`);await l.doString(test('natives'));await l.doString(test('framework_test'));sent.push(...JSON.parse(await l.doString('return dumpSent()')));
const v=await mk();await v.doString(`FW='${fw}'`);await v.doString(test('framework_server_test'))}
// every message must be accepted by the page, and every field known to it
const st=fs.readFileSync(root+'web/src/lib/state.svelte.ts','utf8').replaceAll('\r\n','\n');
let bad=0;const body=st.slice(st.indexOf('$state(')+7,st.indexOf('\n})\n')+2).replace(/\/\*[\s\S]*?\*\//g,'').replace(/ as Rect/,'').replace(/ as Record<[^>]*>/g,'').replace(/ as \{[^}]*\}\[\]/,'');
const state=eval('('+body+')');const shape=JSON.parse(JSON.stringify(state));
for(const m of sent){if(!L.applyMessage(state,m)){bad++;console.log('REJECTED',JSON.stringify(m))}
 if(!Array.isArray(m.data)&&typeof m.data=='object')for(const k in m.data){if(!(k in shape[m.action])){bad++;console.log('UNKNOWN FIELD',m.action,k)}else if(typeof m.data[k]!==typeof shape[m.action][k]&&!(m.data[k]===false&&/status|money/.test(m.action))){bad++;console.log('TYPE',m.action,k,m.data[k])}}}
console.log('messages',sent.length,'bad',bad);
const lays=JSON.parse(await lua.doString('return layouts()'));
for(const l of lays){const H=l.sh,px=H/1080,m=L.mapLayout(l.rect,l.circular,8,px);const k=m.k;const right=m.x+m.w;
 const bottomBlock=l.circular?m.y+m.h+44*k:m.y+m.h+(l.attach?0:8)*k+64*k;const leftBlock=l.circular?m.x-44*k:m.x;
 const off=l.rect.left-l.compLeft
 if(Math.abs(leftBlock-20)>.1||Math.abs(1080-bottomBlock-20)>.1||off<-.1||off>30*px){bad++;console.log('LAYOUT',l,leftBlock,1080-bottomBlock)}}
console.log('layouts',lays.length);
lua=await mk();await lua.doString(fs.readFileSync(__dirname+'/server_test.lua','utf8'));
process.exit(bad?1:0)})().catch(e=>{console.error('FAIL',e.message);process.exit(1)});
