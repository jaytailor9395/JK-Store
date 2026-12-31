# coach lines and commentary, spoken by the free Hindi voice reading Gujarati
import numpy as np,soundfile as sf,sys,librosa
from piper import PiperVoice,SynthesisConfig
from scipy.signal import butter,sosfilt,resample_poly
V=PiperVoice.load('/home/claude/vb/vits-piper-hi_IN-rohan-medium/hi_IN-rohan-medium.onnx');SR=V.config.sample_rate
def say(s,sp,ns):
    a=np.concatenate([c.audio_float_array for c in V.synthesize(s,SynthesisConfig(length_scale=1/sp,noise_scale=ns,noise_w_scale=.85))]);return a/np.abs(a).max()
def bp(x,a,b):return sosfilt(butter(2,[a/(SR/2),b/(SR/2)],'band',output='sos'),x)
def trim(x):
    e=np.where(np.abs(x)>.015)[0];return x[max(0,e[0]-300):e[-1]+1500]
def out(n,x,p=.85):
    x=trim(x);x=np.tanh(x*1.5);x=x/np.abs(x).max()*p;sf.write(f'game/snd/{n}.ogg',x.astype('f4'),SR,format='OGG',subtype='VORBIS');return round(len(x)/SR,1)
C={0:(1.0,.0,.75,[ 'ध्यान थी रमो, आपणे करी शकीए','श्वास लो, पछी सर्व करो','सरस! आवी ज रीते','वाह! बहु सरस','कंई वांधो नहि, आगळ जुओ','भूली जाओ, नवो पोइन्ट','नवो खेलाडी आवे छे']),
 1:(1.12,-3.0,.9,['आ शुं करो छो? ध्यान राखो!','पग चलावो! ऊभा ना रहो!','हां! आ थई ने वात!','जोर थी मारो!','आवी भूल फरी नहि चाले!','ब्लोक मां ऊंचा कूदो!','बदली! जल्दी जाओ!']),
 2:(1.15,2.2,.95,['अरे मज्जा करो यार, जीत आपणी ज छे!','पाणी पी लो, पछी धमाल!','ओ हो हो! शुं स्मैश छे!','धमाल भाई, धमाल!','चालसे, चालसे! फाफडा पछी खाशुं!','अरे रे! बोल ने पकडो भाई!','चल दोस्त, तारो वारो!'])}
if len(sys.argv)<2 or 'coach' in sys.argv:
    for i,(sp,ps,ns,L) in C.items():
        r=[]
        for k,s in enumerate(L):
            a=say(s,sp,ns);a=librosa.effects.pitch_shift(a,sr=SR,n_steps=ps) if ps else a;r.append(out(f'co{i}_{k}',bp(a,140,6500)))
        print('coach',i,r)
M=['गोविंद पार्क मां आपनुं स्वागत छे. मैच शरू थाय छे!','केटली लांबी रैली!','जोरदार स्मैश!','सीधो जमीन पर! कोई अटकावी ना शके!','दीवाल जेवो ब्लोक!','सर्विस मां ज पोइन्ट!','अद्भुत बचाव!','गोविंद पार्क आगळ!','सामे वाळी टीम आगळ नीकळी','स्कोर बराबर!','टाइम आउट लेवायो छे','नवो खेलाडी मैदान मां','रिव्यू मांग्यो छे. जोईए शुं थाय छे','निर्णय बदलायो!','अम्पायर नो निर्णय साचो छे','अम्पायर नो निर्णय चालु रहेशे','शुं मैच हती! जबरजस्त!','नेट ने अड्यो! पोइन्ट सामे गयो','लाइन पर पग! फाउल!','हवे छेल्लो पोइन्ट!']
r=[]
for k,s in enumerate(M):
    a=bp(say(s,1.08,.85),110,7500);r.append(out(f'cm{k}',a+.12*np.r_[np.zeros(900),a[:-900]],.8))
print('commentary',r)
