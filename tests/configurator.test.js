const fs=require('node:fs');
const vm=require('node:vm');
const assert=require('node:assert/strict');
const html=fs.readFileSync('docs/index.html','utf8');
const js=html.split('<script>')[1].split('</script>')[0];
new vm.Script(js); // parse the entire browser script
const ctx=vm.createContext({});
vm.runInContext(js.split('// UI')[0],ctx);
const run=s=>vm.runInContext(s,ctx);
assert.equal(run('validate(defaults).length'),0);
assert.equal(run('buildConfig(defaults).includes("NORMAL_EFFECT=\\\'heartbeat\\\'")'),true);
assert.equal(run('validate({...defaults, BLUE_LED:"../bad"}).includes("BLUE_LED")'),true);
assert.equal(run('validate({...defaults, CUSTOM_STEPS:"1 10 0 0"}).includes("CUSTOM_STEPS")'),true);
assert.equal(run('validate({...defaults, NIGHT_START:"23:00"}).length > 0'),true);
assert.equal(run('sequence("breath", defaults, true).length'),10);
assert.equal(run('sequence("breath", defaults, false)'),null);
assert.equal(run('effects.every(e => sequence(e, defaults, true).length > 0)'),true);
assert.equal(run('validate({...defaults, MONITOR_MODE:"bad"}).includes("MONITOR_MODE")'),true);
assert.equal(run(`buildConfig({...defaults, MONITOR_MODE:"standalone"}).includes("MONITOR_MODE='standalone'")`),true);
assert.equal(run('validate({...defaults, INTERNET_TARGET:"999.1.1.1"}).includes("INTERNET_TARGET")'),true);
assert.equal(run('validate({...defaults, DETECT_CPU:"2"}).includes("DETECT_CPU")'),true);
const cfg=run('buildConfig(defaults)');
// Compare the complete exported key set with the actual shipping config.
assert.deepEqual(cfg.match(/^[A-Z_]+(?==)/gm).sort(),fs.readFileSync('spooky-led.conf','utf8').match(/^[A-Z_]+(?==)/gm).sort());
fs.writeFileSync('/tmp/spooky-led-generated.conf',cfg);
console.log('Configurator core tests passed');
