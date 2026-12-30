from rig import *
import matplotlib;matplotlib.use('Agg');import matplotlib.pyplot as plt,sys
def strip(clips,fn,k=10,R=None):
    R=R if R is not None else rest()
    fig,ax_=plt.subplots(len(clips)*2,1,figsize=(18,3.0*len(clips)*2))
    for r,(nm,c) in enumerate(clips.items()):
        P=fk(l2g(c.L),c.hip,R);t=np.linspace(0,c.n-1,k).astype(int)
        for v in(0,1):
            a=ax_[r*2+v]
            for j,f in enumerate(t):
                for i in range(NB):
                    if PAR[i]>=0 and 'Jaw' not in KEEP[i]:
                        p,q=P[f,PAR[i]],P[f,i];X=lambda u:(-u[0] if v==0 else u[2]-0*c.hip[f,2])+j*1.6
                        a.plot([X(p),X(q)],[p[1],q[1]],'-',lw=2,c='b' if 'L ' in KEEP[i] else 'r' if 'R ' in KEEP[i] else 'k')
            a.set_aspect('equal');a.set_ylim(-.1,3);a.axhline(0,c='g',lw=.5);a.set_title(f"{nm} {'front' if v==0 else 'side(+z right)'} frames {t.tolist()} fps{c.fps:.0f}",fontsize=8,pad=1);a.axis('off')
    plt.tight_layout();plt.savefig(fn,dpi=60);plt.close()
def rb(n):
    d=np.load('/home/claude/g/work/rb/'+n+'.npz');return Clip(g2l(d['G']),d['hip'],float(d['fps']))
if __name__=='__main__':
    c={}
    for n in sys.argv[2:]:
        c[n]=rb(n) if n[1]=='_' else face(cmu(n),0)
    strip(c,sys.argv[1])
