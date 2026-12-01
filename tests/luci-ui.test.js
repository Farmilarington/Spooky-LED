const fs=require('node:fs'),assert=require('node:assert/strict');
async function exercise(source,conf,lang){
 class El{
  constructor(tag,attrs={},children=[]){this.tag=tag;this.attrs=attrs;this.children=children;this.value=attrs.value||'';this.textContent='';this.style={};this.events={};this.disabled=false;}
  appendChild(x){this.children.push(x);return x;}
  get firstChild(){return this.children[0];}
  removeChild(x){this.children.splice(this.children.indexOf(x),1);}
  setAttribute(k,v){this.attrs[k]=v;}
  addEventListener(k,f){this.events[k]=f;}
 }
 const E=(t,a,c)=>new El(t,a,c||[]);
 let stored={...conf},running=false,failSave=false,failRestart=false,calls=[];
 const response=()=>({ok:true,settings:{...stored},running,enabled:false,suggestion:'BLUE_LED=blue:status\nORANGE_LED=yellow:status',diagnostics:'mock',leds:['blue:status','yellow:status','green:status'].map(name=>({name,max:'1',triggers:'[none] timer heartbeat pattern netdev'}))});
 const rpc={declare:({method})=>(...args)=>{calls.push([method,...args]);if(method==='get')return Promise.resolve(response());if(method==='save'){if(failSave)return Promise.resolve({ok:false,message:'test save failed'});stored=JSON.parse(args[0]);return Promise.resolve({ok:true,message:'saved'});}if(method==='service'){if(failRestart)return Promise.resolve({ok:false,message:'test restart failed'});running=args[0]!=='stop';return Promise.resolve({ok:true,message:'service'});}return Promise.resolve({ok:true,message:'preview'});}};
 const view=new Function('view','rpc','E','document','navigator',source)({extend:x=>x},rpc,E,{documentElement:{lang}},{language:lang});
 const root=view.render(await view.load());
 const all=()=>{const out=[];function visit(n){if(!n||typeof n!=='object')return;out.push(n);n.children.forEach(visit);}visit(root);return out;};
 const button=(s)=>all().find(n=>n.tag==='button'&&n.textContent.startsWith(s));
 const field=(s)=>all().find(n=>n.attrs['aria-label']===s);
 const click=async(b)=>{assert.ok(b);assert.equal(Boolean(b.disabled),false);b.events.click();for(let i=0;i<50;i++)await Promise.resolve();};
 const names={ru:['Сохранить и перезапустить','Только сохранить','Отменить правки'],en:['Save and restart','Save only','Discard edits'],zh:['保存并重启','仅保存','撤销修改']}[lang];
 assert.equal(all().filter(n=>n.attrs['aria-label']&&['input','select'].includes(n.tag)).length,56);
 assert.equal(all().filter(n=>n.tag==='button'&&n.attrs['aria-pressed']!==undefined).length,6);
 await click(button('Cyberpunk'));
 assert.equal(stored.NORMAL_EFFECT,'heartbeat');assert.equal(calls.filter(x=>x[0]==='save').length,0);
 const mode=field('MONITOR_MODE');mode.value='standalone';mode.events.change();
 const first=field('BLUE_LED');first.value='green:status';first.events.change();
 await click(button(names[0]));assert.equal(stored.NORMAL_EFFECT,'custom');assert.equal(stored.BLUE_LED,'green:status');assert.equal(stored.MONITOR_MODE,'standalone');assert.equal(running,true);
 const lastCalls=calls.filter(x=>x[0]==='save'||x[0]==='service');assert.equal(lastCalls[0][0],'save');assert.deepEqual(lastCalls[1],['service','restart']);
 const second=field('ORANGE_LED');second.value='green:status';second.events.change();assert.equal(button(names[0]).disabled,true);
 await click(button(names[2]));assert.equal(second.value,'yellow:status');assert.equal(Boolean(button(names[0]).disabled),false);
 await click(button('Ghost'));failSave=true;const restarts=calls.filter(x=>x[0]==='service').length;
 await click(button(names[0]));assert.equal(calls.filter(x=>x[0]==='service').length,restarts);assert.equal(stored.NORMAL_EFFECT,'custom');
 failSave=false;failRestart=true;await click(button(names[0]));assert.equal(stored.NORMAL_EFFECT,'breath');assert.equal(button(names[2]).disabled,true);
 failRestart=false;await click(button('Minimal'));const count=calls.filter(x=>x[0]==='service').length;await click(button(names[1]));assert.equal(stored.NORMAL_EFFECT,'steady');assert.equal(calls.filter(x=>x[0]==='service').length,count);
}
const source=fs.readFileSync('luci/root/www/luci-static/resources/view/spooky-led/settings.js','utf8');
const conf=Object.fromEntries(fs.readFileSync('spooky-led.conf','utf8').split('\n').filter(l=>/^[A-Z_]+=/.test(l)).map(l=>{const i=l.indexOf('=');return[l.slice(0,i),l.slice(i+1).replace(/^'(.*)'$/,'$1')];}));
(async()=>{for(const lang of ['en','ru','zh'])await exercise(source,conf,lang);console.log('LuCI simple view tests passed');})().catch(e=>{console.error(e);process.exitCode=1;});
