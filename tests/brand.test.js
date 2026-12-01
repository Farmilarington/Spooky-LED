const fs=require('node:fs'),assert=require('node:assert/strict');
const h=fs.readFileSync('docs/index.html','utf8'),v=fs.readFileSync('luci/root/www/luci-static/resources/view/spooky-led/settings.js','utf8');
const core=s=>s.split('// BRAND ASSETS START')[1].split('// BRAND ASSETS END')[0];
assert.equal(core(h),core(v));
const a=new Function(core(h)+'\nreturn {brandMark,brandIcons,brandUri};')();
assert.equal(a.brandMark,fs.readFileSync('assets/logo.svg','utf8').trim());
for(const [name,slug] of Object.entries({"Heartbeat":"heartbeat","Ghost":"ghost","Stealth":"stealth","Cyberpunk":"cyberpunk","Minimal":"minimal","Network Monitor":"network-monitor"})){
 const s=fs.readFileSync('assets/presets/'+slug+'.svg','utf8').trim();
 assert.equal(a.brandIcons[name],s);assert.ok(a.brandUri(s).startsWith('data:image/svg+xml'));
 assert.ok(!/<script|<foreignObject|https?:\/\/(?!www\.w3\.org\/2000\/svg)/i.test(s));
}
console.log('Brand assets match both interfaces');
