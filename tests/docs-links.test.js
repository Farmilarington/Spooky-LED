const fs=require('node:fs'),path=require('node:path'),assert=require('node:assert/strict');
const docs=['README.md','README.ru.md','README.zh-CN.md','guides/START.en.md','guides/START.ru.md','guides/START.zh-CN.md','guides/REFERENCE.en.md','guides/REFERENCE.ru.md','guides/REFERENCE.zh-CN.md'];
for(const p of docs){
 const s=fs.readFileSync(p,'utf8');
 for(const m of s.matchAll(/\]\(([^)]+)\)/g)){
  const link=m[1];if(/^(https?:|#)/.test(link))continue;
  const [file,anchor]=link.split('#');if(!file)continue;
  const target=path.resolve(path.dirname(p),file);
  assert.ok(fs.existsSync(target),p+': missing '+link);
  if(anchor&&target.includes('/guides/START.'))assert.ok(fs.readFileSync(target,'utf8').includes('id="'+anchor+'"'),p+': missing '+anchor);
 }
}
for(const p of docs.filter(p=>p.includes('/START.'))){
 const s=fs.readFileSync(p,'utf8');
 for(const f of ["spooky-led_0.7.0-r1_all.ipk","luci-app-spooky-led_0.7.0-r1_all.ipk","spooky-led-0.7.0-r1.apk","luci-app-spooky-led-0.7.0-r1.apk"])assert.ok(s.includes(f),p+': missing '+f);
 assert.ok(s.includes('af439d1310ae9e329795e66fc7ee8767246a58e24a7c009c0b7e9891a3138606'));
 assert.ok(s.includes('sha256sum -c SHA256SUMS'));
}
console.log('Documentation links and package examples verified');
