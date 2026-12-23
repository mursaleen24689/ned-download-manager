const {contextBridge,ipcRenderer}=require('electron'); contextBridge.exposeInMainWorld('license',(action,input)=>ipcRenderer.invoke('ned:license',action,input));
