import {localize,text} from './i18n.js';
const api=globalThis.browser??globalThis.chrome;
localize(document);
if(window.parent!==window)window.parent.postMessage({event:'pomodoist-block-ready'},'*');
let expiresAt=null,status=null,remainingSeconds=0,readAt=Date.now(),version=0,returnUrl=null;
const $=id=>document.getElementById(id);
$('preserved').hidden=window.parent===window||new URLSearchParams(location.search).get('guard')!=='1';
function paint(){
  const left=status==='paused'?remainingSeconds:Math.max(0,remainingSeconds-Math.floor((Date.now()-readAt)/1000));
  const released=!expiresAt || Date.parse(expiresAt)<=Date.now();
  $('released').hidden=!released;
  $('remaining').textContent=released?'':`${Math.floor(left/60)}:${String(left%60).padStart(2,'0')}${status==='paused'?' · '+text('Pause'):''}`;
  if(released) $('task').textContent=text('Return to your task.');
}
async function refresh(){
  const request=++version;
  try {const r=await api.runtime.sendMessage({type:'blockState'});if(request!==version)return;
    returnUrl=r?.ok&&/^pomodoist(?:-stg|-dev)?:\/\/focus$/.test(r.value.returnUrl)?r.value.returnUrl:null;
    if(!r?.ok)return;
    expiresAt=r.value.expiresAt;status=r.value.status;remainingSeconds=r.value.remainingSeconds??0;readAt=Date.now();
    $('task').textContent=r.value.taskTitle||text('Return to your task.');paint();
  }catch{if(request===version){returnUrl=null;paint();}}
}
$('return').addEventListener('click',event=>{
  if(event.isTrusted&&returnUrl&&Date.parse(expiresAt)>Date.now()){
    try {location.assign(returnUrl);return;}catch{}
  }
  api.runtime.sendMessage({type:'returnToTask'}).catch(()=>{});
});
api.runtime.onMessage.addListener((message,sender)=>{if(sender.id===api.runtime.id&&message?.event==='focus-block-state')refresh();});
setInterval(paint,1000);setInterval(refresh,15000);refresh();
