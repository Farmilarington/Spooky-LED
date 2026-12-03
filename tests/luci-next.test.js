const fs=require('fs'),assert=require('assert'),cp=require('child_process');
const root='experiments/luci-next/root/',source=fs.readFileSync(root+'www/luci-static/resources/view/spooky-next/settings.js','utf8'),html=fs.readFileSync('docs/next.html','utf8');
const core=s=>s.split('// NEXT CORE START')[1].split('// NEXT CORE END')[0].trim();
assert.equal(core(source),core(html));
const acl=JSON.parse(fs.readFileSync(root+'usr/share/rpcd/acl.d/luci-app-spooky-next.json'));
assert.deepEqual(acl['luci-app-spooky-next'].read.ubus,{'spooky-next':['inventory']});assert(!acl['luci-app-spooky-next'].write);
const menu=JSON.parse(fs.readFileSync(root+'usr/share/luci/menu.d/luci-app-spooky-next.json'));
assert.equal(menu['admin/services/spooky-next'].action.path,'spooky-next/settings');
const plugin=root+'usr/libexec/rpcd/spooky-next';
assert.deepEqual(JSON.parse(cp.execFileSync('busybox',['ash',plugin,'list'])),{inventory:{}});
assert.throws(()=>cp.execFileSync('busybox',['ash',plugin,'call','save']));
class El{
 constructor(tag,attrs={},children=[]){this.tag=tag;this.attrs=attrs;this.children=Array.isArray(children)?children:[children];this.textContent=typeof children==='string'?children:'';this.value='';this.style={};this.events={};this.disabled=false;}
 appendChild(x){this.children.push(x);return x;}
 get firstChild(){return this.children[0];}
 removeChild(x){this.children.splice(this.children.indexOf(x),1);}
 addEventListener(k,f){this.events[k]=f;}
}
const E=(t,a,c)=>new El(t,a,c||[]);
let calls=[];const rpc={declare:opts=>{assert.equal(opts.object,'spooky-next');assert.equal(opts.method,'inventory');return ()=>{calls.push(opts.method);return Promise.resolve({ok:true,leds:['blue','yellow','red'].map(c=>({name:c+':status',max:'1',triggers:'[none] timer heartbeat pattern'}))});};}};
const view=new Function('view','rpc','E','navigator',source)({extend:x=>x},rpc,E,{});
(async()=>{const root=view.render(await view.load());
function all(){const out=[];function visit(n){if(!n||typeof n!=='object')return;out.push(n);n.children.forEach(visit);}visit(root);return out;}
const button=s=>all().find(n=>n.tag==='button'&&n.textContent===s);
const field=s=>all().find(n=>n.attrs['aria-label']===s);
const click=s=>{const b=button(s);assert(b&&!b.disabled);b.events.click();};
const change=(k,v)=>{const n=field(k);assert(n);n.value=v;n.events.change();};
assert(button('Crimson Ghost').disabled);
assert.equal(all().filter(n=>['input','select'].includes(n.tag)&&n.attrs['aria-label']!=='Preview profile').length,58);
click('Mi Router 4 · 3 LED');change('ENGINE','auto');click('Crimson Ghost');
assert(field('Generated configuration').value.includes("RED_LED='red:status'"));
assert(field('Generated configuration').value.includes("ERROR_COLOR='red'"));
click('AX3000T · 2 LED');assert(button('Copy config').disabled);assert.equal(field('Generated configuration').value,'');
click('Reset draft');assert(!button('Copy config').disabled);
change('ENGINE','sync');assert(button('Network Monitor').disabled);
assert.deepEqual(calls,['inventory']);
console.log('PASS isolated LuCI draft, shared schema, inventory-only ACL and UI mock');
})().catch(e=>{console.error(e);process.exitCode=1;});
