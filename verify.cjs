const fs=require('fs'),path=require('path'),assert=require('assert/strict'),crypto=require('crypto');
const packed=path.resolve(process.argv[2]),installed=path.resolve(process.argv[3]);
function equal(a,b){assert.ok(fs.readFileSync(a).equals(fs.readFileSync(b)),a+' differs from '+b)}
for(const f of fs.readdirSync('app_src',{recursive:true})){
 if(f.startsWith('node_modules')|| !fs.statSync(path.join('app_src',f)).isFile()) continue;
 equal(path.join('app_src',f),path.join(packed,f));
 if(f.startsWith('extension'+path.sep)&&!f.endsWith('.test.cjs')) equal(path.join(packed,f),path.join(installed,'resources/browser',f));
}
for(const f of ['native-host.cjs','profile.json'])equal(path.join(packed,'integration',f),path.join(installed,'resources/browser/integration',f));
equal('app-update.yml',path.join(installed,'resources/app-update.yml'));
assert.ok(!fs.existsSync(path.join(packed,'desktop/issuer.pem')));
const v=require('./channel.json').version;
assert.equal(require(packed+'/package.json').version,v);
const data=fs.readFileSync('release/NED-Download-Manager-Setup.exe');
const hash=crypto.createHash('sha512').update(data).digest('base64');
const meta=fs.readFileSync('release/latest.yml','utf8');
assert.ok(meta.includes('version: '+v)&&meta.includes('size: '+data.length)&&meta.split(hash).length===3);
console.log('Verified payload, extension, update metadata and SHA-512');

