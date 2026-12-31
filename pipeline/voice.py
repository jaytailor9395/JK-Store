# Natural Indian voices (AI4Bharat Indic-TTS: FastPitch + HiFi-GAN, IIT Madras speakers), one male and one female per language.
import os,torch,numpy as np,json,re,warnings; warnings.filterwarnings('ignore')
os.environ['COQUI_TOS_AGREED']='1'
D='/home/claude/g/dl/tts/'
def fixcfg(l):
    p=D+l+'/fastpitch/config.json'; s=open(p).read(); s=s.replace('models/v1/',D); open(p,'w').write(s)
    if 'models/v1' in s: raise SystemExit('cfg')
_S={}
def syn(l):
    if l not in _S:
        fixcfg(l)
        from TTS.utils.synthesizer import Synthesizer
        _S[l]=Synthesizer(tts_checkpoint=D+l+'/fastpitch/best_model.pth',tts_config_path=D+l+'/fastpitch/config.json',tts_speakers_file=D+l+'/fastpitch/speakers.pth',vocoder_checkpoint=D+l+'/hifigan/best_model.pth',vocoder_config=D+l+'/hifigan/config.json',use_cuda=False)
    return _S[l]
SR=22050
def say(t,l='gu',who='male',speed=1.0,pitch=0.0,span=1.0):
    """pitch: shift in the model's own pitch units; span: how lively the melody is (1 = as read, 1.6 = excited)"""
    s=syn(l); m=s.tts_model; m.length_scale=1.0/speed
    if not hasattr(m,'_pp'):
        m._pp=m.pitch_predictor.forward
    def pp(x,mask,_f=m._pp):
        o=_f(x,mask); mu=(o*mask).sum()/mask.sum(); return ((o-mu)*span+mu+pitch)*mask
    m.pitch_predictor.forward=pp
    with torch.no_grad(): w=np.array(s.tts(t,speaker_name=who),dtype=np.float32)
    return w/max(1e-6,np.abs(w).max())
if __name__=='__main__':
    import soundfile as sf,sys,time
    print(syn('gu').tts_model.speaker_manager.name_to_id)
    for i,(t,w,sp,p,sn) in enumerate([('ગોવિંદ પાર્ક માં આપનું સ્વાગત છે. મેચ શરૂ થાય છે!','male',1,0,1),('જોરદાર સ્મેશ! સીધો જમીન પર!','male',1.12,.6,1.7),('જોરદાર સ્મેશ! સીધો જમીન પર!','female',1.1,.5,1.6),('પંદર, બાર. ગોવિંદ પાર્ક ની સર્વિસ','male',1,0,1)]):
        t0=time.time(); a=say(t,'gu',w,sp,p,sn); sf.write(f'/tmp/v{i}.wav',a,SR); print(i,len(a)/SR,round(time.time()-t0,1))
