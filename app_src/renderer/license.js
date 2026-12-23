const el=id=>document.getElementById(id);
function show(s){
  el('id').textContent=s.id;
  el('status').textContent=s.activated?'All features unlocked':'Free trial  •  '+s.remaining+' of 3 downloads remaining';
  if(s.activated){
    el('title').textContent='License active';
    el('hint').textContent='Unlimited downloads and browser integration are available. Keep your license file for your records.';
    el('form').hidden=true;el('done').hidden=false;el('message').textContent='';
  }
}
window.license('status').then(show);
el('done').onclick=()=>window.close();
el('copy').onclick=async()=>{await window.license('copy');el('copy').textContent='Copied'};
for(const action of ['file','activate'])el(action).onclick=async()=>{
  try{
    const result=await window.license(action,el('key').value);
    if(result?.ok)show(result.status);
    else if(result)el('message').textContent=result.error;
  }catch{el('message').textContent='Unable to read or save this license. Check file access and try again.';}
};
