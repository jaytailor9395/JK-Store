# All voices of the game: umpire, commentary (brother / sister), three coaches, two players, crowd - in six ways of speaking
import sys,os,numpy as np,soundfile as sf,json,zlib
sys.path.insert(0,'/home/claude/g/say')
from kk import ko,ph,SR
from scipy.signal import butter,sosfilt,resample_poly,fftconvolve
from fractions import Fraction
O=os.environ.get('SAYOUT','/home/claude/g/say/new/'); ST=['gu','su','ka','ad','hi','en']; LG=dict(gu='gu',su='gu',ka='gu',ad='gu',hi='hi',en='en')
L={}
for l in open('/home/claude/g/say/lines.txt',encoding='utf8'):
    if l.strip() and l[0]!='#':
        c=[x.strip() for x in l.split('|')]; L[c[0]]=c[1:]
# every person on the ground is his own mix of voices
VC={'ump':{'hm_omega':.55,'am_michael':.45},'com':{'hm_psi':.5,'am_puck':.5},'fem':{'hf_alpha':.6,'af_bella':.4},'k0':{'hm_omega':.6,'am_onyx':.4},'k1':{'hm_psi':.45,'am_fenrir':.55},'k2':{'hm_omega':.4,'am_echo':.6},
 'p':{'hm_psi':.6,'am_fenrir':.4},'q':{'hm_omega':.6,'am_adam':.4},'r':{'hm_psi':.5,'am_liam':.5},'s':{'hm_omega':.5,'am_eric':.5}}
def person(t,lg,who,r,sp): # r: size of the voice (1.05 = younger, .95 = heavier), done by resampling so it stays clean
    a=ko(ph(t,lg),VC[who] if isinstance(who,str) else who,sp/r); f=Fraction(1/r).limit_denominator(60); return resample_poly(a,f.numerator,f.denominator) if r!=1 else a
def bp(x,a,b): return sosfilt(butter(2,[a/(SR/2),min(.97,b/(SR/2))],'band',output='sos'),x)
def shelf(x,f,g): h=sosfilt(butter(1,f/(SR/2),'high',output='sos'),x); return x+h*(g-1)
def trim(x,pre=300,post=2600): # the last breath of a word ('point', 'out') is very soft: keep it
    e=np.where(np.abs(x)>.008)[0]; x=x[max(0,e[0]-pre):e[-1]+post].copy(); n=min(500,len(x)//4); x[-n:]*=np.linspace(1,0,n); return x
def echo(x,L): # open ground: single soft returns from the buildings
    n=len(x)+int(.42*SR); y=np.zeros(n); y[:len(x)]=x
    for d,g,lp in L:
        k=int(d*SR); q=sosfilt(butter(1,lp/(SR/2),'low',output='sos'),x)*g; y[k:k+len(q)]+=q
    return y
def out(p,x,pk=.86,drv=1.5):
    x=np.tanh(x/np.abs(x).max()*drv); rms=np.sqrt(np.mean(x[np.abs(x)>.02]**2)); x=x*min(pk/np.abs(x).max(),.30/rms if rms>0 else 1); os.makedirs(os.path.dirname(O+p),exist_ok=True); sf.write(O+p+'.ogg',x.astype('f4'),SR,format='OGG',subtype='VORBIS')
def ump(t,lg,sp=1.0,*_): return echo(shelf(bp(trim(person(t,lg,'ump',1.0,sp)),90,11000),3000,1.15),[(.055,.10,3000),(.13,.045,1800)])
def com(t,lg,fem,hot): # through the ground's loudspeaker, but a good one
    a=person(t,lg,'fem' if fem else 'com',1.0,1.10 if hot else 1.03); return echo(np.tanh(bp(trim(a),110,10500)*1.15),[(.07,.07,3200),(.16,.035,2000)])
KP={0:(.97,.96),1:(1.0,1.10),2:(1.03,1.08)}
def coach(t,lg,c): r,sp=KP[c]; return echo(shelf(bp(trim(person(t,lg,'k%d'%c,r,sp)),90,11000),3000,1.15),[(.05,.06,2600)])
HOT=('p_mad','p_hit','p_block','p_win','p_mine','p_go','p_ow','p_set')
PR={'p':1.02,'q':.98,'r':1.06,'s':1.0}
def player(t,lg,k,b): h=k.startswith(HOT); return echo(shelf(bp(trim(person(t,lg,b,PR[b],1.14 if h else 1.04)),100,11500),3000,1.3 if h else 1.15),[(.045,.07,2600)])
def crowd(t,lg,sd):
    r=np.random.default_rng(sd); M=['hm_omega','hm_psi','am_fenrir','am_puck','am_adam','am_liam','am_eric']; F=['hf_alpha','hf_beta','af_bella','af_nova']; V=[]
    for k in range(9): L=F if k in(3,6,8) else M; a,b=r.choice(L,2,replace=False); w=r.uniform(.35,.65); V.append((trim(person(t,lg,{a:w,b:1-w},r.uniform(.93,1.12),1.08*r.uniform(.93,1.07))),int(abs(r.normal(0,.07))*SR),r.uniform(.45,1.0)))
    y=np.zeros(max(len(a)+d for a,d,_ in V)+10)
    for a,d,g in V: y[d:d+len(a)]+=a*g
    return echo(bp(y,130,8500),[(.05,.25,2600),(.12,.18,1800),(.23,.10,1300)])
W={'gu':'શૂન્ય એક બે ત્રણ ચાર પાંચ છ સાત આઠ નવ દસ અગિયાર બાર તેર ચૌદ પંદર સોળ સત્તર અઢાર ઓગણીસ વીસ એકવીસ બાવીસ ત્રેવીસ ચોવીસ પચ્ચીસ છવ્વીસ સત્તાવીસ અઠ્ઠાવીસ ઓગણત્રીસ ત્રીસ એકત્રીસ બત્રીસ તેત્રીસ ચોત્રીસ પાંત્રીસ છત્રીસ સાડત્રીસ આડત્રીસ ઓગણચાલીસ ચાલીસ'.split(),
 'hi':'ज़ीरो एक दो तीन चार पाँच छह सात आठ नौ दस ग्यारह बारह तेरह चौदह पंद्रह सोलह सत्रह अठारह उन्नीस बीस इक्कीस बाईस तेईस चौबीस पच्चीस छब्बीस सत्ताईस अट्ठाईस उनतीस तीस इकतीस बत्तीस तैंतीस चौंतीस पैंतीस छत्तीस सैंतीस अड़तीस उनतालीस चालीस'.split(),
 'en':['zero','one','two','three','four','five','six','seven','eight','nine','ten','eleven','twelve','thirteen','fourteen','fifteen','sixteen','seventeen','eighteen','nineteen']+[a+('' if not b else ' '+b) for a in('twenty','thirty') for b in('','one','two','three','four','five','six','seven','eight','nine')]+['forty']}
T={'gp':('ગોવિંદ પાર્ક','गोविंद पार्क','Govind Park'),'amroli':('અમરોલી','अमरोली','Amroli'),'motavarachha':('મોટા વરાછા','मोटा वराछा','Mota Varachha'),'katargam':('કતારગામ','कतारगाम','Katargam'),'adajan':('અડાજણ','अडाजण','Adajan'),'rander':('રાંદેર','रांदेर','Rander'),'dabholi':('ડભોલી','डभोली','Dabholi'),'sunrise':('સનરાઇઝ','सनराइज़','Sunrise'),'kiritnagar':('કિરીટનગર','किरीटनगर','Kirit Nagar'),'devikrupa':('દેવીકૃપા','देवीकृपा','Devi Krupa'),'kosad':('કોસાડ','कोसाड','Kosad')}
N='JAY જય जय Jay|Dhruv ધ્રુવ ध्रुव Dhruv|Parth પાર્થ पार्थ Parth|Mohit મોહિત मोहित Mohit|Asli અસલી असली Asli|Meet મીત मीत Meet|Harshil હર્ષિલ हर्षिल Harshil|Sunny સની सनी Sunny|Neel નીલ नील Neel|Ankit અંકિત अंकित Ankit|Hiren હિરેન हिरेन Hiren|Krish ક્રિશ क्रिश Krish|Montu મોન્ટુ मोंटू Montu|Pratik પ્રતીક प्रतीक Pratik|Vicky વિકી विक्की Vicky|Raju રાજુ राजू Raju|Bhavin ભાવિન भाविन Bhavin|Kano કાનો कानो Kano|Jigo જીગો जीगो Jigo|Chintan ચિંતન चिंतन Chintan|Lalo લાલો लालो Lalo|Darshan દર્શન दर्शन Darshan|Mitul મિતુલ मितुल Mitul|Tejas તેજસ तेजस Tejas|Bharat ભરત भरत Bharat|Sagar સાગર सागर Sagar|Kalpesh કલ્પેશ कल्पेश Kalpesh|Nikul નિકુલ निकुल Nikul'
N=[x.split(' ') for x in N.split('|')]
J=[]
def add(p,f,*a): J.append((p,f,a))
for k,v in L.items():
    for si,s in enumerate(ST):
        t=v[si]; lg=LG[s]; q=k.split('_',1)
        if k[0]=='u': add(f'{s}/{k}',ump,t,lg)
        elif k[0]=='c': h=not q[1].startswith(('tout','rev','medi','sub','spon')); add(f'{s}/{k}',com,t,lg,False,h); add(f'{s}/f_{q[1]}',com,t,lg,True,h)
        elif k[0]=='k': add(f'{s}/{k}',coach,t,lg,int(k[1]))
        elif k[0]=='p': [add(f'{s}/{z}_{q[1]}',player,t,lg,k,z) for z in 'pqrs']
        elif k[0]=='m': add(f'{s}/{k}',player,t,lg,k,'p')
        elif k[0]=='w': add(f'{s}/{k}',crowd,t,lg,zlib.crc32((k+s).encode()))
for li,lg in enumerate(['gu','hi','en']):
    e='।' if lg=='hi' else '.'
    for i,w in enumerate(W[lg]): add(f'n/{lg}/a{i}',ump,w+',',lg,1.0,.35,1.2); add(f'n/{lg}/b{i}',ump,w+e,lg,1.0,.0,1.2)
    for k,v in T.items(): add(f'n/{lg}/t_{k}',ump,v[li]+e,lg,1.0,.2,1.3)
    for x in N: add(f'n/{lg}/x_{x[0]}',com,x[1+li]+'!',lg,False,True); add(f'n/{lg}/y_{x[0]}',com,x[1+li]+'!',lg,True,True); add(f'n/{lg}/z_{x[0]}',player,x[1+li]+'!',lg,'p_hit','pqrs'[len(x[0])%4])
if __name__=='__main__':
    json.dump({s:{k:v[i] for k,v in L.items()} for i,s in enumerate(ST)},open('/home/claude/g/game/res/say.json','w'),ensure_ascii=False,separators=(',',':'))
    json.dump({p:(a[0],a[1]) for p,f,a in J},open('/home/claude/g/say/jobs.json','w'),ensure_ascii=False)
    if sys.argv[1]=='n': print(len(J)); sys.exit()
    if sys.argv[1]=='only': J=[j for j in J if any(j[0].endswith(x) or x in j[0] for x in sys.argv[2:])]
    else: a,b=int(sys.argv[1]),int(sys.argv[2]); J=[j for i,j in enumerate(sorted(J,key=lambda j:j[2][1])) if i%b==a]
    for i,(p,f,a) in enumerate(J):
        if os.path.exists(O+p+'.ogg') and sys.argv[1]!='only': continue
        try: out(p,f(*a))
        except Exception as e: print('ERR',p,a[0],e,flush=True)
        if i%50==0: print(i,len(J),flush=True)
    print('done',flush=True)
