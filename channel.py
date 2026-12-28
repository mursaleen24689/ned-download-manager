"""Resolve the release by repository ID and pin the exact tree for both jobs."""
import io,json,sys,os,zipfile,subprocess,urllib.request,shutil,re,time
from pathlib import Path
from tempfile import TemporaryDirectory
def get(url):
    for n in range(3):
        try:
            req=urllib.request.Request(url,headers={'User-Agent':'ned-release-monitor'})
            with urllib.request.urlopen(req,timeout=90) as r:return r.read()
        except OSError:
            if n==2:raise
            time.sleep(3*(n+1))
def semver(s):
    if not re.fullmatch(r'\d{1,4}\.\d{1,4}\.\d{1,4}',s):raise ValueError('Invalid stable version')
    return tuple(map(int,s.split('.')))
state=json.loads(Path('channel.json').read_text())
api='https://api.github.com/repositories/'+str(state['repositoryId'])
def emit(**kwargs):
    with open(os.getenv('GITHUB_OUTPUT',os.devnull),'a',encoding='utf8') as f:
        for k,v in kwargs.items():print(k+'='+v,file=f)
if sys.argv[1]=='plan':
    latest=json.loads(get(api+'/releases/latest'))
    tag=latest['tag_name']
    base=tag.removeprefix('v')
    live=json.loads(get('https://api.github.com/repos/mursaleen24689/ned-download-manager/releases/latest'))['tag_name'].removeprefix('v')
    version=state['version']
    if semver(base)<semver(state['base']):raise SystemExit('Refusing source downgrade')
    if semver(live)>semver(version):raise SystemExit('Release is ahead of source')
    changed=semver(base)>semver(state['base'])
    if changed:
        a,b,c=semver(version)
        version=f'{a}.{b}.{c+1}'
    sha=json.loads(get(api+'/commits/'+tag))['sha']
    if not re.fullmatch('[0-9a-f]{40}',sha):raise ValueError('Invalid release commit')
    if not changed and sha!=state['commit']:raise SystemExit('A previously processed tag changed')
    publish=changed or semver(live)<semver(version)
    print(f'Source {base} • NED {version} • published {live} • new release {publish}')
    emit(version=version,commit=sha,base=base,publish=str(publish).lower(),build=str(publish or os.getenv('GITHUB_EVENT_NAME')=='workflow_dispatch').lower())
else:
    sha,base,version=sys.argv[2:]
    if not re.fullmatch('[0-9a-f]{40}',sha):raise ValueError('Commit ID')
    semver(base);semver(version)
    with TemporaryDirectory() as tmp:
        with zipfile.ZipFile(io.BytesIO(get(api+'/zipball/'+sha))) as z:
            if sum(i.file_size for i in z.infolist())>150000000:raise ValueError('Oversized source')
            z.extractall(tmp)
        root,=Path(tmp).iterdir()
        if json.loads((root/'package.json').read_text())['version']!=base:raise ValueError('Wrong source version')
        if json.loads((root/'package.json').read_text())['name']!=json.loads(get(api))['name']:raise ValueError('Profile name changed')
        subprocess.run([sys.executable,'sync.py',str(root),version,sha],check=True)

