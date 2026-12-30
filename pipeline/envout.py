import numpy as np,json
from PIL import Image
d=np.load('/home/claude/g/work/env.npz');f=open('/home/claude/g/work/envmesh.bin','wb');J=[]
for k in [x[:-2] for x in d.files if x.endswith('_p')]:
    P=d[k+'_p'];n=len(P);C=np.repeat(d[k+'_c'],4,0);cen=P.mean(1)
    # split big sets in regions so the phone can skip what is off screen
    if k in('plaster','facade','metal','rail','cloth','concrete','leaf_neem','leaf_mango','leaf_asop'):reg=np.where(cen[:,2]<-16.8,0,np.where(cen[:,0]<-14.6,1,np.where(cen[:,0]>14.6,2,np.where(cen[:,2]>16.8,3,4))));reg=np.where(np.hypot(cen[:,0],cen[:,2])>34,5,reg)
    else:reg=np.zeros(n,int)
    for r in np.unique(reg):
        s=reg==r;p=P[s].reshape(-1,3);m=len(p);q=s.sum();b=np.arange(q)*4;ix=np.stack([b,b+2,b+1,b,b+3,b+2],1).reshape(-1);t=p[ix].reshape(-1,3,3);ok=np.linalg.norm(np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]),axis=1)>1e-9;ix=ix.reshape(-1,3)[ok].reshape(-1);o=f.tell();c=C[np.repeat(s,4)];c=np.c_[c if k.startswith('leaf') else np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4),np.ones(len(c))]
        for a in(p,d[k+'_n'][s].reshape(-1,3),c,d[k+'_u'][s].reshape(-1,2),d[k+'_l'][s].reshape(-1,2)):f.write(a.astype('<f4').tobytes())
        f.write(ix.astype('<i4').tobytes());J.append(dict(name=f'{k}_{r}',mat=k,n=m,i=len(ix),o=o))
json.dump(J,open('/home/claude/g/work/envmesh.json','w'))
import shutil;shutil.copy('/home/claude/g/work/env.json','/home/claude/g/game/res/env.json');print(len(J),sum(j['i'] for j in J)//3)
