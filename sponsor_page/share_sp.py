from playwright.sync_api import sync_playwright
import base64,pathlib,glob
b64=lambda p:base64.b64encode(pathlib.Path(p).read_bytes()).decode()
with sync_playwright() as p:
    b=p.chromium.launch(executable_path='/usr/bin/google-chrome'); g=b.new_page(viewport={'width':1280,'height':860}); g.goto('http://127.0.0.1:8200/sponsor/#n=તમારી દુકાન&l=અહીં દેખાશે&s=band&c=1&i=shop&j=gate'); g.wait_for_timeout(1800)
    a=g.evaluate("document.querySelector('#big').toDataURL('image/png')")
    F=[f for f in sorted(glob.glob('/tmp/web/fonts/*.woff2'))]; css=''.join(f"@font-face{{font-family:J{i};src:url(data:font/woff2;base64,{b64(f)});font-weight:400 800}}" for i,f in enumerate(F)); fam=','.join(f'J{i}' for i in range(len(F)))
    h=f"""<style>{css}*{{margin:0;box-sizing:border-box}}body{{width:1200px;height:630px;position:relative;font-family:{fam};overflow:hidden;background:#F5A524;color:#1d1917}}img.a{{position:absolute;left:40px;top:40px;width:1120px;height:400px;object-fit:cover;object-position:50% 40%;border-radius:34px}}.t{{position:absolute;left:48px;right:40px;bottom:30px;font-weight:800;font-size:72px;line-height:1.1}}.t span{{display:block;font-size:34px;font-weight:700;margin-top:4px}}img.i{{position:absolute;right:48px;bottom:48px;width:96px;height:96px;border-radius:26px;background:#fff}}</style><img class=a src="{a}"><div class=t>તમારી દુકાન, ગેમના મેદાનમાં<span>JK Volleyball · નામ લખો, ફોટામાં જુઓ</span></div><img class=i src="data:image/png;base64,{b64('/tmp/web/images/icon-192.png')}">"""
    q=b.new_page(viewport={'width':1200,'height':630}); q.set_content(h); q.wait_for_timeout(600); q.screenshot(path='/tmp/web/sponsor/share.jpg',type='jpeg',quality=86); b.close()
