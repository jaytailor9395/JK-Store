# real sounding throats for the crowd: long shouts by thirty different people, kept as grains for snd2.py
import sys,os,numpy as np; sys.path.insert(0,'/home/claude/g/say'); import kk
K=sorted(kk.VO.keys()); rng=np.random.default_rng(4); G={}
P={'hey':['heːːː!','heːːːɪ!','ʔeːːː!','hoːːː!','woːːː!'],'yes':['jeːːːs!','ʋaːːː!','ʋaːːh ʋaːːh!','ʃaːbaːːʃ!'],'ooh':['oːːːh...','ɔːːːh...','uːːːh...','əreːːː!','aːːːh...'],'gp':['ɡoːʋɪnd paːrk!','ɡoːʋɪnd paːrk!','ɡoːʋɪnd paːrk!']}
M=[k for k in K if k[:2] in('am','bm','hm','em','im','pm','af','bf','hf','ef')]; n={'hey':34,'yes':26,'ooh':26,'gp':22}
for k,L in P.items():
    G[k]=[]
    for i in range(n[k]):
        a,b=rng.choice(M,2,replace=False); x=kk.ko(L[i%len(L)],{a:rng.uniform(.4,1),b:rng.uniform(.2,.8)},float(rng.uniform(.62,.92) if k!='gp' else rng.uniform(.95,1.05))); e=np.abs(x)>.02*np.abs(x).max(); w=np.where(e)[0]; x=x[max(0,w[0]-200):w[-1]+600]; G[k].append(x.astype(np.float32)/np.abs(x).max()); print(k,i,a,b,round(len(x)/24000,2),flush=True)
np.savez('/tmp/gr.npz',**{'%s_%d'%(k,i):x for k,L in G.items() for i,x in enumerate(L)})
