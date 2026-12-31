# three coaches from full street characters, warped to the players' skeleton so every motion fits
from tex import *
from rig import KEEP
import sys
SEL=[('Male_Adult_05',),('Male_Adult_15',),('Male_Adult_09',),('Male_Adult_16',),('Male_Adult_03',),('Male_Adult_08',),('Business_Male_05',),('Security_Male_01',)]
if len(sys.argv)>1 and sys.argv[1]=='look':
    ims=[]
    for (n,) in SEL:
        a=tx(n,'body_color',360);b=tx(n,'head_color',360);ims.append(np.concatenate([a,b],0));print(n)
    Image.fromarray((np.concatenate(ims,1)*255).astype(np.uint8)).save('p.jpg');sys.exit()
REF=np.load(A+'Sports_Male_02.npz')['bones'];J={'meshes':{}};f=open('work/mesh2.bin','wb')
for i,n in enumerate(sys.argv[1:]):
    d=dict(np.load(A+n+'.npz'));H=d['bones'];D=REF-H;r=[]
    for k in('body','head','opac'):
        if k+'_p' not in d:continue
        p=(d[k+'_p']+(d[k+'_bw'][...,None]*D[d[k+'_bi']]).sum(1)).astype('<f4');q=d[k+'_n'];q=(q/np.linalg.norm(q,axis=1,keepdims=True)).astype('<f4');uv=d[k+'_uv'].astype('<f4');uv2=np.c_[p[:,0],p[:,1]].astype('<f4');bi=d[k+'_bi'].astype('<i4');bw=d[k+'_bw'].astype('<f4');t=d[k+'_t'][:,[0,2,1]].astype('<i4').reshape(-1);o=f.tell()
        for a in(p,q,uv,uv2,bi,bw,t):f.write(a.tobytes())
        r.append(dict(kind=k,o=o,nv=len(p),ni=len(t)))
        c=tx(n,('opacity' if k=='opac' else k)+'_color',1024 if k=='body' else 512)
        def warm(c):
            sk=skinmask(c)[...,None]*1.0;sk=np.stack([gf(sk[...,0],1.5)]*3,-1);T=np.array([150,104,74])/255.;m=c[skinmask(c)].reshape(-1,3).mean(0) if skinmask(c).any() else T;return c*(1-sk)+np.clip(c*(T/m),0,1)*sk
        if k!='opac':c=warm(c)
        save(f'k{i}_{k[0]}.png',c)
        if k!='opac':save(f'k{i}_{k[0]}n.png',tx(n,k+'_normal',1024 if k=='body' else 512))
    J['meshes'][f'k{i}']=dict(s=r);print(n,sum(x['ni']//3 for x in r),'max bone shift',np.abs(D).max().round(3))
json.dump(J,open('work/mesh2.json','w'))
