# Kokoro-82M (Apache 2.0): one voice is a mix of several, so every person on the ground sounds different
import numpy as np,onnxruntime as ort,json
from kokoro_onnx.config import DEFAULT_VOCAB as V
from phonemizer.backend import EspeakBackend
from phonemizer.backend.espeak.wrapper import EspeakWrapper
import espeakng_loader
EspeakWrapper.set_library(espeakng_loader.get_library_path()); EspeakWrapper.set_data_path(espeakng_loader.get_data_path())
B={}; SR=24000
o=ort.SessionOptions(); o.intra_op_num_threads=1; S=ort.InferenceSession('/home/claude/g/dl/ko/kokoro-v1.0.onnx',o,providers=['CPUExecutionProvider']); VO=np.load('/home/claude/g/dl/ko/voices-v1.0.bin')
def ph(t,l):
    k={'en':'en-us'}.get(l,l)
    if k not in B: B[k]=EspeakBackend(k,preserve_punctuation=True,with_stress=True)
    p=B[k].phonemize([t.replace('।','.')])[0].strip(); return p.replace('ʱ','ʰ').replace('ɭ','ɽ')
def mix(m): return sum(VO[k]*w for k,w in m.items())/sum(m.values())
def ko(p,m,sp=1.0):
    t=[V[c] for c in p if c in V][:508]; v=mix(m); n=S.get_inputs()
    d={n[0].name:np.array([[0,*t,0]],np.int64),n[1].name:v[len(t)].astype(np.float32),n[2].name:np.array([sp],np.float32) if 'float' in n[2].type else np.array([int(sp)],np.int32)}
    return S.run(None,d)[0].reshape(-1)
