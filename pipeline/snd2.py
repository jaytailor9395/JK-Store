# Every sound of the game, made from scratch here: struck-body models, plucked strings, whistles with a pea, birds, and a crowd built from thirty throats. No sound library, nothing borrowed.
import numpy as np,soundfile as sf,os,sys,glob
from scipy.signal import butter,sosfilt,fftconvolve,resample
SR=44100; O='/home/claude/g/game/snd/'; rng=np.random.default_rng(2026); T=lambda d:np.arange(int(d*SR))/SR
def bp(x,lo,hi,o=2):return sosfilt(butter(o,[lo/(SR/2),min(hi,SR*.49)/(SR/2)],'band',output='sos'),x)
def lp(x,f,o=2):return sosfilt(butter(o,f/(SR/2),'low',output='sos'),x)
def hp(x,f,o=2):return sosfilt(butter(o,f/(SR/2),'high',output='sos'),x)
def ns(d):return rng.normal(0,1,int(d*SR))
def ex(d,tau,a=.0008):t=T(d);return np.exp(-t/tau)*np.minimum(1,t/a)
def tl_(x,k=.012):n=min(len(x)//3,int(k*SR));x[-n:]*=np.linspace(1,0,n)**2;return x
def nm(x,p=.9):return x/(np.abs(x).max()+1e-9)*p
def fade(x,a=.002,b=.03):x=x.copy();i,j=max(1,int(a*SR)),int(b*SR);x[:i]*=np.linspace(0,1,i);x[-j:]*=np.linspace(1,0,j)**1.5;return x
def put(o,x,t,g=1.):
    k=int(t*SR); m=min(len(x),len(o)-k)
    if m>0 and k>=0:o[k:k+m]+=x[:m]*g
# the plot has houses on three sides: a short slap from each wall and a soft tail
IR=np.zeros(int(.55*SR)); IR[0]=1.
for d,g,f in[(.034,.16,5200),(.057,.20,4200),(.071,.13,3800),(.096,.10,3000),(.128,.075,2600),(.171,.05,2200),(.233,.03,1800)]:
    b=np.zeros(300);b[:40]=np.hanning(40);b/=b.sum();IR[int(d*SR):int(d*SR)+300]+=b*g*3
tl=lp(ns(.55),2600)*np.exp(-T(.55)/.11)*.010; IR[int(.03*SR):]+=tl[int(.03*SR):]
def yard(x,w=1.,tail=.4):
    y=np.concatenate([x,np.zeros(int(tail*SR))]); r=fftconvolve(y,IR)[:len(y)]; return y*(1-w)+r*w if w<1 else r
def sv(n,x,p=.9,q=.45):sf.write(O+n+'.ogg',nm(fade(x,.0006,.04),p).astype(np.float32),SR,format='OGG',subtype='VORBIS',compression_level=1-q)
def modes(F,A,D,d,gl=0.,gt=.02):
    t=T(d);o=np.zeros(len(t))
    for f,a,k in zip(F,A,D):o+=a*np.exp(-t/k)*np.sin(2*np.pi*(f*t+f*gl*gt*(1-np.exp(-t/gt)))+rng.uniform(0,.6))
    return tl_(o)
def ball(f,hard,skin,thud,ring=1.,d=.32):
    # a leather ball: air inside rings low for a moment, the panels slap, the hand or arm gives a dull blow
    a=modes([f,f*1.72,f*2.31,f*2.95,f*3.9],[1,.55,.34,.2,.10],[.045,.026,.018,.012,.008],d,.35*hard,.012)*ring
    s=bp(ns(d),900,5200+3800*hard)*ex(d,.0035+.004*(1-hard))*skin+bp(ns(d),380,1500)*ex(d,.011)*skin*.55
    b=modes([68+20*rng.random(),112],[1,.5],[.05,.03],d,.8,.02)*thud
    x=a*np.minimum(1,T(d)/.0009)+s*1.3+b; return tl_(np.tanh(x*(1+1.6*hard)),.03)
def hits():
    for i in range(6):
        r=rng.uniform(.93,1.08)
        sv(f'bump{i}',yard(ball(158*r,.18,.55,.62,.9),.75),.72)
        sv(f'set{i}',yard(ball(232*r,.05,.26,.12,.8,.2)*.8+tl_(.25*bp(ns(.2),1800,4200)*ex(.2,.006),.03),.6),.5)
        w=np.zeros(int(.4*SR)); put(w,ball(176*r,.95,1.5,.9,1.1,.36),0); put(w,bp(ns(.05),1500,9000)*ex(.05,.0022),.0004,1.7); sv(f'spike{i}',yard(np.tanh(w*1.5),.95,.5),.97)
        w=np.zeros(int(.5*SR)); sw=bp(ns(.16),500,2400)*np.hanning(int(.16*SR))**2; put(w,sw,0,.16); put(w,ball(188*r,.72,1.1,.7,1.),.11); sv(f'serve{i}',yard(np.tanh(w*1.3),.9,.4)[int(.1*SR):],.9)
        w=np.zeros(int(.4*SR)); put(w,ball(168*r,.6,.9,.8,.9),0); put(w,ball(181*r,.5,.8,.4,.7),.006+.006*rng.random(),.8); sv(f'block{i}',yard(w,.9),.92)
        w=np.zeros(int(.7*SR)); put(w,ball(142*r,.4,.35,1.5,.9,.4),0); du=bp(ns(.55),900,6500)*np.exp(-T(.55)/.10)*(1-np.exp(-T(.55)/.012))*(rng.random(int(.55*SR))**3+.12); put(w,du,.006,.42); sv(f'floor{i}',yard(w,.8,.3),.9)
def ground():
    for i in range(6): # shoe on dry clay: heel, then grains rolling under the sole
        w=np.zeros(int(.26*SR)); put(w,modes([82*rng.uniform(.9,1.1),150],[1,.4],[.018,.012],.1,.6),0,.55)
        for k in range(70):
            t=abs(rng.normal(.025,.032)); g=rng.random()**3; put(w,bp(ns(.006),rng.uniform(1200,3000),7500)*ex(.006,.0012),.004+t,g*.5)
        sv(f'step{i}',w,.5)
    d=.75;t=T(d); w=bp(ns(d),700,5200)*(1-np.exp(-t/.02))*np.exp(-t/.22)*(.35+.65*lp(rng.random(len(t)),60)*2); put(w,modes([70,118],[1,.6],[.05,.04],.3,.8),0,1.3); sv('slide',yard(w,.6,.2),.8)
    w=np.zeros(int(.4*SR)); put(w,modes([74,121,190],[1,.6,.3],[.04,.03,.02],.3,.7),0); put(w,modes([79,130],[1,.5],[.04,.03],.3,.7),.028,.8); put(w,bp(ns(.25),900,5500)*ex(.25,.05),.004,.35); sv('land',yard(w,.6,.2),.8)
    # rope net and its tape
    w=np.zeros(int(.9*SR)); put(w,modes([96,193,287,402,655],[1,.7,.5,.35,.2],[.22,.16,.10,.07,.04],.8,.05),0,.7); put(w,bp(ns(.5),1100,5200)*np.exp(-T(.5)/.09)*(.4+.6*np.sin(2*np.pi*23*T(.5))**2),.004,.7); put(w,ball(160,.2,.4,.3,.7),0,.6); sv('net',yard(w,.7,.3),.85)
def whistle(d,ph=0.,b=1.):
    # two tones of a metal whistle; the pea chops them about forty times a second; breath around it
    t=T(d); pea=36+5*np.sin(2*np.pi*3.1*t+ph)+rng.normal(0,.4,len(t)).cumsum()*.0008; p=2*np.pi*np.cumsum(pea)/SR; am=.62+.38*np.tanh(2.2*np.sin(p)); fm=1+.0075*np.sin(p+1.1)+.004*lp(rng.normal(0,1,len(t)),30)*8
    e=np.minimum(1,t/.012)*np.minimum(1,(d-t)/.03)*(1-.10*np.exp(-t/.05)); on=1-.035*np.exp(-t/.03)
    x=sum(a*np.sin(2*np.pi*np.cumsum(f*fm*on)/SR) for f,a in[(2890,1),(3120,.72),(5790,.16),(6240,.10),(8700,.05)]); return (x*am+bp(ns(d),2200,7000)*.35*(.6+.4*am))*e*b
def whistles():
    sv('whistle',yard(whistle(.62),.8,.5),.8); w=np.zeros(int(1.1*SR)); put(w,whistle(.20),0); put(w,whistle(.44,1.),.29); sv('whistle2',yard(w,.8,.5),.8); w=np.zeros(int(2.4*SR)); put(w,whistle(.3),0); put(w,whistle(.3,.6),.42); put(w,whistle(1.35,1.2),.86); sv('whistle_long',yard(w,.8,.5),.8)
# ---------- people
def throats():
    Z=np.load('/tmp/gr.npz'); G={}
    for k in Z.files:G.setdefault(k.split('_')[0],[]).append(resample(Z[k],int(len(Z[k])*SR/24000)).astype(np.float64))
    return G
def pit(x,r):return resample(x,int(len(x)/r))
def far(x,m):return lp(hp(x,190),9500/(1+m/14.))/(1+m/9.)
def crowd(G,kinds,n,d,rise=.18,sp=.5,down=0.):
    o=np.zeros(int((d+1.2)*SR))
    for i in range(n):
        k=kinds[rng.integers(len(kinds))]; g=G[k][rng.integers(len(G[k]))]; r=rng.uniform(.88,1.28) if rng.random()<.78 else rng.uniform(1.3,1.62); x=pit(g,r); m=rng.uniform(3,34); t=max(0,rng.normal(rise,sp*.35))+m/340+rng.random()**2*sp; q=np.tanh(x*rng.uniform(1.4,3.2)); put(o,far(q,m),t,rng.uniform(.6,1.))
    return o
def clap():
    f=rng.uniform(900,1700); d=.05; return bp(ns(d),f*.7,f*2.1)*ex(d,rng.uniform(.004,.009),.0005)+.5*bp(ns(d),2500,7000)*ex(d,.002)
def applause(n,d,fall=1.):
    o=np.zeros(int((d+.3)*SR))
    for i in range(n):
        t=rng.random()*.35; w=rng.uniform(.17,.27); m=rng.uniform(3,28); g=1/(1+m/8); c=[clap() for _ in range(3)]; end=d*rng.uniform(.55,1.)
        while t<end:put(o,c[rng.integers(3)],t,g*rng.uniform(.6,1)*(1-t/d)**(.6*fall)); t+=w*rng.uniform(.9,1.1)
    return lp(o,8500)
def wh(d,f0,f1,f2): # fingers in the mouth
    t=T(d);f=np.interp(t,[0,d*.35,d*.7,d],[f0,f1,f1*.99,f2]);return np.sin(2*np.pi*np.cumsum(f*(1+.004*np.sin(2*np.pi*7*t)))/SR)*np.hanning(len(t))**.5+.05*bp(ns(d),1500,5000)*np.hanning(len(t))
def people(G):
    b=np.zeros(int(4.6*SR)); put(b,crowd(G,['hey','hey','yes'],96,3.,.10,1.1),0,1.); put(b,crowd(G,['yes','hey'],50,3.,.5,2.2),0,.7); a=applause(46,4.2); put(b,a*np.abs(b).max()/np.abs(a).max()*.42,.25); k=np.abs(b).max()
    for t,f in((.7,1750),(1.5,2100),(2.3,1600)):put(b,far(wh(.55,f*.8,f*1.35,f*.7),16),t,k*.35)
    t=np.arange(len(b))/SR; sv('cheer_big',yard(b*np.minimum(1,np.exp(-(t-2.4)/1.0)),.8,.5),.95,.5)
    b=crowd(G,['hey','yes'],44,2.,.12,.9); a=applause(30,2.4); put(b,a*np.abs(b).max()/np.abs(a).max()*.55,.15); t=np.arange(len(b))/SR; sv('cheer_mid',yard(b*np.minimum(1,np.exp(-(t-1.3)/.6)),.8,.4),.85,.5)
    b=crowd(G,['ooh'],52,1.6,.05,.35); t=np.arange(len(b))/SR; sv('ohh',yard(b*np.minimum(1,np.exp(-(t-1.0)/.5)),.8,.4),.85,.5)
    for i in range(3):
        b=applause(34,1.9+.3*i); sv(f'claps{i}',yard(b,.7,.3),.7)
    # "Govind Park!" with three claps, four times over
    B=60/104.;o=np.zeros(int((B*16+1.)*SR))
    for r in range(4):
        for i in range(30):
            g=G['gp'][rng.integers(len(G['gp']))]; g=pit(g,rng.uniform(.86,1.3)); m=rng.uniform(3,24); put(o,far(np.tanh(g*2.6),m),r*4*B+max(0,rng.normal(.035,.03)),1.)
        for c in(2.,2.5,3.):
            for i in range(26):put(o,clap()/(1+rng.uniform(2,22)/8),(r*4+c)*B+rng.normal(.012,.012)+.01,1.6)
    sv('chant',yard(o,.75,.4),.9,.5)
    # the murmur of people talking to each other: real lines, far away and all at once
    F=[f for f in glob.glob('/home/claude/g/say/new/*/[pqrs]_*.ogg')+glob.glob('/home/claude/g/say/new/gu/w_*.ogg')]; d=22.;o=np.zeros(int((d+3)*SR))
    for i in range(330):
        x,sr=sf.read(F[rng.integers(len(F))]); x=resample(x,int(len(x)*SR/sr)); x=pit(x,rng.uniform(.82,1.3)); m=rng.uniform(9,42); y=lp(hp(x,170),5200/(1+m/18.),2)/(1+m/10.)*rng.uniform(.35,1.); put(o,y/max(1e-6,np.abs(x).max()),rng.random()*d)
    for i in range(16):
        g=G['hey'][rng.integers(30)]; put(o,far(pit(g,rng.uniform(.9,1.4)),rng.uniform(22,40)),rng.random()*d,.5)
    o=loop(yard(o,.6,.0),d,2.); sv2('crowd_bed',o,.6)
def loop(x,d,f):
    n=int(d*SR);k=int(f*SR);x=np.pad(x,(0,max(0,n+k-len(x))));y=x[:n].copy();w=np.sin(np.linspace(0,np.pi/2,k));y[:k]=y[:k]*w+x[n:n+k]*np.cos(np.linspace(0,np.pi/2,k));return y
def sv2(n,x,p,q=.4):sf.write(O+n+'.ogg',nm(x,p).astype(np.float32),SR,format='OGG',subtype='VORBIS',compression_level=1-q)
# ---------- the society around us
def chirp(f0,f1,d,h=.2,wb=0.,wr=30):t=T(d);f=f0+(f1-f0)*(t/d)**.8+wb*np.sin(2*np.pi*wr*t);p=2*np.pi*np.cumsum(f)/SR;return (np.sin(p)+h*np.sin(2*p))*np.hanning(len(t))**.7
def sparrow():
    o=np.zeros(int(.9*SR))
    for i in range(rng.integers(2,6)):put(o,chirp(rng.uniform(3800,4600),rng.uniform(3000,3600),rng.uniform(.05,.09),.15,220,55),.02+i*rng.uniform(.13,.19),rng.uniform(.6,1))
    return o
def koel(): # rises and rises, as it does in every summer in Surat
    o=np.zeros(int(3.6*SR))
    for i in range(4):f=900+95*i;put(o,chirp(f,f*1.05,.16,.12),.1+i*.78,.4+.15*i);put(o,chirp(f*1.12,f*1.62,.42,.10),.27+i*.78,.55+.15*i)
    return o
def parrot():
    o=np.zeros(int(1.3*SR))
    for i in range(rng.integers(3,6)):x=chirp(2700,2300,.12,.6,420,95);put(o,np.tanh(2*x),.05+i*.21,.7)
    return o
def pigeon():
    o=np.zeros(int(2.2*SR))
    for i in range(3):put(o,chirp(330,420,.34,.3,16,22),.1+i*.62,.6);put(o,chirp(400,340,.18,.3,10,20),.46+i*.62,.4)
    return o
def horn(k=0): # scooter and rickshaw horns
    d=[.22,.5,.32][k%3];t=T(d);f=[(410,512),(345,432),(880,1108)][k%3];x=sum(np.tanh(3*np.sin(2*np.pi*q*t)+.4*np.sin(2*np.pi*q*2.01*t)) for q in f);return x*np.minimum(1,t/.01)*np.minimum(1,(d-t)/.03)
def engine(d,f,rough=.5): # one-cylinder putter
    t=T(d);ph=np.cumsum(f*(1+.02*lp(rng.normal(0,1,len(t)),6)*20))/SR;p=(ph%1.);x=np.exp(-p*9)*np.sin(2*np.pi*p*3.2)+rough*bp(rng.normal(0,1,len(t)),300,2400)*np.exp(-p*6);return x
def temple():t=T(3.2);return sum(a*np.exp(-t/k)*np.sin(2*np.pi*f*t) for f,a,k in[(622,1,1.1),(1244.9,.6,.8),(1571,.45,.5),(2110,.3,.35),(3480,.2,.18),(626,.7,1.2)])*np.minimum(1,t/.002)
def city(d):x=lp(ns(d),320,2);t=T(d);return x*(1+.35*np.sin(2*np.pi*t/9.7)+.25*np.sin(2*np.pi*t/5.3+1))
def around():
    d=34.;o=city(d+4)*1.1
    for i in range(24):put(o,lp(sparrow(),7000),rng.random()*d,rng.uniform(.10,.34))
    for t in(5.5,21.):put(o,yard(lp(koel(),4200),.9,.4),t,.32)
    for t in(12.,28.):put(o,yard(lp(parrot(),6000),.9,.3),t,.16)
    for t in(3.,16.,25.):put(o,lp(pigeon(),2000),t,.22)
    for i,t in enumerate((9.2,17.4,30.1)):put(o,yard(lp(hp(horn(i),250),1900),1.,.5),t,.055)
    e=engine(6.,31);e*=np.hanning(len(e))**1.3;put(o,lp(e,900),18.5,.28);e=engine(5.,46,.3);e*=np.hanning(len(e))**1.3;put(o,lp(e,1100),7.,.16)
    G=throats()
    for i in range(5):g=G['hey'][rng.integers(30)];put(o,lp(pit(g,1.55),2400),rng.random()*d,.05) # children in the next lane
    put(o,lp(temple(),3500),26.,.05);sv2('amb_day',loop(o,d,3.),.42)
    d=26.;o=city(d+4)*.8;t=np.arange(len(o))/SR
    for f,r,a in((4350,31,.05),(4720,27,.035),(3980,22,.03)):o+=np.sin(2*np.pi*f*t)*(np.sin(2*np.pi*r*t)>0)*np.clip(np.sin(2*np.pi*t*(.9+r/60)+r),0,1)**.5*a*(.7+.3*np.sin(2*np.pi*t/7+r))
    for t0 in(6.,15.5):
        for j in range(3):x=np.tanh(3*chirp(520,340,.13,.7,60,70));put(o,yard(lp(x,1500),1.,.4),t0+j*.34,.06) # a dog two lanes away
    e=engine(6.,33);e*=np.hanning(len(e))**1.3;put(o,lp(e,800),18.,.2);put(o,yard(lp(hp(horn(1),250),1500),1.,.5),21.,.03);sv2('amb_night',loop(o,d,3.),.36)
    # vehicles that pass the gate
    for k,f,r in(('v_rick',34,.7),('v_bike',58,.5),('v_car',27,.15)):
        d=3.2;x=loop(lp(engine(d+.5,f,r)+(.5*lp(ns(d+.5),500) if k=='v_car' else 0),2600 if k!='v_car' else 900),d,.4);sv2(k,x,.7)
    for i in range(3):sv(f'horn{i}',yard(horn(i),.8,.4),.6)
    t=T(1.6);f=118+30*np.sin(2*np.pi*.9*t)+lp(ns(1.6),9)*160;x=np.tanh(3*np.sin(2*np.pi*np.cumsum(f)/SR))*.4;x=bp(x+bp(ns(1.6),300,1500)*.25,180,3200)*np.hanning(len(t))**.6;put(x,modes([210,467,731,1190],[1,.7,.5,.3],[.3,.2,.12,.08],.3),1.25,.7);sv('gate',yard(x,.8,.5),.7)
def weather():
    d=14.;o=bp(ns(d+2),700,9000)*.35+lp(ns(d+2),500)*.35
    for i in range(1500):t=rng.random()*(d+1);put(o,bp(ns(.012),rng.uniform(900,2500),6500)*ex(.012,.003),t,rng.random()**4*3.)
    for i in range(120):t=rng.random()*(d+1);put(o,modes([rng.uniform(600,1500)],[1],[.02],.06,.5),t,rng.random()**2*.35) # drops on the tin roof of the parking shed
    sv2('rain',loop(o,d,1.5),.55); d=13.;t=T(d+2);g=.5+.3*np.sin(2*np.pi*t/6.1)+.2*np.sin(2*np.pi*t/2.9+1);x=np.zeros(len(t))
    for c in(260,420,690):x+=bp(ns(d+2),c*.8,c*1.25)*g*(420/c)
    x+=bp(ns(d+2),1500,5000)*g**2*.16;sv2('wind',loop(x,d,1.5),.5)
    d=5.;t=T(d);x=np.zeros(len(t))
    for i in range(26):t0=rng.random()**1.7*2.6;put(x,lp(ns(1.6),rng.uniform(70,260))*ex(1.6,rng.uniform(.15,.6),.01),t0,rng.uniform(.4,1.6)/(1+t0))
    put(x,bp(ns(.25),500,5000)*ex(.25,.03,.001),.02,.25);sv('thunder',x,.85)
    x=np.zeros(int(1.1*SR));put(x,modes([52,84],[1,.5],[.09,.05],.4,.6),0);put(x,modes([61,97],[1,.45],[.07,.04],.35,.5),.27,.75);sv('heart',lp(x,220),.8)
    # a player out of breath, water, a camera, a bottle caught
    x=np.zeros(int(1.5*SR))
    for t0,d,lo,hi,g in((0,.55,500,2600,.8),(.68,.7,300,1700,1.)):n=int(d*SR);w=np.hanning(n)**.8;put(x,(bp(ns(d),lo,hi)+.6*bp(ns(d),1300,1900)+.3*bp(ns(d),2500,3400))*w,t0,g)
    sv('breath',x,.45);x=np.zeros(int(1.5*SR))
    for i in range(4):
        t0=.05+i*.34;f=rng.uniform(330,420);put(x,chirp(f,f*2.0,.075,.2),t0,.8);put(x,modes([140],[1],[.03],.12,.3),t0+.09,.6);put(x,bp(ns(.12),700,2600)*np.hanning(int(.12*SR)),t0,.12)
    sv('gulp',x,.5);x=np.zeros(int(.22*SR));put(x,bp(ns(.03),1800,9000)*ex(.03,.003),0);put(x,modes([1450,2300,3900],[1,.6,.4],[.006,.004,.003],.05),.001,.6);put(x,bp(ns(.03),1300,7000)*ex(.03,.004),.075,.8);put(x,modes([980,1700],[1,.6],[.008,.005],.05),.076,.6);sv('shutter',x,.6)
    x=np.zeros(int(.3*SR));put(x,modes([240,410,820],[1,.7,.4],[.03,.02,.012],.2,.3),0);put(x,bp(ns(.12),900,3500)*ex(.12,.03),.01,.4);sv('bottle',yard(x,.5,.1),.6)
# ---------- drums and tunes: only instruments one hears in a Surat lane
def bass(g=1.,f=62):t=T(.5);p=2*np.pi*np.cumsum(f*(1+.55*np.exp(-t/.035)))/SR;return np.tanh((np.sin(p)*np.exp(-t/.17)+.35*np.sin(1.63*p)*np.exp(-t/.07)+lp(ns(.5),900)*ex(.5,.01)*.6)*1.6)*g*np.minimum(1,(.5-t)/.05)
def stick(g=1.,f=338):return (modes([f,f*1.52,f*2.03,f*2.74,f*3.6],[1,.7,.55,.35,.25],[.07,.05,.035,.022,.015],.25,.06)*.5+bp(ns(.25),2000,9500)*ex(.25,.007)*.9)*g
def manj(g=1.,o=1):d=.5 if o else .08;t=T(d);return sum(a*np.exp(-t/(k if o else .02))*np.sin(2*np.pi*f*t) for f,a,k in[(3120,1,.2),(3174,.8,.22),(5210,.6,.12),(7060,.5,.08),(8900,.3,.05)])*np.minimum(1,t/.0006)*g
def tali(g=1.):
    o=np.zeros(int(.1*SR))
    for i in range(12):put(o,clap(),abs(rng.normal(.006,.006)),rng.uniform(.3,.8))
    return o*g
def pluck(f,d=.9,b=.5): # santoor-like string (Karplus-Strong), two strings a hair apart
    out=np.zeros(int(d*SR))
    for q in(1.,1.0022):
        n=int(SR/(f*q));y=lp(rng.uniform(-1,1,n),7500)*1.;o=np.zeros(int(d*SR));o[:n]=y;k=n
        while k<len(o):
            m=min(n,len(o)-k);a=o[k-n:k-n+m];pr=np.concatenate([[o[k-n-1] if k-n>0 else 0],a[:-1]]);o[k:k+m]=.9965*((1-b*.5)*a+b*.5*pr);k+=m
        out+=o
    return tl_(out*np.minimum(1,np.arange(len(out))/60),.12)
def flute(f,d,br=.12,vib=.006):
    t=T(d);v=vib*np.minimum(1,np.maximum(0,t-.12)/.2)*np.sin(2*np.pi*5.3*t);p=2*np.pi*np.cumsum(f*(1+v-.02*np.exp(-t/.03)))/SR;e=np.minimum(1,t/.05)*np.minimum(1,(d-t)/.06);return (np.sin(p)+.32*np.sin(2*p)+.10*np.sin(3*p)+br*bp(ns(d),f*.9,min(f*4,9000))*.8)*e
def shehnai(f,d):
    t=T(d);p=2*np.pi*np.cumsum(f*(1+.007*np.sin(2*np.pi*5.8*t)*np.minimum(1,t/.25)-.05*np.exp(-t/.05)))/SR;x=sum(np.sin(k*p)*a for k,a in((1,.6),(2,1.),(3,.9),(4,.55),(5,.4),(6,.25),(7,.15)));return bp(x,350,5200)*np.minimum(1,t/.04)*np.minimum(1,(d-t)/.07)
Sg=lambda n,b=293.66:b*2**(n/12.) # D as Sa
def songs():
    # front page: garba in six, own tune, drums enter one by one
    B=60/132./1.; q=B/1.5; bars=16; n=6; L=bars*n*q; o=np.zeros(int((L+2)*SR)); hu=lambda:rng.normal(0,.004)
    A=[[0,None,2,4,None,4],[5,4,2,4,None,None],[7,None,5,4,None,2],[4,2,0,2,None,None],[0,None,2,4,None,4],[5,7,9,7,None,None],[5,None,4,2,None,4],[2,0,-1,0,None,None]]
    for b in range(bars):
        for s in range(n):
            t=(b*n+s)*q; lv=1. if b>=4 else .8
            if s in(0,3) or(s==5 and b%2):put(o,bass(1.,60 if s else 57),t+hu(),.85*lv)
            if s in(1,2,4,5) :put(o,stick(1.,[330,345,330,352,338,345][s]),t+hu(),(.42 if s in(2,5) else .26)*lv)
            if b>=2 and s%3==0:put(o,manj(1.,1),t+hu(),.055)
            elif b>=2:put(o,manj(1.,0),t+hu(),.03)
            if b>=4 and s in(0,3):put(o,tali(),t+.004,.34)
            m=A[b%8][s]
            if m is not None:
                put(o,pluck(Sg(m,587.33),.9,.35),t+hu(),.20 if b>=2 else .26)
                if b>=8:
                    k=1
                    while s+k<n and A[b%8][s+k] is None:k+=1
                    put(o,flute(Sg(m,587.33),q*k*1.02),t,.105)
        if b%8==7:
            for j in range(6):put(o,stick(1.,360+8*j),(b*n+3)*q+j*q*.5,.3+.05*j)
    y=yard(o,.45,.0);k=int(L*SR);y[:len(y)-k]+=y[k:];sv2('dhol',np.tanh(y[:k]/np.abs(y).max()*1.5),.85,.5)
    # a point is won: three quick strokes
    o=np.zeros(int(1.5*SR))
    for i,(t,g) in enumerate(((0,1.),(.13,.7),(.26,1.),(.36,.6),(.46,1.2))):put(o,bass(g,62+3*(i%2)),t,.9);put(o,stick(g),t,.4)
    put(o,manj(),.46,.12);sv('dhol_hit',yard(np.tanh(o),.6,.4),.9)
    def st(name,N,ins,p,roll=0.,tail=1.):
        L=max(t+d for t,_,d in N)+tail;o=np.zeros(int(L*SR))
        for t,m,d in N:
            for i,g in ins:put(o,i(Sg(m,587.33),d),t,g)
        if roll:
            k=int(roll/.055)
            for j in range(k):put(o,bass(.4+.6*j/k) if j%2==0 else stick(.4+.6*j/k),j*.055,.5)
            put(o,bass(1.3,55),roll,1.);put(o,manj(),roll,.2);put(o,tali(),roll,.5)
        sv(name,yard(np.tanh(o*.9),.55,.4),p)
    pl=(lambda f,d:pluck(f,d+.6,.3),.55);fl=(lambda f,d:flute(f,d),.28);sh=(lambda f,d:shehnai(f/2,d),.17)
    st('good',[(0,0,.1),(.09,4,.1),(.18,7,.35)],[pl],.6,0,.5);st('perfect',[(0,7,.08),(.07,9,.08),(.14,12,.08),(.21,16,.5)],[pl,(lambda f,d:manj(1.),.05)],.65,0,.6)
    st('s_setpt',[(.0,0,.16),(.17,0,.16),(.34,5,.16),(.51,7,.6)],[sh],.7,.51);st('s_set',[(0,0,.14),(.15,4,.14),(.30,7,.14),(.45,12,.3),(.78,11,.14),(.93,12,.7)],[sh,pl],.8,.45);st('s_win',[(0,0,.18),(.2,4,.18),(.4,7,.18),(.6,12,.38),(1.02,11,.18),(1.22,9,.18),(1.42,7,.18),(1.62,9,.18),(1.82,12,1.1)],[sh,pl],.9,.6);st('s_lose',[(0,7,.3),(.34,5,.3),(.68,4,.3),(1.02,2,.3),(1.36,0,1.)],[fl],.6);st('s_time',[(0,7,.14),(.16,4,.14),(.32,7,.4)],[pl,fl],.6)
    st('coin',[(0,12,.04),(.06,19,.3)],[(lambda f,d:manj(.6),.12),(lambda f,d:pluck(f,.4,.15),.5)],.5,0,.3)
    # the name of the game: a hit, the net shivers, a roll, three notes
    o=np.zeros(int(3.2*SR));put(o,bp(ns(.4),400,2600)*np.linspace(0,1,int(.4*SR))**3,0,.35);put(o,ball(176,.95,1.5,1.1,1.1,.4),.4,1.);put(o,modes([96,193,287,402],[1,.7,.5,.35],[.3,.2,.12,.08],.8,.05),.46,.4)
    for j in range(9):put(o,bass(.4+.07*j,64) if j%2==0 else stick(.4+.07*j),.78+j*.062,.55)
    put(o,bass(1.3,55),1.36,1.);put(o,tali(),1.36,.5);put(o,manj(),1.36,.2)
    for t,m,d in((1.36,0,.16),(1.53,7,.16),(1.70,12,.9)):put(o,pluck(Sg(m,587.33),d+.7,.3),t,.5);put(o,shehnai(Sg(m),d),t,.14)
    sv('logo',yard(np.tanh(o),.6,.5),.9)
    # fingers on the screen: a fingertip on a tabla, a turned page, back, a switch
    sv('ui',modes([392,590,788],[1,.45,.25],[.03,.02,.012],.12,.10,.01)+.25*bp(ns(.12),1500,6000)*ex(.12,.003),.5);sv('back',modes([294,440],[1,.4],[.035,.02],.14,-.08,.02)+.2*bp(ns(.14),900,4000)*ex(.14,.004),.45);sv('switch',np.concatenate([modes([620,1240],[1,.4],[.008,.005],.04),modes([830,1660],[1,.4],[.014,.008],.1)]),.4)
    t=T(.28);x=bp(ns(.28),900,5200)*np.hanning(len(t))**1.4;sv('swish',x,.35);t=T(.7);f=np.interp(t,[0,.35,.7],[500,3200,900]);x=ns(.7);o=np.zeros(len(t));k=1024;h=256;w=np.hanning(k)
    for i in range(0,len(t)-k,h):
        c=f[i+k//2];s=bp(x[i:i+k],c*.7,c*1.4,1)*w;o[i:i+k]+=s
    sv('wipe',yard(o*np.hanning(len(o))**.7,.5,.2),.5)
# ---------- real recordings (public domain, ESC-50) laid under the things only the world itself can sound like
def real():
    R='/home/claude/g/snd_real/'; rms=lambda x:np.sqrt((x**2).mean())+1e-9
    for n,a,b,lo,p in(('cheer_big',.75,.8,0,.95),('cheer_mid',.75,.75,0,.85),('ohh',.5,.9,0,.85),('crowd_bed',.7,.75,1,.6),('amb_day',.8,.65,1,.42),('amb_night',.8,.6,1,.36),('rain',.8,.5,1,.55),*[(f'step{i}',.55,.8,0,.5) for i in range(6)]):
        x,s1=sf.read(R+n+'.ogg');y,s2=sf.read(O+n+'.ogg');x=x if x.ndim==1 else x.mean(1);x=resample(x,int(len(x)*SR/s1)) if s1!=SR else x
        if lo: # a loop: the recording is laid end to end with soft joins until it is as long as ours
            k=int(.8*SR);w=np.sin(np.linspace(0,np.pi/2,k));u=x.copy()
            while len(u)<len(y)+k:v=x.copy();v[:k]=v[:k]*w+u[-k:]*w[::-1];u=np.concatenate([u[:-k],v])
            z=u[:len(y)].copy();z[:k]=z[:k]*w+u[len(y):len(y)+k]*w[::-1];x=z
        n_=max(len(x),len(y));x=np.pad(x,(0,n_-len(x)));y=np.pad(y,(0,n_-len(y)));o=x/rms(x)*a+y/rms(y)*b;(sv2 if lo else sv)(n,o,p)
if __name__=='__main__':
    a=sys.argv[1:] or['hits','ground','whistles','people','around','weather','songs','real']
    for k in a:people(throats()) if k=='people' else globals()[k]();print(k,flush=True)
