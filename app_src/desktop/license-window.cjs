const {BrowserWindow,ipcMain,dialog,clipboard}=require('electron');
const path=require('node:path');
let win;
function openLicenseWindow({parent,iconPath}) {
  if(win && !win.isDestroyed()){win.show();win.focus();return;}
  win=new BrowserWindow({width:550,height:544,useContentSize:true,minWidth:490,minHeight:480,
    title:'NED Download Manager  •  License',icon:iconPath,parent,autoHideMenuBar:true,
    webPreferences:{preload:path.join(__dirname,'license-preload.cjs'),sandbox:true,contextIsolation:true,nodeIntegration:false}});
  win.setMenu(null);
  win.webContents.setWindowOpenHandler(()=>({action:'deny'}));
  win.webContents.on('will-navigate',e=>e.preventDefault());
  win.on('closed',()=>{win=null;});
  win.loadFile(path.join(__dirname,'../renderer/license.html'));
}
function registerLicenseIpc(license,onActivated) {
  ipcMain.handle('ned:license',async(event,action,input)=>{
    if(!win||event.senderFrame!==win.webContents.mainFrame)throw Error('Invalid window');
    if(action==='status')return license.getStatus();
    if(action==='copy'){clipboard.writeText(license.getStatus().id);return;}
    if(action==='file'){
      const choice=await dialog.showOpenDialog(win,{properties:['openFile'],filters:[{name:'NED license',extensions:['ned','txt']}]});
      if(choice.canceled)return;
      const fs=require('node:fs/promises'),file=choice.filePaths[0];
      if((await fs.stat(file)).size>2048)return {ok:false,error:'Select a small .ned license file.'};
      input=await fs.readFile(file,'utf8');
    } else if(action!=='activate') throw Error('Invalid action');
    const result=license.activate(input);
    if(result.ok)onActivated();
    return result;
  });
}
module.exports={openLicenseWindow,registerLicenseIpc};
