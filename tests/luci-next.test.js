const fs=require('fs'),assert=require('assert'),cp=require('child_process');
const root='experiments/luci-next/root/',source=fs.readFileSync(root+'www/luci-static/resources/view/spooky-next/settings.js','utf8'),html=fs.readFileSync('docs/next.html','utf8');
const core=s=>s.split('// NEXT CORE START')[1].split('// NEXT CORE END')[0].trim();
assert.equal(core(source),core(html));
const acl=JSON.parse(fs.readFileSync(root+'usr/share/rpcd/acl.d/luci-app-spooky-next.json'));
assert.deepEqual(acl['luci-app-spooky-next'].read.ubus,{'spooky-next':['inventory','get']});assert.deepEqual(acl['luci-app-spooky-next'].write.ubus,{'spooky-next':['save','restore']});
const menu=JSON.parse(fs.readFileSync(root+'usr/share/luci/menu.d/luci-app-spooky-next.json'));
assert.equal(menu['admin/services/spooky-next'].action.path,'spooky-next/settings');
const plugin=root+'usr/libexec/rpcd/spooky-next';
assert.deepEqual(JSON.parse(cp.execFileSync('busybox',['ash',plugin,'list'])),{inventory:{},get:{},save:{settings:'',revision:''},restore:{revision:''}});
assert.throws(()=>cp.execFileSync('busybox',['ash',plugin,'call','service']));
class El{
 constructor(tag,attrs={},children=[]){this.tag=tag;this.attrs=attrs;this.children=Array.isArray(children)?children:[children];this.textContent=typeof children==='string'?children:'';this.value='';this.style={};this.events={};this.disabled=false;}
 appendChild(x){this.children.push(x);return x;}
 get firstChild(){return this.children[0];}
 removeChild(x){this.children.splice(this.children.indexOf(x),1);}
 addEventListener(k,f){this.events[k]=f;}
}
const E=(t,a,c)=>new El(t,a,c||[]);
let calls=[],revision='default',backup=false,fail=false;
const initial=Object.fromEntries(fs.readFileSync('experiments/controller-test.conf','utf8').split('\n').filter(l=>/^[A-Z_]+=/.test(l)).map(l=>{const i=l.indexOf('=');return[l.slice(0,i),l.slice(i+1).replace(/^'(.*)'$/,'$1')];}));
let stored={...initial},previous={...initial};
const response=()=>({ok:true,settings:{...stored},revision,backup});
const rpc={declare:opts=>{assert.equal(opts.object,'spooky-next');return (...args)=>{calls.push(opts.method);if(opts.method==='inventory')return Promise.resolve({ok:true,leds:['blue','yellow','red'].map(c=>({name:c+':status',max:'1',triggers:'[none] timer heartbeat pattern'})).concat([{name:'blue:power',max:'255',triggers:'[none] timer heartbeat pattern'}])});if(opts.method==='get')return Promise.resolve(response());if(fail)return Promise.resolve({ok:false,message:'test failure'});if(opts.method==='save'){assert.equal(args[1],revision);previous=stored;stored=JSON.parse(args[0]);}else if(opts.method==='restore'){assert.equal(args[0],revision);[stored,previous]=[previous,stored];}else throw Error('unexpected RPC');revision='rev'+calls.length;backup=true;return Promise.resolve(response());};}};
const view=new Function('view','rpc','E','navigator',source)({extend:x=>x},rpc,E,{});
(async()=>{const root=view.render(await view.load());
function all(){const out=[];function visit(n){if(!n||typeof n!=='object')return;out.push(n);n.children.forEach(visit);}visit(root);return out;}
const button=s=>all().find(n=>n.tag==='button'&&n.textContent===s);
const field=s=>all().find(n=>n.attrs['aria-label']===s);
const click=s=>{const b=button(s);assert(b&&!b.disabled);b.events.click();};
const change=(k,v)=>{const n=field(k);assert(n);n.value=v;n.events.change();};
assert(button('Crimson Ghost').disabled);
// A dimmable pair is allowed by Kernel, but explicit Sync requires binary LEDs.
change('BLUE_LED','blue:power');assert(!button('Save draft').disabled);
change('ENGINE','sync');assert(button('Save draft').disabled);assert(button('Copy config').disabled);assert.equal(field('Generated configuration').value,'');
change('ENGINE','kernel');assert(!button('Save draft').disabled);
click('Reset draft');
assert.equal(all().filter(n=>['input','select'].includes(n.tag)&&n.attrs['aria-label']!=='Preview profile').length,58);
click('Mi Router 4 · 3 LED');change('ENGINE','auto');click('Crimson Ghost');
assert(field('Generated configuration').value.includes("RED_LED='red:status'"));
assert(field('Generated configuration').value.includes("ERROR_COLOR='red'"));
click('AX3000T · 2 LED');assert(button('Copy config').disabled);assert.equal(field('Generated configuration').value,'');
click('Reset draft');assert(!button('Copy config').disabled);
change('ENGINE','sync');assert(button('Network Monitor').disabled);
assert.deepEqual(calls,['inventory','get']);
click('Mi Router 4 · 3 LED');change('ENGINE','auto');click('Crimson Ghost');
fail=true;await button('Save draft').events.click();assert.equal(stored.RED_LED,'');
fail=false;await button('Save draft').events.click();assert.equal(stored.RED_LED,'red:status');assert.equal(stored.ERROR_COLOR,'red');
await button('Restore previous').events.click();assert.equal(stored.RED_LED,'');assert.equal(stored.ERROR_COLOR,'orange');
assert.deepEqual(calls,['inventory','get','save','save','restore']);
console.log('PASS isolated LuCI draft, shared schema, narrow ACL and UI mock');
})().catch(e=>{console.error(e);process.exitCode=1;});
