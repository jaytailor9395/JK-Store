import base64
from playwright.sync_api import sync_playwright
b=lambda p:base64.b64encode(open(p,'rb').read()).decode();U='/home/claude/g/game/ui/'
H=f"""<style>@font-face{{font-family:G;src:url(data:font/woff2;base64,{b(U+'g800.woff2')})}}@font-face{{font-family:L;src:url(data:font/woff2;base64,{b(U+'l800.woff2')})}}*{{margin:0;box-sizing:border-box}}body{{width:2048px;font-family:G,L}}
.r{{height:256px;display:flex;align-items:center;justify-content:center;gap:60px;position:relative;overflow:hidden}}</style>
<div class=r style="background:linear-gradient(100deg,#0a5f68 0 22%,#0E7C86 22% 78%,#c8321a 78%);color:#fff"><span style="font-size:150px;letter-spacing:2px;text-shadow:0 6px 0 #0006">ગોવિંદ પાર્ક વોલીબોલ</span><span style="font-size:74px;background:#F5A524;color:#26324A;padding:6px 34px;border-radius:14px">ઉત્રાણ</span></div>
<div class=r style="background:linear-gradient(100deg,#F5A524 0 60%,#C8321A 60%);color:#26324A"><span style="font-size:138px">ગોવિંદ પાર્ક</span><span style="font-size:104px;color:#fff;margin-left:180px">JK Store</span></div>"""
with sync_playwright() as p:
    br=p.chromium.launch();g=br.new_page(viewport={'width':2048,'height':512});g.set_content(H);g.wait_for_timeout(500);g.screenshot(path='/home/claude/g/game/tex/env/banner.png');br.close()
