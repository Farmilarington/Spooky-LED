const fs=require('node:fs');
function exerciseConfigurator(html) {
    // Minimal DOM adapter for interaction regression tests, not a browser renderer.
    class El {
        constructor(tag='div'){this.tagName=tag;this.children=[];this.attrs={};this.style={};this.value='';this.textContent='';this.checked=false;this.open=false;this.classList={toggle(){}};this.events={};}
        append(...nodes){this.children.push(...nodes);}
        replaceChildren(...nodes){this.children=nodes;}
        setAttribute(k,v){this.attrs[k]=String(v);}
        addEventListener(k,f){this.events[k]=f;}
    }
    const ids=Object.fromEntries([...html.matchAll(/\bid="([^"]+)"/g)].map(m=>[m[1],new El()]));
    ids.binary.checked=true;
    const doc={getElementById:k=>{if(!ids[k])throw Error('Missing element: '+k);return ids[k];},createElement:t=>new El(t),documentElement:{},body:new El()};
    const js=html.split('<script>')[1].split('</script>')[0];
    const state=new Function('document','navigator','matchMedia','performance','requestAnimationFrame',js+'\nreturn {read:()=>({...values}),controls:()=>controls,selected:()=>selected,page:()=>page,model:()=>model,validate,buildConfig};')(doc,{language:'ru-RU'},()=>({matches:true}),{now:()=>0},()=>{});
    const check=(v,m)=>{if(!v)throw Error(m);};
    check(state.read().MONITOR_MODE==='standalone','safe new browser default');
    check(Object.keys(state.controls()).length===56,'all fields available');
    check(ids.presetCards.children.length===6,'six style cards');
    check(ids.basic.children.length===3,'simple setup');
    check(ids.expert.open===false,'advanced initially collapsed');
    check(ids.lang.value==='ru','language auto-selection');
    check(state.page()===0&&ids.routerPage.hidden&&ids.downloadPage.hidden,'one page at a time');
    check(ids.download.disabled===true,'choose hardware before download');
    ids.styleNext.onclick();check(state.page()===1&&!ids.routerPage.hidden,'router step');
    ids.modelCards.children[1].onclick();check(state.model()==='other'&&state.read().BLUE_LED===''&&ids.routerNext.disabled,'other router requires names');
    const orange=state.controls().ORANGE_LED;orange.value='custom:amber:status';orange.events.input();
    const led=state.controls().BLUE_LED;led.value='custom:blue:status';led.events.input();
    const mode=state.controls().MONITOR_MODE;mode.value='zms';mode.events.input();
    ids.routerBack.onclick();ids.presetCards.children[3].onclick();
    check(state.read().NORMAL_EFFECT==='custom','Cyberpunk applied');
    check(state.read().BLUE_LED==='custom:blue:status'&&state.read().MONITOR_MODE==='zms','preserve hardware and mode');
    check(state.selected()==='NORMAL','preview reset to normal');
    ids.lang.value='zh';ids.lang.onchange();
    check(state.read().NORMAL_EFFECT==='custom','language preserves config');
    ids.presetJson.value='{"format":"spooky-led-preset","version":1,"settings":{"MONITOR_MODE":"standalone"}}';
    ids.presetImport.onclick();
    check(state.read().MONITOR_MODE==='zms','invalid import rejected');
    const timer=state.controls().FAST_ON_MS;timer.value='0';timer.events.input();
    check(ids.download.disabled===true&&ids.expert.open===true,'invalid advanced settings block export');
    timer.value='200';timer.events.input();ids.styleNext.onclick();ids.routerNext.onclick();check(state.page()===2&&!ids.downloadPage.hidden&&!ids.download.disabled,'download step after valid setup');
    ids.reset.onclick();
    check(state.read().MONITOR_MODE==='standalone'&&ids.download.disabled===true&&state.page()===0,'reset requires hardware selection');
    ids.styleNext.onclick();ids.modelCards.children[0].onclick();check(!ids.routerNext.disabled&&state.read().BLUE_LED==='blue:status','AX3000T defaults');
    check(state.validate(state.read()).length===0,'valid complete config');
    return 'Configurator interaction tests passed';
}
console.log(exerciseConfigurator(fs.readFileSync('docs/index.html','utf8')));
