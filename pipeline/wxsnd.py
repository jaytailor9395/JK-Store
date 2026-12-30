# rain and wind loops, distant thunder, heartbeat: all synthesised
import numpy as np,soundfile as sf
from scipy.signal import butter,sosfilt
SR=44100;O='game/snd/';rng=np.random.default_rng(9)
def bp(x,a,b,o=2):return sosfilt(butter(o,[a/(SR/2),b/(SR/2)],'band',output='sos'),x)
def lp(x,f,o=2):return sosfilt(butter(o,f/(SR/2),'low',output='sos'),x)
def loop(x,n,k=int(.8*SR)):
    y=x[:n].copy();y[:k]=y[:k]*np.sqrt(np.linspace(0,1,k))+x[n:n+k]*np.sqrt(np.linspace(1,0,k));return y
def nm(x,p):return x/np.abs(x).max()*p
def sv(n,x):sf.write(O+n+'.ogg',x.astype(np.float32),SR,format='OGG',subtype='VORBIS');print(n,round(len(x)/SR,2),round(float(np.sqrt((x**2).mean())),3))
n=10*SR;m=n+SR;w=rng.standard_normal(m)
r=bp(w,900,9000)*.5+bp(rng.standard_normal(m),250,900)*.35
d=np.zeros(m)
for _ in range(2600): # single drops on leaves, tin and soil
    i=rng.integers(0,m-3000);f=rng.uniform(700,4200);L=rng.integers(250,1100);t=np.arange(L)/SR;d[i:i+L]+=rng.uniform(.05,.5)**2*np.sin(2*np.pi*f*t*(1-.15*t*SR/L))*np.exp(-t*rng.uniform(220,700))
sv('rain',nm(loop(r/np.std(r)*.16+d/np.std(d)*.07,n),.6))
t=np.arange(m)/SR;g=.45+.28*np.sin(2*np.pi*t/10*1+.4)+.18*np.sin(2*np.pi*t/10*3+2)+.09*np.sin(2*np.pi*t/10*7);g=np.maximum(g,.06)
v=bp(rng.standard_normal(m),120,480)*g*1.6+bp(rng.standard_normal(m),500,1700)*g**2.2*.8;sv('wind',nm(loop(v,n),.55))
k=int(5.5*SR);t=np.arange(k)/SR;e=np.exp(-t/1.5)*(1-np.exp(-t/.25));h=lp(rng.standard_normal(k),140,4)*e*(1+.6*np.sin(2*np.pi*2.3*t)*np.exp(-t));sv('thunder',nm(h,.8))
k=int(3.0*SR);x=np.zeros(k)
for b in(0,.95,1.9):
    for o,a in((0,1),(.26,.7)):
        i=int((b+o)*SR);L=int(.22*SR);t=np.arange(L)/SR;x[i:i+L]+=a*np.sin(2*np.pi*(62*t-40*t**2))*np.exp(-t*20)*(1-np.exp(-t*400))
sv('heart',nm(x+.4*lp(np.tanh(3*x),300),.9))
