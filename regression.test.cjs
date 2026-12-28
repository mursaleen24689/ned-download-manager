const test=require('node:test'),assert=require('node:assert/strict'),fs=require('node:fs'),crypto=require('node:crypto'),path=require('node:path');
test('one stable Chromium identity and no external store registration',()=>{
 const manifest=require('./app_src/extension/manifest.json');
 const id=crypto.createHash('sha256').update(Buffer.from(manifest.key,'base64')).digest('hex').slice(0,32).replace(/./g,h=>String.fromCharCode(97+parseInt(h,16)));
 assert.equal(id,require('./app_src/desktop/extension-store.cjs').EXTENSION_ID);
 assert.doesNotMatch(fs.readFileSync('installer.nsi','utf8'),/update_url|DISPATCH/);
});
test('trial counts completions and reserves active slots',async t=>{
 const root=fs.mkdtempSync(path.join(require('os').tmpdir(),'ned-test-'));
 t.after(()=>fs.rmSync(root,{recursive:true,force:true}));
 const {createLicenseManager}=require('./app_src/desktop/license.cjs');
 const l=createLicenseManager(root);
 assert.equal(l.activate('incorrect').ok,false);
 assert.equal(l.canDownload(3),false);
 const {DownloadEngine}=await import('./app_src/core/engine.mjs');
 const engine=new DownloadEngine({dataDirectory:root,downloadDirectory:root,license:l});
 engine.settings.maxConcurrent=5;
 engine.downloads=Array.from({length:6},(_,id)=>({id,status:'queued'}));
 engine.run=async d=>{await Promise.resolve();if(!d.id)throw Error('failed');d.status='complete';engine.emit('complete',d)};
 engine.persist=async()=>{};
 engine.tick();
 assert.equal(engine.jobs.size,3);
 await new Promise(resolve=>setTimeout(resolve,80));
 assert.equal(engine.downloads.filter(d=>d.status==='complete').length,3);
 assert.equal(createLicenseManager(root).canDownload(),false);
});
test('the desktop, bridge and extension share NED policy',()=>{
 const read=f=>fs.readFileSync('app_src/'+f,'utf8');
 assert.match(read('desktop/main.cjs'),/new DownloadEngine\(\{ license,/);
 assert.match(read('core/bridge.mjs'),/!engine.license.isActivated/);
 assert.match(read('extension/background.js'),/com\.ned\.downloadmanager/);
 assert.match(read('desktop/browser-registration.cjs'),/com\.ned\.downloadmanager/);
 assert.equal(require('./app_src/desktop/extension-store.cjs').storeBrowser('Chrome'),false);
 assert.equal(require('./app_src/extension/manifest.json').version,require('./app_src/package.json').version);
 assert.equal(read('desktop/profile.json'),read('integration/profile.json'));
 assert.match(fs.readFileSync('app-update.yml','utf8'),/repo: ned-download-manager/);
});
