const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const issuer = fs.readFileSync(path.join(__dirname, 'issuer-public.pem'));
const MAX_FREE_DOWNLOADS = 3;

function verifyKey(key, id) {
  const parts = /^NED1\.([A-F0-9]{24})\.([\w-]{86})$/.exec(key);
  return !!parts && parts[1] === id &&
    crypto.verify(null, Buffer.from('NED1:'+id), issuer, Buffer.from(parts[2], 'base64url'));
}

function createLicenseManager(directory) {
  fs.mkdirSync(directory,{recursive:true});
  const file = path.join(directory, 'ned-license.json');
  let state;
  function save(next) {
    fs.writeFileSync(file+'.tmp',JSON.stringify(next));
    fs.renameSync(file+'.tmp',file);
    state=next;
  }
  try { state=JSON.parse(fs.readFileSync(file,'utf8')); }
  catch(error) {
    if(error.code!=='ENOENT') throw error;
    // Old builds charged for attempts, so start a fresh completion counter once.
    save({id:crypto.randomBytes(12).toString('hex').toUpperCase(),used:0,key:''});
  }
  let active=verifyKey(state.key,state.id);
  return {
    MAX_FREE_DOWNLOADS,
    isActivated:()=>active,
    canDownload:(running=0)=>active || state.used+running < MAX_FREE_DOWNLOADS,
    getStatus:()=>({id:state.id.match(/.{4}/g).join('-'),activated:active,remaining:Math.max(0,MAX_FREE_DOWNLOADS-state.used)}),
    recordDownload() {
      if(!active) save({...state,used:state.used+1});
    },
    activate(input) {
      const key=String(input).replace(/\s/g,'');
      if(!verifyKey(key,state.id)) return {ok:false,error:'Use a new NED1 license issued for the installation ID shown here.'};
      save({...state,key});
      active=true;
      return {ok:true,status:this.getStatus()};
    }
  };
}
module.exports={createLicenseManager,MAX_FREE_DOWNLOADS};
