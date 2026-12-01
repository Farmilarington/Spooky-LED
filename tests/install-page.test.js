const fs=require('node:fs'),assert=require('node:assert/strict');
const html=fs.readFileSync('docs/install.html','utf8'),js=html.split('<script>')[1].split('</script>')[0];
new Function(js);
const c=new Function(js.split('// UI')[0]+'\nreturn {selection,selectLanguage,downloads,words};')();
assert.equal(c.selectLanguage('ru-RU'),'ru');assert.equal(c.selectLanguage('__proto__'),'en');assert.equal(c.selection('bad',0),null);
for(const k of ['ipk','apk']){
 const s=c.selection(k,0);assert.ok(s.url.includes('/artifacts/'));assert.equal(s.files.length,2);
 assert.equal(c.selection(k,Date.parse('2027-01-01')).url,null);
}
assert.ok(c.selection('source',Date.parse('2027-01-01')).url.endsWith('.zip'));
assert.ok(c.selection('apk',0).command.includes('sha256sum -c SHA256SUMS'));
assert.ok(c.selection('apk',0).command.includes('apk add --allow-untrusted'));
for(const lang of ['en','ru','zh']){assert.equal(c.words[lang].choices.length,3);assert.equal(c.words[lang].apk.length,3);}
const index=fs.readFileSync('docs/index.html','utf8');assert.ok(index.includes('install.html?lang='));
for(const p of ['README.md','README.ru.md','README.zh-CN.md']){const s=fs.readFileSync(p,'utf8');assert.ok(s.includes(c.downloads.ipk.url)&&s.includes(c.downloads.apk.url)&&s.includes(c.downloads.source.url)&&s.includes('install.html?lang='));}
console.log('Download page selection, expiry and link consistency passed');
