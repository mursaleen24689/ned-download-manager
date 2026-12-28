"""Import compatible stable releases. Never execute the input project's build scripts."""
from pathlib import Path
import sys, json, re
src=Path(sys.argv[1])
dst=Path("app_src")
metadata=json.loads((src/"package.json").read_text(encoding="utf8"))
package=json.loads((dst/"package.json").read_text(encoding="utf8"))
version=sys.argv[2]
def require(ok,msg):
    if not ok: raise SystemExit(msg)
require(re.fullmatch(r"\d+\.\d+\.\d+",version),"Invalid version")

require(metadata['dependencies']==package['dependencies'],"Dependency changes require a new tested runtime")
require(metadata["license"]=="MIT" and (src/"LICENSE").read_text()==(dst/"LICENSE").read_text(),"License change")
def read(p): return p.read_text(encoding='utf-8-sig')
def write(p,s):
    p.parent.mkdir(exist_ok=True,parents=True)
    p.write_text(s,encoding='utf8',newline='\n')
def change(s,old,new):
    # Exact anchor first, then tolerate changes in indentation or line breaks.
    if s.count(old)==1:return s.replace(old,new)
    pat=r'\s+'.join(map(re.escape,old.split()))
    matches=list(re.finditer(pat,s))
    require(len(matches)==1,'Incompatible source near '+old[:65])
    m=matches[0]
    return s[:m.start()]+new+s[m.end():]
brand=metadata['build']['productName']
slug=metadata['name']
short=brand.split()[0]
oldrepo=metadata['repository']['url'].removesuffix('.git')
def rename(s):
    for a,b in [(oldrepo,package['repository']['url'].removesuffix('.git')),(metadata['build']['publish'][0]['owner'],'mursaleen24689'),
                ('com.'+brand.lower().replace(' ','.'),'com.ned.downloadmanager'),
                (brand,'NED Download Manager'),(slug,'ned-download-manager'),(short,'NED'),(short.lower(),'ned')]:
        s=s.replace(a,b)
    return s
require(re.fullmatch(r'[a-z][a-z0-9-]+',slug),'Unexpected profile name')
for directory in ['desktop','integration']:
    write(dst/directory/'profile.json',json.dumps({'directory':'.'+slug}))
identity=json.loads(read(dst/'extension/manifest.json'))['key']
current=read(dst/'desktop/main.cjs')
help_line=next(x for x in current.splitlines() if "label: 'Help', submenu:" in x)
content={}
for folder in ['desktop','core','integration','renderer','extension','tests']:
    for file in sorted((src/folder).rglob('*')):
        require(not file.is_symlink(),'Unexpected symbolic link')
        if not file.is_file(): continue
        key=file.relative_to(src).as_posix()
        if key.startswith('tests/fixtures/'):continue
        if key in ['desktop/extension-store.cjs','tests/installer-arguments.test.mjs'] or key.startswith('extension/icons/'):continue
        if folder=='integration' and file.name not in ('native-host.cjs','NativeHostLauncher.cs') and not file.name.endswith('.test.cjs'):continue
        require(not file.name.startswith(('license','issuer-')),'Reserved name')
        require(file.suffix in ['.js','.cjs','.mjs','.css','.html','.json','.cs','.txt','.xml','.m3u8','.mpd','.md'], 'Unknown resource '+key)
        s=rename(read(file))
        if key in ['desktop/main.cjs','integration/native-host.cjs','integration/native-host.test.cjs']:
            # Preserve the existing on-disk data location across upgrades.
            s=s.replace("'.ned-download-manager'", "require('./profile.json').directory")
        if key=='desktop/main.cjs':
            s=s.replace("else return engine.action(id, action);","else if (['resume','start','retry'].includes(action) && !license.canDownload()) { activate(); throw Error('Activate to resume.'); } else return engine.action(id, action);")
            s=change(s,'engine = await new DownloadEngine({',"""const license = require('./license.cjs').createLicenseManager(sharedDataDirectory);
      const { openLicenseWindow, registerLicenseIpc } = require('./license-window.cjs');
      const activate = () => openLicenseWindow({ parent:window, iconPath:appIconPath, license });
      engine = await new DownloadEngine({ license,""")
            s=change(s,'const inspectedBrowsers =',"""if (!license.isActivated()) return;
          if (!connectBrowsers.prepared) {
            const registration = require('./browser-registration.cjs');
            const { EXTENSION_ID } = require('./extension-store.cjs');
            for (const browser of ['Chrome','Edge','Brave']) {
              if (await browserSetup.findBrowserExecutable(browser))
                await registration.registerBrowser({browser,extensionId:EXTENSION_ID},{dataDirectory:sharedDataDirectory,integrationRoot});
            }
            connectBrowsers.prepared=true;
          }
          const inspectedBrowsers =""")
            s=change(s,'const openIntegrationWindow = async () => {',"""registerLicenseIpc(license, () => { engine.tick(); void connectBrowsers(); });
      const openIntegrationWindow = async () => {
        if (!license.isActivated()) { activate(); return; }""")
            s=change(s,'add: data => engine.add(data),',"""add: data => {
          if (!license.canDownload()) { activate(); throw Error('Three downloads completed. Activate to continue.'); }
          return engine.add(data);
        },""")
            s=change(s,"return handler(data,", """if (['registerBrowser','browserSetup'].includes(name) && !license.isActivated()) throw Error('Activate browser integration in Help first.');
        return handler(data,""")
            s=change(s,next(x for x in s.splitlines() if "label: 'Help', submenu:" in x),help_line)
            s=s.replace('engine.settings.startWithWindows !== false','engine.settings.startWithWindows === true')
        if key=='tests/engine.test.mjs':
            s=s.replace('Windows startup is enabled by default','Windows startup is disabled by default')
            s=s.replace('assert.equal(f.engine.settings.startWithWindows, true);','assert.equal(f.engine.settings.startWithWindows, false);',1)
            s=s.replace('await f.engine.updateSettings({ startWithWindows: false });\n  assert.equal(f.engine.settings.startWithWindows, false);','await f.engine.updateSettings({ startWithWindows: true });\n  assert.equal(f.engine.settings.startWithWindows, true);')
        if key=='desktop/updater.cjs':
            s=change(s,'const recurring = setInterval', '''const first = setTimeout(() => check(), 30000);
    first.unref?.();
    const recurring = setInterval''')
            s=s.replace('return () => clearInterval(recurring);','return () => { clearTimeout(first); clearInterval(recurring); };')
        if key=='desktop/browser-registration.cjs':
            s=change(s,"manifestName=browser==='Opera'?'Chrome':browser","manifestName='NED-'+(browser==='Opera'?'Chrome':browser)")
        if key=='desktop/browser-registration.cjs':
            s=change(s,'''                ids.add(id); matchedProfiles.add(profile.name);
              }
              continue;''','''                ids.add(id); matchedProfiles.add(profile.name);
                continue;
              }
              // Unpacked Chrome entries can contain just location and an absolute path.
              // Fall through to validate the actual folder, never a disabled or removed entry.
              if (inspected.state !== 'missing' || entry?.location !== 4) continue;''')
        if key=='extension/content.js':
            s=change(s,'      const style=getComputedStyle(node);','''      // YouTube scrolls inside its app shell. Its zero-height body does not clip the player.
      if (node === document.body && /(^|[.])youtube[.]com$/.test(location.hostname)) break;
      const style=getComputedStyle(node);''')
            s=change(s,'records.delete(record); continue;', 'records.delete(record); seen.delete(record.video); continue;')
            s=change(s,'const above = !minimal &&', '''const inPlayer = /(^|[.])youtube[.]com$/.test(location.hostname) && record.video.closest?.('#movie_player');
      const above = !inPlayer && !minimal &&''')
            s=change(s,"document.addEventListener('yt-navigate-finish',position,", '''document.addEventListener('yt-navigate-finish',()=>{
    for (const record of records) record.clips=undefined;
    scan();
    schedulePosition();
  },''')
        if key in ['extension/lifecycle.test.cjs','integration/browser-registration.test.cjs']:
            # Keep the local regression tests when regenerating managed upstream files.
            marker='// NED browser regressions'
            tests=read(dst/key).split(marker,1)
            require(len(tests)==2,'Missing NED browser test coverage')
            s=s.rstrip()+'\n\n'+marker+tests[1]
        if key=='core/engine.mjs':
            s=change(s,'downloadDirectory, tickMs = 500','downloadDirectory, license, tickMs = 500')
            s=change(s,'    super();',"""    super();
    this.license=license;
    if (license) this.on('complete', () => license.recordDownload());""")
            s=change(s,'this.jobs.size < this.settings.maxConcurrent) {',"""this.jobs.size < this.settings.maxConcurrent) {
        if (this.license && !this.license.canDownload(this.jobs.size)) continue;""")
            s=s.replace('startWithWindows: true','startWithWindows: false')
            require("this.emit('complete'," in s,'Download completion API changed')
        if key=='core/bridge.mjs':
            s=change(s,"if (req.method !== 'POST'", """if(engine.license && !engine.license.isActivated()) return answer(403,{error:'Activate NED Download Manager in Help to use browser integration.'});
    if (req.method !== 'POST'""")
        if key=='renderer/app.js':
            s=s.replace('Reinstall it from the official store to reconnect.', 'Load the included folder using the steps below.').replace('If you just installed the app, fully close and reopen this browser to see its extension approval prompt.', 'Disable any older integration before loading this folder.')
        if key in ['extension/manifest.json','extension/manifest.firefox.json']:
            m=json.loads(s)
            m['version']=version
            if key=='extension/manifest.json':m['key']=identity
            s=json.dumps(m,indent=2)+'\n'
        require('dnolinbkicmedadaigcedkmndcpahmml' not in s,'Unexpected store reference')
        content[key]=s
for key in ('desktop/main.cjs','core/bridge.mjs','core/engine.mjs','extension/manifest.json','extension/background.js','desktop/browser-registration.cjs','integration/native-host.cjs'):
    require(key in content,'Missing '+key)
for key in ['desktop/browser-registration.cjs','extension/background.js']:
    require('com.ned.downloadmanager' in content[key],'Native identity changed')
previous=Path('managed-files.json')
if previous.exists():
    removed=set(json.loads(read(previous)))-set(content)
    require(not removed,'Source files moved or removed: '+str(removed))
for key,s in content.items():
    require(not any(x.startswith('.') or ':' in x for x in Path(key).parts),'Invalid source path')
    write(dst/key,s)
write(previous,json.dumps(sorted(content),indent=2)+'\n')
package.update(version=version,author='NED Download Manager contributors')
write(dst/'package.json',json.dumps(package,indent=2)+'\n')
write(Path('channel.json'),json.dumps({'repositoryId':1432452126,'base':metadata['version'],'version':version,'commit':sys.argv[3]},indent=2)+'\n')
write(dst/'THIRD-PARTY.md',rename(read(src/'THIRD-PARTY.md')))
print('Prepared',len(content),'files for NED',version)

