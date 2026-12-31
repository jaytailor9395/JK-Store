import sherpa_onnx,soundfile as sf,sys,json,glob,re,difflib,os
D='/home/claude/g/dl/asr/'+[x for x in os.listdir('/home/claude/g/dl/asr') if x.startswith('sherpa')][0]+'/'
R=sherpa_onnx.OfflineRecognizer.from_omnilingual_asr_ctc(model=D+'model.int8.onnx',tokens=D+'tokens.txt',num_threads=2)
J=json.load(open('/home/claude/g/say/jobs.json')); O='/home/claude/g/game/snd/say/'
def hear(p):
    a,sr=sf.read(O+p+'.ogg',dtype='float32'); s=R.create_stream(); s.accept_waveform(sr,a); R.decode_stream(s); return s.result.text,len(a)/sr
dv=lambda t:''.join(chr(ord(c)-0x180) if 0x0a80<=ord(c)<=0x0aff else c for c in t).replace('ँ','ं').replace('़','')
cl=lambda t:re.sub(r'[\s!?.,।]+','',dv(t)).lower()
if __name__=='__main__':
    P=sys.argv[1:]; P=[p for p in J if os.path.exists(O+p+'.ogg') and (not P or any(x in p for x in P))]; S=[]
    for p in P:
        h,d=hear(p); r=difflib.SequenceMatcher(None,cl(J[p][0]),cl(h)).ratio(); S.append((r if re.search('[\u0900-\u097f\u0a80-\u0affa-z]',h) else .5,p,J[p][0],h,round(d,1)))
    S.sort()
    for x in S[:int(os.environ.get('N','40'))]: print('%.2f %-14s %4.1fs %s  =>  %s'%(x[0],x[1],x[4],x[2],x[3]))
    print('mean',sum(x[0] for x in S)/len(S),len(S))
