import numpy as np,soundfile as sf,glob,os,json,sys
from scipy.signal import butter,sosfilt,fftconvolve,resample_poly,resample
SR=44100;E='/home/claude/g/dl/esc/audio/';O='/home/claude/g/game/snd/';os.makedirs(O,exist_ok=True);rng=np.random.default_rng(5)
t=lambda d:np.arange(int(d*SR))/SR
def bp(x,lo,hi,o=2):return sosfilt(butter(o,[lo/(SR/2),min(hi,SR*.49)/(SR/2)],'band',output='sos'),x)
def lp(x,f,o=2):return sosfilt(butter(o,f/(SR/2),'low',output='sos'),x)
def hp(x,f,o=2):return sosfilt(butter(o,f/(SR/2),'high',output='sos'),x)
def env(n,a,d):e=np.exp(-np.arange(n)/SR/d);k=max(1,int(a*SR));e[:k]*=np.linspace(0,1,k);return e
# courtyard: slap-back from homes about 17 m away, then a short tail
ir=np.zeros(int(1.1*SR));ir[0]=1
for d,g in[(.051,.20),(.098,.30),(.112,.22),(.121,.18),(.168,.13),(.205,.11),(.243,.08)]:
    k=int(d*SR);b=rng.normal(size=220)*np.exp(-np.arange(220)/50);ir[k:k+220]+=g*b/np.abs(b).sum()*7
n=len(ir);tail=lp(rng.normal(size=n),3200)*np.exp(-np.arange(n)/SR/.26);tail[:int(.04*SR)]=0;ir+=tail*.018
def room(x,w=1.):
    k=ir.copy();k[1:]*=w;return fftconvolve(x,k)[:len(x)+int(.8*SR)]
def nm(x,p=.9):return x/(np.abs(x).max()+1e-9)*p
def fade(x,a=.004,b=.03):x=x.copy();i,j=int(a*SR),int(b*SR);x[:i]*=np.linspace(0,1,i);x[-j:]*=np.linspace(1,0,j);return x
def sv(n,x,p=.9,q=.5):
    x=fade(nm(x,p));sf.write(O+n+'.ogg',x.astype(np.float32),SR,format='OGG',subtype='VORBIS');return x
def ball(f,dk,slap,sb,hi,dur=.35,body=1.,shell=.35):
    T=t(dur);n=len(T);fr=f*(1+.55*np.exp(-T/.010));x=body*np.sin(2*np.pi*np.cumsum(fr)/SR)*env(n,.0008,dk)
    for m,a,d in[(1.62,.5,.030),(2.35,.32,.022),(3.4,.18,.014)]:x+=shell*a*np.sin(2*np.pi*f*m*T+rng.uniform(0,6))*env(n,.0006,d)
    z=rng.normal(size=n);x+=slap*nm(bp(z,sb,hi),1)*env(n,.0004,.0055)+slap*.35*nm(bp(z,sb*.5,hi*.6),1)*env(n,.0006,.018);return x
for i in range(4):
    v=rng.uniform(.93,1.08);sv(f'bump{i}',room(ball(150*v,.040,.55,700,3600),.5),.75);sv(f'set{i}',room(ball(205*v,.022,.32,1200,5200,.25,.6),.35),.5)
    sv(f'spike{i}',room(np.tanh(1.8*ball(128*v,.060,1.25,900,7800,.5,1.15)),1.15),.97);sv(f'serve{i}',room(np.tanh(1.4*ball(140*v,.050,.95,800,6200,.45)),1.),.9)
    a=ball(135*v,.050,1.0,600,5200,.45);b=np.r_[np.zeros(int(.011*SR)),ball(170*v,.03,.7,900,5200,.4)][:len(a)];b=np.r_[b,np.zeros(len(a)-len(b))];sv(f'block{i}',room(np.tanh(1.5*(a+b)),1.),.95)
    s=ball(92*v,.055,.25,300,1500,.6,1.1,.2);z=rng.normal(size=len(s));s+=.5*nm(bp(z,900,7000),1)*env(len(s),.003,.075);sv(f'floor{i}',room(s,.6),.85)
z=rng.normal(size=int(.7*SR));T=t(.7);sv('net',room(bp(z,500,4500)*env(len(z),.012,.10)*(1+.6*np.sin(2*np.pi*27*T))+.25*np.sin(2*np.pi*170*T)*env(len(z),.002,.05),.5),.55)
def whistle(d,ph):
    T=t(d);v=2750+60*np.sin(2*np.pi*5*T);pea=.55+.45*np.sin(2*np.pi*(46+8*np.sin(2*np.pi*3*T))*T);p=np.cumsum(v)/SR*2*np.pi;x=(np.sin(p)+.45*np.sin(p*1.055)+.16*np.sin(2*p))*pea+.10*bp(rng.normal(size=len(T)),2000,7000);e=np.ones(len(T));k=int(.018*SR);e[:k]=np.linspace(0,1,k)**.5;k=int(.05*SR);e[-k:]=np.linspace(1,0,k);return x*e*ph
sv('whistle',room(np.r_[whistle(.62,1.)],1.),.62);sv('whistle2',room(np.r_[whistle(.20,1.),np.zeros(int(.07*SR)),whistle(.55,1.)],1.),.62);sv('whistle_long',room(np.r_[whistle(.28,1),np.zeros(3000),whistle(.28,1),np.zeros(3000),whistle(1.1,1)],1.),.62)
def L(n):
    x,s=sf.read(E+n+'.wav');x=x if x.ndim==1 else x.mean(1);nz=np.where(np.abs(x)>1e-4)[0];return x[nz[0]:nz[-1]]
# real crowd recordings (CC0), layered
c1,c2=L('5-221567-A-22'),L('5-221568-A-22');cl=[L(x) for x in('1-115920-A-22','1-115920-B-22','3-138114-A-22','3-181278-A-22','3-130330-A-22')]
def lay(xs,d,gain,step=(.0,.6)):
    n=int(d*SR);o=np.zeros(n)
    for x,g in zip(xs,gain):
        y=x
        if len(y)<n:y=np.tile(y,int(np.ceil(n/len(y))))
        k=rng.integers(0,max(1,len(y)-n+1));o+=g*nm(y[k:k+n],1)
    return o
def pit(x,r):return resample(x,int(len(x)/r))
sys.path.insert(0,'/home/claude/vb')
from piper import PiperVoice,SynthesisConfig
V=PiperVoice.load('/home/claude/vb/vits-piper-hi_IN-rohan-medium/hi_IN-rohan-medium.onnx') if os.path.exists('/home/claude/vb/vits-piper-hi_IN-rohan-medium/hi_IN-rohan-medium.onnx') else PiperVoice.load(glob.glob('/home/claude/vb/vits-piper-hi_IN-rohan-medium/*.onnx')[0])
def say(s,sp=1.,ns=.8):
    c=list(V.synthesize(s,SynthesisConfig(length_scale=1/sp,noise_scale=ns)));x=np.concatenate([k.audio_float_array for k in c]);x=resample_poly(x,SR,c[0].sample_rate);nz=np.where(abs(x)>.012)[0];return nm(x[max(0,nz[0]-300):nz[-1]+2500],1)
def shout(x,dr=2.6):x=hp(x,260);x=np.tanh(dr*x)+.25*np.tanh(dr*2*bp(x,1500,4200));return nm(x,1)
def group(texts,n,spread,sp=(1.,1.25),pr=(.86,1.5)):
    P=[say(s,rng.uniform(*sp),1.) for s in texts for _ in range(2)];o=np.zeros(int((max(len(p) for p in P)/SR*1.2+spread+.3)*SR))
    for i in range(n):
        y=shout(pit(P[rng.integers(len(P))],rng.uniform(*pr)),2.);k=int(abs(rng.normal(0,spread))*SR);k=min(k,len(o)-len(y)-1);k=max(k,0);o[k:k+len(y)]+=y*rng.uniform(.3,1)
    return o
roar=lay([c1,c2,pit(c1,.93),pit(c2,1.07)],4.4,[1,1,.7,.7]);T=t(4.4);e=np.minimum(1,T/.16)*np.exp(-np.maximum(0,T-1.5)/1.15)
yeah=group(['हेएएए','ओओओए','आआआए','येएएस'],46,.10);y=np.zeros(len(T));y[:min(len(y),len(yeah))]=yeah[:len(y)];big=nm(roar*e,1)+.55*nm(y,1);sv('cheer_big',room(big,.7),.95)
cp=lay([cl[0],cl[2],cl[3],pit(cl[2],1.08)],3.4,[1,1,.8,.7]);T=t(3.4);sv('cheer_mid',room(nm(lay([c1,c2],3.4,[.7,.7])*np.minimum(1,T/.2)*np.exp(-np.maximum(0,T-.8)/.8),1)*.6+nm(cp*np.minimum(1,T/.25)*np.exp(-np.maximum(0,T-1.3)/.8),1)*.8,.6),.8)
oh=group(['ओओओह','अरे यार','ओह हो'],30,.09,(.85,1.05),(.8,1.25));sv('ohh',room(oh,.8),.75)
# steady murmur bed, loopable
n=int(14*SR);bed=lay([lp(c1,2600),lp(c2,2400),lp(pit(c1,.8),2000),cl[4]],14.8,[.8,.8,.7,.12]);bab=group(['चलो चलो भाई','शु लागे छे जीतशे','जोरदार रमे छे','अरे जो जो','आपणी टीम छे भाई','चाय लावजो'],60,5.,(.95,1.2),(.8,1.45));bab=np.resize(bab,len(bed));bed=nm(bed,1)*.5+nm(lp(bab,2200),1)*.42
k=int(.8*SR);b2=bed[:n].copy();b2[:k]=b2[:k]*np.linspace(0,1,k)**.5+bed[n:n+k]*np.linspace(1,0,k)**.5;x=nm(lp(b2,3800),.6);sf.write(O+'crowd_bed.ogg',x.astype(np.float32),SR,format='OGG',subtype='VORBIS')
def loop(x,d,name,p):
    n=int(d*SR);k=int(.6*SR);x=np.tile(x,int(np.ceil((n+k)/len(x)))) if len(x)<n+k else x;y=x[:n].copy();y[:k]=y[:k]*np.linspace(0,1,k)**.5+x[n:n+k]*np.linspace(1,0,k)**.5;sf.write(O+name+'.ogg',nm(y,p).astype(np.float32),SR,format='OGG',subtype='VORBIS')
def seq(ns,d,gap):
    o=np.zeros(int(d*SR));k=0
    for a in ns:
        y=fade(L(a),.05,.2);
        if k+len(y)>len(o):break
        o[k:k+len(y)]+=nm(y,rng.uniform(.4,1));k+=len(y)+int(rng.uniform(*gap)*SR)
    return o
loop(seq(['4-223127-A-14','1-56233-A-9','3-181132-A-14','4-156227-A-9','2-122616-A-14','4-182795-A-14'],24,(.3,1.4)),23,'amb_day',.35);loop(np.r_[nm(L('4-195707-A-13'),1),nm(L('4-181362-A-13'),1)],8.5,'amb_night',.35)
g=nm(hp(L('4-218304-A-25'),200),1);en=np.convolve(np.abs(g),np.ones(900)/900,'same');pk=[];w=en.copy()
for _ in range(8):
    i=int(w.argmax());pk.append(i);w[max(0,i-9000):i+9000]=0
for j,i in enumerate(pk[:6]):sv(f'step{j}',g[max(0,i-1800):i+5200],.5)
z=rng.normal(size=int(.9*SR));sv('slide',room(bp(z,500,6500)*env(len(z),.05,.20)+.9*np.r_[ball(70,.07,.1,200,900,.5),np.zeros(len(z)-int(.5*SR))],.4),.7);s=ball(75,.05,.12,200,1200,.35,1.,.1);z=rng.normal(size=len(s));sv('land',s+.35*bp(z,800,6000)*env(len(s),.003,.05),.55)
# people calling the hitter's name, and short calls
NM=['जय','ध्रुव','पार्थ','मोहित','असली','मीत','हर्षिल','सनी','नील','अंकित','हिरेन','क्रिश','मोंटू','प्रतीक']
for i,n_ in enumerate(NM):
    a=shout(say(f'मार, {n_}!',1.12),2.2);b=shout(pit(say(f'स्मैश, {n_}!',1.2),1.22),2.);o=np.zeros(max(len(a),len(b))+int(.35*SR));o[:len(a)]+=a*.8;k=int(.14*SR);o[k:k+len(b)]+=b*.6;sv(f'call{i}',room(o,.9),.7)
for n_,s,sp in[('v_out','आउट!',1.),('v_ace','एस! सीधी सर्विस!',1.1),('v_block','ब्लॉक! दीवाल!',1.1),('v_kill','जोरदार स्मैश!',1.1),('v_mine','मारी!',1.2),('v_setpoint','सेट पॉइंट!',1.),('v_matchpoint','मैच पॉइंट!',1.),('v_win','गोविंद पार्क जीती गयुं!',1.05),('v_lose','सामेनी टीम जीती गई.',1.),('v_set','सेट पूरो!',1.),('v_rally','शुं रैली हती! कमाल!',1.1)]:sv(n_,room(nm(np.tanh(1.3*hp(say(s,sp),150)),1),.5),.8)
ch=[]
for r in range(3):
    a=group(['गोविंद पार्क!'],34,.035,(1.1,1.2),(.86,1.4));c=lay([cl[0]],.32,[1])*env(int(.32*SR),.004,.07);o=np.zeros(int(1.75*SR));o[:min(len(o),len(a))]+=nm(a,1)[:len(o)]
    for q in(1.02,1.24,1.46):k=int(q*SR);o[k:k+len(c)][:]+=nm(c,.9)[:len(o[k:k+len(c)])]
    ch.append(o)
sv('chant',room(np.concatenate(ch),.7),.8)
# dhol
def dha(f=78,a=1.):
    T=t(.55);n=len(T);x=np.sin(2*np.pi*np.cumsum(f*(1+.9*np.exp(-T/.028)))/SR)*env(n,.001,.17)+.35*np.sin(2*np.pi*f*2.3*T)*env(n,.001,.06)+.25*bp(rng.normal(size=n),300,1800)*env(n,.001,.018);return a*np.tanh(1.7*x)
def na(f=330,a=1.):
    T=t(.22);n=len(T);x=sum(g*np.sin(2*np.pi*f*m*T+rng.uniform(0,6))*env(n,.0005,d) for m,g,d in[(1,1,.045),(1.59,.7,.035),(2.14,.5,.03),(2.65,.4,.022),(3.6,.3,.014)])+.8*bp(rng.normal(size=n),2200,9000)*env(n,.0004,.010);return a*x*.6
def tasha(a=1.):
    T=t(.12);n=len(T);return a*(.8*bp(rng.normal(size=n),1800,9500)*env(n,.0004,.016)+.4*np.sin(2*np.pi*640*T)*env(n,.0005,.02))
def groove(bars,bpm,P,fill=True):
    st=60/bpm/4;N=16;o=np.zeros(int((bars*N*st+1)*SR))
    def put(x,k):k=int(max(0,k+rng.normal(0,.0035))*SR);m=min(len(x),len(o)-k);o[k:k+m]+=x[:m]
    for b in range(bars):
        D,Nn,Ts=P[b%len(P)]
        for i in range(N):
            s=(b*N+i)*st+(st*.12 if i%2 else 0)
            if D[i]!='.':put(dha(74 if D[i]=='D' else 92,1. if D[i]=='D' else .6),s)
            if Nn[i]!='.':put(na(330 if Nn[i]=='n' else 392,.9 if Nn[i].isupper() or Nn[i]=='n' else .5),s)
            if Ts[i]!='.':put(tasha(.75 if Ts[i]=='x' else .35),s)
        if fill and b%4==3:
            for i in range(8):put(tasha(.3+.07*i),(b*N+12+i*.5)*st)
    n=int(bars*N*st*SR);o[:len(o)-n]+=o[n:];return o[:n]
P=[('D..d..D...D.d...','..n..n..n.n..nN.','x-x-x-x-x-x-x-x-'),('D..d..D...D.d.d.','..n..n..n.n.N.nn','x-xxx-x-x-xxx-x-'),('D..d..D..d..D...','n..n..n.n..n..nn','x-x-x-xxx-x-x-xx'),('D.D...d.D.D.d...','..n.n..n..n.nnN.','x-x-xxx-x-x-xxx-')]
g=groove(8,122,P);hey=nm(group(['हे!'],26,.02,(1.1,1.3),(.8,1.35)),1);
for b in(3,7):
    k=int((b*16+14)*60/122/4*SR);m=min(len(hey),len(g)-k);g[k:k+m]+=hey[:m]*.7
cla=nm(lay([cl[2]],.25,[1])*env(int(.25*SR),.003,.05),1)
for b in range(8):
    for i in(4,12):
        k=int((b*16+i)*60/122/4*SR);m=min(len(cla),len(g)-k);g[k:k+m]+=cla[:m]*.55
w=fftconvolve(np.r_[g,g],ir)[len(g):2*len(g)];x=nm(np.tanh(.9*nm(g*.8+w*.5,1.6)),.85);sf.write(O+'dhol.ogg',x.astype(np.float32),SR,format='OGG',subtype='VORBIS')
gw=groove(3,132,P,False);sv('dhol_hit',room(np.r_[gw[:int(1.9*SR)],np.zeros(4000)],.6),.8)
T=t(.09);sv('ui',(np.sin(2*np.pi*620*T)+.5*np.sin(2*np.pi*930*T))*env(len(T),.001,.016)+.3*bp(rng.normal(size=len(T)),2000,6000)*env(len(T),.0005,.004),.35)
for n_,f in(('good',(784,1175)),('perfect',(988,1480,1976))):
    x=np.zeros(int(.5*SR))
    for i,q in enumerate(f):
        T=t(.32);y=(np.sin(2*np.pi*q*T)+.3*np.sin(2*np.pi*q*2.76*T))*env(len(T),.001,.07);k=int(i*.045*SR);x[k:k+len(y)]+=y[:len(x)-k]
    sv(n_,x,.32)
print(len(os.listdir(O)),sum(os.path.getsize(O+f) for f in os.listdir(O))//1024,'KB')
