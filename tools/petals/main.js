const {app,BrowserWindow,ipcMain}=require('electron'); const path=require('path');
app.commandLine.appendSwitch('ignore-gpu-blocklist'); app.whenReady().then(()=>{ const b=new BrowserWindow({width:200,height:120,show:true,frame:false,webPreferences:{nodeIntegration:true,contextIsolation:false,backgroundThrottling:false}});
 b.webContents.on('console-message',(e)=>console.log(e.message)); ipcMain.on('done',()=>app.exit(0)); b.loadFile(path.join(__dirname,'render.html')); });
