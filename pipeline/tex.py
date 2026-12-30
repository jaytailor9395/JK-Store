import numpy as np,sys,os,json
from PIL import Image,ImageFilter
from scipy.ndimage import gaussian_filter as gf,binary_opening,binary_dilation,binary_closing,label,distance_transform_edt
A='/home/claude/g/work/av/';B='/home/claude/g/dl/rb/Assets/Avatars/'
GO='/home/claude/g/game/tex/';os.makedirs(GO,exist_ok=True)
import glob
def tx(n,k,s=None):
    f=[x for x in glob.glob(f'{B}*/{n}/Textures/*{k}.tga')][0];im=Image.open(f).convert('RGB' if 'opac' not in k else 'RGBA')
    if s:im=im.resize((s,s),Image.LANCZOS)
    return np.asarray(im).astype(np.float32)/255
def lin(x):return np.where(x<.04045,x/12.92,((x+.055)/1.055)**2.4)
def srgb(x):x=np.clip(x,0,1);return np.where(x<.0031308,x*12.92,1.055*x**(1/2.4)-.055)
def raster(uv,at,T,S):
    out=np.zeros((S,S,at.shape[1]),np.float32);cov=np.zeros((S,S),bool);px=uv*S-.5
    for t in T:
        a,b,c=px[t];x0=int(max(0,np.floor(min(a[0],b[0],c[0]))-1));x1=int(min(S-1,np.ceil(max(a[0],b[0],c[0]))+1));y0=int(max(0,np.floor(min(a[1],b[1],c[1]))-1));y1=int(min(S-1,np.ceil(max(a[1],b[1],c[1]))+1))
        if x1<x0 or y1<y0:continue
        X,Y=np.meshgrid(np.arange(x0,x1+1),np.arange(y0,y1+1));d=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
        if abs(d)<1e-9:continue
        u=((b[1]-c[1])*(X-c[0])+(c[0]-b[0])*(Y-c[1]))/d;v=((c[1]-a[1])*(X-c[0])+(a[0]-c[0])*(Y-c[1]))/d;w=1-u-v;e=-.02;m=(u>=e)&(v>=e)&(w>=e)
        val=u[...,None]*at[t[0]]+v[...,None]*at[t[1]]+w[...,None]*at[t[2]];out[y0:y1+1,x0:x1+1][m]=val[m];cov[y0:y1+1,x0:x1+1]|=m
    i=distance_transform_edt(~cov,return_distances=False,return_indices=True);return out[i[0],i[1]],cov
TYP=np.array([166,117,84])/255.
def skinmask(c):
    r,g,b=c[...,0],c[...,1],c[...,2];mx=c.max(-1);mn=c.min(-1);s=(mx-mn)/(mx+1e-5);return (r>g*1.08)&(g>b*1.02)&(s>.18)&(s<.72)&(r>.28)
def save(n,a):Image.fromarray((np.clip(a,0,1)*255+.5).astype(np.uint8)).save(GO+n)
def body(n,out,S=2048):
    d=np.load(A+n+'.npz');c=tx(n,'body_color');nm=tx(n,'body_normal');P,cov=raster(d['body_uv'],d['body_p'].astype(np.float32),d['body_t'],S)
    y=P[...,1];x=np.abs(P[...,0]);z=P[...,2];r,g,b=c[...,0],c[...,1],c[...,2];sm=lambda m,s=1.2:np.clip(gf(m.astype(np.float32),s),0,1)
    shoe=y<(.105 if n.endswith('04') else .115)
    if n.endswith('02'):
        trim=(r>.55)&(g<.42)&(b<.3)&((r-g)>.35)&(y>.5)&~((np.abs(P[...,0])<.13)&(y>1.12)&(y<1.36)&(z>.0)) # collar/cuffs, not the logo
        torso=(x<.24)&(y>.86)
        sk=skinmask(c)&~trim&((y<.62)&(y>.42)|(x>.30)&(y>.75)|((y>.1)&(y<.12)));sk=binary_opening(binary_closing(sk,iterations=3),iterations=3)
        arm=(x>.33)&(y>.8)&(c.mean(-1)>.2)&(r>b*1.15)&~trim;sk|=arm
        kit=~sk&~shoe;sock=kit&(y<.47);shorts=kit&(y>=.47)&(((y<.86)&(x<.36)));
        # shorts live in the two outer UV columns, jersey in the centre
        u=(np.arange(S)+.5)/S;V=(np.arange(S)+.5)/S;UU,VV=np.meshgrid(u,V);outer=((UU<.345)|(UU>.655))&(VV<.215);inner=(UU>.27)&(UU<.73)
        shorts=kit&outer&(y<1.12)&~sock;jer=kit&~shorts&~sock
        side=jer&(x>.135)&(x<.23)&(y<1.24)&(np.abs(z-.01)<.075);sash=jer&(np.abs((P[...,0]*.75+(y-1.30)))<.0)
        stripe=shorts&(np.abs(z-.0)<.018)&(x>.13);hoop=sock&((np.abs(y-.40)<.014)|(np.abs(y-.36)<.007))
    else:
        blue=(b>r*1.5)&(b>.15);sk=skinmask(c)&~blue;sk=binary_opening(binary_closing(sk,iterations=3),iterations=3);kit=~sk&~shoe
        jer=binary_closing(blue,iterations=2)&(y>.7);shorts=kit&~jer&(y>.45);sock=kit&~jer&(y<=.45);trim=np.zeros_like(sk);dark=jer&(b<.42)
        side=jer&~dark;stripe=shorts&(np.abs(z)<.02)&(x>.13);hoop=sock&(np.abs(y-.17)<.01)
        edge=jer&binary_dilation(sk,iterations=9);trim=edge
    # skin normalised
    L=lin(c);mean=np.median(L[sk&(y>.8)] if (sk&(y>.8)).any() else L[sk],0);sn=L/mean*lin(TYP);
    lo=gf(sn,(60,60,0));sn=sn*(1-.35)+.35*sn/np.maximum(lo.mean(-1,keepdims=True),1e-3)*lin(TYP).mean()
    # fabric shading from the wrinkle normals
    ny=nm[...,1]*2-1;nx=nm[...,0]*2-1;sh=1+.55*gf(ny,2)-.12*np.abs(gf(nx,2));sh*=np.clip(1-.5*(gf(np.hypot(nx,ny),14)),.7,1)
    ao=np.ones_like(sh)
    under=jer&(x>.15)&(y<1.36)&(y>1.22);ao-=.18*gf(under.astype(np.float32),25)
    rng=np.random.default_rng(1);weave=1+.03*(rng.random((S,S))-.5)
    fab=np.clip(sh*ao*weave,.35,1.35)*.62
    kitm=sm(jer|shorts|sock);skm=sm(sk);base=np.where((kitm>skm)[...,None],fab[...,None].repeat(3,-1),srgb(sn));sho=sm(shoe)[...,None];base=base*(1-sho)+c*sho
    # masks: R primary, G secondary, B trim, A = kit(1) / skin(.5) / raw(0)
    R=(jer&~side&~trim)|(sock&~hoop);G=side|(shorts&~stripe);BB=trim|stripe|hoop
    A_=np.where(sm(shoe)>.5,0,np.where(kitm>.5,1.,.5))
    save(out+'_base.png',base);save(out+'_mask.png',np.stack([sm(R),sm(G),sm(BB),A_],-1));Image.fromarray((nm*255).astype(np.uint8)).resize((1024,1024),Image.LANCZOS).save(GO+out+'_nrm.png')
    return base,np.stack([sm(R),sm(G),sm(BB)],-1)
def head(n,out,tone,hair=.55,S=1024):
    blond=0. if n in('Male_Adult_16','Male_Adult_11','Male_Adult_08') else 1.
    c=tx(n,'head_color',S);L=lin(c);yy,xx=np.mgrid[0:S,0:S]/S
    face=(xx>.40)&(xx<.60)&(yy>.20)&(yy<.24)|(xx>.36)&(xx<.42)&(yy>.33)&(yy<.38)|(xx>.58)&(xx<.64)&(yy>.33)&(yy<.38);sk=skinmask(c);m=np.median(L[face&sk] if (face&sk).sum()>50 else L[face],0)
    T=lin(np.array(tone)/255.);gain=T/m
    cd=np.linalg.norm(L/(L.sum(-1,keepdims=True)+1e-4)-m/m.sum(),axis=-1);lum=L.mean(-1)/m.mean();w=np.clip(1.25-cd*7,0,1)*np.clip((lum-.12)/.35,0,1)
    fz=np.clip(1-((xx-.5)/.27)**4-((yy-.33)/.23)**4,0,1)**.3;neck=np.clip((yy-.42)/.05,0,1);hz=((np.abs(xx-.5)>.285)&(yy<.27))|(yy<.115)|((np.abs(xx-.5)>.235)&(yy<.16));w=np.where(hz,w*blond,w);w=gf(np.maximum(w,np.maximum(fz*(~hz),neck)*np.clip(lum*2.2,0,1)),3)
    hg=np.minimum(gain,1)*hair;hg=np.array([hg.mean()]*3)*np.array([1.,.93,.86])
    o=L*(gain*w[...,None]+hg*(1-w[...,None]));low=yy>.60;tone_neck=yy<.76
    red=(c[...,1]<c[...,0]*.62)|(c.mean(-1)<.06);keep=((yy>.60)&(xx<.36)&binary_closing(red,iterations=3))|((yy>.84)&(xx<.37))|((yy>.64)&(xx<.27)&(xx>.02)&(yy>.70))
    # shading of deep neck kept; mouth/eyes atlas area untouched except brown iris
    o=np.where(keep[...,None],L,o)
    ex,ey=.262,.932;rr=np.hypot(xx-ex,yy-ey);sc=c.max(-1);iris=(rr<.026);o=np.where(iris[...,None],lin(np.array([92,56,32])/255)*np.clip(L.mean(-1,keepdims=True)/.12,.0,1.5),o)
    save(out+'.png',srgb(o));nm=tx(n,'head_normal',S//2);save(out+'_n.png',nm)
    f=glob.glob(f'{B}*/{n}/Textures/*opacity_color.tga')
    if f:
        im=Image.open(f[0]).convert('RGBA').resize((512,512),Image.LANCZOS);a=np.asarray(im).astype(np.float32)/255;a[...,:3]=srgb(lin(a[...,:3])*hg);save(out+'_o.png',a)
    return srgb(o)
HEADS={}
if __name__=='__main__':
    a=body('Sports_Male_02','b0');b=body('Sports_Male_04','b1')
    im=np.concatenate([np.concatenate([a[0],a[1]],1),np.concatenate([b[0],b[1]],1)],1)[::3,::3];Image.fromarray((np.clip(im,0,1)*255).astype(np.uint8)).save('/home/claude/g/a.jpg')
