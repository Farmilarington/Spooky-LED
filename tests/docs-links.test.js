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
 assert.ok(s.includes('4c80c5f7fce99e14c961c43cdf4a83f2b90ded6140e6ff1b32704517e31b478b'));
 assert.ok(s.includes('sha256sum -c SHA256SUMS'));
}
console.log('Documentation links and package examples verified');
