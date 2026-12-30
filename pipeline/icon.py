import base64,math
from playwright.sync_api import sync_playwright
b=lambda p:base64.b64encode(open(p,'rb').read()).decode();U='/home/claude/g/game/ui/'
def ball(cx,cy,r,s=1):
    # flat ball: three curved wedges meeting off-centre
    P=''
    cols=['#C8321A','#F5A524','#0E7C86']
    a=[-90,30,150]
    def p(d,k):t=math.radians(d);return cx+r*k*math.cos(t),cy+r*k*math.sin(t)
    for i in range(3):
        x0,y0=p(a[i],1);x1,y1=p(a[i]+120,1);c0=p(a[i]+62,.62);c1=p(a[i]+182,.62)
        P+=f'<path d="M{cx} {cy} Q{c0[0]:.1f} {c0[1]:.1f} {x0:.1f} {y0:.1f} A{r} {r} 0 0 1 {x1:.1f} {y1:.1f} Q{c1[0]:.1f} {c1[1]:.1f} {cx} {cy}Z" fill="{cols[i]}"/>'
    w=r*.075
    for i in range(3):
        c0=p(a[i]+62,.62);x0,y0=p(a[i],1);P+=f'<path d="M{cx} {cy} Q{c0[0]:.1f} {c0[1]:.1f} {x0:.1f} {y0:.1f}" fill="none" stroke="#fff" stroke-width="{w}" stroke-linecap="round"/>'
        for k,o in((.62,20),):
            q0=p(a[i]+o*1.0+8,1.02);q1=p(a[i]+62+o*.9,.62);q2=p(a[i]+120+ (o*.1),.30+k*.18)
            x,y=p(a[i]+120*k+4,1.0);cxx,cyy=p(a[i]+120*k+52,.66);ex,ey=p(a[i]+150,.36*(1.25-k)+.12)
            P+=f'<path d="M{x:.1f} {y:.1f} Q{cxx:.1f} {cyy:.1f} {ex:.1f} {ey:.1f}" fill="none" stroke="#fff" stroke-width="{w*.72}" stroke-linecap="round"/>'
    return f'<g><clipPath id="c{int(cx)}"><circle cx="{cx}" cy="{cy}" r="{r}"/></clipPath><g clip-path="url(#c{int(cx)})">{P}</g></g>'
net=''.join(f'<rect x="{x}" y="352" width="10" height="66" fill="#26324A"/>' for x in range(118,392,33))+'<rect x="92" y="338" width="328" height="24" rx="12" fill="#26324A"/><rect x="104" y="382" width="304" height="9" fill="#26324A"/><rect x="104" y="410" width="304" height="10" rx="5" fill="#26324A"/>'
icon=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512"><rect width="512" height="512" fill="#fff"/>{ball(256,212,112)}{net}</svg>'
fg=icon.replace('<rect width="512" height="512" fill="#fff"/>','').replace('viewBox="0 0 512 512"','viewBox="-60 -60 632 632"')
sp=f"""<style>@font-face{{font-family:G;src:url(data:font/woff2;base64,{b(U+'g800.woff2')})}}*{{margin:0}}body{{width:1600px;height:900px;background:radial-gradient(circle at 50% 38%,#17909b 0,#0c5a63 42%,#08333a 100%);position:relative;overflow:hidden;font-family:G;text-align:center;color:#fff}}
.n{{position:absolute;left:0;right:0;bottom:0;height:300px;background:repeating-linear-gradient(90deg,#ffffff14 0 3px,transparent 3px 46px),repeating-linear-gradient(0deg,#ffffff14 0 3px,transparent 3px 46px)}}.t{{position:absolute;left:0;right:0;bottom:300px;height:20px;background:#ffffff2e}}</style><div class=n></div><div class=t></div><div style="position:absolute;left:0;right:0;top:120px"><svg width="330" height="330" viewBox="130 86 252 252"><circle cx="256" cy="212" r="121" fill="#fff"/>{ball(256,212,112)}</svg></div><div style="position:absolute;left:0;right:0;top:470px;font-size:112px;line-height:1;text-shadow:0 6px 0 #0005">ગોવિંદ પાર્ક</div><div style="position:absolute;left:0;right:0;top:590px;font-size:72px;color:#F5A524;text-shadow:0 5px 0 #0005">વોલીબોલ</div>"""
with sync_playwright() as p:
    br=p.chromium.launch();g=br.new_page(viewport={'width':512,'height':512});g.set_content('<style>*{margin:0}</style>'+icon);g.screenshot(path=U+'icon.png')
    g=br.new_page(viewport={'width':432,'height':432});g.set_content('<style>*{margin:0}body{background:transparent}</style>'+fg.replace('width="512" height="512"','width="432" height="432"'));g.screenshot(path=U+'icon_fg.png',omit_background=True)
    g=br.new_page(viewport={'width':1600,'height':900});g.set_content(sp);g.wait_for_timeout(400);g.screenshot(path=U+'splash.png');br.close()
from PIL import Image,ImageDraw
Image.new('RGB',(432,432),'white').save(U+'icon_bg.png')
a=Image.open('/home/claude/jk-store/store/com.jk.store/icon.png').convert('RGBA').resize((128,128),Image.LANCZOS);m=Image.new('L',(512,512),0);ImageDraw.Draw(m).rounded_rectangle((0,0,511,511),110,fill=255);a.putalpha(m.resize((128,128),Image.LANCZOS));a.save(U+'jkstore.png')
o=Image.new('RGB',(1500,512),'gray');o.paste(Image.open(U+'icon.png').convert('RGB'),(0,0));o.paste(Image.open(U+'splash.png').convert('RGB').resize((910,512)),(530,0));o.save('/home/claude/g/a.jpg')
