import numpy as np
A=.22*4; Bc=.6; C=.1; D=.2; E=.01; F=.3
f=lambda x:((x*(A*x+C*Bc)+D*E)/(x*(A*x+Bc)+D*F))-E/F
WH=f(4.0); srgb=lambda x:np.where(x<=.0031308,12.92*x,1.055*np.maximum(x,1e-9)**(1/2.4)-.055); lin=lambda s:np.where(s<=.04045,s/12.92,((s+.055)/1.055)**2.4)
def fwd(L): s=srgb(np.clip(f(L)/WH,0,1)); s=.5+(s-.5)*1.06; g=s.sum(-1,keepdims=True)/3; return np.clip(g+(s-g)*1.08,0,1)
xs=np.linspace(0,4,40001); ys=f(xs)/WH
def inv(o): g=o.sum(-1,keepdims=True)/3; s=g+(o-g)/1.08; s=.5+(s-.5)/1.06; return np.interp(lin(np.clip(s,0,1)),ys,xs)
if __name__=='__main__':
    from PIL import Image
    im=lambda q:np.asarray(Image.open(q).convert('RGB'),float)/255
    for k,pts in {"wall":[(1010,350),(1230,300)],"flag":[(520,130),(600,230)],"led":[(430,260),(750,420)],"ring":[(450,350),(640,410)]}.items():
        W,B,G=[im(f'/tmp/cal/{k}_{p}.png') for p in ('w','b','ad')]
        for (x,y) in pts:
            w,b=inv(W[y,x]),inv(B[y,x]); act=G[y,x]; best=None
            for n,c in (("blue","1849a9"),("yellow","ffc12e"),("white","fffaf0")):
                a=lin(np.array([int(c[i:i+2],16)/255 for i in (0,2,4)])); o=fwd(b+a*(w-b)); e=np.abs(o-act).max(); 
                if best is None or e<best[0]: best=(e,n,o)
            simple=None; print(k,(x,y),best[1],'game',(act*255).round(),'made',(best[2]*255).round())
