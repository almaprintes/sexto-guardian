"""Finish Godot's Web export for standalone and browser launches."""
import json
from pathlib import Path
import sys
from shutil import copyfile

page = Path(sys.argv[1])
html = page.read_text()
assert html.count('initial-scale=1.0"') == 1
html = html.replace('lang="en"', 'lang="es"').replace('initial-scale=1.0"', 'initial-scale=1.0, viewport-fit=cover"')
# Use the same versioned icon in Godot, the browser, and the iOS home-screen PWA.
assets = Path(__file__).resolve().parent
icon512 = page.stem + '.icon.png'
icon192 = page.stem + '.icon-192.png'
apple_icon = page.stem + '.apple-touch-icon.png'
for size, target in ((512, icon512), (192, icon192), (180, apple_icon)):
    copyfile(assets / f'app-icon-{size}.png', page.with_name(target))
icon_links = (f'<link rel="icon" type="image/png" sizes="192x192" href="{icon192}">\n'
              f'<link rel="apple-touch-icon" sizes="180x180" href="{apple_icon}">\n')
head = icon_links + """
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
#turn { display:none; }
@media (orientation:portrait) {
 #canvas { visibility:hidden; pointer-events:none; }
 #turn { position:fixed; inset:0; z-index:100; display:grid; place-content:center;
  text-align:center; font:500 18px/1.6 system-ui; color:#fff;
  background:radial-gradient(ellipse at top,#34466a,#101831 77%); }
 #turn strong { letter-spacing:.22em; color:#ffd477; font-size:14px; }
 #turn span { font-size:58px; color:#ffd477; }
}
</style>
"""
body = """
<div id="safe"></div>
<div id="turn" role="status"><strong>AETHERIA</strong><span>↻</span>Gira el móvil para jugar en horizontal</div>
<script>
(() => {
 const safe=document.getElementById('safe');
 function fit(){
  const v=window.visualViewport;
  const w=Math.round(v?.width || innerWidth), h=Math.round(v?.height || innerHeight);
  const c=document.getElementById('canvas');
  if(c){
   c.style.setProperty('--gw',w+'px');
   c.style.setProperty('--gh',h+'px');
  }
  const css=getComputedStyle(safe);
  window.guardianInsets=[parseFloat(css.paddingLeft)/w,parseFloat(css.paddingRight)/w,parseFloat(css.paddingBottom)/h];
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
# Patch the stock Godot Web shell, preserving all native download/progress/error handling.
# The logo is the one supplied by the existing Godot export, with transparent margins cropped.
godot_logo = page.stem + '.godot-intro.png'
copyfile(assets / 'godot-intro-logo.png', page.with_name(godot_logo))
head += '<style>\n' + (assets / 'startup.css').read_text() + '\n</style>\n'
intro = (f'<div id="guardian-intro" role="img" aria-label="Godot Game Engine" style="--godot-logo:url({godot_logo})">'
         '<div class="intro-field"></div><div class="intro-orbit"></div><div class="intro-beam"></div>'
         f'<div class="intro-lockup"><img src="{godot_logo}" alt="Godot Game Engine"><div class="intro-shine"></div></div></div>'
         '<script>' + (assets / 'startup.js').read_text() + '</script>')
assert html.count('<body>') == 1
html = html.replace('<body>', '<body>' + intro, 1)
stock_splash = f'src="{page.stem}.png" alt="">'
assert html.count(stock_splash) == 1
html = html.replace(stock_splash, f'src="{icon512}" alt="Emblema de Aetheria">', 1)
assert html.count('<progress id="status-progress">') == 1
html = html.replace('<progress id="status-progress">',
                    '<div id="guardian-load-title">Aetheria<small>Preparando el mundo…</small></div><progress id="status-progress">', 1)
assert html.count('statusOverlay.remove();') == 1
html = html.replace('statusOverlay.remove();', 'window.guardianFinishLoading(() => statusOverlay.remove());', 1)
assert html.count("statusMode = mode;") == 1
html = html.replace("statusMode = mode;", "statusOverlay.dataset.mode = mode;\n\t\tif (mode === 'notice') window.guardianEndIntro();\n\t\tstatusMode = mode;", 1)

assert '</head>' in html and '</body>' in html
page.write_text(html.replace('</head>',head+'</head>').replace('</body>',body+'</body>'))
manifest = dict(name='El sexto guardián',short_name='Aetheria',id='./',start_url='./',scope='./',
                display='standalone',orientation='landscape',theme_color='#101831',background_color='#101831',
                icons=[dict(src=icon192,sizes='192x192',type='image/png'),
                       dict(src=icon512,sizes='512x512',type='image/png')])
page.with_name('manifest.webmanifest').write_text(json.dumps(manifest))
