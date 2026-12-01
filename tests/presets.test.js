const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
const paths=['docs/index.html','luci/root/www/luci-static/resources/view/spooky-led/settings.js'];
const cores=paths.map(p=>fs.readFileSync(p,'utf8').split('// PRESETS CORE START')[1].split('// PRESETS CORE END')[0]);
assert.equal(cores[0],cores[1]);
const c=vm.createContext({});vm.runInContext(cores[0],c);const run=s=>vm.runInContext(s,c);
assert.equal(run('presetNames.length'),6);
assert.equal(run('presetNames.every(n=>Object.keys(presetParse(presetMake(builtinPresets[n]))).length>0)'),true);
assert.equal(run('presetMerge({BLUE_LED:"custom",DETECT_CPU:"0",INTERNET_TARGET:"9.9.9.9"},builtinPresets.Ghost).BLUE_LED'),"custom");
assert.equal(run('presetMerge({DETECT_CPU:"0"},builtinPresets.Cyberpunk).DETECT_CPU'),"0");
assert.equal(run('presetMerge({INTERNET_TARGET:"9.9.9.9"},builtinPresets.Minimal).INTERNET_TARGET'),"9.9.9.9");
for(const [key,value] of [['BLUE_LED','evil'],['MONITOR_MODE','standalone'],['DETECT_CPU','1'],['NORMAL_EFFECT','bad'],['FAST_ON_MS','0'],['CUSTOM_STEPS','1 100 0 0'],['__proto__','bad']]){
 const raw=JSON.stringify({format:'spooky-led-preset',version:1,settings:{[key]:value}});
 assert.throws(()=>run('presetParse('+JSON.stringify(raw)+')'));
}
assert.throws(()=>run('presetParse("not json")'));
assert.equal(run('Object.keys(presetParse(presetMake({NORMAL_COLOR:"blue",BLUE_LED:"x",DETECT_CPU:"1"}))).join()'),"NORMAL_COLOR");
for(const lang of ['en','ru','zh']){
 assert.equal(run('presetLore['+JSON.stringify(lang)+'].map(x=>x[0]).join()'),run('presetNames.join()'));
 assert.equal(run('presetLore['+JSON.stringify(lang)+'].every(x=>x.length===3&&x.every(Boolean))'),true);
}
console.log('Preset validation and preservation passed');
