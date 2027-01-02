"""Finish Godot's Web export for standalone and browser launches."""
import json
from pathlib import Path
import sys

page = Path(sys.argv[1])
html = page.read_text()
assert html.count('initial-scale=1.0"') == 1
html = html.replace('lang="en"', 'lang="es"').replace('initial-scale=1.0"', 'initial-scale=1.0, viewport-fit=cover"')
head = """
<link rel="manifest" href="manifest.webmanifest">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<meta name="theme-color" content="#101831">
<style>
html,body { position:fixed; inset:0; overflow:hidden; overscroll-behavior:none; }
#canvas { touch-action:none; position:fixed; top:0; left:0; width:var(--gw,100%) !important; height:var(--gh,100%) !important; }
#safe { position:fixed; visibility:hidden; pointer-events:none;
 padding:env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left); }
#status,#canvas { background:#070e21; }
</style>
"""
body = """
<div id="safe"></div>

<script>
(() => {
 const safe=document.getElementById('safe');
 const canvas=document.getElementById('canvas');
 if(canvas){
  const keepInGame=e=>{if(e.cancelable)e.preventDefault()};
  // Track touch identifiers, not their order in Safari's live TouchList.
  const start=new Map();
  let pair=null, last=0, safari=0;
  function notify(mode,ratio=1){
   if(typeof window.guardianPinch==='function')window.guardianPinch(mode,ratio);
  }
  function finish(){
   if(pair||safari)notify(0);
   pair=null;safari=0;last=0;
  }
  function sample(e){
   if(safari)finish();
   const rect=canvas.getBoundingClientRect();
   const touches=Array.from(e.touches);
   const live=new Map(touches.map(t=>[t.identifier,t]));
   for(const id of start.keys())if(!live.has(id))start.delete(id);
   if(pair&&!pair.every(id=>live.has(id)))finish();
   for(const t of touches){
    if(start.has(t.identifier))continue;
    const x=(t.clientX-rect.left)/rect.width,y=(t.clientY-rect.top)/rect.height;
    const left=window.guardianInsets?.[0]||0;
    const right=window.guardianInsets?.[1]||0;
    const bottom=window.guardianInsets?.[2]||0;
    const scale=Math.max(1280/rect.width,640/rect.height);
    const dx=(1-right-x)*rect.width*scale,dy=(1-bottom-y)*rect.height*scale;
    const joystick=Math.hypot((x-left)*rect.width*scale-165,dy-135)<92;
    const buttons=[[123,142,68],[280,105,68],[135,292,68],[280,250,65],[422,105,59],[310,382,60]].some(([u,v,r])=>Math.hypot(dx-u,dy-v)<r);
    start.set(t.identifier,!joystick&&!buttons);
   }
   if(e.type==='touchcancel'){finish();return}
   if(!pair){
    const ids=Array.from(start.keys()).filter(id=>start.get(id));
    if(ids.length<2)return;
    pair=ids.slice(0,2);safari=0;last=0;
   }
   const [a,b]=pair.map(id=>live.get(id));
   const span=Math.max(12,Math.hypot(a.clientX-b.clientX,a.clientY-b.clientY));
   keepInGame(e);
   if(!last)notify(1);
   else if(e.type==='touchmove')notify(2,span/last);
   last=span;
  }
  for(const name of ['touchstart','touchmove','touchend','touchcancel']){
   window.addEventListener(name,e=>{
    if(e.target===canvas||pair||start.size)sample(e);
   },{passive:false,capture:true});
  }
  for(const name of ['gesturestart','gesturechange','gestureend']){
   canvas.addEventListener(name,e=>{
    keepInGame(e);
    // Never let Safari's parallel GestureEvents latch a control touch.
    if(name==='gestureend'){if(safari)finish();return}
    if(pair||start.size)return;
    if(!safari)notify(1);
    else if(e.scale>0)notify(2,e.scale/safari);
    safari=e.scale||1;
   },{passive:false,capture:true});
  }
  window.guardianShowPhoto=(base64,filename)=>{
   const bytes=Uint8Array.from(atob(base64),c=>c.charCodeAt(0));
   const file=new File([bytes],filename,{type:"image/png"});
   const url=URL.createObjectURL(file);
   const panel=document.createElement("div");
   panel.setAttribute("role","dialog");
   panel.setAttribute("aria-label","Foto de Aetheria");
   panel.style.cssText="position:fixed;inset:0;z-index:1000;background:#080e20f8;color:#fff4d8;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:8px;padding:12px;box-sizing:border-box;font:600 14px system-ui";
   const img=document.createElement("img");
   img.src=url;img.alt="Captura de Aetheria";img.style.cssText="max-width:96%;max-height:calc(100% - 60px);min-height:0;object-fit:contain;touch-action:auto";
   const bar=document.createElement("div");
   bar.style.cssText="display:flex;gap:10px;justify-content:center;align-items:center;flex-wrap:wrap";
   const btn=(label,action)=>{
    const b=document.createElement("button");b.type="button";b.textContent=label;
    b.style.cssText="padding:10px 18px;font:inherit;background:#18263f;color:#fff4d8;border:1px solid #d5b879;border-radius:12px;cursor:pointer";
    b.addEventListener("click",action);bar.append(b);return b;
   };
   const msg=document.createElement("span");
   const download=()=>{const a=document.createElement("a");a.href=url;a.download=filename;document.body.append(a);a.click();a.remove();msg.textContent="PNG listo para guardar en Archivos"};
   btn("Volver",()=>{panel.remove();URL.revokeObjectURL(url);canvas.focus()});
   btn("Guardar PNG",download);
   if(navigator.share && (!navigator.canShare || navigator.canShare({files:[file]})))btn("Compartir",async()=>{
    try{await navigator.share({files:[file],title:"Aetheria · El sexto guardián"});msg.textContent=""}
    catch(e){if(e.name!=="AbortError")msg.textContent="Usa Guardar PNG para compartir desde Archivos"}
   });
   panel.append(img,bar,msg);document.body.append(panel);
  };
  const resetTouches=()=>{finish();start.clear()};
  window.addEventListener('blur',resetTouches);
  window.addEventListener('pagehide',resetTouches);
  document.addEventListener('visibilitychange',resetTouches);
 }
 function fit(){
  const v=window.visualViewport;
  const w=Math.round(v?.width || innerWidth), h=Math.round(v?.height || innerHeight);
  const c=document.getElementById('canvas');
  if(c){
   c.style.setProperty('--gw',w+'px');
   c.style.setProperty('--gh',h+'px');
  }
  const outer=parent.document.getElementById('safe');
  const css=outer?parent.getComputedStyle(outer):getComputedStyle(safe);
  window.guardianInsets=[parseFloat(css.paddingLeft)/w,parseFloat(css.paddingRight)/w,parseFloat(css.paddingBottom)/h];
  if(outer && parent.matchMedia('(orientation:portrait)').matches)
   window.guardianInsets=[parseFloat(css.paddingTop)/w,parseFloat(css.paddingBottom)/w,parseFloat(css.paddingLeft)/h];
  window.scrollTo(0,0);
 }
 function refresh(){requestAnimationFrame(fit);setTimeout(fit,300);setTimeout(fit,750)}
 window.addEventListener('resize',refresh);
 window.addEventListener('orientationchange',refresh);
 window.addEventListener('pageshow',refresh);
 window.visualViewport?.addEventListener('resize',refresh);
 document.addEventListener('visibilitychange',refresh);
 fit();
})();
</script>
"""
assert '</head>' in html and '</body>' in html
assert html.count('statusProgress.value = current;')==1 and 'function displayFailureNotice(err)' in html
html=html.replace('statusProgress.value = current;', 'parent.guardianProgress?.(current,total); statusProgress.value = current;')
html=html.replace('function displayFailureNotice(err) {','function displayFailureNotice(err) { parent.guardianFailure?.();')
html=html.replace('<script src="'+page.stem+'.js"', '<script onerror="parent.guardianRetry?.()" src="'+page.stem+'.js"')
html=html.replace('statusOverlay.remove();','statusOverlay.remove(); setTimeout(()=>{if(!window.startGuardian)parent.guardianRetry?.()},15000);')
page.with_suffix('.play.html').write_text(html.replace('</head>',head+'</head>').replace('</body>',body+'</body>'))
for slot in range(1,6):
    portrait=Path(__file__).parent/'.portada'/f'retrato{slot}.webp'
    page.with_name(f'{page.stem}-{slot}.webp').write_bytes(portrait.read_bytes())
page.write_text(Path(__file__).with_name('apertura.html').read_text().replace('@BUILD@',page.stem))
manifest = dict(name='El sexto guardián',short_name='Aetheria',id='./',start_url='./',scope='./',
                display='standalone',orientation='landscape',theme_color='#101831',background_color='#101831',
                icons=[dict(src=page.stem+'.icon.png',sizes='any',type='image/png')])
page.with_name('manifest.webmanifest').write_text(json.dumps(manifest))
